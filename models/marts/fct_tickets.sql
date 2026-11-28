SELECT
    ticket_id,
    account_id,
    opened_at,
    closed_at,
    opened_date,
    priority,
    category,
    status,
    resolution_hours,
    is_completed,
    is_open,
    updated_at

FROM {{ ref('int_ticket_metrics') }}