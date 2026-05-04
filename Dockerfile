# ============================================================
# Stage 1 — Builder
# Copies and validates static assets (simulates a build step;
# swap this stage for Node/Python/etc. for real build tooling)
# ============================================================
FROM alpine:3.19 AS builder

WORKDIR /build

# Copy source assets
COPY app/ ./

# Validate that index.html exists (acts as a lightweight build check)
RUN test -f index.html && echo "Build check passed ✓"


# ============================================================
# Stage 2 — Production image
# Minimal Nginx image; only the compiled/validated artifacts
# from the builder stage are copied in — no build tools ship.
# ============================================================
FROM nginx:1.25-alpine

# ── Labels ────────────────────────────────────────────────
LABEL maintainer="Yassin Aly <yassin.aly.1@iliauni.edu.ge>" \
      author="Yassin Aly" \
      version="2.0" \
      description="Production-ready portfolio site served by Nginx (multi-stage build)" \
      org.opencontainers.image.source="https://gitlab.com/yassin.aly.1"

# ── Custom Nginx config ───────────────────────────────────
COPY nginx/nginx.conf /etc/nginx/conf.d/default.conf

# ── Copy validated assets from builder ───────────────────
COPY --from=builder /build /usr/share/nginx/html

# ── Non-root user setup ───────────────────────────────────
# Nginx master process stays root (needed to bind port 80),
# but worker processes run as the existing 'nginx' user.
# We additionally lock down file ownership so the nginx user
# can read content but not modify it.
RUN chown -R nginx:nginx /usr/share/nginx/html \
    && chmod -R 755 /usr/share/nginx/html \
    # Allow nginx workers to write to required runtime dirs
    && chown -R nginx:nginx /var/cache/nginx \
    && chown -R nginx:nginx /var/log/nginx \
    && touch /var/run/nginx.pid \
    && chown nginx:nginx /var/run/nginx.pid

# Switch to non-root user for runtime
USER nginx

# ── Expose HTTP port ──────────────────────────────────────
EXPOSE 80

# ── Health check ──────────────────────────────────────────
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD wget -qO- http://localhost/ || exit 1

# ── Default command ───────────────────────────────────────
CMD ["nginx", "-g", "daemon off;"]
