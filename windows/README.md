# Rumble Roses XX for Windows (x64)

A Windows build of the Android port's game code: the same `android/rrxx` codegen and
`android/native/overlay` SDK overlays (local 2P, ReShade, experimental Wi-Fi net play, DLC,
Rumble-XX patches), with the Vulkan and D3D12 renderers. Made for the ROG Xbox Ally X.

`windows/build.sh --xex /path/to/default.xex` cross-builds it from Linux (clang 19 +
[xwin](https://github.com/Jake-Shadle/xwin) for the MSVC CRT and Windows SDK) and writes the
package to `windows/out/RumbleRosesXX`. Bring your own legally obtained copy of the game; the
package contains code recompiled from it, so it is never published here.

Layout next to the exe: `rrxx.toml` (settings, see `rrxx.toml.in`), the extracted disc in
`game\` or its path in `game_path.txt`, saves in `user\`, shader cache in `cache\`.
Player notes: [README-player.txt](README-player.txt).
