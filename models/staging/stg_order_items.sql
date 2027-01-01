SELECT
    item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct::INT -- pretypovanie lebo pôvodný ingestion mal discount_pct ako text
FROM {{source('bronze','order_items')}}