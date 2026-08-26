CREATE TABLE users (
  id UUID PRIMARY KEY,
  display_name TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE items (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  category TEXT NOT NULL CHECK (category IN ('head', 'top', 'bottom', 'footwear', 'jewelry')),
  subtype TEXT NOT NULL,
  attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  color_primary TEXT NOT NULL,
  color_secondary TEXT,
  fabric TEXT NOT NULL,
  formality TEXT NOT NULL CHECK (formality IN ('casual', 'semi-formal', 'formal')),
  season TEXT NOT NULL CHECK (season IN ('all', 'summer', 'winter', 'monsoon')),
  image_path TEXT NOT NULL,
  times_worn INTEGER NOT NULL DEFAULT 0 CHECK (times_worn >= 0),
  last_worn_at TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'clean' CHECK (status IN ('clean', 'dirty')),
  classifier_source TEXT NOT NULL CHECK (classifier_source IN ('gemini', 'mock')),
  classifier_model TEXT,
  classifier_prompt_version TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX items_user_category_created_idx ON items (user_id, category, created_at DESC);
CREATE INDEX items_user_status_idx ON items (user_id, status);

CREATE TABLE wear_log (
  id UUID PRIMARY KEY,
  item_id UUID NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  worn_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE settings (
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  key TEXT NOT NULL,
  value TEXT,
  PRIMARY KEY (user_id, key)
);

INSERT INTO users (id, display_name) VALUES ('00000000-0000-4000-8000-000000000001', 'Demo user');
