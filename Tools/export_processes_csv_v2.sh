#!/usr/bin/env bash
# ==============================================================================
# Name        : export_processes_csv_v2.sh
# Description : Print all running processes as CSV, sorted by owner and name.
#               process_path is empty when it cannot be read (other users'
#               processes need root). Uptime is in seconds.
# Usage       : ./export_processes_csv_v2.sh [-h] > processes.csv
# Requires    : Linux /proc, ps (procps), sort, readlink
# ==============================================================================

# Stop on errors, on unset variables and on failures inside pipelines
set -euo pipefail

# Column names of the CSV output
readonly CSV_HEADER="process_owner,process_name,process_path,uptime_of_process"

# Print the help text
usage() {
  # Show the command syntax
  printf 'Usage: %s [-h] > processes.csv\n' "${0##*/}"
}

# Print one value as a quoted CSV field
csv_quote() {
  # Double every quote inside the value, as the CSV format requires
  printf '"%s"' "${1//\"/\"\"}"
}

# Print "user pid seconds name" for every process, sorted by user and name
list_processes() {
  # The name comes last because it may contain spaces; "=" hides the header
  ps -eo user:32=,pid=,etimes=,comm= | sort -f -k1,1 -k4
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
  # Fields of one process
  local user pid uptime name path
  # Print the column names
  printf '%s\n' "$CSV_HEADER"
  # Read one process per line; the name takes the rest of the line
  while read -r user pid uptime name; do
    # Find the program file; leave it empty when access is denied
    path=$(readlink "/proc/$pid/exe" 2>/dev/null || true)
    # Print the CSV row
    printf '%s,%s,%s,%s\n' "$(csv_quote "$user")" "$(csv_quote "$name")" "$(csv_quote "$path")" "$uptime"
  done < <(list_processes)
}

# Start the program with all command-line arguments
main "$@"
