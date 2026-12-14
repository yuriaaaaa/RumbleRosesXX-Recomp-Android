#!/usr/bin/env bash
# Builds Rumble Roses XX for Windows x64 (tested target: ROG Xbox Ally X) from Linux.
#
# Same game code as the Android port (android/rrxx codegen + android/native/overlay SDK
# overlays: 2P, ReShade, Wi-Fi net play, DLC, Rumble-XX patches), cross-compiled with
# clang 19 against the MSVC CRT/Windows SDK fetched by xwin. Vulkan + D3D12 renderers.
#
# The game is not part of this repository: pass your own legally obtained default.xex.
#
# Usage: windows/build.sh --xex /path/to/default.xex [--out DIR]
# Needs: clang-19, lld-19, llvm-19, cmake >= 3.25, ninja, python3, cargo (for xwin),
#        and on a fresh Debian/Ubuntu host the X11/Wayland dev packages SDL3's host
#        configure wants (libxcursor-dev libxi-dev libxrandr-dev libxss-dev libxtst-dev
#        libxkbcommon-dev libwayland-dev wayland-protocols libegl-dev).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
OUT="$ROOT/windows/out"
while [ $# -gt 0 ]; do
  case "$1" in
    --xex) export RRXX_XEX="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
export XWIN="${XWIN:-$HOME/.cache/rrxx-xwin}"
JOBS="${JOBS:-$(nproc)}"

echo "==> Windows SDK + MSVC CRT (xwin; accepts Microsoft's license)"
if [ ! -d "$XWIN/crt/include" ]; then
  command -v xwin >/dev/null || cargo install xwin --locked
  xwin --accept-license splat --output "$XWIN"
fi
python3 -I "$HERE/xwin_casefix.py" "$ROOT/android/rexglue-sdk"

echo "==> Submodules and the port's SDK overlays"
git -C "$ROOT" submodule update --init --depth 1 --recursive android/rexglue-sdk
bash "$ROOT/android/scripts/apply_overlays.sh"
git -C "$ROOT/android/rexglue-sdk/thirdparty/simde" apply --reverse --check "$HERE/simde-msvc-stream-pi.patch" 2>/dev/null \
  || git -C "$ROOT/android/rexglue-sdk/thirdparty/simde" apply "$HERE/simde-msvc-stream-pi.patch"

echo "==> Recompiling default.xex (host rexglue codegen)"
CC=clang-19 CXX=clang++-19 bash "$ROOT/android/scripts/build_host_codegen.sh"

echo "==> Windows build"
BUILD="$ROOT/windows/build"
cmake -S "$HERE" -B "$BUILD" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$HERE/clang-msvc-xwin.cmake" -DXWIN="$XWIN" \
  -DCMAKE_BUILD_TYPE=Release \
  -DRRXX_SOURCE_DIR="$ROOT/android/rrxx" \
  -DREXSDK_SOURCE_DIR="$ROOT/android/rexglue-sdk"
ninja -C "$BUILD" -j"$JOBS" RumbleRosesXX

echo "==> Package"
PKG="$OUT/RumbleRosesXX"
rm -rf "$PKG" && mkdir -p "$PKG/reshade/Shaders" "$PKG/reshade/Textures" "$PKG/logs"
cp "$BUILD"/RumbleRosesXX.exe "$BUILD"/rexruntime.dll "$BUILD"/rexgpu-xenos.dll "$PKG/"
cp "$HERE/rrxx.toml.in" "$PKG/rrxx.toml.template"
cp "$HERE/README-player.txt" "$PKG/README.txt"
printf 'Techniques=\n' > "$PKG/reshade/ReShadePreset.ini"
echo "Done: $PKG (fill __ROOT__/__DLC__ in rrxx.toml.template, save as rrxx.toml; put the"
echo "extracted disc in a 'game' folder next to the exe, or its path in game_path.txt)."
echo "It contains code recompiled from your disc: keep it to yourself."
