# FindMyStuff AI assistant adapters: MCP for staff, A2A for students.
# Build from the repository root (it uses the generated client package):
#   docker build -f findmystuff_agents/Dockerfile -t findmystuff-agents .
#
# Holds no secrets. Settings: FINDMYSTUFF_URL (the API), AGENTS_PUBLIC_URL
# (how callers reach this service), FINDMYSTUFF_APP_URL (the app, for links),
# AGENTS_ALLOWED_ORIGINS.

FROM dart:3.14.0@sha256:c78970229c8944bd6076caf4e5977ef569ba66750d301a2149f63b41a6725cec AS build
WORKDIR /src
COPY lost_and_found_client/ lost_and_found_client/
COPY findmystuff_agents/ findmystuff_agents/
WORKDIR /src/findmystuff_agents
RUN dart pub get && dart compile exe bin/agents_server.dart -o /agents_server

FROM debian:bookworm-slim@sha256:e67eeead736ff7bbe258ef088bff683635c561b1fcfefad0806c1df4ab49ce0e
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
