SELECT * FROM {{ref('dim_customer')}}
WHERE email NOT LIKE '%@%.%'