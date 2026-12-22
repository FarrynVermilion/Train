# 6-Stack Mastery-Gated Training Workspace (Rootless Podman)

A rootless Podman workspace for an indefinite, AI-free, 6-stack coding course:

- **Rust / Axum** (`rust`)
- **Go / Gin** (`go`)
- **PHP / Laravel** (`php`)
- **Java / Spring Boot** (`java`)
- **TypeScript Multi-Framework** (`node` and `bun` sharing `./tracks/ts/`)
- **Python / Django** (`python`)

Track your daily rotation and progress in [COURSE_PROGRESS.md](./COURSE_PROGRESS.md) and review the shared Tier 4 spec in [CAPSTONE_SPEC.md](./CAPSTONE_SPEC.md).

---

## Prerequisites

- Rootless **Podman** and **podman-compose**
- `make` and `git`
- VS Code with the **Dev Containers** extension (optional, recommended with an AI-free profile)

---

## Workspace Layout

```text
.
├── compose.yaml            # Profiles: db + rust, go, php, java, node, bun, python
├── Makefile                # Daily wrapper around podman-compose
├── COURSE_PROGRESS.md      # Rotation schedule, progress table, TIL log
├── CAPSTONE_SPEC.md        # Shared Tier 4 OpenAPI-style specification
├── scripts/
│   └── clone-tier1.sh      # On-demand Tier 1 repo cloner
├── containers/             # 7 Containerfiles (one per language runtime)
└── tracks/
    ├── rust/               # TRACK_SYLLABUS.md (+ cloned repos/katas)
    ├── go/
    ├── php/
    ├── java/
    ├── python/
    └── ts/                 # Shared mount for both node and bun containers
        ├── TRACK_SYLLABUS.md
        ├── core/
        ├── react/
        ├── vue/
        ├── node/
        └── bun/
```

All bind mounts use `:Z` for SELinux compatibility, and all language containers run with `userns_mode: keep-id` so files edited inside `/workspace` keep your host UID/GID ownership. Each container mounts its own named cache volume (`cargo_cache`, `go_cache`, `maven_cache`, `composer_cache`, `pnpm_cache`, `bun_cache`, `uv_cache`) with writable permissions.

---

## Port Map (Bound Strictly to `127.0.0.1`)

| Service | Profile | Host → Container Port(s) | Notes |
| --- | --- | --- | --- |
| `postgres` | `db` | `127.0.0.1:5432:5432` | `postgres:17-alpine`, user `train`, pass `train_password`, db `train_dev` |
| `redis` | `db` | `127.0.0.1:6379:6379` | `redis:7-alpine` |
| `rust` | `rust` | `127.0.0.1:3000:3000` | Axum API |
| `go` | `go` | `127.0.0.1:8080:8080` | Gin API |
| `php` | `php` | `127.0.0.1:8000:8000` | Laravel API |
| `java` | `java` | `127.0.0.1:8081:8080` | Spring Boot API |
| `node` | `node` | `127.0.0.1:5173:5173`, `127.0.0.1:3001:3001` | Vite (React/Vue) + Node API |
| `bun` | `bun` | `127.0.0.1:5174:5173`, `127.0.0.1:3002:3002` | Vite under Bun + Bun API |
| `python` | `python` | `127.0.0.1:8001:8000` | Django/DRF API |

Language containers automatically receive:
- `DATABASE_URL=postgresql://train:train_password@postgres:5432/train_dev`
- `REDIS_URL=redis://redis:6379/0`

---

## Daily Workflow (`Makefile`)

For first-time interactive setup (build image, initialize/clone Tier 1 exercises including `rustlings init`, Go/PHP repo choice, or optional React/Vue clones, and optionally start the container):

```bash
# Interactive stack picker
make init

# Or go straight to one stack's prompts
make init STACK=rust
```

`make build STACK=<stack>` stays strictly image-only (useful when rebuilding toolchains later). Build only the stack you plan to use today:

```bash
# 1. Build a stack image (image-only)
make build STACK=rust

# 2. Start the stack (T1/T2 — no DB needed)
make up STACK=rust

# Or start the stack WITH PostgreSQL + Redis (T3/T4)
make up-db STACK=rust

# 3. Open a shell inside /workspace
make shell STACK=rust

# 4. Stop when finished for the day
make down STACK=rust
# (or stop stack + db)
make down-db STACK=rust
```

Valid `STACK` values: `rust`, `go`, `php`, `java`, `node`, `bun`, `python`.

### Switching Between `node` and `bun` (or Running Side-by-Side)

Both `node` and `bun` mount `./tracks/ts:/workspace:Z` and expose non-overlapping ports:

```bash
# Work in pure Node.js 22 (pnpm)
make down STACK=bun
make up STACK=node
make shell STACK=node

# Switch to pure Bun 1
make down STACK=node
make up STACK=bun
make shell STACK=bun

# Or run both side-by-side (Vite: 5173 vs 5174, API: 3001 vs 3002)
make up STACK=node
make up STACK=bun
```

---

## Cloning Tier 1 Repos on Demand

Use `./scripts/clone-tier1.sh` instead of cloning everything upfront:

```bash
./scripts/clone-tier1.sh go      # -> ./tracks/go/golings
./scripts/clone-tier1.sh php     # -> ./tracks/php/php_koans
./scripts/clone-tier1.sh java    # -> ./tracks/java/java-koans
./scripts/clone-tier1.sh ts      # -> ./tracks/ts/core/beginners-typescript-tutorial
./scripts/clone-tier1.sh react   # -> ./tracks/ts/react/react-typescript-tutorial
./scripts/clone-tier1.sh vue     # -> ./tracks/ts/vue/vuejs-challenges
./scripts/clone-tier1.sh python  # -> ./tracks/python/python_koans
./scripts/clone-tier1.sh rust    # prints rustlings init instructions
./scripts/clone-tier1.sh all     # runs all targets
```

For Rust, `rustlings` is pre-installed inside the `rust` container:

```bash
make up STACK=rust
make shell STACK=rust
rustlings init
```

### Exercism CLI (Inside Any Container)

Every Containerfile installs the `exercism` CLI into `/usr/local/bin/exercism`. `XDG_CONFIG_HOME` points inside each stack's persistent named cache volume, so configure your token once per container:

```bash
exercism configure --token=<YOUR_EXERCISM_TOKEN> --workspace=/workspace/exercism
```

---

## VS Code Dev Containers (Rootless Podman + AI-Free Profile)

Create an AI-free VS Code profile named `detox` (no Copilot or AI completion extensions), then launch it:

```bash
code --profile detox
```

In the `detox` profile's `settings.json`, configure Dev Containers to use Podman:

```json
{
  "dev.containers.dockerPath": "podman",
  "dev.containers.dockerComposePath": "podman-compose",
  "dev.containers.executeInWSL": false
}
```

To attach to today's running container:
1. Start the container with `make up STACK=<stack>` (or `make up-db STACK=<stack>`).
2. In VS Code (`code --profile detox`), open the Command Palette (`Ctrl+Shift+P`).
3. Run **Dev Containers: Attach to Running Container...** and select the active container (e.g., `train_rust_1`).
4. Open `/workspace` inside the attached window.
