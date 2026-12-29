SELECT
     ROW_NUMBER() OVER(ORDER BY order_date)::INT AS date_id,
     order_date,
     EXTRACT(DAY FROM order_date)::INT AS day,
     EXTRACT(MONTH FROM order_date)::INT AS month,
     EXTRACT(YEAR FROM order_date)::INT AS year,
     EXTRACT(ISODOW FROM order_date)::INT AS day_of_week,
     TO_CHAR(order_date,'Day')::VARCHAR(20) AS day_name,
     EXTRACT(WEEK FROM order_date)::INT AS week,
     TO_CHAR(order_date,'Month')::VARCHAR(20) AS month_name,
     EXTRACT(QUARTER FROM order_date)::INT AS quarter
FROM {{ref('stg_orders')}}