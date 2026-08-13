# Benefit Analytics Platform

Proof of concept for a data analytics platform focused on benefit engagement, partner performance and client population behavior.

The project was created to explore how data can support decisions around:

- what benefit to offer;
- to whom it should be offered;
- which client populations show stronger affinity with each category;
- which partners generate engagement, conversion and economic value.

All data used in this project is synthetic.

---

## Business Hypothesis

The platform was designed around a two-sided value proposition.

On one side, client companies expect their populations to perceive value in the benefits offered.

On the other side, benefit partners expect exposure, redemptions, transactions and recurring usage.

The end user is where these two value propositions meet.

From an analytics perspective, the central question becomes:

> What should be offered, to whom, and how can engagement be converted into measurable business value?

---

## Architecture

```text
Synthetic Data Generation
        |
        v
Python / Faker / NumPy / Pandas
        |
        v
Local CSV Files
        |
        v
Boto3
        |
        v
AWS S3 - Raw Landing Zone
        |
        v
Snowflake Storage Integration
        |
        v
RAW
        |
        v
STAGING
        |
        v
MART
        |
        v
Data Studio
```

---

## Technology Stack

### Data Generation
- Python
- Pandas
- NumPy
- Faker

### Cloud / Ingestion
- AWS S3
- AWS IAM
- Boto3

### Data Warehouse
- Snowflake
- External Stage
- Storage Integration
- SQL

### Analytics / BI
- Data Studio

### Version Control
- Git
- GitHub

---

## Synthetic Data Model

The project simulates:

- 3 client companies;
- 3,000 users;
- 15 benefit partners;
- 30 benefits;
- approximately 40,000 behavioral events;
- approximately 1,000 transactions.

The behavioral funnel includes:

```text
Benefit Impression
        ↓
Benefit View
        ↓
Benefit Click
        ↓
Coupon Generated
        ↓
Coupon Redeemed
        ↓
Transaction
```

The synthetic generator includes controlled behavioral differences across:

- client populations;
- benefit categories;
- user engagement segments;
- partner performance.

This allows the analytical layer to be validated against known patterns intentionally introduced during data generation.

---

## Data Warehouse Layers

### RAW

Preserves data loaded from the S3 landing zone with minimal transformation.

Main tables:

- `CLIENTS`
- `USERS`
- `PARTNERS`
- `BENEFITS`
- `EVENTS`
- `TRANSACTIONS`

### STAGING

Prepares and enriches raw data for analytical consumption.

Examples of derived attributes:

- event date;
- event hour;
- transaction date;
- effective discount rate;
- active benefit flag.

### MART

Business-oriented analytical datasets.

Current marts:

- `CLIENT_PERFORMANCE`
- `PARTNER_PERFORMANCE`
- `CLIENT_CATEGORY_PERFORMANCE`

See `sql/marts/README.md` for details.

---

## Analytical Questions

### Client Performance

How are client populations performing in terms of:

- adoption;
- engagement;
- buyers;
- transactions;
- GMV;
- conversion?

### Partner Performance

Which benefit partners generate:

- engagement;
- redemptions;
- transactions;
- GMV;
- stronger downstream conversion?

### Client × Category Performance

Which benefit categories show stronger affinity with each client population?

This analysis separates:

- engagement volume;
- CTR;
- redemption volume;
- click-to-redemption efficiency.

---

## Key Metrics

### CTR — Click Through Rate

Measures the proportion of benefit impressions that generated a click.

```text
CTR = Clicks / Impressions
```

### Click-to-Redemption Rate

Measures how effectively clicks progress to actual benefit redemption.

```text
Click-to-Redemption Rate = Redemptions / Clicks
```

### Redemption Rate

Measures how many generated coupons were actually redeemed.

```text
Redemption Rate = Redeemed Coupons / Generated Coupons
```

### Buyer Penetration

Measures the proportion of users who became buyers.

```text
Buyer Penetration = Buyers / Total Users
```

### GMV — Gross Merchandise Volume

Represents the total gross value of transactions before discounts.

```text
GMV = SUM(gross_amount)
```

---

## Dashboard

The BI layer is organized around three analytical perspectives:

### 1. Executive Overview

Provides a high-level view of:

- users;
- engagement;
- buyers;
- transactions;
- GMV;
- client performance.

### 2. Partner Performance

Compares partners by:

- GMV;
- transactions;
- average ticket;
- CTR;
- redemption rate.

### 3. Client × Category Performance

Explores the relationship between client populations and benefit categories.

The page highlights:

- impressions;
- clicks;
- redemptions;
- CTR;
- click-to-redemption rate;
- top client-category combinations.

---

## Data Quality

The SQL pipeline includes validation queries for:

- row counts;
- duplicate identifiers;
- consistency between RAW and STAGING;
- expected analytical mart grain.

The goal is to demonstrate that analytical consumption should not be separated from data quality and governance practices.

---

## Security

AWS credentials are not stored in the repository.

The project uses:

- AWS credential chain for local development;
- IAM policies;
- Snowflake Storage Integration;
- a dedicated IAM Role for Snowflake S3 access.

Sensitive local configuration files are excluded through `.gitignore`.

---

## Repository Structure

```text
benefit-analytics-platform/
│
├── data/
│   ├── raw/
│   └── processed/
│
├── docs/
│   └── data_dictionary.md
│
├── sql/
│   ├── raw/
│   ├── staging/
│   └── marts/
│
├── src/
│   ├── analytics/
│   ├── data_generation/
│   ├── ingestion/
│   ├── recommendation/
│   └── transformations/
│
├── dashboard/
├── tests/
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

---

## Current Scope

The current version focuses on an end-to-end batch analytics workflow.

Implemented:

- synthetic data generation;
- S3 ingestion;
- Snowflake integration;
- RAW / STAGING / MART modeling;
- data quality validations;
- BI dashboards.

---

## Possible Next Steps

Potential evolutions include:

- user-level benefit recommendation ranking;
- behavioral segmentation;
- communication channel analysis;
- temporal cohort analysis;
- experimentation and A/B testing;
- recommendation models such as AWS Personalize;
- AI agents for business self-service analytics;
- semantic modeling with Looker / LookML;
- automated orchestration and monitoring.

---

## Disclaimer

This project is an independent proof of concept.

All companies, users, partners, events and transactions contained in the dataset are fictional and synthetically generated.

---

# Analytical Data Marts

The MART layer contains business-oriented datasets designed for direct analytical and BI consumption.

Each mart has a clearly defined analytical grain and business purpose.

## CLIENT_PERFORMANCE

### Grain

One row per client.

### Purpose

Provides an executive view of client population adoption, engagement, conversion and economic value.

### Main Metrics

- total users;
- engaged users;
- buyers;
- impressions;
- views;
- clicks;
- coupons generated;
- coupons redeemed;
- transactions;
- GMV;
- discount value;
- net amount;
- engagement rate;
- buyer penetration;
- CTR;
- redemption rate.

### Main Business Question

> How is each client population performing across engagement, conversion and economic value?

## PARTNER_PERFORMANCE

### Grain

One row per partner.

### Purpose

Measures how each benefit partner performs across engagement, conversion and transaction generation.

### Main Metrics

- unique users;
- impressions;
- views;
- clicks;
- coupons generated;
- coupons redeemed;
- transactions;
- buyers;
- GMV;
- average ticket;
- CTR;
- redemption rate.

### Main Business Question

> Which partners generate the strongest engagement, conversion and economic contribution?

## CLIENT_CATEGORY_PERFORMANCE

### Grain

One row per client and benefit category.

### Purpose

Identifies behavioral affinity between client populations and benefit categories.

### Main Metrics

- impressions;
- clicks;
- redemptions;
- unique users;
- CTR;
- click-to-redemption rate.

### Main Business Question

> Which categories perform best for each client population?

This mart supports the Client × Category Performance dashboard and helps distinguish between:

- engagement volume;
- conversion efficiency;
- category affinity;
- client-specific behavior.

## Metric Aggregation

Rates should preferably be recalculated from their base measures when aggregating multiple rows.

For example:

```text
CTR = SUM(clicks) / SUM(impressions)
```

rather than:

```text
AVG(ctr)
```

Likewise:

```text
Click-to-Redemption Rate =
SUM(redemptions) / SUM(clicks)
```

This avoids distortions caused by averaging already aggregated rates.

---

# Data Dictionary

## CLIENTS

| Column | Description |
|---|---|
| client_id | Unique client identifier |
| client_name | Fictional client company name |
| industry | Client industry |
| region | Client geographic region |
| contract_start_date | Simulated contract start date |

## USERS

| Column | Description |
|---|---|
| user_id | Unique user identifier |
| client_id | Client associated with the user |
| age_range | Synthetic age group |
| state | User state |
| user_segment | Behavioral engagement segment |
| created_at | Simulated registration date |

## PARTNERS

| Column | Description |
|---|---|
| partner_id | Unique partner identifier |
| partner_name | Fictional partner name |
| category | Partner benefit category |
| coverage | Geographic coverage |
| partner_since | Simulated partnership start date |

## BENEFITS

| Column | Description |
|---|---|
| benefit_id | Unique benefit identifier |
| partner_id | Partner offering the benefit |
| benefit_name | Fictional benefit name |
| category | Benefit category |
| discount_pct | Advertised discount percentage |
| coverage | Geographic availability |
| valid_from | Benefit start date |
| valid_to | Benefit expiration date |

## EVENTS

| Column | Description |
|---|---|
| event_id | Unique event identifier |
| user_id | User responsible for the event |
| benefit_id | Benefit associated with the event |
| event_type | Behavioral funnel event |
| event_timestamp | Event timestamp |
| session_id | Session identifier |
| channel | Interaction channel |

### Event Types

```text
benefit_impression
benefit_view
benefit_click
coupon_generated
coupon_redeemed
```

## TRANSACTIONS

| Column | Description |
|---|---|
| transaction_id | Unique transaction identifier |
| user_id | Buyer identifier |
| benefit_id | Benefit associated with transaction |
| partner_id | Partner associated with transaction |
| transaction_timestamp | Transaction timestamp |
| gross_amount | Transaction value before discount |
| discount_amount | Discount granted |
| net_amount | Transaction value after discount |

# Metric Dictionary

| Métrica | Significado literal | O que representa no projeto | Como calculamos |
|---|---|---|---|
| **CTR** | **Click Through Rate** — Taxa de Cliques | Mede quantos cliques aconteceram em relação às impressões de benefícios | `clicks / impressions` |
| **Redemption Rate** | Taxa de Resgate | Mede quantos cupons gerados foram efetivamente resgatados | `coupons_redeemed / coupons_generated` |
| **Click-to-Redemption Rate** | Taxa de Clique até Resgate | Mede quantos cliques evoluíram até resgate | `redemptions / clicks` |
| **Engagement Rate** | Taxa de Engajamento | Mede a proporção da base de usuários que teve alguma interação registrada | `engaged_users / total_users` |
| **Buyer Penetration** | Penetração de Compradores | Mede qual proporção da base total chegou a realizar uma compra | `buyers / total_users` |
| **GMV** | **Gross Merchandise Volume** — Volume Bruto de Mercadorias/Transações | Soma o valor original das compras antes do desconto | `SUM(gross_amount)` |
| **Net Revenue / Net Amount** | Valor Líquido | Soma o valor efetivamente pago após o desconto | `SUM(net_amount)` |
| **Discount Value** | Valor concedido em desconto | Soma o valor total de desconto concedido aos usuários | `SUM(discount_amount)` |
| **Average Ticket** | Ticket Médio | Valor médio bruto de cada transação | `AVG(gross_amount)` |
| **Transactions** | Transações | Quantidade total de compras registradas | `COUNT(*)` na tabela de transações |
| **Buyers** | Compradores | Quantidade de usuários únicos que realizaram ao menos uma compra | `COUNT(DISTINCT user_id)` nas transações |
| **Engaged Users** | Usuários Engajados | Usuários únicos que tiveram algum evento registrado | `COUNT(DISTINCT user_id)` na tabela de eventos |
| **Impressions** | Impressões | Número de vezes que um benefício foi exibido | `COUNT_IF(event_type = 'benefit_impression')` |
| **Views** | Visualizações | Número de vezes que o detalhe de um benefício foi aberto | `COUNT_IF(event_type = 'benefit_view')` |
| **Clicks** | Cliques | Número de interações de clique registradas | `COUNT_IF(event_type = 'benefit_click')` |
| **Coupons Generated** | Cupons Gerados | Número de cupons solicitados/gerados | `COUNT_IF(event_type = 'coupon_generated')` |
| **Coupons Redeemed / Redemptions** | Cupons Resgatados | Número de cupons efetivamente utilizados | `COUNT_IF(event_type = 'coupon_redeemed')` |
| **Unique Users** | Usuários Únicos | Quantidade de usuários distintos presentes em determinada análise | `COUNT(DISTINCT user_id)` |

## Metric Notes

- **GMV is not platform revenue.** In this project, GMV represents the gross transaction value generated before discounts.
- **Engagement Rate is a project-specific analytical definition.** Here, an engaged user is any distinct user with at least one recorded behavioral event.
- **Rates should be recalculated from base measures when aggregating multiple rows.**

```text
CTR = SUM(clicks) / SUM(impressions)
```

instead of:

```text
AVG(ctr)
```

Likewise:

```text
Click-to-Redemption Rate = SUM(redemptions) / SUM(clicks)
```

This avoids distortions caused by averaging already aggregated rates.
