-- Business rule:
-- Completed tickets must have a closing timestamp.
-- Open tickets must not have a closing timestamp.
-- Closing time cannot precede opening time.
--
-- Business impact:
-- Violations would distort average resolution time,
-- completion rates and support performance reporting
-- in fct_tickets.

SELECT
    ticket_id,
    status,
    opened_at,
    closed_at,
    resolution_hours

FROM {{ ref('fct_tickets') }}

WHERE
    opened_at IS NULL

    OR status IS NULL

    OR (
        status IN ('closed', 'resolved')
        AND closed_at IS NULL
    )

    OR (
        status = 'open'
        AND closed_at IS NOT NULL
    )

    OR closed_at < opened_at