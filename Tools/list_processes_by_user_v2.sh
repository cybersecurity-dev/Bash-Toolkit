#!/usr/bin/env bash
# ==============================================================================
# Name        : list_processes_by_user_v2.sh
# Description : List running processes grouped by user, sorted by name.
# Usage       : ./list_processes_by_user_v2.sh [-h]
# Requires    : ps (procps), sort
# ==============================================================================

# Stop on errors, on unset variables and on failures inside pipelines
set -euo pipefail

# Column layout shared by the header and all rows
readonly ROW_FORMAT='%-16s %-8s %s\n'
# Line printed between two users
readonly SEPARATOR="-----------------------------------"

# Print the help text
usage() {
  # Show the command syntax
  printf 'Usage: %s [-h]\n' "${0##*/}"
}

# Print one table row
print_row() {
  # The format is a constant defined above, so it is safe to use as a variable
  # shellcheck disable=SC2059
  printf "$ROW_FORMAT" "$@"
}

# Print "user pid name" for every process, sorted by user and name
list_processes() {
  # The name comes last because it may contain spaces; "=" hides the header
  ps -eo user:32=,pid=,comm= | sort -f -k1,1 -k3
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
  # Fields of one process, and the user of the previous row
  local user pid name previous_user=""
  # Print the column titles
  print_row "USER" "PID" "PROCESS"
  # Read one process per line; the name takes the rest of the line
  while read -r user pid name; do
    # A new user starts a new group (this also underlines the header)
    if [[ "$user" != "$previous_user" ]]; then
      # Separate the groups
      printf '%s\n' "$SEPARATOR"
    fi
    # Print the process
    print_row "$user" "$pid" "$name"
    # Remember the user for the next row
    previous_user="$user"
  done < <(list_processes)
}

# Start the program with all command-line arguments
main "$@"
