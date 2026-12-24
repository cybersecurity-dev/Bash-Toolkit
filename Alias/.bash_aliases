alias cmd_update_bashrc='source ~/.bashrc'

#---------------------------------------------------------------------------------------------------
# $OSTYPE is "linux-gnu" on most distros, so detect the package manager instead.
if command -v dnf &>/dev/null; then
	alias cmd_update_linux='sudo dnf upgrade --refresh'
elif command -v apt-get &>/dev/null; then
	alias cmd_update_linux='sudo apt-get update && sudo apt-get upgrade'
	alias cmd_clean_fix='sudo apt-get update --fix-missing && sudo apt-get autoclean && sudo apt-get autoremove'
fi

#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias cmd_show_system_distro='cat /etc/os-release'
alias cmd_show_system_kernel='uname -a'
alias cmd_show_system_cpu='cat /proc/cpuinfo'
alias cmd_show_system_ram='free -m'
#---------------------------------------------------------------------------------------------------



#---------------------------------------------------------------------------------------------------
alias cmd_count_files="ls -l . | grep -Ec '^-'"
alias cmd_count_filetypes="find . -type f | sed -n 's/..*\.//p' | sort | uniq -c"
alias cmd_count_directory="tree -a . | tail -1"
#---------------------------------------------------------------------------------------------------



#---------------------------------------------------------------------------------------------------
alias cmd_delete_empty_directory="find . -empty -type d -delete"
alias cmd_delete_empty_file="find . -empty -type f -delete"
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias cmd_ping='ping -c 10 www.google.com'
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias cmd_watch_system_wHtop='htop -u $USER'
alias cmd_watch_system_wBpytop='bpytop'
#---------------------------------------------------------------------------------------------------



#---------------------------------------------------------------------------------------------------
alias cmd_watch_ports='ss -lt'
alias cmd_watch_ports_wprotocol='sudo netstat -tulanp'
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias listen_SwissClassic96kbps='mplayer http://stream.srg-ssr.ch/m/rsc_de/aacp_96'
alias listen_SwissClassic128kbps='mplayer http://stream.srg-ssr.ch/m/rsc_de/mp3_128'

alias listen_SwissJazz96kbps='mplayer http://stream.srg-ssr.ch/m/rsj/aacp_96'
alias listen_SwissJazz128kbps='mplayer http://stream.srg-ssr.ch/m/rsj/mp3_128'

alias listen_SwissPop96kbps='mplayer http://stream.srg-ssr.ch/m/rsp/aacp_96'
alias listen_SwissPop128kbps='mplayer http://stream.srg-ssr.ch/m/rsp/mp3_128'
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------

# Print the lowest PID whose command line matches the pattern.
function fn_print_process_id() {
    pgrep -f -- "$1" | head -n 1
}

# Run <name>.py in the background; output goes to <name>.out and <name>.err.
function fn_run_python3_background() {
  nohup python3 "$1.py" 1> "$1.out" 2> "$1.err" &
}

function mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}

#---------------------------------------------------------------------------------------------------

#---------------------------------------------------------------------------------------------------
alias dw='cd ~/workspace'
alias dw_jupyter='cd ~/workspace/w_jupyter'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias conda_network='cd $HOME/workspace/w_network/ && conda activate .venv_network'
alias conda_malware='cd $HOME/workspace/w_malware/ && conda activate .venv_malware'
alias conda_reverse='cd $HOME/workspace/w_reverse/ && conda activate .venv_reverse'
alias conda_python='cd $HOME/workspace/w_python/  && conda activate .venv_python'
alias conda_packer='cd $HOME/workspace/w_packer/  && conda activate .venv_packer'
alias conda_vulnerability='cd $HOME/workspace/w_vulnerability/ && conda activate .venv_vulnerability'
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias run_jupyter='dw_jupyter && jupyter notebook --no-browser --port=8855'
alias run_jupyter_nohup='dw_jupyter && nohup jupyter notebook --no-browser --port=8855 1> "jupyter_notebook.out" 2> "jupyter_notebook.err" &'

alias run_jupyterLab='dw_jupyter && jupyter lab --no-browser --port=8855'
alias run_jupyterLab_nohup='dw_jupyter && nohup jupyter lab --no-browser --port=8855 1> "jupyter_lab.out" 2> "jupyter_lab.err" &'

alias run_list_running_server='jupyter notebook list'
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias cmd_find_identify_large_directories='du -h --max-depth=1 | sort -hr'
alias cmd_find_large_individual_files='find . -type f -exec du -h {} + 2>/dev/null | sort -hr | head -n 20'
alias cmd_list_number_of_files='find . -type f | cut -d/ -f2 | sort | uniq -c | sort -nr | head -n 10'
#---------------------------------------------------------------------------------------------------

#---------------------------------------------------------------------------------------------------
alias cmd_show_cpu="lscpu | grep -E '^Thread|^Core|^Socket|^CPU\('"
alias cmd_show_cpu_model="grep -m 1 'model name' /proc/cpuinfo"
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
# Create power aliases only for the states the kernel supports (the file is missing on WSL/containers)
if [[ -r /sys/power/state ]]; then
  available_states=$(</sys/power/state)
  case "$available_states" in
    *freeze*|*standby*|*mem*) alias cmd_power_suspend='sudo systemctl suspend' ;;
  esac
  case "$available_states" in
    *disk*) alias cmd_power_hibernate='sudo systemctl hibernate' ;;
  esac
  unset available_states
fi
#---------------------------------------------------------------------------------------------------


#---------------------------------------------------------------------------------------------------
alias cmd_show_ip_local='ip addr show'
alias cmd_show_ip_geoloc='curl ipinfo.io'
alias cmd_show_ipv4_global='echo "Your IP: $(curl -s https://api.ipify.org/)"'
function cmd_show_ipv6_global() {
    printf '──────────── My IP Addresses: ────────────\n'
    printf 'IPv4: '
    curl -4 -s --connect-timeout 2 ifconfig.me || printf 'Not Available'
    printf '\nIPv6: '
    curl -6 -s --connect-timeout 2 ifconfig.me || printf 'Not Available'
    printf '\n─────────────────────────────────────────\n'
}
#---------------------------------------------------------------------------------------------------



#---------------------------------------------------------------------------------------------------
function print_directory_size() {
    sudo du -sh -- "${1:-.}"
}

# Without arguments: readable, sorted, coloured (red from 90%). With arguments: the normal df.
function df() {
    if (( $# > 0 )); then
        command df "$@"
        return
    fi
    command df -h 2>/dev/null |
    {
        read -r header
        echo "$header"
        grep -vE '^/dev/loop|^efivarfs' | sort -k6,6
    } |
    sed -E '
        s/(100|9[0-9])%/\x1b[31m&\x1b[0m/
        t
        s/[0-9]{1,2}%/\x1b[32m&\x1b[0m/
    '
}
#---------------------------------------------------------------------------------------------------
