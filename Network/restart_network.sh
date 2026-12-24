#!/usr/bin/env bash
# Renew the DHCP lease (if dhclient is installed), flush the neighbour table and
# restart the network services that are enabled on this machine.
#
# Usage: ./restart_network.sh [-f]
#   -f   Run even over SSH (this will probably drop your connection)

set -uo pipefail

# Names differ between distros; only the ones enabled here are restarted
SERVICES=(NetworkManager systemd-networkd networking systemd-resolved smb smbd nmb nmbd)

FORCE=false
while getopts ":f" opt; do
  case $opt in
    f) FORCE=true ;;
    *) echo "Usage: $0 [-f]" >&2; exit 1 ;;
  esac
done

if [[ -n "${SSH_CONNECTION:-}" ]] && ! $FORCE; then
  echo "Error: you are connected over SSH and would lose the connection. Use -f to run anyway." >&2
  exit 1
fi

failed=0
run() {
  echo "+ $*"
  "$@" || { echo "  failed: $*" >&2; failed=1; }
}

echo "Restart network."
echo "============================"
# dhclient is often in /sbin, which may not be in a normal user's PATH
if PATH="$PATH:/usr/sbin:/sbin" command -v dhclient &>/dev/null; then
  run sudo dhclient -r
  run sudo dhclient
fi
run sudo ip -s -s neigh flush all
for service in "${SERVICES[@]}"; do
  if systemctl is-enabled --quiet "$service" 2>/dev/null; then
    run sudo systemctl restart "$service"
  fi
done
echo "============================"
if [[ -t 0 ]]; then
  read -n 1 -s -r -p "Press any key to continue..."
  echo
fi
exit "$failed"
