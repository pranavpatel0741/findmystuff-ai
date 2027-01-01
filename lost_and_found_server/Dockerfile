# FindMyStuff AI server.
#
# Run modes (SERVERPOD_SERVER_ROLE):
#   monolith    - the API plus background jobs (photo analysis, re-matching,
#                 retention). Production runs this.
#   serverless  - the API only, for extra replicas when scaled out; one
#                 monolith then runs the background jobs.
#   maintenance - with SERVERPOD_APPLY_MIGRATIONS=true, applies database
#                 migrations and exits 0: the pre-deploy migration job.
# Secrets come from SERVERPOD_PASSWORD_<name> environment variables; the
# passwords file is never copied in (.dockerignore).

FROM dart:3.14.4@sha256:a13cce24105ed39b6d44637815dada6c8ac9e8cb977f91597a18c28ed6c7efd8 AS build
WORKDIR /app
COPY . .
RUN dart pub get && dart compile exe bin/main.dart -o /app/server

FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
WORKDIR /app
# Debian's security updates replace exact package versions, so the base
# image is pinned by digest instead of the package.
# hadolint ignore=DL3008
RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates \
  && rm -rf /var/lib/apt/lists/* \
  && useradd --system --uid 10001 findmystuff

COPY --from=build /app/server /app/server
COPY --from=build /app/config/ /app/config/
COPY --from=build /app/web/ /app/web/
COPY --from=build /app/migrations/ /app/migrations/
COPY --from=build /app/skills/ /app/skills/
COPY --from=build /app/lib/src/generated/protocol.yaml /app/lib/src/generated/protocol.yaml

USER 10001

# The API listens on PORT when the platform gives one, else 8080. On Azure
# Container Apps each replica is its own server id, so the health metrics
# of two running at once (a release, or scaled out) stay apart.
ENTRYPOINT ["/bin/sh", "-c", "export SERVERPOD_API_SERVER_PORT=${PORT:-8080}; export SERVERPOD_SERVER_ID=${CONTAINER_APP_REPLICA_NAME:-${SERVERPOD_SERVER_ID:-default}}; exec /app/server"]
# Answers on its port (bash's /dev/tcp: the image has no curl).
HEALTHCHECK --interval=30s --timeout=3s --start-period=20s \
  CMD ["/bin/bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/${PORT:-8080}"]
