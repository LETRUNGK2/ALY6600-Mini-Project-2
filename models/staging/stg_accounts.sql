WITH source_data AS (

    SELECT *
    FROM {{ source('clouddesk', 'accounts') }}

)

SELECT
    CAST(account_id AS INT64) AS account_id,
    TRIM(company_name) AS company_name,
    industry,
    region,
    CAST(signup_date AS DATE) AS signup_date,
    CAST(updated_at AS TIMESTAMP) AS updated_at

FROM source_data