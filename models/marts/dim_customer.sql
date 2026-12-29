SELECT
    customer_id,
    full_name,
    email,
    city,
    state,
    city_tier,
    signup_date,
    is_prime
FROM {{ref('stg_customers')}}