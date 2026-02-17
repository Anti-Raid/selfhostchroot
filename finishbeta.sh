#!/bin/bash

# run_once was made with help from Gemini
run_once() {
    if [ "$#" -lt 2 ]; then
        echo "Error: Missing arguments." >&2
        echo "Usage: run_once <marker_file> \"<command | pipeline>\"" >&2
        return 1
    fi

    local marker_file="$1"
    shift # Remove the marker file from the arguments

    if [ ! -e "$marker_file" ]; then
        echo "=> Running: $*"
        
        # Use 'eval' so Bash correctly interprets pipes, redirects, and logic operators inside the string
        eval "$*"
        
        local exit_code=$?
        
        if [ $exit_code -eq 0 ]; then
            mkdir -p "$(dirname "$marker_file")"
            touch "$marker_file"
            echo "=> Success. Created marker: $marker_file"
        else
            echo "=> Command failed (exit code $exit_code). Marker file not created." >&2
            return $exit_code
        fi
    else
        echo "=> Skipping: Marker '$marker_file' already exists."
    fi
}

echo "Now setting up chroot"
echo "Adding universe repository"

sudo apt install -y postgresql-common ca-certificates software-properties-common
run_once "/.universeadd.done" "sudo add-apt-repository universe"

run_once "/.pg.done" "sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh && sudo apt install postgresql-18"

# Setup Golang PPA
run_once "/.golangppaadd.done" "sudo add-apt-repository ppa:longsleep/golang-backports"
sudo apt update
run_once "/.go.done" "sudo apt install golang-go wget curl make libtool tmux libssl-dev zlib1g-dev"

# Setup rust
run_once "/.rustup.done" "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"

# Setup additional utilities
run_once "/.additional.done" "sudo apt install build-essential g++ cmake"
run_once "/.additional1.done" "sudo apt install libpq-dev postgresql-server-dev-18"
run_once "/.installserver.done" "sudo apt install ubuntu-server-minimal"
