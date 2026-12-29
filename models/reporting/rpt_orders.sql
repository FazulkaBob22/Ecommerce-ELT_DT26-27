SELECT 
	dc.full_name,
	dc.city,
	dc.state,
	oi.order_id,
	oi.quantity * oi.unit_price AS whole_order,
FROM {{ref('fact_order_item')}} oi
JOIN {{ref('dim_customer')}} dc ON dc.customer_id = oi.customer_id
ORDER BY whole_order
LIMIT 7