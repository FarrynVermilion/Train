FROM docker.io/library/python:3.13

ARG EXERCISM_VERSION=3.5.9

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    libpq-dev \
    gcc \
    && rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

RUN uv pip install --system --no-cache pytest sniffer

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

RUN mkdir -p /home/dev /cache/uv/cache /cache/uv/pip /cache/uv/xdg-cache /cache/uv/xdg-config \
    && chmod -R 0777 /home/dev /cache/uv

ENV HOME=/home/dev \
    UV_CACHE_DIR=/cache/uv/cache \
    PIP_CACHE_DIR=/cache/uv/pip \
    XDG_CACHE_HOME=/cache/uv/xdg-cache \
    XDG_CONFIG_HOME=/cache/uv/xdg-config

WORKDIR /workspace
