# FindMyStuff AI web app: the Flutter web build behind nginx.
#
# Build the app first (CI does this):
#   flutter build web --release --wasm --pwa-strategy=none
#   docker build -t findmystuff-web .
# Run with API_URL set to the API, e.g. https://api.findmystuff.example.edu/.
# The same image works anywhere: config.json is written at start-up.

FROM nginx:1.27-alpine
ENV PORT=8080
COPY deploy/default.conf.template /etc/nginx/templates/default.conf.template
COPY deploy/40-findmystuff-config.sh /docker-entrypoint.d/40-findmystuff-config.sh
RUN chmod +x /docker-entrypoint.d/40-findmystuff-config.sh
COPY build/web/ /usr/share/nginx/html/
# Readable by nginx whatever permissions the build machine left (a file
# readable only by its owner is a 403, and the app never starts).
RUN chmod -R a+rX /usr/share/nginx/html
