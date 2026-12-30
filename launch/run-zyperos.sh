#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
cd "$root"
state="$root/state-runtime-v1"
disc="$root/disc.iso"
[ -x "$state/ttyd-us" ] && [ -r "$state/libSDL3.so.0" ] && [ -r "$disc" ] || { echo "Missing native game, SDL3 shim, or user-provided USA game disc."; exit 1; }
[ "$(dd if="$disc" bs=1 count=6 2>/dev/null)" = G8ME01 ] || { echo "Expected USA G8ME01 disc."; exit 1; }
# Persistent game saves. Seed settings only on first start, never overwrite.
mkdir -p "$root/saves" "$root/cache"
userdir=${PAPERCUT_TEST_USER_DIR:-$root/saves}
mkdir -p "$userdir"
[ -e "$userdir/settings.txt" ] || cp "$root/default-settings.txt" "$userdir/settings.txt"
scale=$(cat "$root/render-scale.txt" 2>/dev/null || echo 0.85)
case "$scale" in 0.80|0.85|0.90|0.95|1.00|1.0) ;; *) scale=0.85;; esac
# Keep the native ZyperOS graphics stack and audio. No driver replacement.
export LD_LIBRARY_PATH="$state${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
unset PAPERCUT_STATE_HEAP_TRIM PAPERCUT_STATE_PERSISTENT_BUFFERS PAPERCUT_STATE_SMART_ZERO PAPERCUT_STATE_SMART_IDLE PAPERCUT_STATE_TRANSIENT_GL PAPERCUT_STATE_DISCARD_STAGING
if [ -n "${ZY_STATE_FDS:-}" ]; then
  [ "${ZYPEROS_RELAY:-}" = 1 ] && [ -n "${PORTSTATE_LIST:-}" ] || { echo "Incomplete ZyperOS checkpoint launch." >&2; exit 78; }
  export SDL3SHIM_SDL2_LIB="$state/libSDL2-2.0.so.0"
  export PAPERCUT_STATE_HEAP_TRIM=1
  export PAPERCUT_STATE_PERSISTENT_BUFFERS=1
  export PAPERCUT_STATE_SMART_ZERO=1 PAPERCUT_STATE_SMART_IDLE=1
  export PAPERCUT_STATE_TRANSIENT_GL=1 PAPERCUT_STATE_DISCARD_STAGING=1
else
  export SDL3SHIM_SDL2_LIB=/usr/lib/libSDL2-2.0.so.0
fi
[ -r "$SDL3SHIM_SDL2_LIB" ] || { echo "Missing required SDL2 runtime." >&2; exit 78; }
export SDL_VIDEODRIVER=sdl2 SDL3SHIM_SDL2_VIDEODRIVER=kmsdrm
export SDL_AUDIODRIVER=sdl2 SDL3SHIM_SDL2_AUDIODRIVER=alsa SDL_JOYSTICK_HIDAPI=0
export SDL_GAMECONTROLLERCONFIG='19000000010000000221000000010000,gkd_pixel2_joypad,a:b0,b:b1,x:b3,y:b2,back:b8,start:b9,leftshoulder:b4,rightshoulder:b5,dpup:b10,dpdown:b11,dpleft:b12,dpright:b13,lefttrigger:b6,righttrigger:b7,-lefty:b10,+lefty:b11,-leftx:b12,+leftx:b13,crc:d243,platform:Linux,
190043d2010000000221000000010000,gkd_pixel2_joypad,a:b0,b:b1,x:b3,y:b2,back:b8,start:b9,leftshoulder:b4,rightshoulder:b5,dpup:b10,dpdown:b11,dpleft:b12,dpright:b13,lefttrigger:b6,righttrigger:b7,-lefty:b10,+lefty:b11,-leftx:b12,+leftx:b13,crc:d243,platform:Linux,'
export TTYD_GKD_CONTROLS=1 TTYD_QA_FB_SCALE="$scale" TTYD_MIXED_FPS=1 TTYD_GX_THREAD=1 TTYD_PASS_STREAM=0 TTYD_GPU=opengles TTYD_MSAA=0 TTYD_NO_MODS=1
export TTYD_USER_DIR="$userdir" TTYD_CACHE_DIR="$root/cache" MESA_SHADER_CACHE_DIR="$root/cache" XDG_CACHE_HOME="$root/cache"
unset TTYD_QA_CLOCK TTYD_QA_GPU_PASSES TTYD_QA_LOCAL_640 TTYD_QA_LOCAL_SPARSE TTYD_QA_ROUND_ROBIN TTYD_QA_SERVER_WAIT TTYD_FAST TTYD_NO_MIXED_FPS LIBGL_ALWAYS_SOFTWARE
# The firmware owns clock policy and restoration; run one process.
exec "$state/ttyd-us" "$disc" >> "$root/last-run.log" 2>&1
