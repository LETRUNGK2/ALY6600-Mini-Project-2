WITH source_data AS (

    SELECT *
    FROM {{ source('clouddesk', 'users') }}

)

SELECT
    CAST(user_id AS INT64) AS user_id,
    CAST(account_id AS INT64) AS account_id,
    LOWER(TRIM(email)) AS email,
    LOWER(TRIM(role)) AS role,
    CAST(created_at AS DATE) AS created_at,
    CAST(last_login AS DATE) AS last_login,
    CAST(updated_at AS TIMESTAMP) AS updated_at

FROM source_data