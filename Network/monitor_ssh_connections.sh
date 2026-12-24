#!/usr/bin/env bash
# Show an alert whenever a new incoming SSH connection is established.
# Connections are matched by local port, so root is not required.
#
# Usage: ./monitor_ssh_connections.sh
# Environment: SSH_PORT (default 22), POLL_SECONDS (default 1)

set -uo pipefail
export LC_ALL=C   # comm and sort must agree on the ordering

SSH_PORT="${SSH_PORT:-22}"
POLL_SECONDS="${POLL_SECONDS:-1}"

if ! command -v ss &>/dev/null; then
  echo "Error: required command 'ss' not found." >&2
  exit 1
fi

# Function to display an alert
alert() {
  if command -v notify-send &> /dev/null; then
    notify-send "New SSH Connection" "$1"
  else
    echo -e "\a$1"
  fi
}

# Print the remote address:port of each established SSH connection, sorted
list_connections() {
  ss -Htn state established "( sport = :$SSH_PORT )" | awk '{print $4}' | sort -u
}

known_connections=$(list_connections)
echo "Watching for new SSH connections on port $SSH_PORT (Ctrl+C to stop)"

while true; do
  sleep "$POLL_SECONDS"
  current_connections=$(list_connections)
  new_connections=$(comm -13 <(echo "$known_connections") <(echo "$current_connections"))

  if [[ -n "$new_connections" ]]; then
    alert "New SSH connection detected: $new_connections"
  fi
  known_connections="$current_connections"
done
