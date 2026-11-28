WITH accounts AS (

    SELECT *
    FROM {{ ref('stg_accounts') }}

),

subscription_summary AS (

    SELECT
        account_id,
        COUNT(*) AS total_subscriptions,
        COUNTIF(status = 'active') AS active_subscriptions,

        SUM(
            CASE
                WHEN status = 'active' THEN mrr
                ELSE 0
            END
        ) AS active_mrr,

        SUM(
            CASE
                WHEN status = 'active' THEN seats
                ELSE 0
            END
        ) AS active_seats,

        COUNTIF(
            status = 'active' AND mrr = 99999
        ) AS flagged_active_subscriptions,

        SUM(
            CASE
                WHEN status = 'active' AND mrr = 99999
                THEN mrr
                ELSE 0
            END
        ) AS flagged_active_mrr,

        SUM(
            CASE
                WHEN status = 'active' AND mrr != 99999
                THEN mrr
                ELSE 0
            END
        ) AS unflagged_active_mrr

    FROM {{ ref('stg_subscriptions') }}
    GROUP BY account_id

),

user_summary AS (

    SELECT
        account_id,
        COUNT(*) AS total_users,
        COUNTIF(role = 'admin') AS total_admins

    FROM {{ ref('stg_users') }}
    GROUP BY account_id

),

final AS (

    SELECT
        a.*,
        COALESCE(s.total_subscriptions, 0) AS total_subscriptions,
        COALESCE(s.active_subscriptions, 0) AS active_subscriptions,
        COALESCE(s.active_mrr, 0) AS active_mrr,
        COALESCE(s.active_seats, 0) AS active_seats,
        COALESCE(s.flagged_active_subscriptions, 0) AS flagged_active_subscriptions,
        COALESCE(s.flagged_active_mrr, 0) AS flagged_active_mrr,
        COALESCE(s.unflagged_active_mrr, 0) AS unflagged_active_mrr,
        COALESCE(u.total_users, 0) AS total_users,
        COALESCE(u.total_admins, 0) AS total_admins

    FROM accounts a

    LEFT JOIN subscription_summary s
        ON a.account_id = s.account_id

    LEFT JOIN user_summary u
        ON a.account_id = u.account_id

)

SELECT *
FROM final