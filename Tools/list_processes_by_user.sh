#!/usr/bin/env bash
# List running processes grouped by user, sorted by process name.
#
# Usage: ./list_processes_by_user.sh

set -euo pipefail

printf '%-16s %-8s %s\n' "USER" "PID" "PROCESS"
echo "-----------------------------------"

# comm comes last because it may contain spaces
ps -eo user:32=,pid=,comm= | sort -f -k1,1 -k3 | awk '
{
    if ($1 != prev_user && NR > 1) {
        print "-----------------------------------"
    }
    user = $1; pid = $2
    prev_user = $1
    sub(/^[^ ]+ +[0-9]+ /, "")
    printf "%-16s %-8s %s\n", user, pid, $0
}'
