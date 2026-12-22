FROM docker.io/library/rust:1

ARG EXERCISM_VERSION=3.5.9

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    pkg-config \
    libssl-dev \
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

RUN cargo install --locked --root /usr/local rustlings cargo-watch \
    && cargo install --locked --root /usr/local sqlx-cli --no-default-features --features native-tls,postgres \
    && rm -rf /usr/local/cargo/registry /usr/local/cargo/git

RUN rustup component add clippy rustfmt rust-src

RUN mkdir -p /home/dev /cache/cargo/home/bin /cache/cargo/xdg-cache /cache/cargo/xdg-config \
    && chmod -R 0777 /home/dev /cache/cargo

ENV HOME=/home/dev \
    CARGO_HOME=/cache/cargo/home \
    XDG_CACHE_HOME=/cache/cargo/xdg-cache \
    XDG_CONFIG_HOME=/cache/cargo/xdg-config \
    PATH="/cache/cargo/home/bin:/usr/local/cargo/bin:${PATH}"

WORKDIR /workspace
