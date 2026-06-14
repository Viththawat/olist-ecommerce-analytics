WITH items_agg AS (
    SELECT order_id, SUM(price) AS total_item_price
    FROM olist_order_items ooi
    GROUP BY order_id
),
orders_with_quarter AS (
    SELECT 
        order_id, 
        EXTRACT(YEAR FROM (oo.order_purchase_timestamp)::timestamp)::int AS year,
        EXTRACT(QUARTER FROM (oo.order_purchase_timestamp)::timestamp)::int AS quarter,
        CONCAT(
            EXTRACT(YEAR FROM (oo.order_purchase_timestamp)::timestamp), 
            '-Q', 
            EXTRACT(QUARTER FROM (oo.order_purchase_timestamp)::timestamp)
        ) AS year_quarter
    FROM olist_orders oo
    WHERE oo.order_status NOT IN ('canceled', 'unavailable')
)
SELECT 
    owq.year,
    owq.quarter,
    owq.year_quarter,
    round(SUM(ia.total_item_price)::numeric,2) AS gmv,
    COUNT(DISTINCT owq.order_id) AS order_count
FROM orders_with_quarter owq
INNER JOIN items_agg ia ON owq.order_id = ia.order_id
GROUP BY owq.year, owq.quarter, owq.year_quarter
ORDER BY owq.year, owq.quarter;