#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
COMPOSE="${COMPOSE:-podman-compose}"
read -r -a COMPOSE_CMD <<< "${COMPOSE}"
COMPOSE_FILE="${ROOT_DIR}/compose.yaml"
ALL_STACKS=(rust go php java node bun python)

usage() {
  cat <<'EOF'
Usage: ./scripts/init-stack.sh [stack...|all]

Interactive setup wizard for one or more training stacks:
  1. Optionally builds the stack's Podman image
  2. Initializes/clones Tier 1 exercises (or migrates existing ./rust/rustlings)
  3. Optionally starts the stack container

Stacks: rust, go, php, java, node, bun, python, all
When run with no arguments, an interactive stack picker is displayed.
EOF
}

confirm() {
  local prompt="$1"
  local default="${2:-y}"
  local hint="[Y/n]"
  if [ "${default}" = "n" ]; then
    hint="[y/N]"
  fi

  local reply=""
  while true; do
    read -r -p "${prompt} ${hint}: " reply || reply=""
    if [ -z "${reply}" ]; then
      reply="${default}"
    fi
    case "${reply}" in
      [Yy]|[Yy][Ee][Ss]) return 0 ;;
      [Nn]|[Nn][Oo]) return 1 ;;
      *) echo "Please answer y or n." ;;
    esac
  done
}

clone_if_missing() {
  local repo_url="$1"
  local dest_dir="$2"

  mkdir -p "$(dirname "${dest_dir}")"
  if [ -d "${dest_dir}/.git" ] || { [ -d "${dest_dir}" ] && [ -n "$(ls -A "${dest_dir}" 2>/dev/null)" ]; }; then
    echo "[skip] ${dest_dir} already exists."
    return 0
  fi

  echo "[clone] ${repo_url} -> ${dest_dir}"
  git clone "${repo_url}" "${dest_dir}"
}

is_valid_stack() {
  local candidate="$1"
  for s in "${ALL_STACKS[@]}"; do
    if [ "${s}" = "${candidate}" ]; then
      return 0
    fi
  done
  return 1
}

init_tier1_rust() {
  local target_dir="${ROOT_DIR}/tracks/rust/rustlings"
  local legacy_dir="${ROOT_DIR}/rust/rustlings"

  if [ -d "${target_dir}" ] && [ -n "$(ls -A "${target_dir}" 2>/dev/null)" ]; then
    echo "[skip] ./tracks/rust/rustlings already exists."
    return 0
  fi

  if [ -d "${legacy_dir}" ] && [ -n "$(ls -A "${legacy_dir}" 2>/dev/null)" ]; then
    if confirm "Found existing ./rust/rustlings. Move it into ./tracks/rust/rustlings instead of running rustlings init?" y; then
      mkdir -p "${ROOT_DIR}/tracks/rust"
      mv "${legacy_dir}" "${target_dir}"
      rmdir "${ROOT_DIR}/rust" 2>/dev/null || true
      echo "[done] Moved ./rust/rustlings -> ./tracks/rust/rustlings."
      return 0
    fi
  fi

  if confirm "Run 'rustlings init' inside the rust container into ./tracks/rust/rustlings?" y; then
    "${COMPOSE_CMD[@]}" -f "${COMPOSE_FILE}" --profile rust run --rm rust rustlings init
  else
    echo "[skip] Skipped rustlings init."
  fi
}

init_tier1_go() {
  echo "Choose Go Tier 1 repo:"
  echo "  1) mauricioabreu/golings (default)"
  echo "  2) stonecharioteer/goforgo"
  echo "  3) Both"
  echo "  4) Skip"
  local choice=""
  read -r -p "Selection [1]: " choice || choice=""
  case "${choice:-1}" in
    1)
      "${ROOT_DIR}/scripts/clone-tier1.sh" go
      ;;
    2)
      clone_if_missing "https://github.com/stonecharioteer/goforgo.git" "${ROOT_DIR}/tracks/go/goforgo"
      ;;
    3)
      "${ROOT_DIR}/scripts/clone-tier1.sh" go
      clone_if_missing "https://github.com/stonecharioteer/goforgo.git" "${ROOT_DIR}/tracks/go/goforgo"
      ;;
    4)
      echo "[skip] Skipped Go Tier 1 clone."
      ;;
    *)
      echo "[skip] Unrecognized selection '${choice}'; skipping Go Tier 1 clone."
      ;;
  esac
}

init_tier1_php() {
  echo "Choose PHP Tier 1 repo:"
  echo "  1) akoebbe/php_koans (default)"
  echo "  2) Porrapat/php_koans"
  echo "  3) Both"
  echo "  4) Skip"
  local choice=""
  read -r -p "Selection [1]: " choice || choice=""
  case "${choice:-1}" in
    1)
      "${ROOT_DIR}/scripts/clone-tier1.sh" php
      ;;
    2)
      clone_if_missing "https://github.com/Porrapat/php_koans.git" "${ROOT_DIR}/tracks/php/porrapat_php_koans"
      ;;
    3)
      "${ROOT_DIR}/scripts/clone-tier1.sh" php
      clone_if_missing "https://github.com/Porrapat/php_koans.git" "${ROOT_DIR}/tracks/php/porrapat_php_koans"
      ;;
    4)
      echo "[skip] Skipped PHP Tier 1 clone."
      ;;
    *)
      echo "[skip] Unrecognized selection '${choice}'; skipping PHP Tier 1 clone."
      ;;
  esac
}

init_tier1_ts() {
  if confirm "Clone Shared Tier 1 (beginners-typescript-tutorial) into ./tracks/ts/core/?" y; then
    "${ROOT_DIR}/scripts/clone-tier1.sh" ts
  fi
  if confirm "Also clone Tier 3A React tutorial into ./tracks/ts/react/?" n; then
    "${ROOT_DIR}/scripts/clone-tier1.sh" react
  fi
  if confirm "Also clone Tier 3B Vue 3 challenges into ./tracks/ts/vue/?" n; then
    "${ROOT_DIR}/scripts/clone-tier1.sh" vue
  fi
}

init_stack() {
  local stack="$1"
  echo ""
  echo "=== Initializing stack: ${stack} ==="

  if confirm "Build the '${stack}' container image now?" y; then
    "${COMPOSE_CMD[@]}" -f "${COMPOSE_FILE}" --profile "${stack}" build
  else
    echo "[skip] Skipped image build for '${stack}'."
  fi

  case "${stack}" in
    rust)
      init_tier1_rust
      ;;
    go)
      init_tier1_go
      ;;
    php)
      init_tier1_php
      ;;
    java)
      if confirm "Clone matyb/java-koans into ./tracks/java/java-koans?" y; then
        "${ROOT_DIR}/scripts/clone-tier1.sh" java
      else
        echo "[skip] Skipped Java Tier 1 clone."
      fi
      ;;
    node|bun)
      init_tier1_ts
      ;;
    python)
      if confirm "Clone gregmalcolm/python_koans into ./tracks/python/python_koans?" y; then
        "${ROOT_DIR}/scripts/clone-tier1.sh" python
      else
        echo "[skip] Skipped Python Tier 1 clone."
      fi
      ;;
  esac

  if confirm "Start the '${stack}' container now (make up STACK=${stack})?" n; then
    "${COMPOSE_CMD[@]}" -f "${COMPOSE_FILE}" --profile "${stack}" up -d
    echo "[ready] Container '${stack}' is running. Attach with: make shell STACK=${stack}"
  fi
}

select_stacks_interactive() {
  echo "Select stack(s) to initialize (space- or comma-separated):"
  echo "  1) rust"
  echo "  2) go"
  echo "  3) php"
  echo "  4) java"
  echo "  5) node (TypeScript)"
  echo "  6) bun (TypeScript)"
  echo "  7) python"
  echo "  8) all"
  echo "  q) quit"

  local raw=""
  read -r -p "Selection [q]: " raw || raw=""
  raw="${raw//,/ }"

  if [ -z "${raw}" ] || [ "${raw}" = "q" ] || [ "${raw}" = "Q" ]; then
    echo "Cancelled."
    return 0
  fi

  local -a selected=()
  for token in ${raw}; do
    case "${token}" in
      1|rust) selected+=("rust") ;;
      2|go) selected+=("go") ;;
      3|php) selected+=("php") ;;
      4|java) selected+=("java") ;;
      5|node) selected+=("node") ;;
      6|bun) selected+=("bun") ;;
      7|python) selected+=("python") ;;
      8|all)
        selected=("${ALL_STACKS[@]}")
        break
        ;;
      q|Q)
        echo "Cancelled."
        return 0
        ;;
      *)
        echo "Error: invalid selection '${token}'." >&2
        exit 1
        ;;
    esac
  done

  for s in "${selected[@]}"; do
    init_stack "${s}"
  done
}

if [ "$#" -eq 0 ]; then
  select_stacks_interactive
  exit 0
fi

declare -a requested=()
for arg in "$@"; do
  case "${arg}" in
    -h|--help|help)
      usage
      exit 0
      ;;
    all)
      requested=("${ALL_STACKS[@]}")
      ;;
    *)
      if ! is_valid_stack "${arg}"; then
        echo "Error: invalid stack '${arg}'. Valid values: ${ALL_STACKS[*]} all" >&2
        exit 1
      fi
      requested+=("${arg}")
      ;;
  esac
done

for s in "${requested[@]}"; do
  init_stack "${s}"
done
