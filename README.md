# SaaS Subscription Billing in SQL

A small MySQL database for a fictional subscription business, with the queries a billing or support team would use: recurring revenue, churn, unpaid invoices and revenue per customer.

The data is invented: 400 customers, 412 subscriptions, 3,079 invoices and 3,434 payment attempts, from January 2024 to a snapshot on December 31, 2025.

## Run it

Requires MySQL 8.0. Tested on 8.0.46.

```sh
mysql -u root -p < schema.sql
mysql -u root -p --default-character-set=utf8mb4 < seed.sql
mysql -u root -p -t < queries/mrr.sql
```

`schema.sql` drops and recreates the five tables in the `saas_subscriptions` database, so you can start over at any time.

## Data model

```mermaid
erDiagram
  customers ||--o{ subscriptions : has
  plans ||--o{ subscriptions : defines
  subscriptions ||--o{ invoices : generates
  invoices ||--o{ payments : "is attempted by"
```

- An invoice can have several payment attempts. A failed charge is retried after 3 and 7 days.
- An invoice still unpaid after 14 days ends the subscription. Until then it is `past_due`.
- A customer can cancel and come back later with a new subscription.

## Queries and results

### Monthly recurring revenue: [`mrr.sql`](queries/mrr.sql)

Yearly plans count as 1/12 of their price. Revenue from `past_due` subscriptions is shown separately because it may never be collected.

```text
+----------+---------------+---------+
| status   | subscriptions | mrr     |
+----------+---------------+---------+
| active   |           269 | 6377.50 |
| past_due |             5 |   80.00 |
+----------+---------------+---------+
```

### Annual recurring revenue: [`arr.sql`](queries/arr.sql)

Active subscriptions only. The total equals the active MRR multiplied by 12.

```text
+------------+---------------+----------+
| plan_name  | subscriptions | arr      |
+------------+---------------+----------+
| Basic      |           119 | 14280.00 |
| Enterprise |            22 | 26400.00 |
| Pro        |            77 | 23100.00 |
| Pro Annual |            51 | 12750.00 |
| TOTAL      |           269 | 76530.00 |
+------------+---------------+----------+
```

### Monthly churn: [`churn_rate.sql`](queries/churn_rate.sql)

Subscriptions canceled during the month, divided by those open when the month began.

```text
+---------+---------------+----------+-----------+
| month   | open_at_start | canceled | churn_pct |
+---------+---------------+----------+-----------+
| 2025-01 |           169 |        5 |       3.0 |
| 2025-02 |           179 |        5 |       2.8 |
| 2025-03 |           186 |        6 |       3.2 |
| 2025-04 |           195 |        6 |       3.1 |
| 2025-05 |           209 |       11 |       5.3 |
| 2025-06 |           209 |       10 |       4.8 |
| 2025-07 |           216 |        7 |       3.2 |
| 2025-08 |           233 |        8 |       3.4 |
| 2025-09 |           242 |        9 |       3.7 |
| 2025-10 |           249 |        6 |       2.4 |
| 2025-11 |           263 |       11 |       4.2 |
| 2025-12 |           271 |        8 |       3.0 |
+---------+---------------+----------+-----------+
```

### Unpaid invoices to recover: [`failed_payments.sql`](queries/failed_payments.sql)

Only invoices whose subscription is still `past_due`, with the number of attempts and the days overdue.

```text
+------------+-------------------------+-----------+--------+--------------+--------------+----------+--------------+
| invoice_id | email                   | plan_name | amount | invoice_date | days_overdue | attempts | last_attempt |
+------------+-------------------------+-----------+--------+--------------+--------------+----------+--------------+
|       3075 | customer396@example.com | Pro       |  25.00 | 2025-12-19   |           12 |        3 | 2025-12-26   |
|       2839 | customer313@example.com | Basic     |  10.00 | 2025-12-21   |           10 |        3 | 2025-12-28   |
|       2845 | customer314@example.com | Basic     |  10.00 | 2025-12-21   |           10 |        3 | 2025-12-28   |
|       2984 | customer350@example.com | Basic     |  10.00 | 2025-12-28   |            3 |        2 | 2025-12-31   |
|       2686 | customer279@example.com | Pro       |  25.00 | 2025-12-29   |            2 |        1 | 2025-12-29   |
+------------+-------------------------+-----------+--------+--------------+--------------+----------+--------------+
```

### Revenue per customer: [`lifetime_value.sql`](queries/lifetime_value.sql)

Money collected so far, not a forecast. First five rows:

```text
+-------------+-------------------+---------------+----------------+
| customer_id | full_name         | subscriptions | lifetime_value |
+-------------+-------------------+---------------+----------------+
|          82 | Isabel Morales    |             2 |        2425.00 |
|           6 | Olivia Ruiz       |             1 |        2400.00 |
|          14 | Andrés García     |             1 |        2400.00 |
|          17 | Camila Fernández  |             1 |        2400.00 |
|          20 | Sofía Ramírez     |             1 |        2400.00 |
+-------------+-------------------+---------------+----------------+
```

### Active subscriptions

- [`subscribers_by_plan.sql`](queries/subscribers_by_plan.sql) counts them per plan.
- [`active_subscriptions.sql`](queries/active_subscriptions.sql) lists them with customer and plan.

## What an earlier version got wrong

The first version of the MRR query only counted monthly plans. On this data it returns 3,115.00 instead of 6,377.50, so it misses about half of the recurring revenue. The churn query counted cancellations in the current month number of *any* year and never divided by the number of subscriptions. Both are fixed above.

## Limits

- Plan prices never change, so there is no price history.
- There are no discounts, refunds, taxes or mid-cycle plan changes.
- `churn_rate.sql` and `failed_payments.sql` use a fixed snapshot date, set in `@as_of`. Change it if you load other data.

## Regenerate the data

The generator uses a fixed random seed, so it always produces the same file.

```sh
python3 tools/generate_seed.py > seed.sql
```
