SELECT
    c.full_name AS name,
    foi.unit_price * foi.quantity AS amount_spent
FROM {{ref('fact_order_item')}} foi
JOIN {{ref('dim_customer')}} c ON c.customer_id = foi.customer_id
GROUP BY name
ORDER BY amount_spent DESC
LIMIT 7