-- Phase 3 (R14, R19): Per-user upload quota tracking & club_id foreign keys

CREATE TABLE IF NOT EXISTS user_uploads (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    storage_key VARCHAR(255) NOT NULL,
    size_bytes BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_uploads_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE INDEX idx_user_uploads_user_time ON user_uploads(user_id, created_at);

ALTER TABLE users ADD COLUMN IF NOT EXISTS club_id INT NULL;
ALTER TABLE events ADD COLUMN IF NOT EXISTS club_id INT NULL;

CREATE INDEX idx_users_club_id ON users(club_id);
CREATE INDEX idx_events_club_id ON events(club_id);

-- Backfill club_id from club_profiles where names match exactly (case-insensitive)
UPDATE users u
SET club_id = (
    SELECT cp.id FROM club_profiles cp
    WHERE LOWER(TRIM(cp.club_name)) = LOWER(TRIM(u.club_name))
    LIMIT 1
)
WHERE u.club_id IS NULL AND u.club_name IS NOT NULL AND TRIM(u.club_name) <> '';

UPDATE events e
SET club_id = (
    SELECT cp.id FROM club_profiles cp
    WHERE LOWER(TRIM(cp.club_name)) = LOWER(TRIM(e.organizer_name))
    LIMIT 1
)
WHERE e.club_id IS NULL AND e.organizer_name IS NOT NULL AND TRIM(e.organizer_name) <> '';
