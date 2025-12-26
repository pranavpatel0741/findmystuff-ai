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
COPY --from=build /app/lib/src/generated/protocol.yaml /app/lib/src/generated/protocol.yaml

# Cloud Run sends traffic to PORT (default 8080)
EXPOSE 8080

# Use shell form if you want env var expansion; or hardcode args if you don't.
ENTRYPOINT ["/bin/sh", "-c", "/app/server --mode=${runmode:-production} --server-id=${serverid:-default} --logging=${logging:-verbose} --role=${role:-serverless}"]
