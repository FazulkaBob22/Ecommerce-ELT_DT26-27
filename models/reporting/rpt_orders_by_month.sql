SELECT
    DATE_TRUNC('month', d.order_date)::DATE AS order_month,
    COUNT(DISTINCT foi.order_id) AS order_amount
FROM {{ ref('fact_order_item')}} foi
JOIN {{ref ('dim_date')}} d ON d.date_id = foi.date_id
GROUP BY 1
ORDER BY 1