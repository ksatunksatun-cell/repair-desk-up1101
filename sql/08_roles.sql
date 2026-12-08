-- Один раз на кластер, от владельца с CREATEROLE. Параметры подключения описаны в README.
BEGIN;
CREATE ROLE up1101_pastukhov_op LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
CREATE ROLE up1101_pastukhov_ro LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
\ir ../checks/grants.sql
COMMIT;
