FROM docker.io/library/node:22-slim

ARG EXERCISM_VERSION=3.5.9

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    unzip \
    && rm -rf /var/lib/apt/lists/*

ENV COREPACK_HOME=/usr/local/share/corepack

RUN mkdir -p "${COREPACK_HOME}" \
    && corepack enable \
    && corepack prepare pnpm@latest --activate \
    && chmod -R a+rX "${COREPACK_HOME}"

RUN set -eux; \
    arch="$(uname -m)"; \
    case "${arch}" in \
        x86_64) exercism_arch="x86_64" ;; \
        aarch64|arm64) exercism_arch="arm64" ;; \
        *) echo "Unsupported architecture: ${arch}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/exercism/cli/releases/download/v${EXERCISM_VERSION}/exercism-${EXERCISM_VERSION}-linux-${exercism_arch}.tar.gz" \
        | tar -xz -C /usr/local/bin exercism; \
    chmod +x /usr/local/bin/exercism

RUN mkdir -p /cache/pnpm/store /cache/pnpm/xdg /cache/pnpm/npm /cache/pnpm/config \
    && chmod -R 0777 /cache/pnpm

ENV PNPM_HOME=/cache/pnpm \
    PNPM_STORE_DIR=/cache/pnpm/store \
    XDG_CACHE_HOME=/cache/pnpm/xdg \
    XDG_CONFIG_HOME=/cache/pnpm/config \
    npm_config_cache=/cache/pnpm/npm \
    PATH="/cache/pnpm:${PATH}"

WORKDIR /workspace
