# ── Stage 1: builder ──────────────────────────────────────────────────────────
# Use the full Node image to install dependencies
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files first so Docker caches this layer
# and only re-runs npm install when dependencies change
COPY package*.json ./
RUN npm ci --only=production

# ── Stage 2: runtime ──────────────────────────────────────────────────────────
# Start fresh from a minimal image — the builder stage is discarded
# This means no npm, no build tools, no cache in the final image
FROM node:18-alpine AS runtime

# Run as non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy only what we need from the builder stage
COPY --from=builder /app/node_modules ./node_modules
COPY app.js .

USER appuser

EXPOSE 8080

CMD ["node", "app.js"]
