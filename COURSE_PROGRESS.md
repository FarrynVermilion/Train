# Course Progress Tracker

Indefinite, mastery-gated 6-stack coding course run locally with rootless Podman and AI-free editing.

## Weekly Rotation

| Day | Stack Focus | Container Profile(s) | Host Port(s) |
| --- | --- | --- | --- |
| **Mon** | Rust / Axum | `rust` (+ `db` in T3/T4) | `127.0.0.1:3000` |
| **Tue** | Go / Gin | `go` (+ `db` in T3/T4) | `127.0.0.1:8080` |
| **Wed** | PHP / Laravel | `php` (+ `db` in T3/T4) | `127.0.0.1:8000` |
| **Thu** | Java / Spring Boot | `java` (+ `db` in T3/T4) | `127.0.0.1:8081` |
| **Fri** | TypeScript Multi-Framework | `node` and/or `bun` (+ `db` in T3/T4) | `node`: `5173`, `3001` / `bun`: `5174`, `3002` |
| **Sat** | Python / Django | `python` (+ `db` in T3/T4) | `127.0.0.1:8001` |
| **Sun** | Rest / Parity Review | — | Cross-stack spec & TIL review |

---

## Mastery Progress Table

| Stack | Current Tier | Active Repo/Module | Last Completed | Next Action |
| --- | --- | --- | --- | --- |
| **Rust/Axum** | T1 | `rustlings` | — | Run `rustlings init` inside `rust` container |
| **Go/Gin** | T1 | `golings` | — | Run `./scripts/clone-tier1.sh go` |
| **PHP/Laravel** | T1 | `php_koans` | — | Run `./scripts/clone-tier1.sh php` |
| **Java/Spring** | T1 | `java-koans` | — | Run `./scripts/clone-tier1.sh java` |
| **TS Core** | T1 | `beginners-typescript-tutorial` | — | Run `./scripts/clone-tier1.sh ts` |
| **TS/React** | Locked (needs TS T2) | `react-typescript-tutorial` | — | Clear TS Core T2 gate first |
| **TS/Vue** | Locked (needs TS T2) | `vuejs-challenges` | — | Clear TS Core T2 gate first |
| **TS/Node** | Locked (needs TS T2) | `node` katas | — | Clear TS Core T2 gate first |
| **TS/Bun** | Locked (needs TS T2) | `bun` katas | — | Clear TS Core T2 gate first |
| **Python/Django** | T1 | `python_koans` | — | Run `./scripts/clone-tier1.sh python` |

---

## Tier Advancement Rules

1. **No skipping tiers:** A stack stays in its current tier until every item in its `TRACK_SYLLABUS.md` advancement gate passes.
2. **No AI completion:** Write solutions manually inside an AI-free profile (`code --profile detox`). Read official docs, compiler messages, and tests.
3. **Green checks required:** Linters, type-checkers, and race/query-budget checks must pass before marking a tier complete.
4. **Update this table at the end of every session** so the next rotation day starts with zero friction.

---

## TIL (Today I Learned) Log

Record concise, high-signal takeaways after each session (especially cross-stack contrasts).

| Date | Stack | Insight / Gotcha |
| --- | --- | --- |
| YYYY-MM-DD | — | *(Add your first entry after Day 1)* |
