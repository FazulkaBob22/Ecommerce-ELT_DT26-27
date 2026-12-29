SELECT * FROM {{ref('dim_customer')}}
WHERE is_prime NOT IN(0,1)