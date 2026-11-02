# Build stage
FROM dart:3.8.0 AS build
WORKDIR /app
COPY . .
RUN dart pub get
RUN dart compile exe bin/main.dart -o /app/server

# Runtime stage (glibc-based)
FROM debian:bookworm-slim
WORKDIR /app

# (Optional but recommended for HTTPS / cert validation)
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
  && rm -rf /var/lib/apt/lists/*

COPY --from=build /app/server /app/server
COPY --from=build /app/config/ /app/config/
COPY --from=build /app/web/ /app/web/
COPY --from=build /app/migrations/ /app/migrations/
COPY --from=build /app/skills/ /app/skills/
COPY --from=build /app/lib/src/generated/protocol.yaml /app/lib/src/generated/protocol.yaml


# Use shell form if you want env var expansion; or hardcode args if you don't.
ENTRYPOINT ["/bin/sh", "-c", "export SERVERPOD_API_SERVER_PORT=${PORT:-8080}; exec /app/server"]