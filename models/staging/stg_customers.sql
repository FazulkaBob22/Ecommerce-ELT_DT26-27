SELECT
    customer_id,
    NULLIF(TRIM(full_name),'') AS full_name,
    NULLIF(TRIM(email),'') AS email,
    NULLIF(TRIM(city),'') AS city,
    NULLIF(TRIM(state),'') AS state,
    city_tier   --zmena
    signup_date,
    is_prime
FROM {{source('bronze','customers')}}