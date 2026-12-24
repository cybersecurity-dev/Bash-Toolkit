#!/usr/bin/env bash
# ==============================================================================
# Name        : export_ip_geolocation_v2.sh
# Description : Append this machine's public IP geolocation to a CSV file.
# Usage       : ./export_ip_geolocation_v2.sh [-h] [output.csv]
# Requires    : curl, jq
# ==============================================================================

# Stop on errors, on unset variables and on failures inside pipelines
set -euo pipefail

# Web service that returns the geolocation as JSON
readonly API_URL="https://ipinfo.io/json"
# Output file used when none is given
readonly DEFAULT_OUTPUT="ipinfo.csv"
# Column names, written once when the CSV file is created
readonly CSV_HEADER="status_code,status_description,ip,city,region,country,loc,org,postal"

# Print an error message and stop
die() {
  # Send the message to stderr so it never mixes with normal output
  printf 'Error: %s\n' "$1" >&2
  # Report failure to the caller
  exit 1
}

# Print the help text
usage() {
  # Show the command syntax and the default output file
  printf 'Usage: %s [-h] [output.csv]   (default: %s)\n' "${0##*/}" "$DEFAULT_OUTPUT"
}

# Stop if one of the given commands is not installed
require_commands() {
  # Name of the command being checked
  local cmd
  # Check every command passed as an argument
  for cmd in "$@"; do
    # Stop at the first command that is missing
    command -v "$cmd" >/dev/null 2>&1 || die "required command '$cmd' not found."
  done
}

# Download the geolocation and print the JSON body
fetch_geolocation() {
  # Full response, and the HTTP status code taken from it
  local response status_code
  # Ask curl to add the status code on a last line of its own
  response=$(curl -sS -w '\n%{http_code}' "$API_URL") || die "could not reach $API_URL"
  # Keep only the text after the last newline: the status code
  status_code="${response##*$'\n'}"
  # Accept only a successful answer
  [[ "$status_code" == "200" ]] || die "HTTP request failed with status code $status_code"
  # Print everything before the last newline: the JSON body
  printf '%s\n' "${response%$'\n'*}"
}

# Convert the JSON on stdin to one CSV row
json_to_csv_row() {
  # @csv quotes every text field, so commas inside values are safe
  jq -r '[200, "OK", .ip, .city, .region, .country, .loc, .org, .postal] | @csv'
}

# Program entry point
main() {
  # Show the help text when asked for
  if [[ "${1:-}" == "-h" ]]; then
    # Print the syntax
    usage
    # Leave successfully
    exit 0
  fi
  # Use the first argument as output file, or the default
  local output_file="${1:-$DEFAULT_OUTPUT}"
  # Downloaded JSON and the CSV row made from it
  local json row
  # Check the dependencies before doing any work
  require_commands curl jq
  # Download the data
  json=$(fetch_geolocation)
  # Build the CSV row
  row=$(json_to_csv_row <<<"$json")
  # Write the column names only when the file is new
  [[ -f "$output_file" ]] || printf '%s\n' "$CSV_HEADER" > "$output_file"
  # Append the new row
  printf '%s\n' "$row" >> "$output_file"
  # Tell the user where the data went
  printf 'Data saved to %s\n' "$output_file"
  # Show the complete file
  cat -- "$output_file"
}

# Start the program with all command-line arguments
main "$@"
