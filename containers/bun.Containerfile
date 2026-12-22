FROM docker.io/oven/bun:1-slim

ARG EXERCISM_VERSION=3.5.9

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    unzip \
    && rm -rf /var/lib/apt/lists/*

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

RUN mkdir -p /cache/bun/install/bin /cache/bun/xdg /cache/bun/config \
    && chmod -R 0777 /cache/bun

ENV BUN_INSTALL_CACHE_DIR=/cache/bun \
    BUN_INSTALL=/cache/bun/install \
    XDG_CACHE_HOME=/cache/bun/xdg \
    XDG_CONFIG_HOME=/cache/bun/config \
    PATH="/cache/bun/install/bin:${PATH}"

WORKDIR /workspace
