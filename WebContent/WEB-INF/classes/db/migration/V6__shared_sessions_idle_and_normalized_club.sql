-- Phase 5 Review Fixes:
-- 1. Add created_at and last_active_at to shared_sessions for 30-min idle + 8-hour absolute cap
-- 2. Add normalized_organizer column & composite index on events; drop unusable idx_events_org_date

ALTER TABLE shared_sessions ADD COLUMN IF NOT EXISTS created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE shared_sessions ADD COLUMN IF NOT EXISTS last_active_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE events ADD COLUMN IF NOT EXISTS normalized_organizer VARCHAR(150) NULL;
UPDATE events SET normalized_organizer = LOWER(TRIM(organizer_name)) WHERE organizer_name IS NOT NULL;

DROP INDEX idx_events_org_date ON events;
CREATE INDEX idx_events_norm_org_date ON events (normalized_organizer, event_date);
