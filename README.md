# BattleRush2D

BattleRush2D is an original, cartoon-styled 2D military platform shooter built in Godot 4. It keeps its own characters and visual identity while taking broad gameplay and HUD inspiration from side-scrolling arena shooters. The project is self-contained: original vector-style art/effects, ten original vector mission backdrops, synthesized audio, and one bundled font.

## Run on macOS

1. Install **Godot 4.2 or newer, Standard edition** (the project was parser-checked in Godot 4.7.2).
2. Extract `BattleRush2D_Final.zip`.
3. Open Godot Project Manager, choose **Import**, select the extracted `BattleRush2D/project.godot`, and open the project.
4. Press **F6** to run the main scene or **F5** to run the project.
5. If Godot reports project migration after opening an older copy, use the latest extracted project folder and allow the migration there. Do not keep opening an older duplicate from Godot's recent-project list.

## Controls

- **A / D** or **← / →**: move
- **Space**: jump; **Shift**: jetpack
- **Mouse**: aim; **left click**: fire
- **J / K**: fire in the facing direction; **Up / Down**: angle keyboard fire
- **R**: reload
- **1–5**: pistol, assault rifle, shotgun, sniper rifle, machine gun; mouse wheel also switches
- **Esc**: pause / resume
- **Touch screens (landscape)**: drag the left virtual joystick to move; tap a target in the play area to aim; hold FIRE to shoot; tap JUMP, hold JET, tap WPN to cycle weapons, and tap R to reload. A pause button remains in the upper right. On desktop, enable **Settings → Touch Controls Preview** and enter a mission to preview this overlay.

The pistol has unlimited ammunition. Other weapons have distinct damage, range, cadence, magazine sizes, and reserve ammunition. Collect ammo boxes and reload with R. Music, shooting, explosions, and environment/movement audio have separate saved volume controls and a master mute toggle.

## Campaign and menus

The menu includes campaign/level selection, multiplayer lobby, settings, and quit. Ten long side-scrolling missions unlock in order: Desert Military Base, Abandoned Warzone, Military Industrial Zone, Night Mountain Foothills, Mountain Summit Headquarters, Alpine Supply Pass, Jungle River Ruins, Coastal Fortress, Volcanic Foundry, and Arctic Command. Each mission has its own layered illustrated panorama, terrain palette, and set dressing. Missions 5 and 10 end at elevated extraction beacons and feature commander fights. The mission-complete report highlights the mission name, score, cleared-enemy count, elapsed time, and a three-star performance rating, with Next Level, Replay Level, and Main Menu actions. Extraction uses a marked landing pad with animated locator lighting and a clear locked/ready state. Pause includes Resume, Settings, Main Menu/Leave Room, and Quit.

## Online multiplayer setup

The lobby uses Godot's ENet high-level multiplayer with a listen-server host. Up to eight players (host plus seven clients) can join. The host simulates the match and publishes player, health, weapon/ammo, enemy, projectile, pickup, score, and mission state. Clients send movement, aim, jump, jetpack, fire, reload, and weapon selection input.

### Test two devices on the same Wi-Fi

1. Run the extracted project on both devices using compatible Godot builds.
2. On the host, choose **Multiplayer Lobby**, enter a callsign, and click **Create Room**. The lobby should show the host and indicate UDP port **24567**.
3. Find the host device's private LAN IP address in macOS **System Settings → Wi-Fi → Details** (or the operating system's network settings on the second device).
4. On the joining device, enter that private IP in **Host Address to Join** and click **Join Room**. The roster should list both callsigns.
5. The host clicks **Start Match**. Move, jump, use the jetpack, switch all five weapons, fire, reload, damage enemies, collect ammo, and complete the mission. The host controls shared pause and match restart.
6. If the host firewall prompts, allow incoming connections for Godot. Both devices must be on the same reachable network; guest Wi-Fi/client isolation can prevent peer connections.

### Test across the internet

This build supports direct Internet connections, but does not include matchmaking, a relay, account service, or a dedicated server. The host must have a publicly reachable address and forward **UDP port 24567** on the router/firewall to the host device. Share the host's public IP with the joining player; the client enters it in the lobby. The router may not support inbound forwarding (for example, carrier-grade NAT); in that case use a reachable VPS/server or add a relay service. Keep the host game running for the whole match. The host is authoritative for match state, but this prototype does not have production anti-cheat, encrypted identity, reconnection, or prediction/interpolation.

## Included assets and licenses

- `assets/backgrounds/bongseng/`: source artwork is retained in the project for reference and credit, but the game no longer draws its countryside road panorama. Mission skies, ridgelines, foliage, and summit peak are drawn in original GDScript. See [`ASSET_CREDITS.md`](ASSET_CREDITS.md) for creator, source, and usage terms.

- `assets/branding/uin_logo.png`: the logo supplied by the project owner, shown at small size in the top-left corner of the game.
- `assets/fonts/Rajdhani-SemiBold.ttf`: Rajdhani SemiBold from Google Fonts / Indian Type Foundry, licensed under the SIL Open Font License 1.1. License text is in `assets/fonts/OFL.txt`.
- `assets/audio/music_loop.wav`, `field_ambience.wav`, `shoot.wav`, `jump.wav`, `jetpack.wav`, `explosion.wav`, `reload.wav`: original synthesized audio made for this project; no third-party audio asset is included.
- `assets/backgrounds/level_01.svg` through `level_05.svg`: original project artwork retained for reference. Campaign backdrops and foreground rock platforms are drawn by the game.
- Soldier sprites, weapons, UI, muzzle flashes, hit sparks, explosions, and environmental effects are drawn by the game's GDScript using Godot's drawing API.

No downloaded game sprites, Mini Militia artwork, or external plugins are included.

## QA status and local checklist

The project was scanned and launched in **Godot 4.7.2 headless mode**. A temporary validation script instantiated all ten missions in solo and co-op, checked backdrop loading and enemy totals (including the commander missions), and checked extraction placement on both summit missions. No GDScript parser/runtime errors appeared in those checks. The headless environment emitted OS certificate-store and editor preference-save warnings. This does not substitute for a full interactive playthrough, touchscreen-device test, or two-device network test. Run the steps below in the editor and watch **Debugger → Errors**:

1. Open every menu, select and deploy each of the ten solo missions, then use the in-game pause menu and return to play. Verify the extraction marker is above the final ledge in missions 5 and 10.
2. Exercise movement, jump, jetpack, shooting with mouse and keyboard, weapons 1–5, ammo pickup, reload, damage, enemy death, extraction, victory, next mission, defeat, retry, and return to menu.
3. Adjust each audio slider, toggle mute, quit and relaunch to verify saved settings.
4. On a touchscreen device, run in landscape and confirm the virtual joystick moves smoothly in both directions, aim by tapping or dragging over a target, hold FIRE, and use JUMP, JET, WPN, RELOAD, and pause. For Android installation, install Godot export templates, configure the Android SDK/JDK in Editor Settings, add an Android export preset, and export/install the APK.
5. Run the two-device LAN steps above. Confirm the host can select all ten missions, co-op enemy counts are double solo, names and colors identify local/remote players, roster updates, synchronized movement/health/deaths/shooting/weapon state, shared progression, replay, and disconnect handling.
6. If testing online, verify inbound UDP 24567 through the host firewall and router, then repeat with a remote connection.

## Private Battle Royale prototype

From **Multiplayer / Battle Royale**, create or join a private ENet room. In the lobby, tap **Mode** to switch between **Campaign Co-op** and **Private Battle Royale**. In Campaign Co-op, the host taps the mission selector to choose any of the ten levels; the selected level is synchronized to clients. Co-op spawns twice the solo enemy count, including two reduced-health commanders in the summit and arctic missions. Unique player names are synchronized above characters (default names become Player 1, Player 2, Player 3, and so on); each device shows its local player name in blue and teammates in white. Duplicate callsigns are made unique by the host. The room host starts Battle Royale once at least two players are connected (up to the room capacity). Players spawn across the Warzone arena, pick up ammunition, fight each other, and must stay inside the shrinking safe zone. Eliminated players spectate; the last player alive wins. The touch HUD remains enabled on supported phones, and aim by tapping a target then holding FIRE.

A small **local rating** is saved on each device (`user://player_profile.cfg`): +25 for a win and -12 for a loss. It is a local prototype score, not a secure or shared competitive rank. Rooms are host-address ENet rooms; this build has no public matchmaking, account system, anti-cheat validation, global leaderboard, relay, or dedicated authoritative server. For two-phone tests, use the same Wi-Fi and join the host's LAN IP; internet play needs UDP 24567 forwarded to the host. A real ranked service requires a deployed backend and server-side rating updates before it should be presented as an official ranked ladder.

## Build and install on Android

The ZIP contains the Godot project, not a prebuilt APK. Open the project in Godot 4.7.2, install the matching Godot export templates from **Editor → Manage Export Templates**, install OpenJDK 17 and Android Studio's SDK packages, then set **Editor Settings → Export → Android → Java SDK Path** and **Android SDK Path**. In **Project → Export**, add an **Android** preset, choose an APK output path, and export. Enable USB debugging to install directly, or transfer the APK to the phone and allow installation from that source. The project locks phones to landscape and uses a 1280×720 canvas that scales without distortion across desktop and mobile windows; touch controls stay anchored to the screen corners and appear automatically on touch devices. Follow the version-specific [Godot Android export setup](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html) if the editor shows a setup error.

## Visual pass notes

The gameplay scene uses a sampled uneven ground contour and irregular floating rock ledges. Player, enemy, and network-player landings use those same contours. The ledges have level-colored rock faces, dark outlines, scattered stones, grass blades and shrubs. The old countryside panorama and its straight field road are no longer drawn in gameplay; ten original SVG panoramas provide layered skies and mission landmarks; foreground ground and rock platforms remain procedurally drawn by the game. These original elements take broad inspiration from colorful mobile side-scrolling shooters without reusing Mini Militia character or map art.


## Current limitations

Two-device synchronization and touch-device layout still need a real device test. The online mode is a host-authoritative ENet prototype requiring UDP 24567 reachability; it has no relay, matchmaking, account service, or production anti-cheat. The environment obstacles and set dressing are visual props; walkable ground and platform top surfaces use the game’s custom sampled collision logic rather than polygon physics bodies, and most props are not solid blockers.
