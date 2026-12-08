WITH changed AS (UPDATE repair.orders SET status=CASE status WHEN 'accepted' THEN 'working' ELSE 'done' END,finished_on=CASE WHEN status='working' THEN CURRENT_DATE END
 WHERE order_id=($1::jsonb->>'id')::int AND status=($1::jsonb->>'before') AND status IN ('accepted','working') RETURNING order_id) SELECT (SELECT to_json(order_id) FROM changed) AS result
