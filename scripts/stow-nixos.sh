#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
live=/etc/nixos/configuration.nix
[[ "$live" -ef nix/configuration.nix ]] && exit 0
# Only replace the known live version or an exact match.
if ! cmp -s "$live" nix/configuration.nix; then
  diff -u "$live" <(sed '/^  programs.nix-ld.enable = true;$/d' nix/configuration.nix)
fi
sudo -v
backup=$(sudo mktemp /etc/nixos/configuration.nix.bak.XXXXXXXX)
sudo cp -p "$live" "$backup"
echo "Backup saved to $backup"
sudo rm -- "$live"
if ! sudo stow --dir="$PWD" --target=/etc/nixos nix || [[ ! "$live" -ef nix/configuration.nix ]]; then
  sudo cp -p --remove-destination "$backup" "$live"
  exit 1
fi
systemctl --user restart nixos-sync.path
