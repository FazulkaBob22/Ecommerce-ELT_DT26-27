SELECT
    c.full_name AS name,
    ROUND(SUM(foi.unit_price * foi.quantity * (1 - foi.discount_pct / 100.0)), 2) AS amount_spent
FROM {{ref('fact_order_item')}} foi
JOIN {{ref('dim_customer')}} c ON c.customer_id = foi.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY amount_spent DESC
LIMIT 7