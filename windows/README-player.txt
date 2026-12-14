Rumble Roses XX for Windows (ROG Xbox Ally X)
=====================================================
Same game code as the Android port 0.1.9 (2P, ReShade, Wi-Fi net play, DLC, Rumble-XX patches),
built for Windows x64 with the Vulkan renderer. Private build: it contains code recompiled from
your own disc, so don't share it.

Play: double-click RumbleRosesXX.exe (or the Desktop / Start menu shortcut).
The settings launcher opens first: D-pad (or arrows / touch) to pick a setting, A (Enter) to
change it, then Play (Start button). Settings marked "(restarts the window)" make the game
start again by itself once you press Play.

In game: hold Start + Select (View + Menu) together for "Quit the game?" - Exit or Continue.
B also means Continue.

Keep the game files on an internal SSD: a USB hard drive spins down when idle and the
game then freezes for ~2.5 s while it spins back up.

Files
  rrxx.toml          all settings (the launcher edits it; Notepad works too). Fullscreen, resolution, players, net play, patches.
  game_path.txt      where the game files are (the extracted disc folder with default.xex).
                     If you'd rather keep a copy here, put the disc files in a "game" folder and delete this file.
  user\              your saves and profile (created on first start)
  cache\             shader cache (first match in each arena can hitch once while it fills)
  logs\rrxx.log      log of the last run - send this if something goes wrong
  reshade\           ReShade effects: copy your phone's "Rumble Roses XX/reshade" folder contents here,
                     then set reshade_enabled = true in rrxx.toml

Two players: in rrxx.toml set
  input_merge_controllers = false
  input_player1 = "pad1"
  input_player2 = "pad2"

Net play (experimental, same Wi-Fi as the other phone/PC): set net_play = true.
The first time, Windows Firewall asks about RumbleRosesXX: allow it on Private networks.

Sharper picture: resolution_scale = 2 (1440p inside, more GPU work).
If the picture is wrong or it crashes on start, try graphics_backend = "d3d12".
