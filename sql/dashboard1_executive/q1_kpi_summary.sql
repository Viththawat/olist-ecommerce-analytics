WITH valid_orders AS (
    SELECT o.order_id, o.customer_id
    FROM olist_orders o
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
order_items_agg AS (
    SELECT order_id, SUM(price) AS total_gmv
    FROM olist_order_items
    GROUP BY order_id
),
order_payments_agg AS (
    SELECT order_id, SUM(payment_value) AS total_payment
    FROM olist_order_payments
    GROUP BY order_id
),
active_sellers_cte AS (
    SELECT COUNT(DISTINCT oi.seller_id) AS active_sellers
    FROM olist_order_items oi
    INNER JOIN valid_orders vo ON oi.order_id = vo.order_id
)
SELECT
    ROUND(SUM(oia.total_gmv)::numeric, 2)                                     AS total_gmv,
    ROUND(SUM(opa.total_payment)::numeric, 2)                                  AS total_payment,
    COUNT(DISTINCT vo.order_id)                                                AS order_count,
    ROUND((SUM(opa.total_payment) / COUNT(DISTINCT vo.order_id))::numeric, 2) AS aov,
    COUNT(DISTINCT c.customer_unique_id)                                       AS active_customers,
    (SELECT active_sellers FROM active_sellers_cte)                            AS active_sellers
FROM valid_orders vo
INNER JOIN olist_customers c      ON vo.customer_id = c.customer_id
INNER JOIN order_items_agg oia    ON vo.order_id    = oia.order_id
LEFT JOIN  order_payments_agg opa ON vo.order_id    = opa.order_id;