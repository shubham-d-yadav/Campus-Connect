-- Widen password_resets.otp_code to store salted SHA-256 OTP hashes (76+ chars)
ALTER TABLE password_resets MODIFY COLUMN otp_code VARCHAR(255) NOT NULL;
