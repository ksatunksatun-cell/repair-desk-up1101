WITH new_order AS (INSERT INTO repair.orders(device_id,staff_id,due_on)
 VALUES (($1::jsonb->>'device')::int,($1::jsonb->>'master')::int,($1::jsonb->>'due')::date) RETURNING order_id),
 line AS (INSERT INTO repair.order_items SELECT order_id,($1::jsonb->>'service')::int,($1::jsonb->>'qty')::int,
 (SELECT price FROM repair.services WHERE service_id=($1::jsonb->>'service')::int) FROM new_order) SELECT to_json(order_id) AS result FROM new_order
