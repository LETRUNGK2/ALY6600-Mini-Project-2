WITH source_data AS (

    SELECT *
    FROM {{ source('clouddesk', 'subscriptions') }}

)

SELECT
    CAST(subscription_id AS INT64) AS subscription_id,
    CAST(account_id AS INT64) AS account_id,
    LOWER(TRIM(plan)) AS plan,
    CAST(seats AS INT64) AS seats,
    CAST(mrr AS NUMERIC) AS mrr,
    LOWER(TRIM(status)) AS status,
    CAST(started_at AS DATE) AS started_at,
    CAST(updated_at AS TIMESTAMP) AS updated_at

FROM source_data