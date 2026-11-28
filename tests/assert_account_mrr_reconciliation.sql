-- Business rule:
-- Reported active MRR must reconcile with source
-- subscription revenue for each customer account.
-- Flagged revenue must remain separately identifiable.
--
-- Business impact:
-- Incorrect revenue aggregation could overstate
-- customer value and distort financial reporting.
-- Missing flagged amounts could cause analysts to
-- unknowingly include suspicious revenue in KPIs.

WITH expected AS (

    SELECT
        account_id,
        SUM(mrr) AS expected_mrr,
        COUNTIF(mrr = 99999) AS expected_flagged_count,
        SUM(
            CASE
                WHEN mrr = 99999 THEN mrr
                ELSE 0
            END
        ) AS expected_flagged_mrr

    FROM {{ ref('stg_subscriptions') }}

    WHERE status = 'active'

    GROUP BY account_id

)

SELECT
    d.account_id,
    d.active_mrr,
    d.flagged_active_subscriptions,
    d.flagged_active_mrr,
    d.unflagged_active_mrr

FROM {{ ref('dim_account') }} d

LEFT JOIN expected e
    ON d.account_id = e.account_id

WHERE
    d.active_mrr IS DISTINCT FROM
        COALESCE(e.expected_mrr, 0)

    OR d.flagged_active_subscriptions IS DISTINCT FROM
        COALESCE(e.expected_flagged_count, 0)

    OR d.flagged_active_mrr IS DISTINCT FROM
        COALESCE(e.expected_flagged_mrr, 0)

    OR d.active_mrr IS DISTINCT FROM
        (d.flagged_active_mrr + d.unflagged_active_mrr)