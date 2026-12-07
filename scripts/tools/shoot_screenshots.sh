#!/usr/bin/env bash
# PR 截图：需 xvfb + Godot 4.4
set -euo pipefail
GODOT="${GODOT:-$HOME/godot/Godot_v4.4.1-stable_linux.x86_64}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
shoot() {
  BH_SHOT="$1" BH_CAPTURE="$ROOT/screenshots/$2" BH_CAPTURE_WAIT="${3:-10}" \
    timeout 28 xvfb-run -a "$GODOT" --path . --rendering-driver opengl3
}
shoot combat combat.png 11
shoot hud_combat hud_combat.png 11
shoot levelup levelup.png 6
shoot boss_charge boss_charge.png 9
shoot boss_giant boss_giant.png 9
shoot pickup pickup.png 8
echo "Done -> $ROOT/screenshots/"