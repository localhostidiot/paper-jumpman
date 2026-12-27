#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")" && pwd -P)"
mkdir -p "$root/work"
prepare() {
  local url="$1" rev="$2" path="$3" patch="$4"
  if [[ -d "$path/.git" || -f "$path/.git" ]]; then
    [[ "$(git -C "$path" rev-parse HEAD)" = "$rev" ]] || { echo "Wrong revision: $path"; exit 1; }
  else
    git clone --no-checkout "$url" "$path"
    git -C "$path" -c core.autocrlf=false checkout --detach "$rev"
  fi
  if git -C "$path" apply --reverse --check --ignore-space-change "$patch" >/dev/null 2>&1; then
    echo "Already applied: $(basename "$patch")"
  else
    git -C "$path" apply --check --ignore-space-change "$patch"
    git -C "$path" apply --ignore-space-change "$patch"
  fi
}
prepare https://github.com/jimmygzzmtz/paper-cut-r36s.git 661af72cfeeccb24830676bbe906d31bd7e5b957 "$root/work/paper-cut" "$root/patches/paper-cut.patch"
git -C "$root/work/paper-cut" submodule update --init --recursive
prepare https://github.com/jimmygzzmtz/aurora-r36s.git 5c79c19a883a90dc3a5cd9285ddc1bb187c8f405 "$root/work/paper-cut/extern/aurora" "$root/patches/aurora.patch"
prepare https://github.com/bmdhacks/SDL.git 6057d79baf8321bf190479a699655f06cc2a962f "$root/work/sdl3-on-sdl2" "$root/patches/sdl3-shim.patch"
echo 'Pinned sources and patches ready.'
