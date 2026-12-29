SELECT 
    p.category,
    SUM(foi.return_count) AS return_count
FROM {{ref('fact_order_item')}} foi
JOIN {{ref('dim_product')}} p ON p.product_id = foi.product_id
GROUP BY p.category
ORDER BY return_count DESC
LIMIT 5