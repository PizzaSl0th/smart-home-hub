-- Smart Home Hub - Database Schema
-- Run this in your Supabase SQL editor to set up the database

-- Devices table (plant monitors, smart mirrors, etc.)
CREATE TABLE IF NOT EXISTS devices (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        TEXT NOT NULL,
    type        TEXT NOT NULL,       -- 'plant_monitor', 'smart_mirror', etc.
    location    TEXT,
    config      JSONB DEFAULT '{}',  -- device-specific config (sleep interval, thresholds)
    last_seen   TIMESTAMP WITH TIME ZONE,
    created_at  TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Sensor readings (all devices, all sensor types)
CREATE TABLE IF NOT EXISTS sensor_readings (
    id          BIGSERIAL PRIMARY KEY,
    device_id   UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
    sensor_type TEXT NOT NULL,       -- 'moisture', 'temperature', 'light', 'humidity'
    value       FLOAT NOT NULL,
    unit        TEXT,                -- '%', '°C', 'lux', etc.
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for fast time-series queries
CREATE INDEX IF NOT EXISTS idx_readings_device_time
    ON sensor_readings(device_id, recorded_at DESC);

CREATE INDEX IF NOT EXISTS idx_readings_type_time
    ON sensor_readings(sensor_type, recorded_at DESC);

-- Automatic cleanup: delete readings older than 13 months to save space
-- (When self-hosted, remove this and instead compress to daily averages)
CREATE OR REPLACE FUNCTION delete_old_readings()
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    DELETE FROM sensor_readings
    WHERE recorded_at < NOW() - INTERVAL '13 months';
END;
$$;

-- Notification rules
CREATE TABLE IF NOT EXISTS notification_rules (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id   UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
    sensor_type TEXT NOT NULL,
    condition   TEXT NOT NULL,       -- 'below', 'above'
    threshold   FLOAT NOT NULL,
    message     TEXT NOT NULL,
    enabled     BOOLEAN DEFAULT TRUE,
    created_at  TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Seed: example plant monitor device
INSERT INTO devices (name, type, location, config) VALUES
    ('Monstera Monitor', 'plant_monitor', 'Living Room', '{"sleep_interval_minutes": 15, "moisture_threshold_low": 30, "moisture_threshold_high": 80}')
ON CONFLICT DO NOTHING;
