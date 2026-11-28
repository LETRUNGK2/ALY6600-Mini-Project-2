-- Business rule:
-- Each subscription in the snapshot must have
-- exactly one current historical version.
--
-- Business impact:
-- Multiple current versions could double-count
-- subscriptions and recurring revenue in reporting.
-- No current version would prevent identification
-- of the latest subscription state.

SELECT
    subscription_id,
    COUNTIF(dbt_valid_to IS NULL) AS current_versions

FROM {{ ref('snap_subscriptions') }}

GROUP BY subscription_id

HAVING COUNTIF(dbt_valid_to IS NULL) != 1