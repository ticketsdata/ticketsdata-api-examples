#!/usr/bin/env bash
# Look up live listings for one event with the TicketsData API.
# Usage:
#   export TD_USERNAME="you@example.com"
#   export TD_PASSWORD="your-password"
#   ./curl_example.sh <platform> <event_url>
# Get the platform codes from your dashboard or the list_marketplaces tool, which uses no credits.

set -euo pipefail

PLATFORM="${1:?Usage: ./curl_example.sh <platform> <event_url>}"
EVENT_URL="${2:?Usage: ./curl_example.sh <platform> <event_url>}"

curl -sS -G "https://ticketsdata.com/fetch" \
  --data-urlencode "username=${TD_USERNAME}" \
  --data-urlencode "password=${TD_PASSWORD}" \
  --data-urlencode "platform=${PLATFORM}" \
  --data-urlencode "event_url=${EVENT_URL}"
