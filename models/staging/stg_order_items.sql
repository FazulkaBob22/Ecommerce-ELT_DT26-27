SELECT
    item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct 
FROM {{source('bronze','order_items')}}