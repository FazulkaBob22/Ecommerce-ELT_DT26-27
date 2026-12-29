SELECT 
    p.category,
    foi.return_count
FROM {{ref('fact_order_item')}} foi
JOIN {{ref('dim_product')}} p ON p.product_id = foi.product_id
GROUP BY p.category
ORDER BY foi.return_count
LIMIT 5