#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
variant=${PAPER_VARIANT:-standard}
case "$variant" in
  standard) work="$root/work"; output="$root/dist";;
  zyperos) work="$root/work/zyperos"; output="$root/dist/zyperos";;
  *) echo 'PAPER_VARIANT must be standard or zyperos' >&2; exit 2;;
esac
mkdir -p "$work"
prepare() {
  local url="$1" rev="$2" path="$3" patch="$4"
  if [[ -d "$path/.git" || -f "$path/.git" ]]; then
    [[ "$(git -C "$path" rev-parse HEAD)" = "$rev" ]] || { echo "Wrong revision: $path"; exit 1; }
  else
    git clone --no-checkout "$url" "$path"
    git -C "$path" -c core.autocrlf=false checkout --detach "$rev"
  fi
  if [[ "$variant" = zyperos && -e "$work/base-patches-applied" ]]; then
    return
  elif git -C "$path" apply --reverse --check --ignore-space-change "$patch" >/dev/null 2>&1; then
    echo "Already applied: $(basename "$patch")"
  else
    git -C "$path" apply --check --ignore-space-change "$patch"
    git -C "$path" apply --ignore-space-change "$patch"
  fi
}
prepare https://github.com/jimmygzzmtz/paper-cut-r36s.git 661af72cfeeccb24830676bbe906d31bd7e5b957 "$work/paper-cut" "$root/patches/paper-cut.patch"
if [[ ! -e "$work/base-patches-applied" ]]; then
  git -C "$work/paper-cut" submodule update --init --recursive
fi
prepare https://github.com/jimmygzzmtz/aurora-r36s.git 5c79c19a883a90dc3a5cd9285ddc1bb187c8f405 "$work/paper-cut/extern/aurora" "$root/patches/aurora.patch"
prepare https://github.com/bmdhacks/SDL.git 6057d79baf8321bf190479a699655f06cc2a962f "$work/sdl3-on-sdl2" "$root/patches/sdl3-shim.patch"
if [[ "$variant" = zyperos ]]; then
  touch "$work/base-patches-applied"
  # Fetch firmware project's upstream SDL patches at the exact tested RC1
  # revision. No firmware is built or installed by this workflow.
  zrev=571388c5187ada236bbf48a0b37bba8ba4617204
  zsrc="$work/zyper-source"
  if [[ ! -d "$zsrc/plastron/buildroot" ]]; then
    tmp=$(mktemp -d "$work/zyper-download.XXXXXX")
    trap 'rm -rf -- "$tmp"' EXIT
    curl -fL --retry 3 "https://codeload.github.com/tarikbc/ZyperOS/tar.gz/$zrev" -o "$tmp/source.tar.gz"
    mkdir "$tmp/src"
    tar -xzf "$tmp/source.tar.gz" --strip-components=1 -C "$tmp/src"
    test -f "$tmp/src/plastron/buildroot/package/sdl2-states/sdl2-states.mk"
    mv -- "$tmp/src" "$zsrc"
    rm -rf -- "$tmp"; trap - EXIT
  fi
  sdl2="$work/sdl2-state"
  srev=5d249570393f7a37e037abf22cd6012a4cc56a71
  if [[ ! -d "$sdl2/.git" ]]; then
    git clone --no-checkout https://github.com/libsdl-org/SDL.git "$sdl2"
    git -C "$sdl2" -c core.autocrlf=false checkout --detach "$srev"
  fi
  [[ "$(git -C "$sdl2" rev-parse HEAD)" = "$srev" ]] || { echo "Wrong SDL2 revision"; exit 1; }
  apply_once() {
    local dir="$1" patch="$2"
    if git -C "$dir" apply --reverse --check --ignore-space-change "$patch" >/dev/null 2>&1; then
      return
    fi
    git -C "$dir" apply --check --ignore-space-change "$patch"
    git -C "$dir" apply --ignore-space-change "$patch"
  }
  # The upstream Zyper patches overlap. Use a marker only after all patches
  # pass and apply, so an incomplete checkout fails closed rather than guessing.
  if [[ ! -e "$work/sdl2-upstream-applied" ]]; then
    [[ -z "$(git -C "$sdl2" status --porcelain)" ]] || { echo "SDL2 source not clean; use a fresh optional work directory"; exit 1; }
    for p in "$zsrc"/plastron/buildroot/board/zyperos/patches/sdl2/*.patch "$zsrc"/plastron/buildroot/package/sdl2-states/*.patch; do
      patch --batch --forward -d "$sdl2" -p1 -i "$p"
    done
    touch "$work/sdl2-upstream-applied"
  fi
  apply_once "$work/paper-cut" "$root/patches/zyper/paper-cut.patch"
  apply_once "$work/paper-cut/extern/aurora" "$root/patches/zyper/aurora.patch"
  apply_once "$work/sdl3-on-sdl2" "$root/patches/zyper/sdl3.patch"
  apply_once "$sdl2" "$root/patches/zyper/sdl2.patch"
fi
echo "Pinned sources and patches ready ($variant)."
