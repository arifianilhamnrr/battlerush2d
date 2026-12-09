CREATE TABLE IF NOT EXISTS rooms (
  id TEXT PRIMARY KEY,
  token_hash TEXT NOT NULL,
  name TEXT NOT NULL,
  host_name TEXT NOT NULL,
  address TEXT NOT NULL,
  port INTEGER NOT NULL,
  mode TEXT NOT NULL DEFAULT 'campaign',
  mission INTEGER NOT NULL DEFAULT 0,
  players INTEGER NOT NULL DEFAULT 1,
  max_players INTEGER NOT NULL DEFAULT 8,
  is_private INTEGER NOT NULL DEFAULT 0,
  join_code TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_rooms_join_code
  ON rooms(join_code)
  WHERE join_code IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_rooms_public_updated
  ON rooms(is_private, updated_at);
