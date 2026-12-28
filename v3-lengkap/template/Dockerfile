# syntax=docker/dockerfile:1.7
# =====================================================================
# Image produksi untuk aplikasi React/Vite (PWA statis).
# Tahap 1 build pakai Node, tahap 2 cuma berisi file hasil build + nginx
# tanpa root. Tidak ada Node, npm, atau source code di image akhir.
# Versi image dikunci. Renovate akan membuat MR saat ada versi baru.
# =====================================================================

FROM node:22.24.0-bookworm-slim AS build
WORKDIR /app
ENV CI=true
# Install dependensi dulu supaya layer ini ter-cache selama lockfile sama.
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
# Variabel VITE_* dimasukkan saat build dan TERLIHAT publik di browser.
# Jangan pernah taruh rahasia di variabel VITE_*.
ARG VITE_API_URL=""
ENV VITE_API_URL=$VITE_API_URL
ARG GIT_SHA=unknown
# versi.txt dipakai pipeline untuk memastikan versi baru benar-benar live.
RUN npm run build && echo "$GIT_SHA" > dist/versi.txt

FROM nginxinc/nginx-unprivileged:1.30.6-alpine AS runtime
# Label OCI supaya image bisa dilacak ke commit-nya.
ARG GIT_SHA=unknown
LABEL org.opencontainers.image.revision=$GIT_SHA \
      org.opencontainers.image.title="aplikasi-web"
# Tambal paket OS yang sudah ada perbaikannya tapi belum masuk image dasar.
# Image dasar Alpine sering tertinggal beberapa hari dari tambalan keamanan.
USER root
RUN apk upgrade --no-cache
COPY --chown=101:101 nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --chown=101:101 nginx/keamanan-header.conf /etc/nginx/snippets/keamanan-header.conf
COPY --from=build --chown=101:101 /app/dist /usr/share/nginx/html
USER 101
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD ["wget", "-qO", "/dev/null", "http://127.0.0.1:8080/healthz"]
