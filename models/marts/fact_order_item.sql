{{
    config(
        indexes=[
            {'columns':['order_id']},
            {'columns':['product_id']},
            {'columns':['date_id']},
            {'columns':['customer_id']},
            {'columns':['return_reason_id']},
        ]
    )
}}
WITH r AS (
    SELECT
        item_id,
        reason,
        COUNT(*) OVER (PARTITION BY item_id) AS return_count,
        SUM(refund_amount) OVER (PARTITION BY item_id) AS return_total,
        ROW_NUMBER() OVER (PARTITION BY item_id ORDER BY requested_date DESC, return_id DESC) AS rn
    FROM {{ ref('stg_returns') }}
)
SELECT
    oi.item_id,
    oi.order_id,
    oi.product_id,
    dd.date_id,
    o.customer_id,
    drr.return_reason_id,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    COALESCE(r.return_count, 0)::INT AS return_count,
    COALESCE(r.return_total, 0)::DECIMAL(10,2) AS refund_total
FROM {{ref('stg_order_items')}} oi
JOIN {{ref('stg_orders')}} o ON o.order_id = oi.order_id
JOIN {{ref('dim_date')}} dd ON dd.order_date = o.order_date
LEFT JOIN r ON r.item_id = oi.item_id AND r.rn = 1
LEFT JOIN {{ ref('dim_return_reason') }} drr ON drr.reason = r.reason