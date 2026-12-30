# syntax=docker/dockerfile:1
FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /app
COPY package.json package-lock.json .npmrc ./
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY . .
RUN npm run build

FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS runtime
ARG GIT_SHA=unknown
LABEL org.opencontainers.image.revision=$GIT_SHA
ENV NODE_ENV=production
RUN mkdir -p /app /data && chown node:node /app /data
WORKDIR /app
USER node
COPY --chown=node:node package.json package-lock.json .npmrc ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund && npm cache clean --force
COPY --chown=node:node --from=build /app/dist ./dist
COPY --chown=node:node LICENSE ./
# The runtime only runs `node`. npm, npx and corepack are not used after the
# production dependencies are installed, and the copies of undici, ip-address,
# brace-expansion, minimatch, glob and postcss-selector-parser bundled inside
# npm carry the HarborGate CVE findings, so remove the toolchain.
USER root
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
    /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack /usr/local/bin/yarn*
# The pinned base digest ships zlib 1.3.2-r1. Upgrading it fixes CVE-2026-4738
# (issue 197). Drop this step once the base digest ships zlib >= 1.4-r0.
RUN apk add --no-cache 'zlib>=1.4-r0'
# The pinned base digest ships libcrypto3 and libssl3 3.5.10-r0. This line is an
# explicit floor so a later base change cannot regress them below 3.5.10-r0
# (issue 270). It fixes CVE-2026-107496 (issue 236) and the CVE-2026-88822,
# CVE-2026-88823, CVE-2026-95691 and CVE-2026-95692 fixed in 3.5.9-r1 and later.
# libssl3 depends on libcrypto3 at the exact same version, so both move together.
RUN apk add --no-cache 'libcrypto3>=3.5.10-r0' 'libssl3>=3.5.10-r0'
# The pinned base digest ships busybox, busybox-binsh and ssl_client 1.38.0-r9.
# Upgrading fixes CVE-2026-38755 (issue 304) and CVE-2026-124747 (issue 284). All
# three come from the same busybox source package, so they move together. Drop
# this step once the base digest ships busybox >= 1.38.0-r13.
RUN apk add --no-cache 'busybox>=1.38.0-r13' 'busybox-binsh>=1.38.0-r13' 'ssl_client>=1.38.0-r13'
USER node
ENV HOST=0.0.0.0 PORT=3000 DATABASE_PATH=/data/walley.db DATA_DIR=/data
EXPOSE 3000
CMD ["node", "dist/server/index.js"]
