SELECT
    item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    TRIM(discount_pct)::INT AS discount_pct
FROM {{source('bronze','order_items')}}