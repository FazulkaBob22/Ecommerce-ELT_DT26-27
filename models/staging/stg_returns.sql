SELECT
    return_id,
    item_id,
    NULLIF(TRIM(reason),'') AS reason,
    requested_date,
    refund_amount
FROM {{source('bronze','returns')}}