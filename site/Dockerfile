# syntax=docker/dockerfile:1
FROM caddy:2-alpine
COPY Caddyfile /etc/caddy/Caddyfile
COPY branding /srv/branding
EXPOSE 80
# STARTED_AT fixado no boot do processo: é o sinal de que um deploy subiu.
CMD ["sh", "-c", "export STARTED_AT=$(date -u +%Y-%m-%dT%H:%M:%SZ) && exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile"]
