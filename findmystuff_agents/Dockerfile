# FindMyStuff AI assistant adapters: MCP for staff, A2A for students.
# Build from the repository root (it uses the generated client package):
#   docker build -f findmystuff_agents/Dockerfile -t findmystuff-agents .
#
# Holds no secrets. Settings: FINDMYSTUFF_URL (the API), AGENTS_PUBLIC_URL
# (how callers reach this service), FINDMYSTUFF_APP_URL (the app, for links),
# AGENTS_ALLOWED_ORIGINS.

FROM dart:3.10.4 AS build
WORKDIR /src
COPY lost_and_found_client/ lost_and_found_client/
COPY findmystuff_agents/ findmystuff_agents/
WORKDIR /src/findmystuff_agents
RUN dart pub get
RUN dart compile exe bin/agents_server.dart -o /agents_server

FROM debian:bookworm-slim
RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates \
  && rm -rf /var/lib/apt/lists/* \
  && useradd --system --uid 10001 findmystuff
COPY --from=build /agents_server /agents_server
USER findmystuff

# Listen on every interface, at the platform's PORT if it gives one.
ENV AGENTS_HOST=0.0.0.0
ENTRYPOINT ["/bin/sh", "-c", "export AGENTS_PORT=${PORT:-8095}; exec /agents_server"]
