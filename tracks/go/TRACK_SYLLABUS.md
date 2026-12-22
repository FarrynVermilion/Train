# Go / Gin Track Syllabus

**Container profile:** `go` (`make up STACK=go`, port `127.0.0.1:8080`)  
**Workspace mount:** `./tracks/go:/workspace:Z`  
**Rotation day:** Tuesday

This track progresses through 4 mastery-gated tiers. Do not advance to the next tier until the current tier's advancement gate is met without AI code completion.

---

## Tier 1 — Go Fundamentals & Tooling

- **Primary repo:** `mauricioabreu/golings` (clone with `./scripts/clone-tier1.sh go`; CLI binary pre-installed in the `go` container)
- **Alternative:** `stonecharioteer/goforgo`
- **Focus areas:**
  - Zero values, slices, maps, structs, pointers, methods, interfaces
  - Explicit error handling, `errors.Is` / `errors.As`, wrapping with `%w`
  - Goroutines, channels, `select`, `sync.WaitGroup`, `sync.Mutex`, `context.Context`
  - Standard library idioms (`io.Reader`/`Writer`, `net/http`, `encoding/json`)
- **Advancement gate (T1 → T2):**
  - Pass all exercises in `golings` (or `goforgo`).
  - Run `go vet ./...` cleanly on every completed exercise.

---

## Tier 2 — Test-Driven Go & Idiomatic Design

- **Primary resources:**
  - `quii/learn-go-with-tests` (clone into `/workspace/learn-go-with-tests`)
  - Exercism Go track (`exercism download --track=go --exercise=<slug>`)
- **Focus areas:**
  - Table-driven tests, subtests, fakes/stubs/spies, small consumer-defined interfaces
  - Dependency injection, concurrency patterns, reflection/generics when appropriate
  - Building an HTTP server cleanly with `net/http` before adopting a router framework
- **Advancement gate (T2 → T3):**
  - Complete `learn-go-with-tests` fundamentals and the HTTP server app chapters.
  - Solve at least 15 Exercism Go exercises passing `go test -race ./...`.

---

## Tier 3 — Gin & PostgreSQL Service Katas

Build focused katas inside `/workspace/katas/` using `air` for live reload and `pgx/v5` for PostgreSQL.

- **Required katas:**
  1. **Request Binding & Validation:** `ShouldBindUri`, `ShouldBindQuery`, `ShouldBindJSON`, custom `validator/v10` rules, and structured field error mapping.
  2. **Middleware Pipeline:** Request ID, structured `slog` logging, recovery, CORS, timeout, and JWT authentication/RBAC middleware.
  3. **`pgx` & Context Propagation:** Connection pooling (`pgxpool`), propagating `c.Request.Context()` into every DB query, transaction helper (`Begin`/`Rollback`/`Commit`), and `sqlc` or explicit parameterized SQL.
  4. **Centralized Error Handling:** Typed application errors attached via `c.Error(err)` or returned from handler adapters, mapping cleanly to HTTP status codes.
  5. **Graceful Shutdown:** Wrapping `*gin.Engine` in `http.Server` and draining connections cleanly on `SIGINT`/`SIGTERM` using `signal.NotifyContext`.
  6. **Testing with `httptest` & `-race`:** End-to-end handler tests using `net/http/httptest` plus race-detector runs (`go test -race -count=1 ./...`) and PostgreSQL integration tests.
- **Advancement gate (T3 → T4):**
  - All 6 katas implemented with passing `go test -race ./...` and `go vet ./...`.
  - No ignored errors and no leaked goroutines/connections.

---

## Tier 4 — Capstone (Multi-Project Issue & Inventory Tracker)

Implement the shared specification in [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) under `/workspace/capstone/`.

- **Stack targets:** Go + Gin + `pgxpool` (PostgreSQL) + Redis or worker goroutine pool for async CSV export/webhook jobs.
- **Parity checklist:**
  - JWT access + rotating refresh tokens, `admin`/`member` RBAC
  - Paginated/filtered CRUD across projects, issues, and inventory items
  - Atomic state transitions with `audit_logs` inside a `pgx` transaction
  - Concurrency guard via optimistic locking (`version`) or `SELECT ... FOR UPDATE`
  - Async background job endpoint (`202 Accepted` + job polling/download)
  - Integration tests against live PostgreSQL run with `-race`, verifying conflict handling (`409 Conflict`)
