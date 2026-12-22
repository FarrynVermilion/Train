# PHP / Laravel Track Syllabus

**Container profile:** `php` (`make up STACK=php`, port `127.0.0.1:8000`)  
**Workspace mount:** `./tracks/php:/workspace:Z`  
**Rotation day:** Wednesday

This track progresses through 4 mastery-gated tiers. Do not advance to the next tier until the current tier's advancement gate is met without AI code completion.

---

## Tier 1 — PHP Language Mechanics

- **Primary repo:** `akoebbe/php_koans` (clone with `./scripts/clone-tier1.sh php`)
- **Alternative:** `Porrapat/php_koans`
- **Focus areas:**
  - Arrays, strings, truthiness, strict comparisons (`===`), type juggling traps
  - Functions, closures, arrow functions, OOP classes, interfaces, traits, exceptions
  - Namespaces, Composer autoloading (PSR-4), and PHPUnit basics
- **Advancement gate (T1 → T2):**
  - Complete all koans with zero failing assertions.
  - Enable `declare(strict_types=1);` in all new PHP files going forward.

---

## Tier 2 — Strict PHP 8.x & Exercism

- **Primary resource:** Exercism PHP track (`exercism download --track=php --exercise=<slug>`)
- **Focus areas:**
  - `declare(strict_types=1);`, union/intersection types, `readonly` properties/classes, promoted constructor parameters
  - Backed enums, `match` expressions, named arguments, attributes, first-class callables
  - Immutability, value objects, DTOs, and clean exception hierarchies
- **Advancement gate (T2 → T3):**
  - Solve at least 15 Exercism PHP exercises using strict types and PHP 8.x idioms.
  - Pass PHPUnit tests with clean domain design and minimal primitive obsession.

---

## Tier 3 — Laravel Architecture & API Katas

Build focused katas inside `/workspace/katas/` using Composer, Laravel, and PostgreSQL (`pdo_pgsql`).

- **Required katas:**
  1. **Service Container & Dependency Injection:** Bind interfaces to implementations in Service Providers, constructor-inject services/actions, and avoid hidden facade coupling in domain classes.
  2. **Form Requests & API Resources:** Strict request validation (`FormRequest`), typed DTO mapping, consistent JSON output (`JsonResource` / resource collections), and pagination metadata.
  3. **Eloquent Discipline & `preventLazyLoading()`:** Enable `Model::preventLazyLoading(! app()->isProduction())`, use eager loading (`with()`/`loadMissing()`), query scopes, and indexed filters without N+1 queries.
  4. **Authorization Policies & Sanctum:** Policy classes for resource-level RBAC (`admin`/`member`), token issuing/revocation with Sanctum (or JWT), and `401`/`403` enforcement tests.
  5. **Queues & Database Transactions:** Atomic state transitions wrapped in `DB::transaction()`, audit logging, row locking (`lockForUpdate()`) or optimistic version checks, and queued jobs (Redis or database driver) with retries.
  6. **Automated Testing (Pest / PHPUnit):** Feature tests exercising HTTP routes, validation, policies, queue fakes, and real PostgreSQL transaction/constraint behavior.
- **Advancement gate (T3 → T4):**
  - All 6 katas pass Pest/PHPUnit suites against PostgreSQL with `Model::preventLazyLoading()` enabled.
  - No N+1 queries in list/detail endpoints.

---

## Tier 4 — Capstone (Multi-Project Issue & Inventory Tracker)

Implement the shared specification in [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) under `/workspace/capstone/`.

- **Stack targets:** PHP 8.4 + Laravel + PostgreSQL + Redis queues + Pest/PHPUnit.
- **Parity checklist:**
  - JWT access + rotating refresh tokens (or equivalent API token contract matching `CAPSTONE_SPEC.md`), `admin`/`member` RBAC
  - Paginated/filtered CRUD across projects, issues, and inventory items
  - Atomic state transitions with `audit_logs` inside `DB::transaction()`
  - Concurrency guard via optimistic locking (`version`) or `lockForUpdate()`
  - Async queued job (CSV export or webhook) returning `202 Accepted` + status polling/download
  - PostgreSQL feature tests covering auth, RBAC, rollback, and concurrent update conflict (`409 Conflict`)
