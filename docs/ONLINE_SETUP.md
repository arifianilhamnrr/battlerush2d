# Online Setup

BattleRush2D uses Godot's ENet high-level multiplayer with a host-authoritative listen server. The host runs the match on UDP port `24567`; up to seven clients can join for eight players total. The room directory is optional and only lists public rooms. It does not relay gameplay traffic.

Choose one of these paths:

1. **LAN or direct UDP**: fastest for testing. No accounts or external services required.
2. **playit.gg tunnel**: gives the host a public UDP address without router port forwarding. Recommended for internet play.
3. **playit.gg + Cloudflare Worker/D1 directory**: adds public room browsing and private room-code lookup, still with no paid services.

## 1. LAN or direct UDP

1. Start the game on the host and choose **ONLINE OPERATIONS → HOST ROOM**.
2. Leave **PLAYIT.GG PUBLIC ADDRESS** blank if you only need LAN/direct play.
3. Click **CREATE ROOM**. The room tab shows `LAN / DIRECT • UDP 24567`.
4. Allow incoming UDP `24567` if the firewall prompts.
5. On each client, choose **DIRECT JOIN**, enter the host's private LAN IP (for example `192.168.1.20`), keep port `24567`, and click **JOIN AS PLAYER**.
6. The host clicks **START / RESTART MATCH** once everyone is in the room.

Guest Wi-Fi or client isolation can block device-to-device traffic. In that case use a tunnel.

## 2. playit.gg public tunnel (recommended)

The free playit.gg service can expose a UDP port through carrier-grade NAT without a paid plan. Account availability, limits, and terms are controlled by playit.gg and may change.

1. Create an account at `https://playit.gg` and install/run the playit agent on the host computer.
2. Create a **UDP tunnel** whose local target is `127.0.0.1:24567` (or the host's LAN address on port `24567`).
3. Copy the public address and public port assigned by playit.gg.
4. Start BattleRush2D, open **HOST ROOM**, paste that address and port into **PLAYIT.GG PUBLIC ADDRESS** and **PUBLIC PORT**, then click **CREATE ROOM**.
5. Share the playit.gg address/port with players, or publish it via the room directory below.
6. Clients can also use **DIRECT JOIN** with the playit.gg address and port.

Keep the playit agent and the host game running for the whole match. Do not expose the UDP port to untrusted clients; the directory is public and there is no gameplay encryption or anti-cheat.

## 3. Cloudflare Worker + D1 room directory

The Worker provides room registration, public listing, private-code lookup, heartbeat, and removal. It runs on the Cloudflare Workers free tier and stores rooms in D1. A room disappears after about 120 seconds without a heartbeat.

### Deploy

Prerequisites: a Cloudflare account, Node.js, and network access.

```sh
cd online/worker
npm install
npx wrangler login
npx wrangler d1 create battlerush2d_rooms
```

Copy the `database_id` printed by Wrangler into `online/worker/wrangler.toml`, replacing `REPLACE_WITH_D1_DATABASE_ID`.

```sh
npx wrangler d1 execute battlerush2d_rooms --remote --file=./schema.sql
npx wrangler deploy
```

Wrangler prints the deployed `https://<name>.<account>.workers.dev` URL. Paste that URL into **HOST ROOM → DIRECTORY URL (CLOUDFLARE WORKER)** and click **CREATE ROOM** while a public address is filled in. The setting is saved per user in `user://online_config.cfg`.

To ship a default directory URL with a build, set it in `online/online_config.cfg` before exporting:

```ini
[directory]
url="https://your-worker.workers.dev"
```

The per-user saved value overrides the bundled default.

### Test locally

```sh
cd online/worker
npx wrangler d1 execute battlerush2d_rooms --local --file=./schema.sql
npx wrangler dev --local --port 8787
```

Then set the directory URL to `http://127.0.0.1:8787` in the game. Local-only testing does not require a Cloudflare account.

### API summary

- `GET /health`
- `GET /v1/rooms` (public rooms)
- `GET /v1/rooms?code=ABC123` (private-room lookup)
- `POST /v1/rooms` (returns `id` and bearer `token`)
- `POST /v1/rooms/:id/heartbeat` (bearer token)
- `DELETE /v1/rooms/:id` (bearer token)

Private codes are a convenience, not a security boundary. The Worker returns the room address to anyone who knows a valid code, and ENet traffic is not encrypted by the directory.

## Optional Oracle Cloud route

Oracle Cloud Always Free is **not required** for this build and no Oracle deployment files are included. The playit.gg + Cloudflare path above is the supported zero-cost setup. If you independently choose Oracle, you would need an account/card verification, a VM with a public IP, an inbound UDP `24567` rule, and a relay or host process. Treat that as separate infrastructure work and test it before advertising it.

## Verification checklist

- [ ] Host opens a room and sees `UDP 24567`.
- [ ] A LAN client joins and both rosters show the correct callsigns.
- [ ] A spectator joins and sees `SPECTATING • <name>`.
- [ ] Host starts Campaign Co-op and Battle Royale; clients see the correct mode.
- [ ] Moving, jumping, jetpack, firing, reloading, weapon switching, damage, and extraction stay synchronized.
- [ ] If the directory is configured, the host gets a directory ID and the public room appears in **BROWSE ROOMS**.
- [ ] A private code can be found and joined.
- [ ] Closing the host removes the listed room; a missing heartbeat expires it after roughly two minutes.
- [ ] Reconnect shows attempt `1/5` through `5/5`, then returns to the lobby with a status message.
