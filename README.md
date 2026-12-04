# DAILYPULSE MEDIA — Subscription Intelligence

> **An end-to-end subscription intelligence system for a fictional East African digital media company — connecting acquisition, subscriber lifecycle, recurring revenue, enterprise growth and payment health in one analytical environment.**

### [View the Live Dashboard →](https://dailypulse-subscription-intelligence-maxf82j43xdp6fsugb8pb2.streamlit.app/)

![DAILYPULSE MEDIA Subscription Intelligence Dashboard](docs/assets/dashboard-overview.png)
---

## Overview

**DAILYPULSE MEDIA** is a fictional digital media company created to model the commercial and operational complexity of a modern subscription business.

This project builds a complete subscription intelligence system from the ground up — beginning with synthetic transactional data and ending with an interactive executive dashboard.

The system is designed to answer a broader question than simply:

> *How many subscribers do we have?*

It asks:

> **Where do valuable subscribers come from, how long do they stay, how do they move through the portfolio, what creates recurring value, where is revenue at risk, and where should the business act next?**

The project combines:

- data generation
- relational data modeling
- PostgreSQL
- analytical SQL
- business analysis
- subscription metrics
- dashboard data marts
- Streamlit
- Plotly
- commercial strategy
- data storytelling

---

# The Business Problem

Subscription businesses often track individual metrics in isolation:

- subscriber counts
- revenue
- acquisition
- churn
- payment failures

But these metrics do not always move together.

For example:

- subscriber growth can increase while recurring revenue declines
- MRR can rise while monthly cash collections fall
- a subscription ending may represent a plan migration rather than churn
- a failed payment may recover rather than result in lost revenue
- a channel generating many subscribers may generate relatively little commercial value
- a small number of enterprise subscriber entities may account for the majority of recurring revenue

DAILYPULSE MEDIA was designed to model these relationships as one connected commercial system.

---

# Project Outcome

The final system contains five analytical dashboard modules:

1. **Executive Overview**
2. **Acquisition & Conversion**
3. **Subscribers & Retention**
4. **Commercial & Enterprise**
5. **Payment Health**

Together they provide an operating view of the complete subscription lifecycle.

---

# Dashboard

## Executive Overview

Answers:

> **Is the subscription business becoming healthier and more valuable?**

Tracks:

- active subscribers
- net subscriber movement
- MRR
- ARR run-rate
- successful payment value
- retention
- churn
- enterprise MRR share
- subscriber growth
- recurring-revenue growth

### Latest portfolio snapshot — August 2026

| Metric | Value |
|---|---:|
| Active Subscribers | 1,697 |
| MRR | KES 9.62M |
| ARR Run-Rate | KES 115.42M |
| Month-End Retention | 95.41% |
| Month-End Churn | 4.59% |
| Net Subscriber Change | +107 |
| Successful Payment Value | KES 6.90M |
| Enterprise MRR Share | 89.42% |

---

## Acquisition & Conversion

Answers:

> **Which acquisition channels create valuable subscribers, not just traffic?**

![Acquisition & Conversion Dashboard](docs/assets/dashboard-acquisition.png)

Analyzes:

- first-touch customers
- trials
- trial conversion
- paid subscribers
- current subscribers
- channel conversion
- observed payment value
- recorded acquisition cost
- cost per paid subscriber
- commercial value over / under index

The acquisition model uses **first-touch attribution** so each customer is assigned to one acquisition channel.

---

## Subscribers & Retention

Answers:

> **Are subscribers staying as the portfolio grows?**

![Subscribers & Retention Dashboard](docs/assets/dashboard-retention.png)

Tracks:

- active subscribers
- month-end retention
- month-end churn
- reactivations
- retained subscribers
- lost subscribers
- cohort retention

Key retention horizons:

| Horizon | Weighted Active Rate |
|---|---:|
| M0 | 91.64% |
| M1 | 78.53% |
| M3 | 68.73% |
| M6 | 59.86% |
| M12 | 45.62% |

The dashboard also includes an interactive reporting-month selector for monthly lifecycle metrics.

---

## Commercial & Enterprise

Answers:

> **Where does recurring value sit, and where can the business expand it?**

![Commercial & Enterprise Dashboard](docs/assets/dashboard-commercial.png)

Analyzes:

- product economics
- subscriber share
- MRR share
- enterprise accounts
- enterprise seats
- seat penetration
- enterprise MRR
- enterprise ARR
- account concentration
- account expansion opportunity

The enterprise portfolio is segmented into:

- **Acquire**
- **Win Back**
- **High Expansion Opportunity**
- **Expansion Opportunity**
- **Protect / Retain**

---

## Payment Health

Answers:

> **Where is payment friction occurring, and how well is it being recovered?**

![Payment Health Dashboard](docs/assets/dashboard-payment-health.png)

Tracks:

- payment attempts
- successful payments
- failed payments
- failure rate
- payment methods
- failure reasons
- failed attempt value
- past-due episodes
- recovery rate
- recovery time

The page includes a reporting-month selector so payment performance can be examined through time.

---

# Headline Findings

## 1. Recurring value is growing faster than subscriber scale

Active subscribers grew from:

**73 → 1,697**

between March 2025 and August 2026.

Over the same period, MRR grew from:

**KES 264K → KES 9.62M**

Subscriber growth:

**+2,224.66%**

MRR growth:

**+3,541.20%**

The portfolio therefore became more valuable faster than it became larger.

---

## 2. Enterprise subscriptions dominate portfolio economics

Corporate ePaper represents only:

**4.01% of active subscriber entities**

but contributes:

**89.42% of current MRR**

This means DAILYPULSE MEDIA is economically an enterprise-led subscription business despite having a much larger individual subscriber population.

---

## 3. Subscriber volume and acquisition quality are different

Organic Search is the largest acquisition engine:

- 718 paid subscribers
- 25.69% of paid subscribers
- 25.20% of observed payment value

Meanwhile Paid Social represents:

- 50.46% of recorded acquisition cost
- only 9.78% of observed payment value

Acquisition strategy therefore needs to optimize for **downstream value**, not volume alone.

---

## 4. Longer billing commitments are substantially more durable

Annual subscriptions show significantly stronger retention than weekly and daily products.

Examples:

| Segment | M3 | M6 |
|---|---:|---:|
| Digital News Annual | 100% | 100% |
| ePaper Annual | 100% | 100% |
| Digital News Weekly | 18.63% | 13.39% |
| ePaper Weekly | 10.81% | 8.97% |

This makes billing-frequency migration an important retention lever.

---

## 5. Enterprise expansion headroom is substantial

Across the organisation portfolio:

| Opportunity | Organisations |
|---|---:|
| High Expansion Opportunity | 30 |
| Expansion Opportunity | 30 |
| Protect / Retain | 8 |
| Win Back | 9 |
| Acquire | 23 |

Most enterprise accounts therefore still offer meaningful commercial growth potential.

---

## 6. Payment health is relatively strong

Across the full reporting period:

- 13,259 payment attempts
- 12,817 successful payments
- 442 failed payments
- 3.33% overall failure rate

Failure rate by payment method:

| Method | Failure Rate |
|---|---:|
| Bank Transfer | 0.79% |
| Mobile Money | 3.19% |
| Card | 4.32% |

---

## 7. Payment failure does not automatically mean lost revenue

The modeled environment contains:

**394 past-due episodes**

All 394 subsequently recovered.

Median recovery time:

**0.75 days**

This demonstrates why temporary payment friction should be measured separately from true subscriber loss.

---

# Data Environment

The project contains more than **59,000 interconnected synthetic records**.

| Dataset | Records |
|---|---:|
| Customers | 5,000 |
| Organisations | 100 |
| Marketing Touchpoints | 18,992 |
| Trials | 1,917 |
| Subscription Records | 3,333 |
| Payment Attempts | 13,259 |
| Subscription Events | 16,668 |

The synthetic environment is deterministic and reproducible.

---

# Data Architecture

```mermaid
flowchart TD

    A[Python Synthetic Data Generation]

    B[CSV Source Data]

    C[PostgreSQL / Supabase]

    D[Transactional Data Model]

    E[Analytics Views]

    F[Business Analysis]

    G[Dashboard Data Marts]

    H[Streamlit Dashboard]

    I[Business Recommendations]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    E --> G
    G --> H
    F --> I
    H --> I
```

The dashboard does **not** recreate core analytical logic in Python.

Business definitions are implemented upstream in SQL and exposed through validated dashboard marts.

This keeps the presentation layer lightweight and the metric definitions consistent.

---

# Analytical Layers

## Transaction Layer

Contains the core business entities:

- customers
- organisations
- products
- plans
- marketing touchpoints
- trials
- subscriptions
- payments
- subscription events

---

## Analytics Layer

Core analytical views include:

- `vw_subscription_fact`
- `vw_payment_fact`
- `vw_customer_lifecycle`
- `vw_monthly_subscription_metrics`
- `vw_acquisition_performance`
- `vw_subscription_cohorts`
- `vw_organisation_performance`
- `vw_recurring_revenue_fact`

---

## Dashboard Mart Layer

The Streamlit dashboard reads from:

- `mart_executive_monthly`
- `mart_acquisition_channel`
- `mart_retention_cohort`
- `mart_commercial_portfolio`
- `mart_enterprise_accounts`
- `mart_payment_health`

These marts were validated before dashboard development began.

---

# Key Metric Definitions

## MRR

Monthly normalized recurring value of active subscription contracts.

MRR is **not** equivalent to cash collected during the month.

---

## ARR Run-Rate

Calculated as:

**MRR × 12**

ARR is an annualized recurring run-rate, not guaranteed future revenue.

---

## Month-End Retention

Calculated as:

**Retained Subscribers ÷ Previous Active Subscribers**

---

## Month-End Churn

Calculated as:

**Lost Active Subscribers ÷ Previous Active Subscribers**

---

## Reactivation

A previously inactive subscriber returning to a paid subscription.

Reactivation is not counted as first-time acquisition.

---

## Recorded Acquisition Cost

Modeled touchpoint-level acquisition cost.

It should **not** be interpreted as fully loaded CAC.

---

## Payment Value to Cost Ratio

Observed successful payment value divided by recorded channel cost.

This is a directional commercial-efficiency measure, **not formal ROAS**.

---

# Validation

The project includes a dedicated validation layer in:

```text
sql/99_validation_checks.sql
```

Validation covers:

- source record counts
- referential integrity
- subscription reconciliation
- payment reconciliation
- cohort integrity
- recurring revenue consistency
- enterprise totals
- plan migrations
- dashboard mart outputs

The final Phase 4 dashboard-mart QA suite contains **25 reconciliation checks**.

All 25 passed before dashboard development proceeded.

---

# Technology Stack

### Data Generation

- Python
- pandas
- NumPy
- Faker

### Database

- PostgreSQL
- Supabase

### Data Access

- SQLAlchemy
- psycopg

### Analytics

- SQL
- pandas

### Visualization

- Plotly
- Streamlit

### Development

- Git
- GitHub
- GitHub Codespaces

---

# Repository Structure

```text
dailypulse-subscription-intelligence/
│
├── app.py
│
├── .streamlit/
│   └── config.toml
│
├── data/
│   └── raw/
│
├── docs/
│   ├── analytics_methodology.md
│   ├── data_dictionary.md
│   ├── erd.md
│   ├── insight_register.md
│   ├── key_findings.md
│   ├── project_overview.md
│   └── recommendations.md
│
├── sql/
│   ├── 01_create_schema.sql
│   ├── 02_seed_reference_data.sql
│   ├── 03_create_analytics_views.sql
│   ├── 04_business_analysis.sql
│   ├── 05_create_dashboard_marts.sql
│   └── 99_validation_checks.sql
│
├── src/
│   ├── generate_base_data.py
│   ├── generate_acquisition_data.py
│   ├── generate_subscription_data.py
│   ├── generate_commercial_data.py
│   │
│   ├── load_base_data.py
│   ├── load_acquisition_data.py
│   ├── load_subscription_data.py
│   ├── load_commercial_data.py
│   │
│   └── dashboard/
│       ├── charts.py
│       ├── components.py
│       ├── db.py
│       ├── formatting.py
│       └── styles.py
│
├── .gitignore
├── requirements.txt
└── README.md
```

---

# Running the Project Locally

## 1. Clone the repository

```bash
git clone <repository-url>
cd dailypulse-subscription-intelligence
```

---

## 2. Create a virtual environment

```bash
python -m venv .venv
```

Activate it using the appropriate command for your operating system.

---

## 3. Install dependencies

```bash
pip install -r requirements.txt
```

---

## 4. Configure the database connection

Create a local `.env` file:

```text
DATABASE_URL=<your-postgresql-connection-string>
```

The `.env` file is excluded from version control.

Do not commit database credentials.

---

## 5. Run the Streamlit dashboard

```bash
streamlit run app.py
```

Streamlit will normally serve the application at:

```text
http://localhost:8501
```

---

# Documentation

Additional project documentation is available in the `docs/` directory.

### Project Overview

`docs/project_overview.md`

High-level explanation of the business problem, architecture and project scope.

### Analytics Methodology

`docs/analytics_methodology.md`

Definitions and methodological assumptions behind the major metrics.

### Key Findings

`docs/key_findings.md`

Executive interpretation of the analytical results.

### Recommendations

`docs/recommendations.md`

Commercial and operational actions derived from the analysis.

### Insight Register

`docs/insight_register.md`

Detailed analysis-by-analysis evidence and reasoning.

### Data Dictionary

`docs/data_dictionary.md`

Definitions for the underlying data model.

### ERD

`docs/erd.md`

Relational structure of the subscription intelligence environment.

---

# Analytical Limitations

This project uses synthetic data.

Several limitations are intentional and documented.

### Acquisition Cost

Recorded acquisition costs are simulated touchpoint costs and do not represent fully loaded CAC.

### ROAS

Payment-value-to-cost ratios are directional indicators and are not formal ROAS.

### Retention

Cohort retention is measured as month-end active rate rather than strict survival retention.

### Payment Recovery

The generated environment produces 100% recovery of modeled past-due episodes.

A production model should include permanently unresolved failures and involuntary churn.

### Enterprise Opportunity

Organisation size is used to estimate seat-expansion potential.

It should not be interpreted as a formal market-sizing model.

---

# Future Analytical Extensions

Potential next iterations include:

- fully loaded CAC
- subscriber lifetime value
- LTV:CAC
- CAC payback period
- predictive churn scoring
- enterprise expansion propensity
- subscriber engagement data
- content-consumption analytics
- campaign-level attribution
- revenue forecasting
- automated anomaly detection
- scenario planning

---

# What This Project Demonstrates

This project demonstrates the ability to move from:

> **raw transactional data**

to:

> **a validated analytical model**

to:

> **business insight**

to:

> **an interactive decision-support product**

The work spans multiple disciplines:

- data modeling
- SQL analytics
- data engineering
- data validation
- business intelligence
- subscription economics
- visualization
- commercial strategy
- product thinking

The result is not simply a dashboard.

It is a modeled **subscription intelligence operating system**.

---

## Disclaimer

DAILYPULSE MEDIA is a fictional company.

All customers, organisations, transactions, subscription activity, financial values and business outcomes in this repository are synthetically generated for analytical and portfolio-development purposes.