# Java / Spring Boot Track Syllabus

**Container profile:** `java` (`make up STACK=java`, host port `127.0.0.1:8081` → container `8080`)  
**Workspace mount:** `./tracks/java:/workspace:Z`  
**Rotation day:** Thursday

This track progresses through 4 mastery-gated tiers. Do not advance to the next tier until the current tier's advancement gate is met without AI code completion.

---

## Tier 1 — Java Core & Object Fundamentals

- **Primary repo:** `matyb/java-koans` (clone with `./scripts/clone-tier1.sh java`)
- **Focus areas:**
  - Primitives vs boxed types, `equals`/`hashCode`, strings, arrays, collections (`List`, `Set`, `Map`)
  - OOP, inheritance vs composition, interfaces, checked vs unchecked exceptions
  - Generics, enums, immutability, inner classes, and JUnit assertions
- **Advancement gate (T1 → T2):**
  - Complete all `java-koans` modules cleanly using Maven/Java inside the container.

---

## Tier 2 — Modern Java (17/21+) & Exercism

- **Primary resource:** Exercism Java track (`exercism download --track=java --exercise=<slug>`)
- **Focus areas:**
  - `record` types, `sealed` interfaces/classes, pattern matching for `switch`/`instanceof`
  - Streams API, `Optional` discipline (return types, not fields/params), `java.time` API
  - Functional interfaces, lambdas, clean value objects, and JUnit 5 parameterized tests
- **Advancement gate (T2 → T3):**
  - Solve at least 15 Exercism Java exercises using Java 17/21 features and Maven (`mvn test`).

---

## Tier 3 — Spring Katas & Spring Boot Slices

- **Primary repo:** `BNYMellon/spring-kata` (clone into `/workspace/spring-kata`)
- **Additional Spring Boot katas inside `/workspace/katas/`:**
  1. **DTO Validation & Mapping:** Java `record` request/response DTOs with Jakarta Bean Validation (`@Valid`, `@NotBlank`, custom constraints), keeping JPA entities off the wire.
  2. **Global Error Handling (`@RestControllerAdvice`):** RFC 7807 / consistent JSON error envelope mapping validation errors, domain exceptions, optimistic locking conflicts (`409`), and access denied (`403`).
  3. **JPA `JOIN FETCH` & `@Transactional`:** Preventing N+1 queries with `JOIN FETCH` / `@EntityGraph`, explicit transaction boundaries (`readOnly = true` for reads), `@Version` optimistic locking or `PESSIMISTIC_WRITE` (`SELECT FOR UPDATE`), and Flyway migrations.
  4. **Spring Security JWT:** Stateless `SecurityFilterChain`, password hashing (`BCryptPasswordEncoder`), JWT access/refresh filters, and method/route RBAC (`ROLE_ADMIN`, `ROLE_MEMBER`).
  5. **Slice & Integration Testing:** `@WebMvcTest` for controller/validation/security slices, `@DataJpaTest` against PostgreSQL for repository/query correctness, and full `@SpringBootTest` tests for transactions and concurrency.
- **Advancement gate (T3 → T4):**
  - Complete `BNYMellon/spring-kata` core exercises.
  - Implement all 5 Spring Boot katas with passing `mvn test` slice and PostgreSQL integration tests.

---

## Tier 4 — Capstone (Multi-Project Issue & Inventory Tracker)

Implement the shared specification in [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) under `/workspace/capstone/`.

- **Stack targets:** Java 21 + Spring Boot 3.x + Spring Data JPA + Flyway + Spring Security JWT + PostgreSQL + async executor/Redis job worker.
- **Parity checklist:**
  - JWT access + rotating refresh tokens, `admin`/`member` RBAC
  - Paginated/filtered CRUD across projects, issues, and inventory items
  - Atomic state transitions with `audit_logs` inside `@Transactional`
  - Concurrency guard via `@Version` optimistic locking or `SELECT ... FOR UPDATE`
  - Async background job endpoint (`202 Accepted` + job polling/download)
  - Integration tests verifying auth, RBAC, rollback, and concurrent update conflict (`409 Conflict`)
