-- Terminate active connections
SELECT pg_terminate_backend(pid) FROM pg_stat_activity 
WHERE datname = 'tadaol_db' AND pid != pg_backend_pid();

-- Drop and recreate database
DROP DATABASE IF EXISTS tadaol_db;
CREATE DATABASE tadaol_db OWNER postgres;
