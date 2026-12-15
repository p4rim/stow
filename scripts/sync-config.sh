#!/usr/bin/env bash
set -euo pipefail
file=nix/configuration.nix
if [[ "$file" -ef /etc/nixos/configuration.nix ]]; then
  git diff --cached --quiet -- "$file" || exit 1
  git diff --quiet -- "$file" && exit 0
  nix-instantiate --parse "$file" >/dev/null
  exec git commit --only -m "Update NixOS configuration" -- "$file"
fi
base=$(git rev-parse --git-path nixos-last-live)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp /etc/nixos/configuration.nix "$tmp/live"
if [[ ! -e $base ]]; then
  cmp "$file" "$tmp/live"
elif cmp -s "$base" "$tmp/live"; then
  exit 0
else
  git diff --quiet HEAD -- "$file" && git diff --cached --quiet -- "$file" || {
    echo 'Commit or stash pending configuration edits before syncing.' >&2
    exit 1
  }
  git merge-file -p "$file" "$base" "$tmp/live" > "$tmp/merged" || {
    echo 'Live and repository edits conflict. Reconcile them manually.' >&2
    exit 1
  }
  nix-instantiate --parse "$tmp/merged" >/dev/null
  if ! cmp -s "$file" "$tmp/merged"; then
    cp "$tmp/merged" "$file"
    git commit --only -m 'Sync configuration.nix from /etc/nixos' -- "$file"
  fi
fi
cp "$tmp/live" "$base.new"
mv "$base.new" "$base"
