# DAILYPULSE MEDIA — Subscription Intelligence System

## Project Overview

DAILYPULSE MEDIA is a fictional East African digital media company used to model a realistic subscription business across consumer and enterprise products.

This project develops an end-to-end subscription intelligence system that moves beyond isolated analytics tables into a connected commercial data environment.

The system covers the full subscriber lifecycle:

- customer acquisition
- trials
- subscription creation
- renewals
- cancellations
- plan changes
- reactivations
- payments
- payment failures
- enterprise subscriptions
- recurring revenue
- retention
- commercial opportunity

The final analytical environment is designed to answer a central business question:

> How can a subscription business understand not only how many subscribers it has, but how those subscribers are acquired, retained, monetized and recovered over time?

---

## Business Context

Subscription businesses often report headline metrics such as active subscribers or monthly revenue independently.

That can hide important differences between:

- subscriber growth and recurring revenue growth
- acquisition volume and acquisition quality
- subscription endings and true customer churn
- cash collected and recurring revenue run-rate
- enterprise account count and enterprise commercial value
- failed payments and permanently lost revenue

The DAILYPULSE MEDIA Subscription Intelligence System was designed to connect these dimensions within one analytical model.

---

## Analytical Scope

The project analyzes six major areas.

### 1. Executive Performance

Tracks the overall health of the subscription portfolio through:

- active subscribers
- subscriber growth
- net subscriber movement
- monthly recurring revenue
- annualized recurring revenue
- successful payment value
- payment failure rate
- retention and churn

---

### 2. Acquisition & Conversion

Evaluates acquisition channels beyond traffic volume by examining:

- first-touch customers
- paid subscribers
- paid conversion rates
- current subscribers
- observed payment value
- recorded acquisition cost
- cost per paid subscriber
- downstream commercial quality

The model uses first-touch attribution to avoid assigning the same customer to multiple acquisition channels.

---

### 3. Subscribers & Retention

Tracks how the subscriber base evolves through:

- retained subscribers
- added subscribers
- lost subscribers
- reactivations
- month-end retention
- month-end churn
- cohort retention

Retention is evaluated at key lifecycle horizons including:

- M0
- M1
- M3
- M6
- M12

These represent month-end active rates rather than strict survival retention because subscribers may later reactivate.

---

### 4. Product & Commercial Performance

Evaluates the economics of the subscription portfolio across:

- product families
- individual products
- plans
- billing frequencies
- recurring revenue
- historical successful payment value
- plan migration

This enables comparison between subscriber scale and commercial contribution.

---

### 5. Enterprise Performance

Analyzes organisational subscriptions using:

- active enterprise accounts
- active seats
- seat penetration
- enterprise MRR
- ARR run-rate
- account concentration
- organisation type
- account opportunity classification

Enterprise accounts are classified into actionable commercial segments including:

- Acquire
- Win Back
- High Expansion Opportunity
- Expansion Opportunity
- Protect / Retain

---

### 6. Payment Health

Monitors the reliability of the payment system through:

- payment attempts
- successful payments
- failed payments
- payment failure rate
- payment methods
- failure reasons
- failed attempt value
- past-due episodes
- recovery rates
- recovery time

This distinguishes temporary payment friction from permanently lost subscriptions.

---

## Data Model

The synthetic system contains interconnected customer, acquisition, subscription and commercial activity.

Core records include:

| Dataset | Records |
|---|---:|
| Customers | 5,000 |
| Organisations | 100 |
| Marketing touchpoints | 18,992 |
| Trials | 1,917 |
| Subscription records | 3,333 |
| Payment attempts | 13,259 |
| Subscription events | 16,668 |

The complete generated environment contains more than 59,000 interconnected records.

All synthetic data is deterministic and reproducible.

---

## Technology Stack

The project was built using:

- Python
- PostgreSQL
- Supabase
- SQL
- pandas
- SQLAlchemy
- psycopg
- Faker
- Plotly
- Streamlit
- GitHub
- GitHub Codespaces

---

## Architecture

The system follows a layered analytical architecture:

1. Synthetic source data generation
2. PostgreSQL relational schema
3. Reference and transactional data loading
4. Analytical views
5. Business analysis
6. Dashboard data marts
7. Interactive Streamlit dashboard
8. Documentation and recommendations

Business logic is primarily implemented in SQL rather than embedded inside the dashboard interface.

This keeps analytical definitions reusable, testable and independent of presentation.

---

## Dashboard

The final Streamlit application contains five analytical modules:

1. Executive Overview
2. Acquisition & Conversion
3. Subscribers & Retention
4. Commercial & Enterprise
5. Payment Health

The dashboard is backed by validated analytical marts rather than direct transactional queries.

---

## Validation

The project includes dedicated validation queries covering:

- source-table record counts
- referential integrity
- analytical-view reconciliation
- cohort integrity
- recurring revenue consistency
- payment reconciliation
- enterprise account totals
- dashboard mart outputs

The final dashboard marts passed the complete validation suite before visualization development began.

---

## Project Objective

The objective of the project is not simply to demonstrate dashboard development.

It demonstrates how a subscription business can move from transactional data to a structured intelligence system capable of supporting:

- commercial decision-making
- subscriber growth strategy
- retention management
- acquisition optimization
- enterprise account development
- revenue monitoring
- payment recovery

The project therefore combines data engineering, analytics, business reasoning and visualization within one connected subscription intelligence architecture.