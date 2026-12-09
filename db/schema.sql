-- GameSphere schema (matches the original Supabase database).
-- Fresh, empty install: run this once in your database's SQL editor.
-- To bring back the old data instead, run db/restore.sql (it includes this schema).

DO $$ BEGIN
  CREATE TYPE post_category AS ENUM ('General', 'RPG', 'Strategy', 'Shooter');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS users (
  id        SERIAL PRIMARY KEY,
  username  VARCHAR(255) NOT NULL UNIQUE,
  password  VARCHAR(255) NOT NULL            -- bcrypt hash
);

-- posts.id is the author's users.id (that is how the app's queries join)
CREATE TABLE IF NOT EXISTS posts (
  postid    SERIAL PRIMARY KEY,
  id        INTEGER NOT NULL REFERENCES users(id),
  title     VARCHAR(255) NOT NULL,
  content   TEXT NOT NULL,
  postdate  TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  category  post_category
);

CREATE TABLE IF NOT EXISTS replies (
  id         SERIAL PRIMARY KEY,
  post_id    INTEGER NOT NULL REFERENCES posts(postid) ON DELETE CASCADE,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content    TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  parent_id  INTEGER REFERENCES replies(id)
);
