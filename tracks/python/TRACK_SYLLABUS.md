# Python / Django Track Syllabus

**Container profile:** `python` (`make up STACK=python`, host port `127.0.0.1:8001` → container `8000`)  
**Workspace mount:** `./tracks/python:/workspace:Z`  
**Rotation day:** Saturday

This track progresses through 4 mastery-gated tiers. Do not advance to the next tier until the current tier's advancement gate is met without AI code completion.

---

## Tier 1 — Python Koans & Core Idioms

- **Primary repo:** `gregmalcolm/python_koans` (clone with `./scripts/clone-tier1.sh python`)
- **Focus areas:**
  - Built-in types, mutability vs immutability, comprehensions, slicing, unpacking
  - Functions, decorators, generators, iterators, context managers, exceptions
  - Classes, dunder methods, descriptors, modules, and unit testing basics
- **Advancement gate (T1 → T2):**
  - Complete all `python_koans` paths cleanly using `uv run` / `python3`.

---

## Tier 2 — Idiomatic Python & Exercism

- **Primary resource:** Exercism Python track (`exercism download --track=python --exercise=<slug>`)
- **Focus areas:**
  - Type annotations (`typing`, `Protocol`, `dataclass`), clean exception design
  - `pathlib`, `itertools`, `functools`, `collections`, standard library mastery
  - Test-driven iteration using `pytest` and `sniffer` (both pre-installed in the container)
- **Advancement gate (T2 → T3):**
  - Solve at least 15 Exercism Python exercises passing `pytest` cleanly.

---

## Tier 3 — Django & DRF Katas

Build focused katas inside `/workspace/katas/` managed with `uv` and backed by PostgreSQL.

- **Required katas:**
  1. **Custom QuerySets & Managers:** Encapsulate reusable filtering/business queries on `models.QuerySet.as_manager()`, keeping views thin.
  2. **`Q` / `F` / Subqueries & `assertNumQueries`:** Write efficient aggregations, annotations, conditional updates with `F()`, `Subquery`/`OuterRef`, and verify query counts with `select_related`/`prefetch_related` + `assertNumQueries`.
  3. **Middleware & `transaction.atomic()`:** Custom request/timing/error middleware, strict atomic state transitions, and row-level locking (`select_for_update()`) or optimistic version checks.
  4. **DRF Serializers & Permissions:** Explicit read/write serializers, validation hooks, custom permission classes (`admin`/`member` RBAC), pagination, filtering, and consistent error responses.
  5. **Background Jobs (Celery / Huey):** Offload slow work (CSV export or webhook delivery) with Redis broker, idempotent retries, and persisted job status.
- **Advancement gate (T3 → T4):**
  - All 5 katas pass `pytest` against PostgreSQL with explicit query-count assertions (`assertNumQueries`) on list/detail endpoints.

---

## Tier 4 — Capstone (Multi-Project Issue & Inventory Tracker)

Implement the shared specification in [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) under `/workspace/capstone/`.

- **Stack targets:** Python 3.13 + Django + Django REST Framework + PostgreSQL + Celery/Huey (Redis) + `pytest`.
- **Parity checklist:**
  - JWT access + rotating refresh tokens, `admin`/`member` RBAC
  - Paginated/filtered CRUD across projects, issues, and inventory items
  - Atomic state transitions with `audit_logs` inside `transaction.atomic()`
  - Concurrency guard via optimistic locking (`version`) or `select_for_update()`
  - Async background job endpoint (`202 Accepted` + job polling/download)
  - PostgreSQL integration tests verifying auth, RBAC, rollback, query budgets, and concurrent update conflict (`409 Conflict`)
