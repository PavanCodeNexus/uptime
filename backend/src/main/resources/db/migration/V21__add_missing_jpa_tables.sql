-- V21: Create tables matching JPA entities (BlindMutualRating, AssetRecord, NotificationRecord)
-- Ensures Hibernate ddl-auto=validate succeeds cleanly in production profile.

CREATE TABLE IF NOT EXISTS uptime_blind_mutual_ratings (
    id BIGSERIAL PRIMARY KEY,
    job_id BIGINT NOT NULL UNIQUE,
    owner_submitted BOOLEAN NOT NULL DEFAULT FALSE,
    tech_submitted BOOLEAN NOT NULL DEFAULT FALSE,
    owner_stars INTEGER,
    tech_stars INTEGER,
    site_safety_tags VARCHAR(500),
    is_revealed BOOLEAN NOT NULL DEFAULT FALSE,
    owner_submitted_at TIMESTAMPTZ,
    tech_submitted_at TIMESTAMPTZ,
    revealed_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS uptime_asset_records (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    industry VARCHAR(255) NOT NULL,
    model_number VARCHAR(255),
    serial_number VARCHAR(255),
    cluster VARCHAR(255),
    health_score INTEGER NOT NULL DEFAULT 92,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS uptime_notifications (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    message VARCHAR(500),
    category VARCHAR(255) DEFAULT 'SYSTEM',
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
