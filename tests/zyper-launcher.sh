#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")/.." && pwd -P)"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/state-runtime-v1" "$tmp/saves"
cp "$root/launch/run-zyperos.sh" "$root/launch/default-settings.txt" "$root/launch/render-scale.txt" "$tmp/"
mv "$tmp/run-zyperos.sh" "$tmp/run.sh"
touch "$tmp/state-runtime-v1/libSDL2-2.0.so.0" "$tmp/state-runtime-v1/libSDL3.so.0"
printf G8ME01 > "$tmp/disc.iso" # six-byte header fixture only; no game data
printf 'user save fixture' > "$tmp/saves/normal.gci"
printf 'user settings fixture' > "$tmp/saves/settings.txt"
cat > "$tmp/state-runtime-v1/ttyd-us" <<'STUB'
#!/bin/sh
set -eu
[ "$PAPERCUT_STATE_HEAP_TRIM" = 1 ] && [ "$PAPERCUT_STATE_PERSISTENT_BUFFERS" = 1 ]
[ "$PAPERCUT_STATE_SMART_ZERO" = 1 ] && [ "$PAPERCUT_STATE_SMART_IDLE" = 1 ]
[ "$PAPERCUT_STATE_TRANSIENT_GL" = 1 ] && [ "$PAPERCUT_STATE_DISCARD_STAGING" = 1 ]
[ "$SDL3SHIM_SDL2_LIB" = "$PWD/state-runtime-v1/libSDL2-2.0.so.0" ]
[ "$TTYD_USER_DIR" = "$PWD/saves" ] && [ "$1" = "$PWD/disc.iso" ]
[ "$TTYD_PASS_STREAM" = 0 ] && [ "$TTYD_MIXED_FPS" = 1 ] && [ "$TTYD_QA_FB_SCALE" = 0.85 ]
printf 'relay launcher validated\n'
STUB
chmod +x "$tmp/state-runtime-v1/ttyd-us"
env -u PAPERCUT_TEST_USER_DIR ZY_STATE_FDS=4,5 ZYPEROS_RELAY=1 PORTSTATE_LIST="$tmp/portstates.txt" "$tmp/run.sh"
grep -q 'relay launcher validated' "$tmp/last-run.log"
[ "$(cat "$tmp/saves/normal.gci")" = 'user save fixture' ]
[ "$(cat "$tmp/saves/settings.txt")" = 'user settings fixture' ]
set +e
env -u ZYPEROS_RELAY -u PORTSTATE_LIST ZY_STATE_FDS=4,5 "$tmp/run.sh" >"$tmp/invalid.log" 2>&1
code=$?
set -e
[ "$code" = 78 ]
grep -q 'Incomplete ZyperOS checkpoint launch' "$tmp/invalid.log"
echo 'optional launcher: relay setup, flags, normal saves, existing settings, invalid relay PASS'
