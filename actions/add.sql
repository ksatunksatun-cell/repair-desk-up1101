WITH locked AS (SELECT order_id FROM repair.orders WHERE order_id=($1::jsonb->>'id')::int AND status IN ('working','accepted') FOR UPDATE), added AS (
 INSERT INTO repair.order_items SELECT order_id,($1::jsonb->>'service')::int,($1::jsonb->>'qty')::int,(SELECT price FROM repair.services WHERE service_id=($1::jsonb->>'service')::int) FROM locked
 ON CONFLICT(order_id,service_id) DO UPDATE SET quantity=repair.order_items.quantity+excluded.quantity RETURNING order_id) SELECT (SELECT to_json(order_id) FROM added) AS result
