#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

usage() {
  cat <<'EOF'
Usage: ./scripts/clone-tier1.sh <target>

Targets:
  rust    Print instructions for initializing rustlings inside the rust container
  go      Clone mauricioabreu/golings into ./tracks/go/golings
  php     Clone akoebbe/php_koans into ./tracks/php/php_koans
  java    Clone matyb/java-koans into ./tracks/java/java-koans
  ts      Clone total-typescript/beginners-typescript-tutorial into ./tracks/ts/core/
  react   Clone total-typescript/react-typescript-tutorial into ./tracks/ts/react/
  vue     Clone webfansplz/vuejs-challenges into ./tracks/ts/vue/
  python  Clone gregmalcolm/python_koans into ./tracks/python/python_koans
  all     Run all targets above
EOF
}

clone_if_missing() {
  local repo_url="$1"
  local dest_dir="$2"

  mkdir -p "$(dirname "${dest_dir}")"
  if [ -d "${dest_dir}/.git" ] || [ -d "${dest_dir}" ] && [ -n "$(ls -A "${dest_dir}" 2>/dev/null)" ]; then
    echo "[skip] ${dest_dir} already exists."
    return 0
  fi

  echo "[clone] ${repo_url} -> ${dest_dir}"
  git clone "${repo_url}" "${dest_dir}"
}

handle_target() {
  local target="$1"
  case "${target}" in
    rust)
      cat <<'EOF'
[rust] Rustlings v6 is pre-installed in the rust container as a CLI binary.
       Do not clone it manually. Instead run:
         make up STACK=rust
         make shell STACK=rust
         rustlings init
       (Inside the container, /workspace is mounted from ./tracks/rust.)
EOF
      ;;
    go)
      clone_if_missing "https://github.com/mauricioabreu/golings.git" "${ROOT_DIR}/tracks/go/golings"
      echo "[note] Alternative Go Tier 1 repo: https://github.com/stonecharioteer/goforgo.git"
      ;;
    php)
      clone_if_missing "https://github.com/akoebbe/php_koans.git" "${ROOT_DIR}/tracks/php/php_koans"
      echo "[note] Alternative PHP Tier 1 repo: https://github.com/Porrapat/php_koans.git"
      ;;
    java)
      clone_if_missing "https://github.com/matyb/java-koans.git" "${ROOT_DIR}/tracks/java/java-koans"
      ;;
    ts)
      clone_if_missing "https://github.com/total-typescript/beginners-typescript-tutorial.git" "${ROOT_DIR}/tracks/ts/core/beginners-typescript-tutorial"
      ;;
    react)
      clone_if_missing "https://github.com/total-typescript/react-typescript-tutorial.git" "${ROOT_DIR}/tracks/ts/react/react-typescript-tutorial"
      ;;
    vue)
      clone_if_missing "https://github.com/webfansplz/vuejs-challenges.git" "${ROOT_DIR}/tracks/ts/vue/vuejs-challenges"
      ;;
    python)
      clone_if_missing "https://github.com/gregmalcolm/python_koans.git" "${ROOT_DIR}/tracks/python/python_koans"
      ;;
    all)
      for t in rust go php java ts react vue python; do
        handle_target "${t}"
      done
      ;;
    -h|--help|help)
      usage
      ;;
    *)
      echo "Error: unknown target '${target}'" >&2
      usage >&2
      exit 1
      ;;
  esac
}

if [ "$#" -ne 1 ]; then
  usage >&2
  exit 1
fi

handle_target "$1"
