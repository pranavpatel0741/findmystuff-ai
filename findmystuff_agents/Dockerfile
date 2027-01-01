# FindMyStuff AI assistant adapters: MCP for staff, A2A for students.
# Build from the repository root (it uses the generated client package):
#   docker build -f findmystuff_agents/Dockerfile -t findmystuff-agents .
#
# Holds no secrets. Settings: FINDMYSTUFF_URL (the API), AGENTS_PUBLIC_URL
# (how callers reach this service), FINDMYSTUFF_APP_URL (the app, for links),
# AGENTS_ALLOWED_ORIGINS.

FROM dart:3.14.4@sha256:a13cce24105ed39b6d44637815dada6c8ac9e8cb977f91597a18c28ed6c7efd8 AS build
WORKDIR /src
COPY lost_and_found_client/ lost_and_found_client/
COPY findmystuff_agents/ findmystuff_agents/
WORKDIR /src/findmystuff_agents
RUN dart pub get && dart compile exe bin/agents_server.dart -o /agents_server

FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
# Debian's security updates replace exact package versions, so the base
# image is pinned by digest instead of the package.
# hadolint ignore=DL3008
RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates \
  && rm -rf /var/lib/apt/lists/* \
  && useradd --system --uid 10001 findmystuff
COPY --from=build /agents_server /agents_server
USER 10001

# Listen on every interface, at the platform's PORT if it gives one.
ENV AGENTS_HOST=0.0.0.0
ENTRYPOINT ["/bin/sh", "-c", "export AGENTS_PORT=${PORT:-8095}; exec /agents_server"]
# Answers on its port (bash's /dev/tcp: the image has no curl).
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
  CMD ["/bin/bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/${PORT:-8095}"]
