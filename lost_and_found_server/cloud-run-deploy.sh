#!/usr/bin/env bash
set -euo pipefail

# ===== EDIT THESE =====
REGION="us-central1"
SERVICE_ACCOUNT="cloud-run@lost-and-found-482321.iam.gserviceaccount.com"
CLOUDSQL_CONN="lost-and-found-482321:us-central1:lost-and-found"
API_SERVICE_NAME="lost-and-found-api"
# ======================

PROJECT_ID="$(gcloud config get-value project)"

echo "Using project: $PROJECT_ID"
echo "Deploying to region: $REGION"

# Build + deploy API service from source (Cloud Build)
gcloud run deploy "$API_SERVICE_NAME" \
  --source . \
  --region "$REGION" \
  --service-account "$SERVICE_ACCOUNT" \
  --add-cloudsql-instances "$CLOUDSQL_CONN" \
  --allow-unauthenticated
