#!/usr/bin/env bash
# Installs the GameFlow Godot SDK addon into addons/gameflow (not committed;
# run this once after cloning, and again to update the pinned ref).
#
#   tools/get_gameflow_sdk.sh [ref]   # branch, tag or commit; default below

set -euo pipefail

REPO="GameFlowGG/gameflow-gameserver-sdk"
REF="${1:-godot-v0.1.2}"

cd "$(dirname "$0")/.."
rm -rf addons/gameflow
mkdir -p addons
curl -fsSL "https://github.com/$REPO/archive/$REF.tar.gz" \
  | tar -xz -C addons --strip-components=4 --wildcards "*/sdk/godot/addons/gameflow"
echo "gameflow addon installed (ref: $REF) -> addons/gameflow"
