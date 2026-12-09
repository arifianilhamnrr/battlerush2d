# Testing

All commands below were run from the project root on macOS with Godot 4.7.2 and a local Wrangler Worker where noted. Results are from this machine; they do not replace testing on a second network, a Windows/Linux PC, or a physical phone.

## Headless startup

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --import
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --quit-after 60
```

Result: import and startup completed without GDScript parser/runtime errors. The macOS export smoke test also launched headlessly without errors.

## Networking probe

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . tests/net_probe.tscn -- --host
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . tests/net_probe.tscn
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . tests/net_probe.tscn -- --spectator
```

Result: host plus player and host plus spectator joined over local ENet. Rosters showed `player`/`spectator` roles correctly, the client target resolved to the local player, and the spectator target resolved to the host player. The host compressed snapshot was **843 bytes**, below the ENet MTU, with no MTU warnings. A clean host shutdown drives clients into the expected reconnect flow.

## Host directory registration probe

With local Wrangler running on `127.0.0.1:8787`:

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . tests/host_directory_probe.tscn
```

Result: host created a room, received directory ID `A7HPUGBX`, appeared in the public listing, heartbeat succeeded, and `_remove_host_room()` removed it from the listing.

## Worker and directory client

```sh
cd online/worker
npx wrangler d1 execute battlerush2d_rooms --local --file=./schema.sql
npx wrangler dev --local --port 8787
```

Result: `/health`, register, list, heartbeat, private-code lookup, duplicate-code rejection (`409 That private room code is already in use.`), and delete were verified with curl. `node --check online/worker/src/index.js` passes. The GDScript probe `tests/directory_probe.tscn` verified `FETCH`, `REGISTER`, `HEARTBEAT`, `PRIVATE`, `LOOKUP`, and `REMOVE` against the local Worker.

## Reconnect exhaustion probe

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . tests/net_probe.tscn -- --host
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . tests/reconnect_probe.tscn
```

Result: after the host exited, attempts progressed `1/5` through `5/5` with an 8-second connection timeout, then the client returned to the lobby with `Connection timed out.` and no runtime errors. The probe is intentionally long (about 60 seconds).

## Visual QA

Screenshots are written to `/var/folders/v1/g89w7dvs4rj4q25jmmvxx09m0000gn/T/opencode/br2d_shots/`:

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --path . tests/visual_probe.tscn
```

Inspected at 1280×720: menu with new Ranger logo, settings, browse/host/direct/room tabs, connecting, gameplay, victory, defeat, and pause. Fixed during QA: settings row overlap, host-tab private-code label overlap, direct-join input/button spacing, victory replay/main-menu overlap, duplicate room-tab status text, and contextual browse empty-state copy.

## Exports

```sh
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-release "macOS" builds/macos/BattleRush2D.zip
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-release "Windows" builds/windows/BattleRush2D.exe
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-release "Linux" builds/linux/BattleRush2D.x86_64
"/Users/malek/Downloads/Godot.app/Contents/MacOS/Godot" --headless --path . --export-debug "Android" builds/android/BattleRush2D.apk
```

Result: all four exports succeeded. The APK is debug-signed with the local debug keystore. The macOS app launched headlessly; Windows, Linux, and the APK were not run on target hardware.

## Not tested here

- Real playit.gg tunnel and a connection between two different networks.
- Deployed Cloudflare Worker/D1 (the code was tested locally only).
- Windows and Linux runtime behavior.
- Physical Android install, touch input, and performance.
- Interactive full ten-mission campaign playthrough on a device.
- Apple notarization or Windows code signing.
