#!/bin/sh
# Points the app at the API for this environment. SIGN_UP=false hides
# sign-up and password reset (a demo whose accounts are made ahead of time).
set -eu
: "${API_URL:?Set API_URL to the FindMyStuff API, e.g. https://api.findmystuff.example.edu/}"
if [ "${SIGN_UP:-true}" = "false" ]; then sign_up=false; else sign_up=true; fi
printf '{"apiUrl": "%s", "signUp": %s}\n' "$API_URL" "$sign_up" > /usr/share/nginx/html/assets/assets/config.json
