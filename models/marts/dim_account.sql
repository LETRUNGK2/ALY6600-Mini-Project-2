SELECT
    account_id,
    company_name,
    industry,
    region,
    signup_date,
    total_subscriptions,
    active_subscriptions,
    active_mrr,
    active_seats,
    flagged_active_subscriptions,
    flagged_active_mrr,
    unflagged_active_mrr,
    total_users,
    total_admins,
    updated_at

FROM {{ ref('int_account_summary') }}