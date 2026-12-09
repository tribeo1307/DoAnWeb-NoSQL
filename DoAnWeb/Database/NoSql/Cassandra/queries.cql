-- Run in cqlsh. Replace customer:123 with the SQL account ID used to log in.
SELECT release_version, data_center FROM system.local;
DESCRIBE KEYSPACE doanweb_history;

-- Newest product views within one partition (UTC October 2026).
SELECT occurred_at, product_id, product_name, event_id
FROM doanweb_history.product_views_by_user_month
WHERE actor_id = 'customer:123' AND month_bucket = 202610
LIMIT 20;

-- 18/10/2026 in Vietnam is [17/10 17:00Z, 18/10 17:00Z).
SELECT occurred_at, search_term, result_count
FROM doanweb_history.search_history_by_user_month
WHERE actor_id = 'customer:123' AND month_bucket = 202610
AND occurred_at >= '2026-10-17T17:00:00Z' AND occurred_at < '2026-10-18T17:00:00Z'
LIMIT 20;

-- Query by user, month and action using its dedicated partition.
SELECT occurred_at, product_id, quantity, resource_id
FROM doanweb_history.user_actions_by_type_month
WHERE actor_id = 'customer:123' AND action_type = 'cart_add' AND month_bucket = 202610
LIMIT 20;

-- Vietnam's whole October crosses TWO UTC month partitions.
SELECT occurred_at, action_type, product_id, search_term
FROM doanweb_history.user_actions_by_user_month
WHERE actor_id = 'customer:123' AND month_bucket = 202610
AND occurred_at >= '2026-09-30T17:00:00Z' AND occurred_at < '2026-10-31T17:00:00Z'
LIMIT 20;
SELECT occurred_at, action_type, product_id, search_term
FROM doanweb_history.user_actions_by_user_month
WHERE actor_id = 'customer:123' AND month_bucket = 202609
AND occurred_at >= '2026-09-30T17:00:00Z' AND occurred_at < '2026-10-31T17:00:00Z'
LIMIT 20;

-- Verify the real primary-key layout; the website uses the same access paths.
SELECT column_name, kind, position, clustering_order
FROM system_schema.columns
WHERE keyspace_name = 'doanweb_history' AND table_name = 'user_actions_by_type_month';
