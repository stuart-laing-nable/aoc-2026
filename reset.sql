SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE state = 'active' AND query NOT LIKE '%pg_stat_activity%';

DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
