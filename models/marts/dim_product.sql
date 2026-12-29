SELECT
    product_id,
    category,
    product_name,
    list_price,
    seller_city,
    launched_on
FROM {{ref('stg_products')}}