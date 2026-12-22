FROM docker.io/oven/bun:1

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

RUN mkdir -p /home/dev /cache/bun/cache /cache/bun/install/bin /cache/bun/xdg-cache /cache/bun/xdg-config \
    && chmod -R 0777 /home/dev /cache/bun

ENV HOME=/home/dev \
    BUN_INSTALL_CACHE_DIR=/cache/bun/cache \
    BUN_INSTALL=/cache/bun/install \
    XDG_CACHE_HOME=/cache/bun/xdg-cache \
    XDG_CONFIG_HOME=/cache/bun/xdg-config \
    PATH="/cache/bun/install/bin:${PATH}"

WORKDIR /workspace
