const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,DELETE,OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type,Authorization",
};

const ROOM_TTL_SECONDS = 120;

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json; charset=utf-8", ...CORS },
  });
}

function clean(value, maxLength) {
  return String(value ?? "")
    .replace(/[\u0000-\u001f\u007f]/g, "")
    .trim()
    .slice(0, maxLength);
}

function randomId(length) {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  const bytes = new Uint8Array(length);
  crypto.getRandomValues(bytes);
  return Array.from(bytes, (byte) => alphabet[byte % alphabet.length]).join("");
}

function randomToken() {
  const bytes = new Uint8Array(32);
  crypto.getRandomValues(bytes);
  return btoa(String.fromCharCode(...bytes))
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

async function hashToken(token) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(token));
  return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
}

function bearerToken(request) {
  const header = request.headers.get("Authorization") || "";
  return header.startsWith("Bearer ") ? header.slice(7) : "";
}

async function cleanup(env) {
  const cutoff = Math.floor(Date.now() / 1000) - ROOM_TTL_SECONDS;
  await env.DB.prepare("DELETE FROM rooms WHERE updated_at < ?").bind(cutoff).run();
}

function publicRoom(row) {
  return {
    id: row.id,
    name: row.name,
    host_name: row.host_name,
    address: row.address,
    port: row.port,
    mode: row.mode,
    mission: row.mission,
    players: row.players,
    max_players: row.max_players,
    is_private: Boolean(row.is_private),
    join_code: row.is_private ? "" : row.join_code || "",
    updated_at: row.updated_at,
  };
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS });
    }
    try {
      if (request.method === "GET" && path === "/health") {
        return json({ ok: true, service: "battlerush2d-directory" });
      }

      if (request.method === "GET" && path === "/v1/rooms") {
        await cleanup(env);
        const code = clean(url.searchParams.get("code"), 12).toUpperCase();
        if (code) {
          const row = await env.DB.prepare(
            "SELECT * FROM rooms WHERE join_code = ? AND is_private = 1 LIMIT 1",
          ).bind(code).first();
          return json({ rooms: row ? [publicRoom(row)] : [] });
        }
        const result = await env.DB.prepare(
          "SELECT * FROM rooms WHERE is_private = 0 ORDER BY updated_at DESC LIMIT 40",
        ).all();
        return json({ rooms: (result.results || []).map(publicRoom) });
      }

      if (request.method === "POST" && path === "/v1/rooms") {
        await cleanup(env);
        let body;
        try {
          body = await request.json();
        } catch {
          return json({ error: "Invalid JSON body." }, 400);
        }
        const name = clean(body.name, 40);
        const hostName = clean(body.host_name, 24);
        const address = clean(body.address, 120);
        const port = Number(body.port);
        const mode = body.mode === "battle_royale" ? "battle_royale" : "campaign";
        const mission = Math.max(0, Math.min(9, Number(body.mission) || 0));
        const players = Math.max(1, Math.min(8, Number(body.players) || 1));
        const maxPlayers = Math.max(2, Math.min(8, Number(body.max_players) || 8));
        const isPrivate = Boolean(body.is_private);
        const joinCode = clean(body.join_code, 12).toUpperCase();
        if (name.length < 2) return json({ error: "Room name is too short." }, 400);
        if (hostName.length < 1) return json({ error: "Host name is required." }, 400);
        if (address.length < 3) return json({ error: "Public address is required." }, 400);
        if (!Number.isInteger(port) || port < 1 || port > 65535) return json({ error: "Invalid port." }, 400);
        if (isPrivate && !/^[A-Z0-9]{4,12}$/.test(joinCode)) {
          return json({ error: "Private rooms need a 4-12 character code." }, 400);
        }
        const id = randomId(8);
        const token = randomToken();
        const now = Math.floor(Date.now() / 1000);
        try {
          await env.DB.prepare(
            `INSERT INTO rooms
             (id, token_hash, name, host_name, address, port, mode, mission, players, max_players, is_private, join_code, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          ).bind(
            id,
            await hashToken(token),
            name,
            hostName,
            address,
            port,
            mode,
            mission,
            players,
            maxPlayers,
            isPrivate ? 1 : 0,
            isPrivate ? joinCode : null,
            now,
            now,
          ).run();
        } catch (error) {
          if (String(error).toUpperCase().includes("UNIQUE")) {
            return json({ error: "That private room code is already in use." }, 409);
          }
          throw error;
        }
        return json({ id, token, join_code: isPrivate ? joinCode : "" }, 201);
      }

      const heartbeatMatch = path.match(/^\/v1\/rooms\/([A-Z0-9]{8})\/heartbeat$/);
      if (request.method === "POST" && heartbeatMatch) {
        const id = heartbeatMatch[1];
        const token = bearerToken(request);
        if (!token) return json({ error: "Missing room token." }, 401);
        let body;
        try {
          body = await request.json();
        } catch {
          body = {};
        }
        const row = await env.DB.prepare("SELECT token_hash FROM rooms WHERE id = ?").bind(id).first();
        if (!row) return json({ error: "Room not found or expired." }, 404);
        if (row.token_hash !== await hashToken(token)) return json({ error: "Invalid room token." }, 403);
        const players = Math.max(1, Math.min(8, Number(body.players) || 1));
        const mode = body.mode === "battle_royale" ? "battle_royale" : "campaign";
        const mission = Math.max(0, Math.min(9, Number(body.mission) || 0));
        const now = Math.floor(Date.now() / 1000);
        await env.DB.prepare(
          "UPDATE rooms SET players = ?, mode = ?, mission = ?, updated_at = ? WHERE id = ?",
        ).bind(players, mode, mission, now, id).run();
        return json({ ok: true, updated_at: now });
      }

      const roomMatch = path.match(/^\/v1\/rooms\/([A-Z0-9]{8})$/);
      if (request.method === "DELETE" && roomMatch) {
        const id = roomMatch[1];
        const token = bearerToken(request);
        if (!token) return json({ error: "Missing room token." }, 401);
        const row = await env.DB.prepare("SELECT token_hash FROM rooms WHERE id = ?").bind(id).first();
        if (!row) return json({ error: "Room not found." }, 404);
        if (row.token_hash !== await hashToken(token)) return json({ error: "Invalid room token." }, 403);
        await env.DB.prepare("DELETE FROM rooms WHERE id = ?").bind(id).run();
        return json({ ok: true });
      }

      return json({ error: "Not found." }, 404);
    } catch (error) {
      console.error(error);
      return json({ error: "Directory service error." }, 500);
    }
  },
};
