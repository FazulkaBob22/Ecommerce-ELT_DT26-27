SELECT
    product_id,
    NULLIF(TRIM(category),'') AS category,
    NULLIF(TRIM(product_name),'') AS product_name,
    list_price,
    NULLIF(TRIM(seller_city),'') AS seller_city, 
    launched_on
FROM {{source('bronze','products')}}