# Rust / Axum Track Syllabus

**Container profile:** `rust` (`make up STACK=rust`, port `127.0.0.1:3000`)  
**Workspace mount:** `./tracks/rust:/workspace:Z`  
**Rotation day:** Monday

This track progresses through 4 mastery-gated tiers. Do not advance to the next tier until the current tier's advancement gate is met without AI code completion.

---

## Tier 1 — Syntax, Ownership & Compiler Fluency

- **Primary repo:** `rust-lang/rustlings` (pre-installed CLI binary in the `rust` container)
- **Setup inside container:**
  ```bash
  rustlings init
  rustlings
  ```
- **Focus areas:**
  - Variables, functions, control flow, structs, enums, pattern matching
  - Ownership, borrowing, lifetimes, slices, strings (`String` vs `&str`)
  - Error handling (`Option`, `Result`, `?`), traits, generics, iterators, smart pointers
  - Collections (`Vec`, `HashMap`) and basic concurrency (`Send`, `Sync`, channels, `Arc<Mutex<T>>`)
- **Advancement gate (T1 → T2):**
  - Complete all `rustlings` exercises with zero compiler warnings.
  - Explain ownership/borrowing rules and rewrite 3 failed borrow-checker snippets from scratch without hints.

---

## Tier 2 — Idiomatic Rust & Problem Solving

- **Primary resources:**
  - `mainmatter/100-exercises-to-learn-rust` (clone into `/workspace/100-exercises-to-learn-rust`)
  - Exercism Rust track (`exercism download --track=rust --exercise=<slug>`)
- **Focus areas:**
  - Deep trait design, operator overloading, `From`/`Into`/`TryFrom`, custom error types (`thiserror`)
  - Lifetimes in structs/APIs, interior mutability (`RefCell`, `RwLock`)
  - Async fundamentals (`tokio` tasks, `select!`, cancellation safety, backpressure)
  - Idiomatic unit/integration testing, doc tests, and `cargo clippy -- -D warnings`
- **Advancement gate (T2 → T3):**
  - Complete `100-exercises-to-learn-rust` (through the async/concurrency chapters).
  - Solve at least 15 Exercism Rust exercises (mix of easy/medium) passing `cargo clippy` cleanly.

---

## Tier 3 — Axum & PostgreSQL Service Katas

Build focused, standalone Axum crates inside `/workspace/katas/` using `cargo-watch` and `sqlx-cli`.

- **Required katas:**
  1. **Typed Extractors & Validation:** `Path`, `Query`, `Json`, custom `FromRequest`/`FromRequestParts` extractors, and structured validation error payloads.
  2. **Shared State & `sqlx`:** `State<Arc<AppState>>` holding a `PgPool`, compile-time checked `sqlx::query_as!`, migrations via `sqlx migrate run`.
  3. **Error Handling with `IntoResponse`:** Domain error enum mapping `sqlx::Error`, validation failures, and auth failures to consistent JSON HTTP responses without leaking internals.
  4. **Tower Middleware & Observability:** Request ID, structured `tracing` logs, CORS, timeout, rate limiting, and bearer JWT auth middleware/extractor.
  5. **Graceful Shutdown:** Signal handling (`SIGINT`/`SIGTERM`) draining active requests via `axum::serve(...).with_graceful_shutdown(...)`.
  6. **In-Process `oneshot` & DB Tests:** Testing routers directly with `tower::ServiceExt::oneshot`, plus real PostgreSQL integration tests using isolated schemas or transactions.
- **Advancement gate (T3 → T4):**
  - All 6 katas implemented cleanly with `cargo test` and `cargo clippy --all-targets -- -D warnings` passing.
  - Zero `.unwrap()` / `.expect()` on untrusted request paths.

---

## Tier 4 — Capstone (Multi-Project Issue & Inventory Tracker)

Implement the shared specification in [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) under `/workspace/capstone/`.

- **Stack targets:** Axum + Tokio + `sqlx` (PostgreSQL) + Tower middleware + Redis/background worker for async CSV export or webhook job.
- **Parity checklist:**
  - JWT access + rotating refresh tokens, `admin`/`member` RBAC
  - Paginated/filtered CRUD across projects, issues, and inventory items
  - Atomic state transitions with `audit_logs` inside a DB transaction
  - Concurrency guard via optimistic locking (`version`) or `SELECT ... FOR UPDATE`
  - Async background job endpoint (`202 Accepted` + job polling/download)
  - Integration tests against live PostgreSQL verifying auth, RBAC, rollback, and concurrent update conflict (`409 Conflict`)
