#!/usr/bin/env bash
# ==============================================================================
# Name        : monitor_ssh_connections_v2.sh
# Description : Show an alert for every new incoming SSH connection.
#               Connections are matched by local port, so root is not needed.
# Usage       : ./monitor_ssh_connections_v2.sh [-h]
# Environment : SSH_PORT      port to watch            (default: 22)
#               POLL_SECONDS  seconds between checks   (default: 1)
# Requires    : ss (iproute2); notify-send is optional
# ==============================================================================

# Stop on errors, on unset variables and on failures inside pipelines
set -euo pipefail

# Use plain byte order, because comm and sort must agree on the ordering
export LC_ALL=C

# Port to watch, taken from the environment when it is set
readonly SSH_PORT="${SSH_PORT:-22}"
# Seconds between two checks, taken from the environment when it is set
readonly POLL_SECONDS="${POLL_SECONDS:-1}"

# Print an error message and stop
die() {
  # Send the message to stderr so it never mixes with normal output
  printf 'Error: %s\n' "$1" >&2
  # Report failure to the caller
  exit 1
}

# Print the help text
usage() {
  # Show the command syntax and the supported environment variables
  printf 'Usage: [SSH_PORT=22] [POLL_SECONDS=1] %s [-h]\n' "${0##*/}"
}

# Show a message as desktop notification, or in the terminal as fallback
alert() {
  # Prefer a desktop notification when the tool is installed and works
  if command -v notify-send >/dev/null 2>&1 && notify-send "New SSH Connection" "$1"; then
    # The notification was shown, so nothing is left to do
    return
  fi
  # Otherwise ring the terminal bell and print the message
  printf '\a%s\n' "$1"
}

# Print the remote address and port of each open SSH connection, sorted
list_connections() {
  # Select established connections on the SSH port; column 4 is the remote side
  ss -Htn state established "( sport = :$SSH_PORT )" | awk '{ print $4 }' | sort -u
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
  # Stop if ss is not installed
  command -v ss >/dev/null 2>&1 || die "required command 'ss' not found."
  # Connections from the previous check, from this check, and the difference
  local known current new
  # Connections that are already open must not cause an alert
  known=$(list_connections)
  # Tell the user that monitoring has started
  printf 'Watching for new SSH connections on port %s (Ctrl+C to stop)\n' "$SSH_PORT"
  # Repeat until the user stops the script
  while true; do
    # Wait before the next check
    sleep "$POLL_SECONDS"
    # Read the connections that are open now
    current=$(list_connections)
    # Keep only the lines that were not there at the previous check
    new=$(comm -13 <(printf '%s\n' "$known") <(printf '%s\n' "$current"))
    # Alert only when there is something new
    if [[ -n "$new" ]]; then
      # Show the remote addresses of the new connections
      alert "New SSH connection detected: $new"
    fi
    # Remember the current state for the next check
    known="$current"
  done
}

# Start the program with all command-line arguments
main "$@"
