FROM docker.io/library/golang:1

ARG EXERCISM_VERSION=3.5.9

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    bash \
    build-essential \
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

RUN GOBIN=/usr/local/bin go install github.com/air-verse/air@latest \
    && GOBIN=/usr/local/bin go install github.com/mauricioabreu/golings/golings@latest \
    && rm -rf /go/pkg /root/.cache

RUN mkdir -p /home/dev /cache/go/gopath/pkg/mod /cache/go/gopath/bin /cache/go/build /cache/go/xdg-cache /cache/go/xdg-config \
    && chmod -R 0777 /home/dev /cache/go

ENV HOME=/home/dev \
    GOPATH=/cache/go/gopath \
    GOMODCACHE=/cache/go/gopath/pkg/mod \
    GOCACHE=/cache/go/build \
    XDG_CACHE_HOME=/cache/go/xdg-cache \
    XDG_CONFIG_HOME=/cache/go/xdg-config \
    PATH="/cache/go/gopath/bin:/usr/local/go/bin:${PATH}"

WORKDIR /workspace
