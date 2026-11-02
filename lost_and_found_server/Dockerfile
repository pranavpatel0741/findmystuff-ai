# FindMyStuff AI server.
#
# Run modes (SERVERPOD_SERVER_ROLE):
#   monolith    - the API plus background jobs (photo analysis, re-matching,
#                 retention). Production runs this.
#   maintenance - with SERVERPOD_APPLY_MIGRATIONS=true, applies database
#                 migrations and exits 0: the pre-deploy migration job.
# Secrets come from SERVERPOD_PASSWORD_<name> environment variables; the
# passwords file is never copied in (.dockerignore).

FROM dart:3.10.4 AS build
WORKDIR /app
COPY . .
RUN dart pub get
RUN dart compile exe bin/main.dart -o /app/server

FROM debian:bookworm-slim
WORKDIR /app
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

USER findmystuff

# Cloud Run gives the port in PORT; the API listens there.
ENTRYPOINT ["/bin/sh", "-c", "export SERVERPOD_API_SERVER_PORT=${PORT:-8080}; exec /app/server"]
