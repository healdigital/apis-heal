FROM node:20-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY tsconfig.json ./
COPY src/ ./src/
RUN npm run build

FROM node:20-alpine

# Image d'exécution : paquets Alpine remis au jour (libssl3/libcrypto3,
# CRITICAL au scan Trivy du 30/11/2026) et npm 11.21.3 à la place du npm
# livré avec Node 20, dont `tar` 6.2.1 est vulnérable (CVE-2026-59873).
RUN apk upgrade --no-cache \
  && npm install -g npm@11.21.3 --no-audit --no-fund \
  && npm cache clean --force

WORKDIR /app

ENV NODE_ENV=production

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/dist ./dist

USER node

EXPOSE 3100

CMD ["node", "dist/server.js"]
