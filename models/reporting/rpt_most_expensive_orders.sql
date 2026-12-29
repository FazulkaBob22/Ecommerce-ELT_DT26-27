SELECT 
	dc.city,
	oi.quantity * oi.unit_price AS whole_order
FROM {{ref('fact_order_item')}} oi
JOIN {{ref('dim_customer')}} dc ON dc.customer_id = oi.customer_id
ORDER BY oi.quantity * oi.unit_price
LIMIT 7