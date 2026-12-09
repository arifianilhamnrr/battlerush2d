# BattleRush2D

BattleRush2D is an original, cartoon-styled 2D military platform shooter built in Godot 4. It keeps its own characters and visual identity while taking broad gameplay and HUD inspiration from side-scrolling arena shooters. The project is self-contained: original vector-style art/effects, ten original vector mission backdrops, synthesized audio, and one bundled font.

## Run on macOS

1. Install **Godot 4.7.2 Standard** and its matching export templates.
2. Open Godot Project Manager, choose **Import**, select this project's `project.godot`, and open the project.
3. Press **F5** to run the game. Prebuilt local artifacts are in `builds/` after an export; see [`docs/BUILDING.md`](docs/BUILDING.md).
4. Allow Godot to reimport assets if prompted. Keep only this copy of the project in the recent-project list.

## Documentation

- [`docs/ONLINE_SETUP.md`](docs/ONLINE_SETUP.md): LAN/direct UDP, playit.gg, Cloudflare Worker/D1, verification checklist.
- [`docs/BUILDING.md`](docs/BUILDING.md): export presets, commands, outputs, signing caveats.
- [`docs/TESTING.md`](docs/TESTING.md): automated probes, visual QA, and known gaps.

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

The menu starts the next unlocked campaign mission, opens the online lobby, settings/profile, or quit. Ten long side-scrolling missions unlock in order: Desert Military Base, Abandoned Warzone, Military Industrial Zone, Night Mountain Foothills, Mountain Summit Headquarters, Alpine Supply Pass, Jungle River Ruins, Coastal Fortress, Volcanic Foundry, and Arctic Command. Each mission has its own layered illustrated panorama, terrain palette, and set dressing. Missions 5 and 10 end at elevated extraction beacons and feature commander fights. The mission-complete report highlights the mission name, score, cleared-enemy count, elapsed time, and a three-star performance rating, with Next Level, Replay Level, and Main Menu actions. Extraction uses a marked landing pad with animated locator lighting and a clear locked/ready state. Pause includes Resume, Settings, Main Menu/Leave Room, and Quit.

## Online multiplayer

The lobby uses Godot's ENet listen-server multiplayer. The host runs the match on UDP `24567`; up to eight players can connect (host plus seven clients), and additional clients can join as spectators. Campaign Co-op and private Battle Royale are host authoritative, with compressed 20 Hz snapshots, callsign/role rosters, public and private room entry, and up to five reconnect attempts.

- **LAN/direct:** host leaves the public address blank and creates a room; clients use **DIRECT JOIN** with the host's LAN IP.
- **Internet without router forwarding:** host runs a free playit.gg UDP tunnel to local port `24567`, enters the assigned public address/port under **HOST ROOM**, and creates the room.
- **Public room browsing:** optionally deploy the included Cloudflare Worker + D1 directory, paste its URL into **HOST ROOM**, and publish the room. Private rooms use a 4–12 character code. The directory never relays gameplay traffic.

See [`docs/ONLINE_SETUP.md`](docs/ONLINE_SETUP.md) for exact deployment commands, API details, security limits, and a two-device checklist. The bundled directory URL is blank so LAN play works without any external service.

## Included assets and licenses

- `assets/backgrounds/bongseng/`: source artwork is retained in the project for reference and credit, but the game no longer draws its countryside road panorama. Mission skies, ridgelines, foliage, and summit peak are drawn in original GDScript. See [`ASSET_CREDITS.md`](ASSET_CREDITS.md) for creator, source, and usage terms.

- `assets/branding/ranger_logo.png`: original Ranger emblem generated for this project and shown in the top-left corner.
- `assets/branding/icon.png`: original square application icon generated for this project.
- `assets/fonts/Rajdhani-SemiBold.ttf`: Rajdhani SemiBold from Google Fonts / Indian Type Foundry, licensed under the SIL Open Font License 1.1. License text is in `assets/fonts/OFL.txt`.
- `assets/audio/music_loop.wav`, `field_ambience.wav`, `shoot.wav`, `jump.wav`, `jetpack.wav`, `explosion.wav`, `reload.wav`: original synthesized audio made for this project; no third-party audio asset is included.
- `assets/backgrounds/level_01.svg` through `level_05.svg`: original project artwork retained for reference. Campaign backdrops and foreground rock platforms are drawn by the game.
- Soldier sprites, weapons, UI, muzzle flashes, hit sparks, explosions, and environmental effects are drawn by the game's GDScript using Godot's drawing API.

No downloaded game sprites, Mini Militia artwork, or external plugins are included.

## QA status

Local automated checks cover Godot import/headless startup, host/player/spectator networking, host directory registration/heartbeat/removal, the GDScript directory client against a local Wrangler Worker, reconnect-timeout progression, visual screenshots, and desktop/Android exports. See [`docs/TESTING.md`](docs/TESTING.md) for commands and results.

Not yet performed here: two real networks, an actual playit.gg tunnel, deployed Cloudflare D1, Windows/Linux runtime, physical Android install, and interactive full campaign playthroughs. Use the checklists in the setup and testing docs before calling a build release-ready.

## Private Battle Royale

The host switches the room to **Battle Royale** in the room tab and starts once at least two players are connected. Players spawn across the Warzone arena, collect ammunition, fight, and stay inside the shrinking safe zone. Eliminated players spectate teammates/opponents; the last player alive wins. The local rating in `user://player_profile.cfg` is +25 for a win and -12 for a loss; it is a per-device prototype score, not a secure ranked ladder. There is no account service, anti-cheat, global leaderboard, or encrypted identity.

## Build and install

The project includes macOS, Windows, Linux, and Android export presets. See [`docs/BUILDING.md`](docs/BUILDING.md) for commands and requirements. The APK is a debug-signed, arm64 build; Windows/Linux/macOS builds are unsigned. No build has been tested on physical Android or Windows/Linux hardware in this environment.

## Visual pass notes

The gameplay scene uses a sampled uneven ground contour and irregular floating rock ledges. Player, enemy, and network-player landings use those same contours. The ledges have level-colored rock faces, dark outlines, scattered stones, grass blades and shrubs. The old countryside panorama and its straight field road are no longer drawn in gameplay; ten original SVG panoramas provide layered skies and mission landmarks; foreground ground and rock platforms remain procedurally drawn by the game. These original elements take broad inspiration from colorful mobile side-scrolling shooters without reusing Mini Militia character or map art.


## Current limitations

Real cross-network play, the Cloudflare/playit deployment, Windows/Linux runtime, and physical Android remain user-side tests. The online mode is a host-authoritative ENet game requiring UDP 24567 reachability (directly or through playit.gg); the optional directory is not a relay, account service, or anti-cheat system. Most environment props are visual, and walkable surfaces use the game's custom sampled collision logic rather than polygon physics bodies. Visual QA now captures at 1280×720; the touch layout and reconnect exhaustion path were validated locally, but not on a physical phone or across two real networks.
