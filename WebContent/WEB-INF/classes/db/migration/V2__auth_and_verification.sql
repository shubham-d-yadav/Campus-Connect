-- V2: Authentication Hardening, Email Verification, Session Versioning & Normalized Email Index

ALTER TABLE users ADD COLUMN email_verified BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE users ADD COLUMN verification_token_hash VARCHAR(128) NULL;
ALTER TABLE users ADD COLUMN verification_expires_at TIMESTAMP NULL;
ALTER TABLE users ADD COLUMN session_version INT NOT NULL DEFAULT 1;
ALTER TABLE users ADD COLUMN must_reset_password BOOLEAN NOT NULL DEFAULT FALSE;

-- Normalize stored emails so plain equality queries use the UNIQUE index
UPDATE users SET email = LOWER(TRIM(email));

-- Force password reset for any legacy plain-text or bare SHA-256 accounts
UPDATE users SET must_reset_password = TRUE WHERE password NOT LIKE 'PBKDF2$%';

CREATE INDEX idx_users_verif_token ON users (verification_token_hash);
