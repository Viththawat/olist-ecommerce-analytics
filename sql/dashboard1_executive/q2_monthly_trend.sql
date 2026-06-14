WITH items_agg AS (
SELECT order_id, SUM(price) AS total_item_price
FROM olist_order_items ooi
GROUP BY order_id
),
payments_agg AS(
SELECT order_id, SUM(payment_value) AS total_payment_per_order
FROM olist_order_payments oop
GROUP BY order_id
),
orders_with_month AS(
SELECT order_id, DATE_TRUNC('month',(oo.order_purchase_timestamp)::TIMESTAMP) AS year_month
FROM olist_orders oo
WHERE oo.order_status NOT IN ('canceled', 'unavailable')
)
SELECT owm.year_month,
ROUND(SUM(ia.total_item_price)::NUMERIC,2) AS gmv,
ROUND(SUM(pa.total_payment_per_order)::NUMERIC,2) AS total_payment,
COUNT(DISTINCT owm.order_id) AS order_count,
ROUND(
        ((SUM(ia.total_item_price)::NUMERIC - LAG(SUM(ia.total_item_price)::NUMERIC) OVER (ORDER BY owm.year_month))
        / NULLIF(LAG(SUM(ia.total_item_price)::NUMERIC) OVER (ORDER BY owm.year_month), 0)) * 100
    , 2) AS mom_gmv_growth_pct,
    ROUND(
        ((COUNT(DISTINCT owm.order_id)::NUMERIC - LAG(COUNT(DISTINCT owm.order_id)::NUMERIC) OVER (ORDER BY owm.year_month))
        / NULLIF(LAG(COUNT(DISTINCT owm.order_id)::NUMERIC) OVER (ORDER BY owm.year_month), 0)) * 100
    , 2) AS mom_order_growth_pct
FROM orders_with_month owm
INNER JOIN items_agg ia ON owm.order_id = ia.order_id
LEFT JOIN payments_agg pa ON owm.order_id = pa.order_id
GROUP BY owm.year_month
ORDER BY owm.year_month;