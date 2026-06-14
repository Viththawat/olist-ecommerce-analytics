WITH items_agg AS (
    SELECT order_id, SUM(price) AS total_item_price
    FROM olist_order_items ooi
    GROUP BY order_id
),
orders_with_year AS (
    SELECT
        order_id,
        EXTRACT(YEAR FROM (oo.order_purchase_timestamp)::timestamp)::int AS year
    FROM olist_orders oo
    WHERE oo.order_status NOT IN ('canceled', 'unavailable')
)
SELECT
    owy.year,
    round(SUM(ia.total_item_price)::numeric,2) AS gmv,
    COUNT(DISTINCT owy.order_id) AS order_count,
    ROUND(
        ((SUM(ia.total_item_price)::numeric - LAG(SUM(ia.total_item_price)::numeric) OVER (ORDER BY owy.year))
        / NULLIF(LAG(SUM(ia.total_item_price)::numeric) OVER (ORDER BY owy.year), 0)) * 100
    , 2) AS yoy_gmv_growth_pct
FROM orders_with_year owy
INNER JOIN items_agg ia ON owy.order_id = ia.order_id
GROUP BY owy.year
ORDER BY owy.year;
