-- Общий фрагмент для исходной и восстановленной БД, включая database-level ACL.
SELECT current_database() AS db_name \gset
REVOKE ALL ON DATABASE :"db_name" FROM PUBLIC;
REVOKE ALL ON SCHEMA public,repair FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA repair FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA repair FROM PUBLIC;
GRANT CONNECT ON DATABASE :"db_name" TO up1101_pastukhov_op,up1101_pastukhov_ro;
GRANT USAGE ON SCHEMA repair TO up1101_pastukhov_op,up1101_pastukhov_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA repair TO up1101_pastukhov_op,up1101_pastukhov_ro;
GRANT INSERT,UPDATE ON repair.orders,repair.order_items TO up1101_pastukhov_op;
GRANT USAGE ON SEQUENCE repair.orders_order_id_seq TO up1101_pastukhov_op;
