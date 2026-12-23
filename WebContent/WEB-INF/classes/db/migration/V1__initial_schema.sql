-- V1: Baseline CampusConnect Schema (Compatible with MySQL 8+ and H2 MODE=MySQL)

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'STUDENT',
    department VARCHAR(80),
    academic_year VARCHAR(50),
    club_name VARCHAR(100),
    phone VARCHAR(20),
    prn VARCHAR(30),
    is_profile_claimed BOOLEAN DEFAULT FALSE,
    slot_type VARCHAR(20) DEFAULT 'LEAD',
    division VARCHAR(20) DEFAULT 'A',
    profile_picture VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    short_description VARCHAR(300) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(50) NOT NULL,
    department VARCHAR(80) NOT NULL,
    eligible_year VARCHAR(50) NOT NULL,
    event_date DATE NOT NULL,
    start_time VARCHAR(20) NOT NULL,
    end_time VARCHAR(20) NOT NULL,
    venue VARCHAR(150) NOT NULL,
    organizer_name VARCHAR(120) NOT NULL,
    organizer_contact VARCHAR(100) NOT NULL,
    registration_deadline DATE NOT NULL,
    max_participants INT DEFAULT 100,
    eligibility VARCHAR(200),
    image VARCHAR(255),
    status VARCHAR(20) DEFAULT 'Published',
    created_by INT,
    benefits VARCHAR(500),
    attendance VARCHAR(120),
    registration_mode VARCHAR(30) DEFAULT 'INTERNAL',
    external_form_url VARCHAR(500),
    certificate_drive_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'CONFIRMED',
    attended_at TIMESTAMP NULL,
    CONSTRAINT uq_reg_user_event UNIQUE (user_id, event_id)
);

CREATE TABLE IF NOT EXISTS saved_events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_saved_user_event UNIQUE (user_id, event_id)
);

CREATE TABLE IF NOT EXISTS password_resets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    otp_code VARCHAR(128) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    is_used BOOLEAN DEFAULT FALSE,
    attempts INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS leadership_handovers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_name VARCHAR(100) NOT NULL,
    slot_type VARCHAR(20) NOT NULL,
    outgoing_user_id INT,
    successor_name VARCHAR(100) NOT NULL,
    successor_email VARCHAR(120) NOT NULL,
    successor_phone VARCHAR(20) NOT NULL,
    successor_prn VARCHAR(30) NOT NULL,
    department VARCHAR(80) NOT NULL,
    academic_year VARCHAR(30) NOT NULL,
    status VARCHAR(30) DEFAULT 'PENDING_APPROVAL',
    notes VARCHAR(300),
    reviewed_by INT,
    requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP NULL
);

CREATE TABLE IF NOT EXISTS audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(50) NOT NULL,
    details VARCHAR(500),
    ip_address VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS club_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_name VARCHAR(100) NOT NULL UNIQUE,
    display_name VARCHAR(120),
    website_url VARCHAR(300),
    instagram_url VARCHAR(300),
    linkedin_url VARCHAR(300),
    twitter_url VARCHAR(300),
    github_url VARCHAR(300),
    discord_url VARCHAR(300),
    description TEXT,
    tags VARCHAR(300),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by INT
);

CREATE TABLE IF NOT EXISTS event_feedback (
    id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT NOT NULL,
    comments TEXT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_feedback_user_event UNIQUE (user_id, event_id)
);

CREATE INDEX idx_events_status_date ON events (status, event_date);
CREATE INDEX idx_events_status_cat ON events (status, category);
CREATE INDEX idx_events_status_dept ON events (status, department);
CREATE INDEX idx_events_organizer ON events (organizer_name);
CREATE INDEX idx_events_deadline ON events (status, registration_deadline);
CREATE INDEX idx_reg_event_status ON registrations (event_id, status);
CREATE INDEX idx_feedback_event_user ON event_feedback (event_id, user_id);
