FROM docker.io/library/eclipse-temurin:21-jdk

ARG EXERCISM_VERSION=3.5.9

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    maven \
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

RUN mkdir -p /cache/m2/repository /cache/m2/config /cache/m2/xdg \
    && chmod -R 0777 /cache/m2

ENV MAVEN_USER_HOME=/cache/m2 \
    MAVEN_OPTS="-Dmaven.repo.local=/cache/m2/repository" \
    XDG_CACHE_HOME=/cache/m2/xdg \
    XDG_CONFIG_HOME=/cache/m2/config

WORKDIR /workspace
