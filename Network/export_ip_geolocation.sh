#!/usr/bin/env bash
# Append this machine's public IP geolocation (from ipinfo.io) to a CSV file.
#
# Usage: ./export_ip_geolocation.sh [output.csv]     (default: ipinfo.csv)

set -euo pipefail

OUTPUT_FILE="${1:-ipinfo.csv}"

for cmd in curl jq; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "Error: required command '$cmd' not found." >&2
    exit 1
  fi
done

# curl prints the body followed by the status code on its own last line
if ! response=$(curl -sS -w '\n%{http_code}' https://ipinfo.io/json); then
  echo "Error: could not reach ipinfo.io" >&2
  exit 1
fi
status_code="${response##*$'\n'}"
json_content="${response%$'\n'*}"

if [[ "$status_code" != "200" ]]; then
  echo "Error: HTTP request failed with status code $status_code" >&2
  exit 1
fi

# @csv quotes every text field, so commas in "loc" and "org" are safe
row=$(jq -r '[200, "OK", .ip, .city, .region, .country, .loc, .org, .postal] | @csv' <<<"$json_content")

if [[ ! -f "$OUTPUT_FILE" ]]; then
  echo "status_code,status_description,ip,city,region,country,loc,org,postal" > "$OUTPUT_FILE"
fi
echo "$row" >> "$OUTPUT_FILE"

echo "Data saved to $OUTPUT_FILE"
cat "$OUTPUT_FILE"
