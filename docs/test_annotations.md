# CloudDesk — Data Quality Tests and Annotations

## Testing overview

The CloudDesk dbt pipeline implements 22 data quality tests covering uniqueness, mandatory fields, accepted values, referential integrity and custom business rules. Tests are distributed across staging models, analytical marts and the subscription snapshot to protect critical points in the transformation pipeline.

## 1. Staging tests

| Model | Test | Business justification and downstream consequence |
|---|---|---|
| stg_accounts | Unique account_id | Duplicate accounts would violate the intended grain of dim_account and multiply support tickets when the fact and dimension are joined. |
| stg_accounts | Not null account_id | Missing account identifiers would prevent subscriptions, users and support tickets from being attributed to the correct customer. |
| stg_subscriptions | Unique subscription_id | Duplicate subscriptions would inflate active MRR, subscription counts and licensed seats in int_account_summary. |
| stg_subscriptions | Not null subscription_id | Missing subscription identifiers would prevent reliable identification of individual subscriptions in the SCD Type 2 snapshot. |
| stg_subscriptions | Not null updated_at | Missing update timestamps would compromise the timestamp-based snapshot's ability to detect and preserve subscription changes. |
| stg_subscriptions | Accepted status values | Unexpected subscription statuses could exclude valid subscriptions from active revenue calculations and understate customer value in dim_account. |
| stg_subscriptions | Account relationship | Subscriptions without matching accounts would be excluded from account-level revenue and seat reporting. |
| stg_users | Unique user_id | Duplicate user identifiers would overstate registered user counts and potentially administrator counts in dim_account. |
| stg_users | Unique email | Duplicate email identities could indicate multiple records for the same platform user, overstating distinct user adoption if email represents a unique identity. |
| stg_users | Accepted role values | Unexpected roles could prevent administrators from being counted correctly in int_account_summary. |
| stg_users | Account relationship | Users without matching accounts would be excluded from customer-level user metrics. |
| stg_tickets | Accepted priority values | Inconsistent priority categories would fragment ticket urgency reporting and distort support workload analysis. |
| stg_tickets | Accepted status values | Unexpected ticket statuses could cause tickets to be omitted from completion and open-ticket indicators, producing inaccurate completion rates. |

## 2. Mart tests

| Model | Test | Business justification and downstream consequence |
|---|---|---|
| dim_account | Unique account_id | Duplicate dimension records would multiply fact records during customer-level and industry-level ticket reporting. |
| dim_account | Not null account_id | Missing dimension keys would prevent reliable joins between customer profiles and support tickets. |
| fct_tickets | Unique ticket_id | Duplicate tickets would inflate support volume and potentially distort average resolution time and completion rates. |
| fct_tickets | Not null ticket_id | Missing identifiers would prevent individual support requests from being tracked and investigated reliably. |
| fct_tickets | Not null account_id | Missing account identifiers would prevent support performance from being attributed to customer accounts. |
| fct_tickets | Account relationship | Tickets without matching dimension records would disappear from inner-join reports, understating ticket volumes by industry or region. |

## 3. Custom SQL tests

### 3.1 Valid ticket resolution

**Test:** assert_valid_ticket_resolution

Completed tickets must have a closing timestamp, open tickets must not have a closing timestamp, and closing times must not precede opening times.

Missing opening timestamps and invalid status nulls are also identified.

If this test fails, negative or missing resolution times could distort average support resolution time and compromise the interpretation of completion metrics.

Open tickets legitimately have null closing timestamps. Therefore, applying an unconditional not-null test to closed_at would incorrectly classify valid records as data defects.

### 3.2 Subscription snapshot integrity

**Test:** assert_one_current_subscription

Every subscription represented in the snapshot must have exactly one current version under the configured snapshot design.

Multiple current versions could double-count subscription revenue and licensed seats in historical reporting. A missing current version would prevent analysts from identifying the latest recorded subscription state.

### 3.3 Account MRR reconciliation

**Test:** assert_account_mrr_reconciliation

Reported account-level active MRR must reconcile with active subscription records. Flagged subscription counts and flagged revenue must also match the underlying staging data.

Reported MRR must equal flagged MRR plus unflagged MRR.

Failure would indicate incorrect aggregation or inconsistent handling of anomalous revenue, potentially overstating customer value and distorting financial reporting.

## 4. Revenue data quality investigation

The subscription dataset contains 17 subscriptions with an MRR value of 99,999, including 13 active subscriptions.

| Metric | Result |
|---|---:|
| Reported active MRR | 1,362,542 |
| Flagged active MRR | 1,299,987 |
| Unflagged active MRR | 62,555 |
| Percentage of active MRR flagged | 95.41% |

The pipeline preserves all original subscription values while separately identifying suspicious revenue. The observed value of 99,999 is used as a provisional anomaly indicator rather than a confirmed business pricing limit.

No source revenue values are deleted or arbitrarily replaced. Further business validation is required before the flagged revenue can be considered reliable. Unflagged revenue is not independently certified as correct.

## 5. Test execution results

| Test category | Passed |
|---|---:|
| Unique | 6 |
| Not null | 6 |
| Accepted values | 4 |
| Relationships | 3 |
| Custom SQL | 3 |
| Total | 22 |

The final test execution completed successfully with 22 passed tests, zero warnings and zero errors.

These results confirm that the pipeline satisfies the implemented validation rules. They do not establish that every source value is accurate or that all possible data quality issues have been identified.
