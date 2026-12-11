-- =====================================================
-- FodderMap brain.db Draft Schema
-- version 2.1
-- Started: December 8, 2026
-- Completed: 
-- =====================================================
--
-- ********************Summary**************************
-- 
-- Log key project metadata
-- **** project_data 
--
-- Node Tables:
-- **** scans (history nodes) 
-- **** assets (nodes) 
-- **** ips (nodes) 
--
-- Edge Tables:
-- **** ip_mappings (ips to assets / technically a junction)
-- **** relationships (assets to assets)
--
-- Hybrid Node/Edge Tables
-- **** dns_records
-- **** endpoints
--
-- Junction Tables:
-- **** scan_assets (scans to assets)
-- **** scan_ip_mappings (scans to ip mappings)
-- **** scan_relationships (scans to relationships)
--
-- *****************************************************

-- Project metadata stored as key/value pairs.
CREATE TABLE project_data (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);

INSERT INTO project_data (key, value)
VALUES ('schema_version', '2.1');

-- One row per scan. Timestamps are Unix milliseconds (UTC).
CREATE TABLE scans (
    id INTEGER PRIMARY KEY,
    started_at INTEGER NOT NULL CHECK (typeof(started_at) = 'integer'), 
    completed_at INTEGER CHECK (typeof(completed_at) IN ('null', 'integer')),
    status TEXT NOT NULL DEFAULT 'running'
        CHECK (status IN ('running', 'complete', 'failed', 'interrupted')),
    scope_snapshot_id TEXT NOT NULL,
    CHECK (status <> 'running' OR completed_at IS NULL),
    CHECK (status NOT IN ('complete', 'failed') OR completed_at IS NOT NULL)
);

-- Stable resolver identity for each configured DNS viewpoint.
CREATE TABLE resolvers (
    id INTEGER PRIMARY KEY,
    viewpoint TEXT NOT NULL,
    address TEXT NOT NULL,
    port INTEGER NOT NULL DEFAULT 53
        CHECK (typeof(port) = 'integer' AND port BETWEEN 1 AND 65535),
    
    UNIQUE (viewpoint, address, port)
);

-- One inventory row per admitted DNS name.
CREATE TABLE assets (
    id INTEGER PRIMARY KEY,
    asset_name TEXT NOT NULL UNIQUE
        CHECK (
            asset_name <> '' 
            AND asset_name = lower(asset_name) 
            AND substr(asset_name, -1) <> '.'
        )
);

-- Admission and retirement history for each inventory asset.
CREATE TABLE asset_inventory_events (
    id INTEGER PRIMARY KEY,
    asset_id INTEGER NOT NULL REFERENCES assets(id) ON DELETE RESTRICT,
    event_type TEXT NOT NULL CHECK (event_type IN ('admitted', 'retired')),
    occurred_at INTEGER NOT NULL CHECK (typeof(occurred_at) = 'integer')
);

CREATE INDEX idx_asset_inventory_events ON asset_inventory_events (asset_id);

