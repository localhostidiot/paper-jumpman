#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
variant=${PAPER_VARIANT:-standard}
case "$variant" in
  standard) work="$root/work"; output="$root/dist";;
  zyperos) work="$root/work/zyperos"; output="$root/dist/zyperos";;
  *) echo 'PAPER_VARIANT must be standard or zyperos' >&2; exit 2;;
esac
src="$work/paper-cut"
sdl="$work/sdl3-on-sdl2"
toolchain="$root/cmake/arm64.cmake"
test -d "$src/extern/aurora" && test -d "$sdl" || { echo 'Run ./prepare.sh first'; exit 1; }
cmake -S "$sdl" -B "$work/build-sdl" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$toolchain" -DCMAKE_BUILD_TYPE=Release -DSDL_SDL2_BACKEND=ON -DSDL_GPU=OFF -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST_LIBRARY=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF -DSDL_VULKAN=OFF -DSDL_ALSA=OFF -DSDL_PULSEAUDIO=OFF -DSDL_PIPEWIRE=OFF -DSDL_JACK=OFF -DSDL_SNDIO=OFF -DSDL_HIDAPI_JOYSTICK=OFF
cmake --build "$work/build-sdl" --target SDL3-shared --parallel "${JOBS:-4}"
mkdir -p "$work/shim"
ln -sfn "$sdl/include" "$work/shim/include"
ln -sfn "$work/build-sdl/libSDL3.so.0" "$work/shim/libSDL3.so.0"
ln -sfn libSDL3.so.0 "$work/shim/libSDL3.so"
cmake -S "$src" -B "$work/build-paper" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$toolchain" -DCMAKE_BUILD_TYPE=Release -DTTYD_VERSION=G8ME01 -DTTYD_BACKEND=aurora -DTTYD_AURORA_GLES=ON -DTTYD_RELS_STATIC=ON -DTTYD_NO_DISC_ASSETS=ON -DTTYD_TOUCH_OVERLAY=OFF -DAURORA_DAWN_PROVIDER=none -DAURORA_SDL3_SHIM_DIR="$work/shim" -DAURORA_NOD_PROVIDER=package -DAURORA_NOD_LINKAGE=static -DAURORA_ENABLE_RMLUI=OFF -DAURORA_CACHE_USE_ZSTD=OFF -DTTYD_LLVM_AR=/usr/bin/aarch64-linux-gnu-ar -DTTYD_LLVM_NM=/usr/bin/aarch64-linux-gnu-nm -DTTYD_LLVM_OBJCOPY=/usr/bin/aarch64-linux-gnu-objcopy
cmake --build "$work/build-paper" --target ttyd-us --parallel "${JOBS:-4}"
if [[ "$variant" = zyperos ]]; then
  test -d "$work/sdl2-state" || { echo 'Run optional prepare first'; exit 1; }
  cmake -S "$work/sdl2-state" -B "$work/build-sdl2-state" -G Ninja \
    -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
    -DCMAKE_C_COMPILER=/usr/bin/aarch64-linux-gnu-gcc -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_FIND_ROOT_PATH="/usr/aarch64-linux-gnu;/usr" \
    -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
    -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF \
    -DSDL_OPENGL=OFF -DSDL_OPENGLES=ON -DSDL_KMSDRM=ON -DSDL_KMSDRM_SHARED=ON \
    -DSDL_LIBUDEV=OFF -DSDL_ALSA=ON -DSDL_ALSA_SHARED=ON -DSDL_PULSEAUDIO=OFF -DSDL_PIPEWIRE=OFF -DSDL_JACK=OFF
  cmake --build "$work/build-sdl2-state" --target SDL2 --parallel "${JOBS:-4}"
fi
echo "Built ARM64 runtime in $work/build-paper/ttyd-us ($variant)"
