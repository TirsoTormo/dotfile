#!/usr/bin/env bash
set -e

if [ ! -f /etc/os-release ]; then
    echo "OS release file missing. Exiting."
    exit 1
fi

. /etc/os-release

if [[ "$ID" != "ubuntu" && "$ID" != "debian" && "$ID_LIKE" != *"ubuntu"* && "$ID_LIKE" != *"debian"* ]]; then
    echo "This is not Ubuntu or Debian. Exiting."
    exit 1
fi

if ! command -v nala >/dev/null 2>&1; then
    echo "Nala not found. Installing..."
    sudo apt-get update -qq
    sudo apt-get install -y -qq nala
else
    echo "Nala is already installed."
fi

echo "Running nala fetch..."
sudo nala fetch

echo "Done."