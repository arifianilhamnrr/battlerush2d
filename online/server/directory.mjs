import http from "node:http";
import net from "node:net";
import crypto from "node:crypto";

const PORT = Number(process.env.PORT || 8787);
const HOST = process.env.HOST || "127.0.0.1";
const ROOM_TTL_SECONDS = 120;

const WS_ROUTES = {
  "/coop": { host: "127.0.0.1", port: Number(process.env.COOP_PORT || 24567) },
  "/br": { host: "127.0.0.1", port: Number(process.env.BR_PORT || 24568) },
};

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,DELETE,OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type,Authorization",
};

/** @type {Map<string, any>} */
const rooms = new Map();

function nowSec() {
  return Math.floor(Date.now() / 1000);
}

function clean(value, maxLength) {
  return String(value ?? "")
    .replace(/[\u0000-\u001f\u007f]/g, "")
    .trim()
    .slice(0, maxLength);
}

function randomId(length) {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  const bytes = crypto.randomBytes(length);
  return Array.from(bytes, (b) => alphabet[b % alphabet.length]).join("");
}

function randomToken() {
  return crypto.randomBytes(32).toString("base64url");
}

function hashToken(token) {
  return crypto.createHash("sha256").update(token).digest("hex");
}

function bearerToken(req) {
  const header = req.headers.authorization || "";
  return header.startsWith("Bearer ") ? header.slice(7) : "";
}

function cleanup() {
  const cutoff = nowSec() - ROOM_TTL_SECONDS;
  for (const [id, room] of rooms.entries()) {
    if (room.updated_at < cutoff) rooms.delete(id);
  }
}

function publicRoom(room) {
  return {
    id: room.id,
    name: room.name,
    host_name: room.host_name,
    address: room.address,
    port: room.port,
    mode: room.mode,
    mission: room.mission,
    players: room.players,
    max_players: room.max_players,
    is_private: Boolean(room.is_private),
    join_code: room.is_private ? "" : room.join_code || "",
    updated_at: room.updated_at,
  };
}

function sendJson(res, data, status = 200) {
  const payload = JSON.stringify(data);
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(payload),
    ...CORS,
  });
  res.end(payload);
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let raw = "";
    req.on("data", (chunk) => {
      raw += chunk;
      if (raw.length > 65536) {
        reject(new Error("Payload too large"));
        req.destroy();
      }
    });
    req.on("end", () => {
      if (!raw) return resolve({});
      try {
        resolve(JSON.parse(raw));
      } catch {
        reject(new Error("Invalid JSON"));
      }
    });
    req.on("error", reject);
  });
}

const server = http.createServer(async (req, res) => {
  if (req.method === "OPTIONS") {
    res.writeHead(204, CORS);
    res.end();
    return;
  }

  const url = new URL(req.url || "/", `http://${req.headers.host || "localhost"}`);
  const path = url.pathname;

  try {
    if (req.method === "GET" && (path === "/" || path === "/health")) {
      cleanup();
      return sendJson(res, {
        ok: true,
        service: "battlerush2d-directory",
        rooms: rooms.size,
        ws_routes: Object.keys(WS_ROUTES),
      });
    }

    if (req.method === "GET" && path === "/v1/rooms") {
      cleanup();
      const code = clean(url.searchParams.get("code"), 12).toUpperCase();
      if (code) {
        for (const room of rooms.values()) {
          if (room.is_private && room.join_code === code) {
            return sendJson(res, { rooms: [publicRoom(room)] });
          }
        }
        return sendJson(res, { rooms: [] });
      }
      const list = Array.from(rooms.values())
        .filter((r) => !r.is_private)
        .sort((a, b) => (b.players - a.players) || (b.updated_at - a.updated_at))
        .slice(0, 40)
        .map(publicRoom);
      return sendJson(res, { rooms: list });
    }

    if (req.method === "POST" && path === "/v1/rooms") {
      cleanup();
      let body;
      try {
        body = await readJson(req);
      } catch {
        return sendJson(res, { error: "Invalid JSON body." }, 400);
      }

      const name = clean(body.name, 40);
      const hostName = clean(body.host_name, 24);
      const address = clean(body.address, 160);
      const port = Number(body.port);
      const mode = body.mode === "battle_royale" ? "battle_royale" : "campaign";
      const mission = Math.max(0, Math.min(9, Number(body.mission) || 0));
      const players = Math.max(0, Math.min(8, Number.isFinite(Number(body.players)) ? Number(body.players) : 0));
      const maxPlayers = Math.max(2, Math.min(8, Number(body.max_players) || 8));
      const isPrivate = Boolean(body.is_private);
      const joinCode = clean(body.join_code, 12).toUpperCase();

      if (name.length < 2) return sendJson(res, { error: "Room name is too short." }, 400);
      if (hostName.length < 1) return sendJson(res, { error: "Host name is required." }, 400);
      if (address.length < 3) return sendJson(res, { error: "Public address is required." }, 400);
      if (!Number.isInteger(port) || port < 1 || port > 65535) return sendJson(res, { error: "Invalid port." }, 400);
      if (isPrivate && !/^[A-Z0-9]{4,12}$/.test(joinCode)) {
        return sendJson(res, { error: "Private rooms need a 4-12 character code." }, 400);
      }

      if (isPrivate) {
        for (const existing of rooms.values()) {
          if (existing.is_private && existing.join_code === joinCode) {
            return sendJson(res, { error: "That private room code is already in use." }, 409);
          }
        }
      }

      // Deduplicate same public address:port (e.g. dedicated server restart).
      for (const [existingId, existing] of rooms.entries()) {
        if (existing.address === address && existing.port === port) {
          rooms.delete(existingId);
        }
      }

      const id = randomId(8);
      const token = randomToken();
      const now = nowSec();
      rooms.set(id, {
        id,
        token_hash: hashToken(token),
        name,
        host_name: hostName,
        address,
        port,
        mode,
        mission,
        players,
        max_players: maxPlayers,
        is_private: isPrivate,
        join_code: isPrivate ? joinCode : "",
        created_at: now,
        updated_at: now,
      });

      return sendJson(res, { id, token, join_code: isPrivate ? joinCode : "" }, 201);
    }

    const heartbeatMatch = path.match(/^\/v1\/rooms\/([A-Z0-9]{8})\/heartbeat$/);
    if (req.method === "POST" && heartbeatMatch) {
      const id = heartbeatMatch[1];
      const token = bearerToken(req);
      if (!token) return sendJson(res, { error: "Missing room token." }, 401);
      const room = rooms.get(id);
      if (!room) return sendJson(res, { error: "Room not found or expired." }, 404);
      if (room.token_hash !== hashToken(token)) return sendJson(res, { error: "Invalid room token." }, 403);

      let body = {};
      try {
        body = await readJson(req);
      } catch {
        body = {};
      }
      if (Number.isFinite(Number(body.players))) {
        room.players = Math.max(0, Math.min(8, Number(body.players)));
      }
      if (body.mode === "battle_royale" || body.mode === "campaign") {
        room.mode = body.mode;
      }
      if (Number.isFinite(Number(body.mission))) {
        room.mission = Math.max(0, Math.min(9, Number(body.mission)));
      }
      room.updated_at = nowSec();
      return sendJson(res, { ok: true, updated_at: room.updated_at });
    }

    const roomMatch = path.match(/^\/v1\/rooms\/([A-Z0-9]{8})$/);
    if (req.method === "DELETE" && roomMatch) {
      const id = roomMatch[1];
      const token = bearerToken(req);
      if (!token) return sendJson(res, { error: "Missing room token." }, 401);
      const room = rooms.get(id);
      if (!room) return sendJson(res, { error: "Room not found or expired." }, 404);
      if (room.token_hash !== hashToken(token)) return sendJson(res, { error: "Invalid room token." }, 403);
      rooms.delete(id);
      return sendJson(res, { ok: true });
    }

    return sendJson(res, { error: "Not found." }, 404);
  } catch (err) {
    console.error(err);
    return sendJson(res, { error: "Directory service error." }, 500);
  }
});

// Transparent WebSocket reverse-proxy for Godot WebSocketMultiplayerPeer rooms (/coop, /br).
server.on("upgrade", (req, clientSocket, head) => {
  const url = new URL(req.url || "/", `http://${req.headers.host || "localhost"}`);
  const routeKey = url.pathname.replace(/\/+$/, "") || "/";
  const target = WS_ROUTES[routeKey];
  if (!target) {
    clientSocket.write("HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\n");
    clientSocket.destroy();
    return;
  }

  const upstream = net.connect(target.port, target.host, () => {
    const wsKey = req.headers["sec-websocket-key"] || "";
    const wsVer = req.headers["sec-websocket-version"] || "13";
    const headerLines = [
      "GET / HTTP/1.1",
      `Host: ${target.host}:${target.port}`,
      "Upgrade: websocket",
      "Connection: Upgrade",
      `Sec-WebSocket-Key: ${wsKey}`,
      `Sec-WebSocket-Version: ${wsVer}`,
    ];
    if (req.headers["sec-websocket-protocol"]) {
      headerLines.push(`Sec-WebSocket-Protocol: ${req.headers["sec-websocket-protocol"]}`);
    }
    upstream.write(headerLines.join("\r\n") + "\r\n\r\n");
    if (head && head.length > 0) upstream.write(head);
    upstream.pipe(clientSocket);
    clientSocket.pipe(upstream);
  });

  const cleanupSockets = () => {
    if (!upstream.destroyed) upstream.destroy();
    if (!clientSocket.destroyed) clientSocket.destroy();
  };
  upstream.on("error", () => {
    if (!clientSocket.destroyed) {
      clientSocket.write("HTTP/1.1 502 Bad Gateway\r\nConnection: close\r\n\r\n");
    }
    cleanupSockets();
  });
  clientSocket.on("error", cleanupSockets);
  upstream.on("close", cleanupSockets);
  clientSocket.on("close", cleanupSockets);
});

server.listen(PORT, HOST, () => {
  console.log(`BattleRush2D gateway listening on http://${HOST}:${PORT}`);
});
