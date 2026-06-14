WITH payment_grouped AS (
SELECT payment_type,
ROUND(SUM(payment_value)::NUMERIC,2) AS total_payment_value,
COUNT(DISTINCT(oop.order_id)) AS order_count
FROM olist_order_payments oop
INNER JOIN olist_orders oo ON oop.order_id = oo.order_id
WHERE oo.order_status NOT IN ('canceled', 'unavailable')
GROUP BY payment_type
)
SELECT
payment_type,
ROUND(total_payment_value::NUMERIC, 2) AS total_payment_value,
order_count,
ROUND((total_payment_value / SUM(total_payment_value) OVER() * 100)::NUMERIC, 2) AS payment_share_percentage
FROM payment_grouped;