#!/usr/bin/env bash
# Print all running processes as CSV, sorted by owner and process name.
# process_path is empty when it cannot be read (other users' processes need root).
#
# Usage: ./export_processes_csv.sh > processes.csv

set -euo pipefail

# Quote a CSV field, doubling any quotes inside it
csv_quote() { printf '"%s"' "${1//\"/\"\"}"; }

echo "process_owner,process_name,process_path,uptime_of_process"

# comm comes last because it may contain spaces
ps -eo user:32=,pid=,etimes=,comm= | sort -f -k1,1 -k4 |
while read -r user pid uptime name; do
  path=$(readlink "/proc/$pid/exe" 2>/dev/null || true)
  printf '%s,%s,%s,%s\n' "$(csv_quote "$user")" "$(csv_quote "$name")" "$(csv_quote "$path")" "$uptime"
done
