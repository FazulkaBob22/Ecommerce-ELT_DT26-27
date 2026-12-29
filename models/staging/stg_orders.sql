SELECT
    order_id,
    customer_id,
    order_date,
    NULLIF(TRIM(channel),'') AS channel,
    NULLIF(TRIM(payment_method),'') AS payment_method,
    COALESCE(NULLIF(TRIM(coupon_code),''), 'none') AS coupon_code,
    NULLIF(TRIM(status),'') AS status,
    delivered       --pridanie delivered lebo chybali
FROM {{source('bronze', 'orders')}}