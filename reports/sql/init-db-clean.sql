-- TADAOL Platform - PostgreSQL Initialization Script (Clean Version)
-- This script runs automatically when PostgreSQL container starts
-- It sets up database structure and initial configuration using postgres user

-- ============================================
-- 1. CREATE EXTENSIONS
-- ============================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";

-- ============================================
-- 2. CREATE APPLICATION USER
-- ============================================

-- Create the application user if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'tadaol_user') THEN
        CREATE ROLE tadaol_user WITH LOGIN PASSWORD '12345';
    END IF;
END
$$;

-- ============================================
-- 3. CREATE SCHEMAS
-- ============================================

-- Main application schema
CREATE SCHEMA IF NOT EXISTS public;
GRANT ALL PRIVILEGES ON SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON SCHEMA public TO tadaol_user;

-- Audit schema for audit logs
CREATE SCHEMA IF NOT EXISTS audit;
GRANT ALL PRIVILEGES ON SCHEMA audit TO postgres;
GRANT ALL PRIVILEGES ON SCHEMA audit TO tadaol_user;

-- ============================================
-- 4. CONFIGURE USER PERMISSIONS
-- ============================================

-- Make sure user has proper permissions
ALTER ROLE tadaol_user SET search_path TO public, audit;

-- Grant connection permission
GRANT CONNECT ON DATABASE tadaol_db TO tadaol_user;
GRANT ALL PRIVILEGES ON DATABASE tadaol_db TO tadaol_user;

-- ============================================
-- 5. INITIALIZE DATABASE PARAMETERS
-- ============================================

-- Set timezone to UTC
ALTER ROLE tadaol_user SET timezone TO 'UTC';
ALTER ROLE postgres SET timezone TO 'UTC';

-- Set application name for identification
ALTER ROLE tadaol_user SET application_name TO 'tadaol-api';

-- Configure connection parameters
ALTER ROLE tadaol_user SET idle_in_transaction_session_timeout TO '30min';
ALTER ROLE tadaol_user SET statement_timeout TO '30s';

-- ============================================
-- 6. CREATE INITIAL TABLES (if not exists)
-- ============================================

-- Note: Actual table creation is handled by Entity Framework Core migrations
-- This script prepares database for those migrations

CREATE TABLE IF NOT EXISTS public.__EFMigrationsHistory (
    MigrationId character varying(150) NOT NULL,
    ProductVersion character varying(32) NOT NULL,
    PRIMARY KEY (MigrationId)
);

-- ============================================
-- 7. CREATE AUDIT SCHEMA TABLES
-- ============================================

CREATE TABLE IF NOT EXISTS audit.logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    level TEXT NOT NULL,
    logger TEXT NOT NULL,
    message TEXT NOT NULL,
    exception TEXT,
    properties JSONB
);

CREATE INDEX IF NOT EXISTS idx_audit_logs_timestamp ON audit.logs(timestamp);
CREATE INDEX IF NOT EXISTS idx_audit_logs_level ON audit.logs(level);
CREATE INDEX IF NOT EXISTS idx_audit_logs_logger ON audit.logs(logger);

-- ============================================
-- 8. GRANT PERMISSIONS
-- ============================================

-- Grant table permissions
GRANT USAGE ON SCHEMA public TO tadaol_user;
GRANT USAGE ON SCHEMA audit TO tadaol_user;

GRANT CREATE ON SCHEMA public TO tadaol_user;
GRANT CREATE ON SCHEMA audit TO tadaol_user;

-- Grant sequence permissions (for auto-increment IDs)
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO tadaol_user;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA audit TO tadaol_user;

-- Set default privileges for future tables
ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO tadaol_user;
ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA public
    GRANT USAGE, SELECT ON SEQUENCES TO tadaol_user;

ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA audit
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO tadaol_user;
ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA audit
    GRANT USAGE, SELECT ON SEQUENCES TO tadaol_user;

-- ============================================
-- 9. CREATE VIEWS FOR MONITORING
-- ============================================

-- View for database size
CREATE OR REPLACE VIEW public.database_size AS
SELECT
    datname,
    pg_size_pretty(pg_database_size(datname)) AS size
FROM pg_database
WHERE datname = 'tadaol_db';

-- View for table sizes
CREATE OR REPLACE VIEW public.table_sizes AS
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- ============================================
-- 10. LOG INITIALIZATION
-- ============================================

INSERT INTO audit.logs (level, logger, message, properties)
VALUES (
    'Information',
    'PostgreSQL.Init',
    'TADAOL Platform database initialized successfully',
    jsonb_build_object(
        'database', 'tadaol_db',
        'timestamp', CURRENT_TIMESTAMP,
        'version', '1.0.0',
        'user', 'tadaol_user',
        'schemas', ARRAY['public', 'audit']
    )
);

-- ============================================
-- 11. VERIFY SETUP
-- ============================================

-- Print initialization messages
DO $$
BEGIN
    RAISE NOTICE '════════════════════════════════════════';
    RAISE NOTICE '✓ TADAOL Database Initialization Complete';
    RAISE NOTICE '════════════════════════════════════════';
    RAISE NOTICE 'Database: tadaol_db';
    RAISE NOTICE 'User: tadaol_user';
    RAISE NOTICE 'Schemas: public, audit';
    RAISE NOTICE 'Extensions: uuid-ossp, pgcrypto, pg_stat_statements';
    RAISE NOTICE 'Timezone: UTC';
    RAISE NOTICE '════════════════════════════════════════';
    RAISE NOTICE 'Ready for EF Core migrations';
    RAISE NOTICE '════════════════════════════════════════';
END $$;
