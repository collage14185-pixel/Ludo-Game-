-- ============================================================
--  LUDO ROYALE — Supabase SQL Setup
--  Run this entire script in your Supabase SQL Editor once.
-- ============================================================

-- Drop existing table if re-running
DROP TABLE IF EXISTS public.games;

-- Create the games table (single table design — all state in one row)
CREATE TABLE public.games (
  id                TEXT PRIMARY KEY,          -- 6-char code e.g. "ABC123"
  status            TEXT NOT NULL DEFAULT 'waiting',  -- waiting | in_progress | finished
  current_turn      TEXT NOT NULL DEFAULT 'red',      -- red | blue | green | yellow
  dice_value        INTEGER,                           -- null when not rolled yet
  dice_rolled       BOOLEAN NOT NULL DEFAULT FALSE,
  tokens            JSONB NOT NULL DEFAULT '[]'::jsonb,
  players           JSONB NOT NULL DEFAULT '[]'::jsonb,
  winner            TEXT,                              -- null until game ends
  consecutive_sixes INTEGER NOT NULL DEFAULT 0,
  timeouts          JSONB NOT NULL DEFAULT '{}'::jsonb, -- {"red": 0, "blue": 0, ...}
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Auto-update updated_at on any row update
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_games_update
  BEFORE UPDATE ON public.games
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- Enable Row Level Security
ALTER TABLE public.games ENABLE ROW LEVEL SECURITY;

-- Allow anyone to read games (for joining + spectating)
CREATE POLICY "Anyone can read games"
  ON public.games FOR SELECT
  USING (true);

-- Allow anyone to insert games (creating a room)
CREATE POLICY "Anyone can create games"
  ON public.games FOR INSERT
  WITH CHECK (true);

-- Allow anyone to update games (moves, turns, etc.)
CREATE POLICY "Anyone can update games"
  ON public.games FOR UPDATE
  USING (true)
  WITH CHECK (true);

-- Enable Realtime on games table
-- (You also need to enable it in the Supabase Dashboard under Database > Replication)
ALTER PUBLICATION supabase_realtime ADD TABLE public.games;

-- ============================================================
-- DONE! Your Supabase database is ready for Ludo Royale.
-- ============================================================
