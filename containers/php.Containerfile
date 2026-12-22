FROM docker.io/library/php:8.4-cli

ARG EXERCISM_VERSION=3.5.9

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    unzip \
    zip \
    libpq-dev \
    libzip-dev \
    libonig-dev \
    && docker-php-ext-install -j"$(nproc)" pdo_pgsql zip mbstring pcntl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=docker.io/library/composer:2 /usr/bin/composer /usr/local/bin/composer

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

RUN mkdir -p /home/dev /cache/composer/home /cache/composer/cache /cache/composer/xdg-cache /cache/composer/xdg-config \
    && chmod -R 0777 /home/dev /cache/composer

ENV HOME=/home/dev \
    COMPOSER_HOME=/cache/composer/home \
    COMPOSER_CACHE_DIR=/cache/composer/cache \
    XDG_CACHE_HOME=/cache/composer/xdg-cache \
    XDG_CONFIG_HOME=/cache/composer/xdg-config \
    PATH="/cache/composer/home/vendor/bin:${PATH}"

WORKDIR /workspace
