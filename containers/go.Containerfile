FROM docker.io/library/golang:1-alpine

ARG EXERCISM_VERSION=3.5.9

RUN apk add --no-cache \
    git \
    curl \
    ca-certificates \
    bash \
    build-base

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

RUN mkdir -p /cache/go/pkg/mod /cache/go/build /cache/go/bin /cache/go/config /cache/go/xdg \
    && chmod -R 0777 /cache/go

ENV GOPATH=/cache/go \
    GOMODCACHE=/cache/go/pkg/mod \
    GOCACHE=/cache/go/build \
    XDG_CACHE_HOME=/cache/go/xdg \
    XDG_CONFIG_HOME=/cache/go/config \
    PATH="/cache/go/bin:/usr/local/go/bin:${PATH}"

WORKDIR /workspace
