#!/bin/sh
set -eu

if [ -z "${CONTAINER_ID:-}" ]; then
  echo "Run this script inside the gamedev Distrobox container." >&2
  exit 1
fi

# An optional argument overrides the host binary destination.
export_path="${1:-${DISTROBOX_HOST_HOME:-${HOME}}/.local/bin}"

distrobox-export --app /usr/share/applications/jetbrains-rider.desktop
distrobox-export --app /usr/share/applications/godot.desktop
distrobox-export --app /usr/share/applications/chatgpt.desktop
distrobox-export --bin /usr/local/bin/rider --export-path "$export_path"
distrobox-export --bin /usr/local/bin/godot --export-path "$export_path"
distrobox-export --bin /usr/bin/chatgpt --export-path "$export_path"
