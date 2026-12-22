FROM node:24-trixie-slim

ENV TZ="Europe/Oslo"
ENV PLAYWRIGHT_BROWSERS_PATH=/app/playwright-install
ENV HOME=/app

# Changes on every CI run so the apt upgrade isn't served from the build cache
ARG CACHE_BUST
RUN echo "cache bust: ${CACHE_BUST}" \
    && apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

RUN corepack enable pnpm && corepack install -g pnpm@latest

WORKDIR /app

COPY pnpm-lock.yaml package.json ./
RUN pnpm install --frozen-lockfile
RUN pnpm exec playwright install --with-deps chromium \
    && rm -rf /var/lib/apt/lists/*

COPY . /app

RUN chown -R 1069:1069 /app

CMD ["pnpm", "run", "test"]
