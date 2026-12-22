FROM node:24-trixie-slim AS deps
WORKDIR /app
RUN corepack enable pnpm
COPY pnpm-lock.yaml package.json ./
RUN pnpm install --frozen-lockfile

FROM node:24-trixie-slim AS node

# Ubuntu LTS has far fewer open CVEs than Debian for Chromium's dependencies
FROM ubuntu:24.04

ENV TZ="Europe/Oslo"
ENV PLAYWRIGHT_BROWSERS_PATH=/app/playwright-install
ENV HOME=/app
ENV DEBUG_COLORS=false
ENV PATH="/app/node_modules/.bin:${PATH}"

# Only the node binary; npm/corepack aren't used at runtime and only add findings
COPY --from=node /usr/local/bin/node /usr/local/bin/node

# Changes on every CI run so the apt upgrade isn't served from the build cache
ARG CACHE_BUST
RUN echo "cache bust: ${CACHE_BUST}" \
    && apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules

# Headless shell only; Xvfb is only needed for headed mode
RUN playwright install --with-deps --only-shell chromium \
    && apt-get purge -y --auto-remove xvfb xserver-common \
    && rm -rf /var/lib/apt/lists/*

COPY . /app

RUN chown -R 1069:1069 /app

CMD ["/app/node_modules/.bin/playwright", "test"]
