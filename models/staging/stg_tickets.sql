WITH source_data AS (

    SELECT *
    FROM {{ source('clouddesk', 'tickets') }}

)

SELECT
    CAST(ticket_id AS INT64) AS ticket_id,
    CAST(account_id AS INT64) AS account_id,
    CAST(opened_at AS TIMESTAMP) AS opened_at,
    CAST(closed_at AS TIMESTAMP) AS closed_at,
    LOWER(TRIM(priority)) AS priority,
    LOWER(TRIM(category)) AS category,
    LOWER(TRIM(status)) AS status,
    CAST(updated_at AS TIMESTAMP) AS updated_at

FROM source_data