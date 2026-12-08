#!/usr/bin/env bash
# Run Domain & SSL Certificate Expiry Monitor and print the result rows.
# Usage: APIFY_TOKEN=... ./curl.sh
# Needs: curl. jq is optional (used only to pretty-print).
set -euo pipefail
: "${APIFY_TOKEN:?Set APIFY_TOKEN (Apify Console > Settings > API & Integrations)}"

ACTOR="duongtuanvu1111~domain-ssl-expiry-monitor"

# Starts a run, waits for it to finish (up to 300 s) and returns the dataset items as JSON.
curl -sS --fail-with-body -X POST \
  "https://api.apify.com/v2/acts/${ACTOR}/run-sync-get-dataset-items" \
  -H "Authorization: Bearer ${APIFY_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
        "domains": ["apify.com", "github.com", "expired.badssl.com"],
        "warnDays": 30,
        "onlyAlerts": false
      }' \
  | if command -v jq >/dev/null; then
      jq -r '.[] | "\(.domain)\tssl=\(.daysToSslExpiry)d\tdomain=\(.daysToDomainExpiry)d\talerts=\(.alerts | join(","))"'
    else
      cat
    fi
