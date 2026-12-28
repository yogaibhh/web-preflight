# syntax=docker/dockerfile:1.7
# =====================================================================
# Production image for a React/Vite app (static PWA).
# Stage 1 builds with Node, stage 2 only holds the build output + a
# non-root nginx. No Node, npm, or source code in the final image.
# Image versions are pinned. Renovate opens an MR when a new version ships.
# =====================================================================

FROM node:22.24.0-bookworm-slim AS build
WORKDIR /app
ENV CI=true
# Install dependencies first so this layer stays cached while the lockfile is unchanged.
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
# VITE_* variables are baked in at build time and are PUBLICLY visible in the browser.
# Never put secrets in them, and nothing that differs between staging and
# production: both run this same image. The API address is API_URL, see below.
ARG GIT_SHA=unknown
# The pipeline uses version.txt to confirm the new version is really live.
RUN npm run build && echo "$GIT_SHA" > dist/version.txt

# Published as nginx/, not nginxinc/. The old name stopped getting updates at 1.30.6.
FROM nginx/nginx-unprivileged:1.30.9-alpine AS runtime
# OCI labels so the image can be traced back to its commit.
ARG GIT_SHA=unknown
LABEL org.opencontainers.image.revision=$GIT_SHA \
      org.opencontainers.image.title="web-app"
# Patch OS packages that have fixes not yet in the base image.
# Alpine base images often lag security patches by a few days.
USER root
RUN apk upgrade --no-cache
COPY --chown=101:101 nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --chown=101:101 nginx/security-headers.conf /etc/nginx/snippets/security-headers.conf
COPY --chown=101:101 nginx/runtime.conf.template /etc/nginx/templates/runtime.conf.template
# API address, read when the container starts and served as /config.js. Set it
# per environment. The result goes to /tmp because the root filesystem is read-only.
ENV API_URL="" \
    NGINX_ENVSUBST_OUTPUT_DIR=/tmp \
    NGINX_ENVSUBST_FILTER=API_URL
COPY --from=build --chown=101:101 /app/dist /usr/share/nginx/html
USER 101
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD ["wget", "-qO", "/dev/null", "http://127.0.0.1:8080/healthz"]
