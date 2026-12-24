#!/usr/bin/env bash
# ==============================================================================
# Name        : restart_network_v2.sh
# Description : Renew the DHCP lease (if dhclient is installed), flush the
#               neighbour table and restart the enabled network services.
# Usage       : ./restart_network_v2.sh [-f] [-h]
# Options     : -f  Run even over SSH (this will probably drop your connection)
#               -h  Show this help
# Requires    : sudo, ip, systemctl
# ==============================================================================

# Stop on unset variables and on failures inside pipelines.
# Errors do not stop the script: one failed step must not leave the network down.
set -uo pipefail

# dhclient is often in /sbin, which may not be in a normal user's PATH
export PATH="$PATH:/usr/sbin:/sbin"

# Service names differ between distros; only the enabled ones are restarted
readonly SERVICES=(
  NetworkManager    # Most desktop distros
  systemd-networkd  # Many servers and minimal installs
  networking        # Debian ifupdown
  systemd-resolved  # DNS resolver
  smb               # Samba file sharing on Fedora and openSUSE
  smbd              # Samba file sharing on Debian and Ubuntu
  nmb               # Samba name service on Fedora and openSUSE
  nmbd              # Samba name service on Debian and Ubuntu
)

# Number of steps that failed
failed_steps=0

# Print an error message and stop
die() {
  # Send the message to stderr so it never mixes with normal output
  printf 'Error: %s\n' "$1" >&2
  # Report failure to the caller
  exit 1
}

# Print the help text
usage() {
  # Show the command syntax
  printf 'Usage: %s [-f] [-h]\n' "${0##*/}"
  # Explain the force option
  printf '  -f  Run even over SSH (this will probably drop your connection)\n'
  # Explain the help option
  printf '  -h  Show this help\n'
}

# Print a visual separator
print_line() {
  # Same width for every separator
  printf '============================\n'
}

# Run one command, show it, and count it when it fails
run_step() {
  # Show the command before running it
  printf '+ %s\n' "$*"
  # Run the command and handle a failure
  if ! "$@"; then
    # Tell the user which command failed
    printf '  failed: %s\n' "$*" >&2
    # Count the failure for the exit status
    failed_steps=$((failed_steps + 1))
  fi
}

# Request a new address from the DHCP server
renew_dhcp_lease() {
  # Skip this step on systems without dhclient
  command -v dhclient >/dev/null 2>&1 || return 0
  # Give the current address back
  run_step sudo dhclient -r
  # Ask for a new address
  run_step sudo dhclient
}

# Restart each known service that is enabled on this machine
restart_services() {
  # Name of the service being handled
  local service
  # Go through all known service names
  for service in "${SERVICES[@]}"; do
    # Ignore services that are missing or disabled
    if systemctl is-enabled --quiet "$service" 2>/dev/null; then
      # Restart the service
      run_step sudo systemctl restart "$service"
    fi
  done
}

# Program entry point
main() {
  # Whether to run over SSH, and the option being parsed
  local force=false opt
  # Read the command-line options
  while getopts ":fh" opt; do
    # Handle one option
    case $opt in
      f) force=true ;;           # Allow running over SSH
      h) usage; exit 0 ;;        # Show the help text
      *) usage >&2; exit 1 ;;    # Reject unknown options
    esac
  done
  # Protect remote users from locking themselves out
  if [[ -n "${SSH_CONNECTION:-}" && "$force" == false ]]; then
    # Explain the reason and how to continue
    die "you are connected over SSH and would lose the connection. Use -f to run anyway."
  fi
  # Announce the start
  printf 'Restart network.\n'
  # Separate the title from the steps
  print_line
  # Step 1: renew the IP address
  renew_dhcp_lease
  # Step 2: forget all known neighbours (ARP/NDP entries)
  run_step sudo ip -s -s neigh flush all
  # Step 3: restart the services
  restart_services
  # Separate the steps from the end
  print_line
  # Wait for a key only when a person is at the terminal
  if [[ -t 0 ]]; then
    # Read one key without showing it
    read -n 1 -s -r -p "Press any key to continue..."
    # Move to a new line after the prompt
    printf '\n'
  fi
  # Succeed only when no step failed
  (( failed_steps == 0 ))
}

# Start the program with all command-line arguments
main "$@"
