-- Одинаковые предикаты и ORDER BY для обоих замеров. Полный вывод строк контролирует эквивалентность.
ANALYZE repair.orders;
\set b1 'SELECT order_id,received_on,status FROM repair.orders WHERE received_on=DATE ''2023-01-15'' AND status IN (''accepted'',''working'') ORDER BY received_on,order_id'
\set b2 'SELECT order_id,received_on,status FROM repair.orders WHERE staff_id=2 AND received_on BETWEEN DATE ''2023-02-01'' AND DATE ''2023-02-03'' ORDER BY received_on,order_id'
\echo B1 / активные приёмы за день
EXPLAIN (ANALYZE, BUFFERS) :b1;
:b1;
\echo B2 / заказы сотрудника за три дня
EXPLAIN (ANALYZE, BUFFERS) :b2;
:b2;
