# TypeScript Multi-Framework Track Syllabus

**Shared workspace mount:** `./tracks/ts:/workspace:Z` (mounted in both `node` and `bun` containers)  
**Rotation day:** Friday (rotate focus across sub-tracks or pair one frontend + one backend sub-track)

| Runtime Container | Profile | Ports (Host → Container) | Intended Sub-Tracks |
| --- | --- | --- | --- |
| `node` (Node 22 + pnpm, pure Node) | `node` | `127.0.0.1:5173:5173` (Vite), `127.0.0.1:3001:3001` (API) | `core/`, `react/`, `vue/`, `node/` |
| `bun` (Bun 1, pure Bun) | `bun` | `127.0.0.1:5174:5173` (Vite), `127.0.0.1:3002:3002` (API) | `core/`, `react/`, `vue/`, `bun/` |

Because ports do not overlap, you can run `node` and `bun` one at a time or side-by-side without conflict.

---

## Shared Tier 1 — Core TypeScript (`tracks/ts/core/`)

- **Primary repo:** `total-typescript/beginners-typescript-tutorial` (clone with `./scripts/clone-tier1.sh ts`)
- **Focus areas:**
  - Type annotations, inference, unions, intersections, literals, narrowing, discriminated unions
  - Object/function types, records, tuples, generics basics, `as const`, `typeof` / `keyof`
  - Working strictly with `"strict": true` and zero unjustified `any`
- **Advancement gate (Shared T1 → T2):**
  - Complete all exercises in `beginners-typescript-tutorial` with passing type checks.

---

## Shared Tier 2 — Type-Level Mastery & Exercism (`tracks/ts/core/`)

- **Primary resources:**
  - Exercism TypeScript track (`exercism download --track=typescript --exercise=<slug>`)
  - `type-challenges/type-challenges` (clone into `/workspace/core/type-challenges`)
- **Focus areas:**
  - Mapped types, conditional types, template literal types, `infer`, variance
  - Exhaustiveness checking (`never`), branded types, runtime-to-static validation mental models
  - Writing strict unit tests with zero `@ts-ignore` escapes
- **Advancement gate (Shared T2 → Branching T3):**
  - Solve at least 15 Exercism TypeScript exercises.
  - Solve all `easy` and at least 10 `medium` challenges in `type-challenges`.

---

## Branching Tier 3 & Tier 4 Sub-Tracks

After clearing Shared T2, advance through any or all of the four sub-tracks below.

### 3A — React (`tracks/ts/react/`)
- **Primary repo:** `total-typescript/react-typescript-tutorial` (clone with `./scripts/clone-tier1.sh react`)
- **Katas (`react-katas`):**
  - Complex state transitions with `useReducer` and discriminated union actions
  - Custom hooks with proper cleanup, refs, and typed generics
  - Server-state caching, mutations, and invalidation with **TanStack Query**
  - Schema-validated forms with **React Hook Form + Zod**
  - Component and network-mocked integration tests with **Vitest + React Testing Library (RTL) + MSW**
- **Advancement gate (3A → 4A):** All tutorial modules and katas pass `tsc --noEmit` and Vitest/RTL/MSW suites.
- **T4 Capstone Frontend (React):** Consume any backend implementing [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) with auth refresh flow, RBAC-gated views, paginated/filtered tables, optimistic-lock `409` conflict recovery UX, and async job status polling.

### 3B — Vue 3 (`tracks/ts/vue/`)
- **Primary repo:** `webfansplz/vuejs-challenges` (clone with `./scripts/clone-tier1.sh vue`)
- **Katas (`vue-katas`):**
  - Single-File Components using `<script setup lang="ts">`
  - Strictly typed `defineProps`, `defineEmits`, and `defineModel`
  - Reusable composables with `ref`/`computed`/`watchEffect` and cleanup
  - State management with **Pinia** (setup stores)
  - Route auth/RBAC protection with **Vue Router** navigation guards
  - Component tests with **Vitest + `@vue/test-utils`**
- **Advancement gate (3B → 4B):** Complete core `vuejs-challenges` and all Vue katas with passing `vue-tsc --noEmit` and Vitest suites.
- **T4 Capstone Frontend (Vue):** Consume any backend implementing [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) with full parity to the React frontend.

### 3C — Node.js (`tracks/ts/node/`, use `node` container)
- **Runtime:** Pure Node.js 22 (`pnpm`, port `127.0.0.1:3001`)
- **Katas:**
  - HTTP API with **Fastify** (or **Hono on Node**) + **Zod** request/response validation
  - PostgreSQL access via **Drizzle ORM** / `pg` with typed migrations and explicit transactions
  - Node.js **streams** (e.g., streaming CSV export) and graceful **`SIGTERM` shutdown** draining sockets/pools
  - Integration tests with **Vitest + `inject()` / `supertest`** against live PostgreSQL
- **Advancement gate (3C → 4C):** All katas pass strict `tsc --noEmit`, ESLint/lint checks, and Vitest integration tests.
- **T4 Capstone Backend (Node):** Implement [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) in `/workspace/node/capstone/`.

### 3D — Bun (`tracks/ts/bun/`, use `bun` container)
- **Runtime:** Pure Bun 1 (`bun`, port `127.0.0.1:3002`, Vite port `127.0.0.1:5174`)
- **Katas:**
  - HTTP API with **Hono** / **`Bun.serve`** + **Zod** validation
  - PostgreSQL access via **Drizzle ORM** / **`Bun.sql`** with explicit transactions
  - Fast feedback loop with **`bun run --hot`**
  - Web-Standard **`app.fetch()`** integration tests under **`bun:test`** against live PostgreSQL
- **Advancement gate (3D → 4D):** All katas pass `bunx tsc --noEmit` and `bun test` integration tests.
- **T4 Capstone Backend (Bun):** Implement [CAPSTONE_SPEC.md](../../CAPSTONE_SPEC.md) in `/workspace/bun/capstone/`.
