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

SELECT
    foi.item_id,
    do.order_id,
    dp.product_id,
    dd.date_id,
    dc.customer_id,
    drr.return_reason_id,
    foi.quantity,
    foi.unit_price,
    foi.discount_pct,
    COUNT(r.return_id) OVER(
        PARTITION BY drr.return_reason_id
    )::INT AS return_count,
    SUM(r.refund_amount) OVER(
        PARTITION BY drr.return_reason_id
    )::DECIMAL(10,2) AS return_total
FROM {{ref('stg_order_items')}} foi
JOIN {{ref('dim_order')}} do ON foi.order_id = do.order_id
JOIN {{ref('dim_product')}} dp ON foi.product_id = dp.product_id
JOIN {{ref('dim_date')}} dd ON foi.date_id = dd.date_id
JOIN {{ref('dim_customer')}} dc ON foi.customer_id = dc.customer_id
JOIN {{ref('dim_return_reason')}} drr ON foi.return_reason_id = drr.return_reason_id
--niesom si isty ako si myslel ze sa ma toto spravit ale ak to chapem spravne tak tie return count su refund amount takze musim ig nacitat aj stg_returns?? zrejme treba prepisat
JOIN{{ref('stg_returns')}} r ON foi.item_id = r.item_id