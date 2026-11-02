#!/bin/sh
# Points the app at the API for this environment.
set -eu
: "${API_URL:?Set API_URL to the FindMyStuff API, e.g. https://api.findmystuff.example.edu/}"
printf '{"apiUrl": "%s"}\n' "$API_URL" > /usr/share/nginx/html/assets/assets/config.json
