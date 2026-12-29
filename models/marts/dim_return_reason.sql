SELECT
    return_id AS return_reason_id,
    reason
FROM {{ref('stg_returns')}}