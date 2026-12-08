-- Детерминированная опись: структура, ограничения, индексы, строки и состояние identity.
\pset format unaligned
\pset tuples_only on
SELECT table_name,column_name,data_type,is_nullable,coalesce(column_default,'-'),is_identity
FROM information_schema.columns WHERE table_schema='repair' ORDER BY table_name,ordinal_position;
SELECT conrelid::regclass,conname,pg_get_constraintdef(oid) FROM pg_constraint
WHERE connamespace='repair'::regnamespace ORDER BY 1::text,conname;
SELECT tablename,indexname,indexdef FROM pg_indexes WHERE schemaname='repair' ORDER BY indexname;
SELECT format('SELECT %L,count(*),md5(string_agg(to_jsonb(t)::text,chr(10) ORDER BY to_jsonb(t)::text COLLATE "C")) FROM repair.%I t',tablename,tablename)
FROM pg_tables WHERE schemaname='repair' ORDER BY tablename \gexec
SELECT format('SELECT %L,last_value,is_called FROM repair.%I', sequencename,sequencename)
FROM pg_sequences WHERE schemaname='repair' ORDER BY sequencename \gexec
