SELECT
    ROW_NUMBER() OVER (ORDER BY reason)::INT AS return_reason_id,
    reason
FROM (
    SELECT DISTINCT reason
    FROM {{ ref('stg_returns')}}
)