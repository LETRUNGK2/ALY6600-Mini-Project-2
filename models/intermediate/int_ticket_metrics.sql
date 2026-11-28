WITH tickets AS (

    SELECT *
    FROM {{ ref('stg_tickets') }}

)

SELECT
    *,
    DATE(opened_at) AS opened_date,
    TIMESTAMP_DIFF(closed_at, opened_at, SECOND)
        / 3600.0 AS resolution_hours,
    CASE
        WHEN status IN ('closed', 'resolved') THEN 1
        ELSE 0
    END AS is_completed,

    CASE
        WHEN status = 'open' THEN 1
        ELSE 0
    END AS is_open

FROM tickets