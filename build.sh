#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
src="$root/work/paper-cut"
sdl="$root/work/sdl3-on-sdl2"
toolchain="$root/cmake/arm64.cmake"
test -d "$src/extern/aurora" && test -d "$sdl" || { echo 'Run ./prepare.sh first'; exit 1; }
cmake -S "$sdl" -B "$root/work/build-sdl" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$toolchain" -DCMAKE_BUILD_TYPE=Release -DSDL_SDL2_BACKEND=ON -DSDL_GPU=OFF -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST_LIBRARY=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF -DSDL_VULKAN=OFF -DSDL_ALSA=OFF -DSDL_PULSEAUDIO=OFF -DSDL_PIPEWIRE=OFF -DSDL_JACK=OFF -DSDL_SNDIO=OFF -DSDL_HIDAPI_JOYSTICK=OFF
cmake --build "$root/work/build-sdl" --target SDL3-shared --parallel "${JOBS:-4}"
mkdir -p "$root/work/shim"
ln -sfn "$sdl/include" "$root/work/shim/include"
ln -sfn "$root/work/build-sdl/libSDL3.so.0" "$root/work/shim/libSDL3.so.0"
ln -sfn libSDL3.so.0 "$root/work/shim/libSDL3.so"
cmake -S "$src" -B "$root/work/build-paper" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$toolchain" -DCMAKE_BUILD_TYPE=Release -DTTYD_VERSION=G8ME01 -DTTYD_BACKEND=aurora -DTTYD_AURORA_GLES=ON -DTTYD_RELS_STATIC=ON -DTTYD_NO_DISC_ASSETS=ON -DTTYD_TOUCH_OVERLAY=OFF -DAURORA_DAWN_PROVIDER=none -DAURORA_SDL3_SHIM_DIR="$root/work/shim" -DAURORA_NOD_PROVIDER=package -DAURORA_NOD_LINKAGE=static -DAURORA_ENABLE_RMLUI=OFF -DAURORA_CACHE_USE_ZSTD=OFF -DTTYD_LLVM_AR=/usr/bin/aarch64-linux-gnu-ar -DTTYD_LLVM_NM=/usr/bin/aarch64-linux-gnu-nm -DTTYD_LLVM_OBJCOPY=/usr/bin/aarch64-linux-gnu-objcopy
cmake --build "$root/work/build-paper" --target ttyd-us --parallel "${JOBS:-4}"
echo 'Built ARM64 runtime in work/build-paper/ttyd-us'
