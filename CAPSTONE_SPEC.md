# Capstone Specification — Multi-Project Issue & Inventory Tracker

Shared Tier 4 OpenAPI-style specification implemented across backend stacks (**Rust/Axum**, **Go/Gin**, **PHP/Laravel**, **Java/Spring Boot**, **Python/Django**, **TS/Node**, and/or **TS/Bun**) and consumed by the **React** and/or **Vue 3** frontends.

Keeping one strict contract ensures every backend is swappable behind the same frontend client and enables true cross-stack parity testing.

---

## 1. Conventions

- **Base URL:** `/api/v1`
- **Content-Type:** `application/json` (except CSV download `text/csv`)
- **IDs:** UUID v4 strings
- **Timestamps:** ISO-8601 UTC (`2026-12-22T12:00:00Z`)
- **Pagination:** Offset or cursor query params; standard response envelope:
  ```json
  {
    "data": [],
    "meta": { "page": 1, "per_page": 20, "total": 42, "total_pages": 3 }
  }
  ```
- **Error Envelope:**
  ```json
  {
    "error": {
      "code": "CONFLICT",
      "message": "Resource version mismatch",
      "details": {}
    }
  }
  ```
  Standard HTTP statuses: `400`, `401`, `403`, `404`, `409`, `422`, `500`.

---

## 2. Database Schema (PostgreSQL 17)

Use the shared `postgres` service (`postgresql://train:train_password@postgres:5432/train_dev`, ideally in a per-stack database or schema so stacks do not collide).

| Table | Key Columns |
| --- | --- |
| `users` | `id` (UUID PK), `email` (UNIQUE), `password_hash`, `role` (`admin` \| `member`), `created_at` |
| `refresh_tokens` | `id` (UUID PK), `user_id` (FK), `token_hash` (UNIQUE), `expires_at`, `revoked_at` (NULLABLE), `created_at` |
| `projects` | `id` (UUID PK), `key` (UNIQUE short code, e.g. `OPS`), `name`, `description`, `created_by` (FK), `created_at`, `updated_at` |
| `issues` | `id` (UUID PK), `project_id` (FK), `title`, `description`, `status` (`open` \| `in_progress` \| `blocked` \| `closed`), `priority` (`low` \| `medium` \| `high` \| `critical`), `assignee_id` (FK NULLABLE), `version` (INT NOT NULL DEFAULT 1), `created_at`, `updated_at` |
| `inventory_items` | `id` (UUID PK), `project_id` (FK), `sku` (UNIQUE per project), `name`, `quantity` (INT NOT NULL CHECK >= 0), `reserved_quantity` (INT NOT NULL DEFAULT 0 CHECK >= 0), `version` (INT NOT NULL DEFAULT 1), `updated_at` |
| `audit_logs` | `id` (UUID PK), `project_id` (FK NULLABLE), `actor_id` (FK), `entity_type` (`issue` \| `inventory_item` \| `project`), `entity_id` (UUID), `action` (TEXT), `before_state` (JSONB), `after_state` (JSONB), `created_at` |
| `jobs` | `id` (UUID PK), `project_id` (FK NULLABLE), `requested_by` (FK), `type` (`csv_export` \| `webhook`), `status` (`queued` \| `running` \| `completed` \| `failed`), `result_path` (TEXT NULLABLE), `error_message` (TEXT NULLABLE), `created_at`, `updated_at` |

---

## 3. Authentication & RBAC

- **Access token:** Short-lived JWT (15 min) signed with HMAC or asymmetric key, sent as `Authorization: Bearer <token>`.
- **Refresh token:** Rotating opaque or JWT refresh token (7 days), hashed at rest in `refresh_tokens`. Rotating invalidates the previous token; reuse of a revoked token must fail with `401`.
- **Roles:**

| Action | `admin` | `member` |
| --- | :---: | :---: |
| Register / Login / Refresh / Logout | Yes | Yes |
| Read projects, issues, inventory items | Yes | Yes |
| Create / Update / Delete projects | Yes | No (`403`) |
| Create / Update / Transition issues | Yes | Yes |
| Delete issues | Yes | No (`403`) |
| Create / Adjust inventory items | Yes | Reserve/Release only (`403` on delete/seed) |
| Read `audit_logs` | Yes | Project-scoped read-only or `403` |
| Trigger CSV export / webhook job | Yes | Yes (own jobs only) |

---

## 4. API Endpoints

### Health
- `GET /api/v1/health` → `200 OK` `{ "status": "ok", "db": "ok" }`

### Auth
- `POST /api/v1/auth/register` — `{ email, password }` → `201 Created` (assigns `member`; seed `admin` via CLI/migration)
- `POST /api/v1/auth/login` — `{ email, password }` → `200 OK` `{ access_token, refresh_token, user }`
- `POST /api/v1/auth/refresh` — `{ refresh_token }` → `200 OK` rotated token pair (`401` on invalid/revoked)
- `POST /api/v1/auth/logout` — revoke refresh token → `204 No Content`
- `GET /api/v1/auth/me` — current authenticated user profile

### Projects
- `GET /api/v1/projects?page=1&per_page=20&q=`
- `POST /api/v1/projects` (`admin`) — `{ key, name, description }`
- `GET /api/v1/projects/:projectId`
- `PATCH /api/v1/projects/:projectId` (`admin`)
- `DELETE /api/v1/projects/:projectId` (`admin`)

### Issues (Paginated, Filtered, Versioned)
- `GET /api/v1/projects/:projectId/issues?status=&priority=&assignee_id=&q=&sort=updated_at:desc&page=1&per_page=20`
- `POST /api/v1/projects/:projectId/issues`
- `GET /api/v1/issues/:issueId`
- `PATCH /api/v1/issues/:issueId` — requires `version`; rejects stale versions with `409 Conflict`
- `POST /api/v1/issues/:issueId/transitions` — atomic transactional state change:
  - Body: `{ to_status, version, comment? }`
  - Allowed transitions:
    - `open` → `in_progress` | `blocked` | `closed`
    - `in_progress` → `blocked` | `closed` | `open`
    - `blocked` → `in_progress` | `closed`
    - `closed` → `open` (reopen; `admin` only)
  - Must run in a **single DB transaction**: verify transition rule, verify `version` (or lock row with `SELECT ... FOR UPDATE`), update row + increment `version`, insert `audit_logs` record.
- `DELETE /api/v1/issues/:issueId` (`admin`)

### Inventory Items (Concurrency-Guarded)
- `GET /api/v1/projects/:projectId/inventory?sku=&low_stock=&page=1&per_page=20`
- `POST /api/v1/projects/:projectId/inventory` (`admin`)
- `GET /api/v1/inventory/:itemId`
- `POST /api/v1/inventory/:itemId/adjust` — atomic delta adjustment inside a DB transaction using **either** optimistic locking (`WHERE id = $1 AND version = $2`) **or** pessimistic row lock (`SELECT ... FOR UPDATE`):
  - Body: `{ delta, kind: "restock" | "reserve" | "release" | "consume", version? }`
  - Must enforce `quantity >= 0` and `0 <= reserved_quantity <= quantity` (returning `409 Conflict` or `422 Unprocessable Entity` on violation) and write an `audit_logs` row.
- `DELETE /api/v1/inventory/:itemId` (`admin`)

### Audit Logs
- `GET /api/v1/projects/:projectId/audit-logs?entity_type=&entity_id=&page=1&per_page=20`

### Async Background Jobs (CSV Export or Webhook)
- `POST /api/v1/projects/:projectId/exports/issues` → `202 Accepted` `{ job_id, status: "queued" }`
  - Worker generates a CSV export (or sends a signed webhook POST) asynchronously via Redis queue / worker task, updates `jobs.status` (`running` → `completed` / `failed`).
- `GET /api/v1/jobs/:jobId` → `{ id, type, status, error_message, created_at, updated_at }`
- `GET /api/v1/jobs/:jobId/download` → streams `text/csv` when `status === "completed"` (`409` if not ready)

---

## 5. Frontend Requirements (React & Vue 3)

Both `tracks/ts/react` and `tracks/ts/vue` clients must support pointing at any backend via `VITE_API_BASE_URL`:

1. **Auth flow:** Login/register, automatic single-flight access-token refresh on `401`, clean logout.
2. **RBAC-aware UI:** Hide or disable `admin`-only actions for `member` users (never rely on UI hiding alone; backend enforces `403`).
3. **Projects, Issues & Inventory views:** URL-synced filters, pagination, sorting, and Zod-validated create/edit forms.
4. **Concurrency conflict UX:** When a `PATCH` / transition / adjustment returns `409 Conflict`, surface a clear conflict banner with a button to reload the latest version.
5. **Async export UX:** Trigger CSV export, poll `GET /api/v1/jobs/:jobId` until `completed`/`failed`, and provide a download action.

---

## 6. Minimum PostgreSQL Integration Tests

Every backend implementation must include automated tests run against real PostgreSQL covering:

1. Auth happy path + invalid credentials (`401`) + refresh rotation + revoked refresh reuse (`401`).
2. RBAC enforcement (`member` receives `403` on `admin`-only routes).
3. Pagination and multi-filter querying on issues and inventory items.
4. Atomic state transition writes both the updated row and an `audit_logs` row — and rolls back cleanly if an error occurs mid-transaction.
5. Concurrent modification test (two overlapping requests using the same `version` or racing to reserve the last unit of inventory): exactly one succeeds and the other gets `409 Conflict` (no negative stock, no lost update).
6. Async job lifecycle test (`202` → worker runs → `completed` → downloadable CSV).
