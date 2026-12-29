SELECT
    order_id,
    channel,
    payment_method,
    coupon_code,
    status,
    delivered AS delivered_date
FROM {{ref('stg_orders')}}