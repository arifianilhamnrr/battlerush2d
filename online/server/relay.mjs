import http from "node:http";
import crypto from "node:crypto";
import { WebSocketServer, WebSocket } from "ws";

const HOST = process.env.HOST || "127.0.0.1";
const PORT = Number(process.env.PORT || 8787);

// Unambiguous Crockford Base32 alphabet (no I, L, O, U).
const ALPHABET = "0123456789ABCDEFGHJKMNPQRSTVWXYZ";
const HEADER_BYTES = 6; // int32LE peer_id + uint8 mode + uint8 channel
const MAX_PACKET_BYTES = 256 * 1024;
const MAX_ROOMS = 500;
const HEARTBEAT_MS = 25_000;

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,DELETE,OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type,Authorization",
};

function normalizeCode(raw) {
  return String(raw ?? "")
    .trim()
    .toUpperCase()
    .replace(/[-\s]/g, "");
}

function formatCode(norm) {
  if (norm.length === 6) return `${norm.slice(0, 3)}-${norm.slice(3)}`;
  return norm;
}

function cleanText(raw, maxLen) {
  return String(raw ?? "")
    .replace(/[\u0000-\u001f\u007f]/g, "")
    .trim()
    .slice(0, maxLen);
}

function clampInt(val, min, max, fallback) {
  const n = Number(val);
  if (!Number.isFinite(n)) return fallback;
  return Math.max(min, Math.min(max, Math.trunc(n)));
}

function generateRoomKey(existingRooms) {
  for (let attempt = 0; attempt < 64; attempt++) {
    const bytes = crypto.randomBytes(6);
    let key = "";
    for (let i = 0; i < 6; i++) {
      key += ALPHABET[bytes[i] & 31];
    }
    if (!existingRooms.has(key)) return key;
  }
  return null;
}

function sendJson(ws, payload) {
  if (ws && ws.readyState === WebSocket.OPEN) {
    ws.send(JSON.stringify(payload));
  }
}

const startedAt = Date.now();
/** @type {Map<string, any>} */
const rooms = new Map();

function serializeRoom(room) {
  return {
    id: room.key,
    code: room.displayCode,
    join_code: room.isPrivate ? "" : room.displayCode,
    name: room.name,
    host_name: room.hostName,
    address: room.displayCode,
    port: 443,
    mode: room.mode,
    mission: room.mission,
    players: room.players,
    max_players: room.maxPlayers,
    spectators: room.spectators,
    is_private: room.isPrivate,
    state: room.state,
    updated_at: Math.floor(room.updatedAt / 1000),
  };
}

function listPublicRooms() {
  const out = [];
  for (const room of rooms.values()) {
    if (!room.isPrivate) out.push(serializeRoom(room));
  }
  out.sort((a, b) => {
    if (a.state !== b.state) return a.state === "WAITING" ? -1 : 1;
    return b.players - a.players || b.updated_at - a.updated_at;
  });
  return out.slice(0, 40);
}

function closeRoom(room, reason = "Host left the room") {
  if (!rooms.has(room.key)) return;
  rooms.delete(room.key);
  for (const [peerId, peerWs] of room.peers.entries()) {
    peerWs._room = null;
    peerWs._peerId = 0;
    if (peerId !== 1) {
      sendJson(peerWs, { type: "room_closed", reason });
      try {
        peerWs.close(1000, reason);
      } catch {
        // ignore
      }
    }
  }
  room.peers.clear();
}

function detachSocket(ws) {
  const room = ws._room;
  const peerId = ws._peerId;
  if (!room || !peerId) return;

  ws._room = null;
  ws._peerId = 0;

  if (peerId === 1) {
    closeRoom(room, "Host left the room");
    return;
  }

  if (room.peers.get(peerId) === ws) {
    room.peers.delete(peerId);
    const hostWs = room.peers.get(1);
    if (hostWs) {
      sendJson(hostWs, { type: "peer_left", peer_id: peerId });
    }
  }
}

function handleControl(ws, rawText) {
  let msg;
  try {
    msg = JSON.parse(rawText);
  } catch {
    sendJson(ws, { type: "error", code: "BAD_JSON", message: "Invalid JSON control message" });
    return;
  }
  if (!msg || typeof msg.type !== "string") return;

  switch (msg.type) {
    case "ping":
      sendJson(ws, { type: "pong" });
      return;

    case "create_room": {
      if (ws._room) {
        sendJson(ws, { type: "error", code: "ALREADY_IN_ROOM", message: "Already in a room" });
        return;
      }
      if (rooms.size >= MAX_ROOMS) {
        sendJson(ws, { type: "error", code: "SERVER_FULL", message: "Server room limit reached" });
        ws.close(1013, "Server full");
        return;
      }
      const key = generateRoomKey(rooms);
      if (!key) {
        sendJson(ws, { type: "error", code: "CODE_EXHAUSTED", message: "Could not allocate room code" });
        ws.close(1011, "Allocation failed");
        return;
      }
      const displayCode = formatCode(key);
      const room = {
        key,
        displayCode,
        createdAt: Date.now(),
        updatedAt: Date.now(),
        maxPeers: clampInt(msg.max_peers, 2, 16, 12),
        maxPlayers: clampInt(msg.max_players, 2, 8, 8),
        refuseNew: false,
        nextPeerId: 2,
        players: 1,
        spectators: 0,
        state: "WAITING",
        mode: msg.mode === "battle_royale" ? "battle_royale" : "campaign",
        mission: clampInt(msg.mission, 0, 9, 0),
        isPrivate: Boolean(msg.is_private),
        name: cleanText(msg.name, 40) || "Ranger Operation",
        hostName: cleanText(msg.host_name, 24) || "Ranger",
        peers: new Map([[1, ws]]),
      };
      rooms.set(key, room);
      ws._room = room;
      ws._peerId = 1;
      sendJson(ws, { type: "room_created", code: displayCode, peer_id: 1 });
      return;
    }

    case "join_room": {
      if (ws._room) {
        sendJson(ws, { type: "error", code: "ALREADY_IN_ROOM", message: "Already in a room" });
        return;
      }
      const key = normalizeCode(msg.code);
      const room = rooms.get(key);
      if (!room) {
        sendJson(ws, { type: "error", code: "NOT_FOUND", message: "Room code not found." });
        ws.close(1000, "Room not found");
        return;
      }
      if (room.refuseNew) {
        sendJson(ws, { type: "error", code: "REFUSED", message: "Room is closed to new connections." });
        ws.close(1000, "Refused");
        return;
      }
      if (room.peers.size >= room.maxPeers) {
        sendJson(ws, { type: "error", code: "FULL", message: "Room is full." });
        ws.close(1000, "Room full");
        return;
      }
      const peerId = room.nextPeerId++;
      room.peers.set(peerId, ws);
      room.updatedAt = Date.now();
      ws._room = room;
      ws._peerId = peerId;

      sendJson(ws, { type: "room_joined", code: room.displayCode, peer_id: peerId });
      const hostWs = room.peers.get(1);
      if (hostWs) {
        sendJson(hostWs, { type: "peer_joined", peer_id: peerId });
      }
      return;
    }

    case "update_room": {
      const room = ws._room;
      if (!room || ws._peerId !== 1) return;
      if (msg.players !== undefined) room.players = clampInt(msg.players, 1, 8, room.players);
      if (msg.spectators !== undefined) room.spectators = clampInt(msg.spectators, 0, 12, room.spectators);
      if (msg.state === "WAITING" || msg.state === "PLAYING") room.state = msg.state;
      if (msg.mode === "campaign" || msg.mode === "battle_royale") room.mode = msg.mode;
      if (msg.mission !== undefined) room.mission = clampInt(msg.mission, 0, 9, room.mission);
      if (msg.is_private !== undefined) room.isPrivate = Boolean(msg.is_private);
      if (msg.name !== undefined) {
        const cleaned = cleanText(msg.name, 40);
        if (cleaned.length >= 2) room.name = cleaned;
      }
      room.updatedAt = Date.now();
      return;
    }

    case "set_refuse_new": {
      const room = ws._room;
      if (!room || ws._peerId !== 1) return;
      room.refuseNew = Boolean(msg.enable);
      return;
    }

    case "disconnect_peer": {
      const room = ws._room;
      if (!room || ws._peerId !== 1) return;
      const targetId = clampInt(msg.peer_id, 2, 2_147_483_647, 0);
      if (!targetId) return;
      const targetWs = room.peers.get(targetId);
      if (!targetWs) return;
      room.peers.delete(targetId);
      targetWs._room = null;
      targetWs._peerId = 0;
      sendJson(targetWs, { type: "room_closed", reason: "Disconnected by host" });
      try {
        targetWs.close(1000, "Disconnected by host");
      } catch {
        // ignore
      }
      if (!msg.force) {
        sendJson(ws, { type: "peer_left", peer_id: targetId });
      }
      return;
    }

    case "leave_room":
      detachSocket(ws);
      try {
        ws.close(1000, "Left room");
      } catch {
        // ignore
      }
      return;

    default:
      return;
  }
}

function handleBinary(ws, data) {
  const room = ws._room;
  const senderId = ws._peerId;
  if (!room || !senderId) return;

  const buf = Buffer.isBuffer(data) ? data : Buffer.from(data);
  if (buf.length < HEADER_BYTES || buf.length > MAX_PACKET_BYTES + HEADER_BYTES) return;

  const target = buf.readInt32LE(0);
  // Rewrite sender_id authoritatively so peers cannot spoof sender identity.
  const out = Buffer.allocUnsafe(buf.length);
  out.writeInt32LE(senderId, 0);
  buf.copy(out, 4, 4);

  if (senderId === 1) {
    if (target === 0) {
      for (const [peerId, peerWs] of room.peers.entries()) {
        if (peerId !== 1 && peerWs.readyState === WebSocket.OPEN) {
          peerWs.send(out, { binary: true });
        }
      }
    } else if (target > 1) {
      const peerWs = room.peers.get(target);
      if (peerWs && peerWs.readyState === WebSocket.OPEN) {
        peerWs.send(out, { binary: true });
      }
    } else if (target < 0) {
      const excludeId = -target;
      for (const [peerId, peerWs] of room.peers.entries()) {
        if (peerId !== 1 && peerId !== excludeId && peerWs.readyState === WebSocket.OPEN) {
          peerWs.send(out, { binary: true });
        }
      }
    }
  } else {
    // Client -> host (star topology) or peer via host.
    if (target === 1 || target === 0) {
      const hostWs = room.peers.get(1);
      if (hostWs && hostWs.readyState === WebSocket.OPEN) {
        hostWs.send(out, { binary: true });
      }
    } else if (target > 1) {
      const peerWs = room.peers.get(target);
      if (peerWs && target !== senderId && peerWs.readyState === WebSocket.OPEN) {
        peerWs.send(out, { binary: true });
      }
    }
  }
}

function sendHttpJson(res, data, status = 200) {
  const payload = JSON.stringify(data);
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(payload),
    "Cache-Control": "no-store",
    ...CORS,
  });
  res.end(payload);
}

const server = http.createServer((req, res) => {
  if (req.method === "OPTIONS") {
    res.writeHead(204, CORS);
    res.end();
    return;
  }

  const url = new URL(req.url ?? "/", "http://localhost");
  const path = url.pathname;

  if (req.method === "GET" && (path === "/" || path === "/health")) {
    return sendHttpJson(res, {
      ok: true,
      service: "battlerush2d-relay",
      rooms: rooms.size,
      clients: wss.clients.size,
      uptime_sec: Math.floor((Date.now() - startedAt) / 1000),
    });
  }

  if (req.method === "GET" && (path === "/v1/rooms" || path === "/api/rooms")) {
    const code = normalizeCode(url.searchParams.get("code"));
    if (code) {
      const room = rooms.get(code);
      return sendHttpJson(res, { rooms: room ? [serializeRoom(room)] : [] });
    }
    return sendHttpJson(res, { rooms: listPublicRooms() });
  }

  return sendHttpJson(res, { error: "Not found." }, 404);
});

const wss = new WebSocketServer({
  noServer: true,
  maxPayload: MAX_PACKET_BYTES + HEADER_BYTES + 1024,
});

server.on("upgrade", (req, socket, head) => {
  const url = new URL(req.url ?? "/", "http://localhost");
  const cleanPath = url.pathname.replace(/\/+$/, "") || "/";
  if (cleanPath !== "/ws") {
    socket.write("HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\n");
    socket.destroy();
    return;
  }
  wss.handleUpgrade(req, socket, head, (ws) => {
    wss.emit("connection", ws, req);
  });
});

wss.on("connection", (ws) => {
  ws._isAlive = true;
  ws._room = null;
  ws._peerId = 0;

  ws.on("pong", () => {
    ws._isAlive = true;
  });

  ws.on("message", (data, isBinary) => {
    ws._isAlive = true;
    if (isBinary) {
      handleBinary(ws, data);
    } else {
      handleControl(ws, data.toString("utf8"));
    }
  });

  ws.on("close", () => detachSocket(ws));
  ws.on("error", () => detachSocket(ws));
});

const heartbeatTimer = setInterval(() => {
  for (const ws of wss.clients) {
    if (!ws._isAlive) {
      detachSocket(ws);
      ws.terminate();
      continue;
    }
    ws._isAlive = false;
    try {
      ws.ping();
    } catch {
      // ignore
    }
  }
}, HEARTBEAT_MS);
heartbeatTimer.unref?.();

server.listen(PORT, HOST, () => {
  console.log(`[battlerush2d-relay] listening on http://${HOST}:${PORT} (ws /ws)`);
});
