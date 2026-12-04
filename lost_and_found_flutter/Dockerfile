# FindMyStuff AI web app: the Flutter web build behind nginx.
#
# Build the app first (CI does this):
#   flutter build web --release --wasm --pwa-strategy=none
#   docker build -t findmystuff-web .
# Run with API_URL set to the API, e.g. https://api.findmystuff.example.edu/.
# The same image works anywhere: config.json is written at start-up.

# nginx's own image that runs as its unprivileged user (101), not root.
# Base images are pinned by digest; Dependabot proposes updates.
FROM nginxinc/nginx-unprivileged:1.31-alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e
ENV PORT=8080
COPY deploy/default.conf.template /etc/nginx/templates/default.conf.template
COPY deploy/40-findmystuff-config.sh /docker-entrypoint.d/40-findmystuff-config.sh
COPY build/web/ /usr/share/nginx/html/
USER 0
# Readable by nginx whatever permissions the build machine left (a file
# readable only by its owner is a 403, and the app never starts), and
# config.json, written at start-up, owned by nginx.
RUN chmod +x /docker-entrypoint.d/40-findmystuff-config.sh \
  && chmod -R a+rX /usr/share/nginx/html \
  && chown 101:101 /usr/share/nginx/html/assets/assets \
    /usr/share/nginx/html/assets/assets/config.json
USER 101
HEALTHCHECK --interval=30s --timeout=3s \
  CMD ["/bin/sh", "-c", "wget -q -O /dev/null http://127.0.0.1:${PORT}/ || exit 1"]
