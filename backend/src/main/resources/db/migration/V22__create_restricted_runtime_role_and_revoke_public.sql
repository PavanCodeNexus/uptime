-- V22: Create restricted non-superuser, NOBYPASSRLS runtime role and revoke public/anon PostgREST grants.
-- Migration role (postgres) remains separate for Flyway schema changes.

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'uptime_app_runtime') THEN
        CREATE ROLE uptime_app_runtime WITH
            NOLOGIN
            NOSUPERUSER
            NOCREATEDB
            NOCREATEROLE
            NOREPLICATION
            NOBYPASSRLS;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO uptime_app_runtime;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO uptime_app_runtime;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO uptime_app_runtime;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO uptime_app_runtime;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT USAGE, SELECT ON SEQUENCES TO uptime_app_runtime;

-- Lock down direct PostgREST access from anon and authenticated roles
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;
