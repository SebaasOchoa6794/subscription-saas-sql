# SaaS Subscription Management – SQL Project

A SQL-based simulation of a subscription billing system inspired by platforms like Recurly.  
Includes database schema, sample data, and real SaaS business metrics such as MRR, ARR, churn, failed payments, and LTV.

## Features
- Customers, plans, subscriptions, invoices, and payments
- Monthly and yearly billing cycles
- Active, past_due, and canceled subscription flows
- Real SaaS KPIs implemented in SQL
- Easy to extend and run

## Project Structure

```txt
subscription-saas-sql/
│── README.md
│── schema.sql
│── seed.sql
└── queries/
    ├── mrr.sql
    ├── arr.sql
    ├── churn_rate.sql
    ├── failed_payments.sql
    ├── active_subscriptions.sql
    ├── lifetime_value.sql
    └── subscribers_by_plan.sql
```


## How to Run
1. Import `schema.sql`
2. Import `seed.sql`
3. Run any query inside the `/queries` folder

## Technologies
- MySQL  
- SQL queries for SaaS analytics  
- Modeled after modern billing platforms like Recurly, Chargebee, Stripe Billing
