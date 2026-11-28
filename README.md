# CloudDesk — Mini Project 2

**Course:** ALY6600 — Data Warehouse

## Project overview

CloudDesk is a B2B SaaS company that manages customer accounts, subscriptions, platform users and support tickets.

This project implements a layered dbt ELT pipeline using Google BigQuery to transform raw operational data into tested, documented and business-ready analytical marts.

## Technology stack

- Python 3.12.10
- dbt Core 1.12.7
- dbt BigQuery 1.12.4
- Google BigQuery
- Visual Studio Code
- GitHub

## Source data

| Source table | Records | Grain |
|---|---:|---|
| accounts | 60 | One row per customer account |
| subscriptions | 70 | One row per subscription |
| users | 301 | One row per user |
| tickets | 600 | One row per support ticket |

## Pipeline architecture

The pipeline follows a three-layer architecture.

### Staging layer

- stg_accounts
- stg_subscriptions
- stg_users
- stg_tickets

Staging models standardize data types and text values while preserving the original source grain. All raw tables are accessed through the dbt source function.

### Intermediate layer

- int_account_summary
- int_ticket_metrics

The intermediate layer performs business calculations, aggregation and joins. Subscription and user records are aggregated separately before joining with accounts to prevent record multiplication.

### Marts layer

- dim_account: 60 customer account records.
- fct_tickets: 600 support ticket records.

Both marts are materialized as physical BigQuery tables. All upstream model dependencies are defined through the dbt ref function.

### Subscription snapshot

The snap_subscriptions snapshot implements Slowly Changing Dimension Type 2 using the timestamp strategy.

The subscription_id column serves as the unique key, while updated_at is used to detect changes. Historical versions of subscription attributes can be retained rather than overwritten.

The initial snapshot contains 70 current subscription records. A second execution against unchanged data completed without inserting additional versions.

## Data quality

The pipeline implements 22 data tests across five test categories:

- Unique
- Not null
- Accepted values
- Relationships
- Custom SQL business rules

Detailed test explanations and downstream business consequences are documented in [Test Annotations](docs/test_annotations.md).

Suspicious subscription revenue values are preserved and reported separately to ensure transparency without arbitrarily modifying source records.

## Business results

| Metric | Result |
|---|---:|
| Customer accounts | 60 |
| Registered users | 301 |
| Total subscriptions | 70 |
| Active subscriptions | 58 |
| Total support tickets | 600 |
| Completed tickets | 430 |
| Open tickets | 170 |
| Ticket completion rate | 71.67% |
| Average resolution time | 117.20 hours |
| Reported active MRR | 1,362,542 |
| Flagged active MRR | 1,299,987 |
| Unflagged active MRR | 62,555 |

## Execution instructions

Configure a BigQuery connection profile named clouddesk_dbt using OAuth authentication. Load the four source tables into the clouddesk_raw dataset and configure the target dataset as clouddesk_analytics.

Execute the following commands in the project directory:

```bash
dbt debug
dbt run
dbt snapshot
dbt test
dbt docs generate
dbt docs serve
```

## Execution results

| Command | Passed | Warnings | Errors |
|---|---:|---:|---:|
| dbt run | 8 | 0 | 0 |
| dbt snapshot | 1 | 0 | 0 |
| dbt test | 22 | 0 | 0 |

## Limitations

The snapshot records changes observed after its initial execution and does not reconstruct historical subscription changes that were not captured.

The timestamp strategy assumes the source system reliably updates updated_at whenever relevant subscription attributes change.

The MRR anomaly indicator is based on an observed suspicious value and requires further business confirmation before flagged revenue can be treated as reliable.

## Conclusion

The CloudDesk project demonstrates a complete dbt transformation workflow, including layered modeling, dimensional marts, historical change tracking, data quality testing and documentation.
