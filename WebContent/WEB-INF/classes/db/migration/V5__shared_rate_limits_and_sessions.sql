-- Phase 5 (R10, R18): Shared rate-limit store, shared session store, and query-plan indexes

CREATE TABLE IF NOT EXISTS rate_limits (
    rate_key VARCHAR(255) PRIMARY KEY,
    attempts INT NOT NULL DEFAULT 1,
    window_start_ms BIGINT NOT NULL,
    expires_at_ms BIGINT NOT NULL
);

CREATE INDEX idx_rate_limits_expires ON rate_limits (expires_at_ms);

CREATE TABLE IF NOT EXISTS shared_sessions (
    session_token VARCHAR(128) PRIMARY KEY,
    user_id INT NOT NULL,
    session_version INT NOT NULL DEFAULT 1,
    csrf_token VARCHAR(128),
    expires_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_shared_sessions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE INDEX idx_shared_sessions_user ON shared_sessions (user_id);
CREATE INDEX idx_shared_sessions_expires ON shared_sessions (expires_at);

-- Composite indexes informed by EXPLAIN plans on discovery, club, and registration queries
CREATE INDEX idx_events_status_date_id ON events (status, event_date, id);
CREATE INDEX idx_events_org_date ON events (organizer_name, event_date);
CREATE INDEX idx_reg_event_status_user ON registrations (event_id, status, user_id);
CREATE INDEX idx_audit_logs_created ON audit_logs (created_at, id);
