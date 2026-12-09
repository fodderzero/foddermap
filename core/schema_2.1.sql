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

