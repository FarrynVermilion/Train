FROM docker.io/library/node:22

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

RUN mkdir -p /home/dev /cache/pnpm/home /cache/pnpm/store /cache/pnpm/npm /cache/pnpm/xdg-cache /cache/pnpm/xdg-config /cache/pnpm/xdg-data /cache/pnpm/xdg-state \
    && chmod -R 0777 /home/dev /cache/pnpm

ENV HOME=/home/dev \
    PNPM_HOME=/cache/pnpm/home \
    PNPM_STORE_DIR=/cache/pnpm/store \
    npm_config_cache=/cache/pnpm/npm \
    XDG_CACHE_HOME=/cache/pnpm/xdg-cache \
    XDG_CONFIG_HOME=/cache/pnpm/xdg-config \
    XDG_DATA_HOME=/cache/pnpm/xdg-data \
    XDG_STATE_HOME=/cache/pnpm/xdg-state \
    PATH="/cache/pnpm/home:${PATH}"

WORKDIR /workspace
