-- rpt_categories_by_return_count
SELECT category, return_count
FROM dbt_reporting.rpt_categories_by_return_count

-- rpt_cities_by_amount_of_items_bought
SELECT city, items_bought
FROM dbt_reporting.rpt_cities_by_amount_of_items_bought
LIMIT 10

-- rpt_customers_by_amount_spent
SELECT name, amount_spent
FROM dbt_reporting.rpt_customers_by_amount_spent

-- rpt_city_most_expensive_orders
SELECT city, whole_order
FROM dbt_reporting.rpt_city_most_expensive_orders


-- rpt_orders_by_month
SELECT order_month, order_amount
FROM dbt_reporting.rpt_orders_by_month
ORDER BY order_month ASC