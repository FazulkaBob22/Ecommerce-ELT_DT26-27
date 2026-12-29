SELECT * FROM {{ref('fact_order_item')}}
WHERE unit_price < 0