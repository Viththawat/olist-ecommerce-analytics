WITH base_orders AS (
    SELECT order_id
    FROM olist_orders oo
    WHERE oo.order_status NOT IN ('canceled', 'unavailable')
),
joined_data AS (
    SELECT 
        ooi.order_id,
        ooi.price,
        COALESCE(pct.product_category_name_english, 'Unknown') AS category_name_en
    FROM base_orders bo
    INNER JOIN olist_order_items ooi ON bo.order_id = ooi.order_id
    LEFT JOIN olist_products op ON ooi.product_id = op.product_id
    LEFT JOIN product_category_name_translation pct ON op.product_category_name = pct.product_category_name
),
category_metrics AS (
    SELECT 
        category_name_en,
        round(SUM(price)::numeric,2) AS total_gmv,
        COUNT(DISTINCT order_id) AS order_count,
        AVG(price) AS avg_item_price
    FROM joined_data
    GROUP BY category_name_en
)
SELECT 
    category_name_en,
    total_gmv,
    order_count,
    ROUND(avg_item_price::numeric, 2) AS avg_item_price,
    RANK() OVER (ORDER BY total_gmv DESC) AS revenue_rank
FROM category_metrics
ORDER BY revenue_rank;