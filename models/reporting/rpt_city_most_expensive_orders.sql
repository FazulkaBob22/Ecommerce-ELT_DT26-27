SELECT
	oi.order_id,
	dc.city,
	ROUND(SUM(oi.quantity * oi.unit_price),2) AS whole_order
FROM {{ref('fact_order_item')}} oi
JOIN {{ref('dim_customer')}} dc ON dc.customer_id = oi.customer_id
GROUP BY oi.order_id, dc.city
ORDER BY whole_order DESC
LIMIT 7