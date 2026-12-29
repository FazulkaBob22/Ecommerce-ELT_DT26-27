SELECT
    DATE_TRUNC('month', d.order_date) AS order_month,
    COUNT(*) AS order_amount
FROM {{ ref('fact_order_item')}} foi
JOIN {{ref ('dim_date')}} d ON d.date_id = foi.date_id
GROUP BY DATE_TRUNC('month', d.order_date)