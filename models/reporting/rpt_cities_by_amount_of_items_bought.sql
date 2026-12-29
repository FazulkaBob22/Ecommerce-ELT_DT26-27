SELECT 
	dc.city,
	COUNT(oi.quantity) AS items_bought,
FROM {{ref('fact_order_item')}} oi
JOIN {{ref('dim_customer')}} dc ON dc.customer_id = oi.customer_id
GROUP BY dc.city