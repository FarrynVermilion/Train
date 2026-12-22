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

RUN mkdir -p /home/dev /cache/m2/home/repository /cache/m2/xdg-cache /cache/m2/xdg-config \
    && chmod -R 0777 /home/dev /cache/m2

ENV HOME=/home/dev \
    MAVEN_USER_HOME=/cache/m2/home \
    MAVEN_OPTS="-Dmaven.repo.local=/cache/m2/home/repository" \
    XDG_CACHE_HOME=/cache/m2/xdg-cache \
    XDG_CONFIG_HOME=/cache/m2/xdg-config

WORKDIR /workspace
