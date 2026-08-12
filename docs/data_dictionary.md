# Data Dictionary

## clients

Represents companies that contract the benefits platform.

| Column | Type | Description |
|---|---|---|
| client_id | STRING | Unique client identifier |
| client_name | STRING | Client company name |
| industry | STRING | Client industry |
| region | STRING | Main operating region |
| contract_start_date | DATE | Contract start date |

---

## users

Represents end users eligible to consume benefits.

| Column | Type | Description |
|---|---|---|
| user_id | STRING | Unique user identifier |
| client_id | STRING | Client the user belongs to |
| age_range | STRING | User age group |
| state | STRING | Brazilian state |
| user_segment | STRING | Behavioral/demographic segment |
| created_at | DATE | User registration date |

---

## partners

Represents companies that supply benefits.

| Column | Type | Description |
|---|---|---|
| partner_id | STRING | Unique partner identifier |
| partner_name | STRING | Partner name |
| category | STRING | Partner category |
| coverage | STRING | Geographic coverage |
| partner_since | DATE | Partnership start date |

---

## benefits

Represents offers supplied by partners.

| Column | Type | Description |
|---|---|---|
| benefit_id | STRING | Unique benefit identifier |
| partner_id | STRING | Partner providing the benefit |
| benefit_name | STRING | Benefit description |
| category | STRING | Benefit category |
| discount_pct | FLOAT | Discount percentage |
| coverage | STRING | Geographic coverage |
| valid_from | DATE | Start date |
| valid_to | DATE | End date |

---

## events

Represents user behavior over benefits.

Grain: one user interaction with one benefit at one point in time.

| Column | Type | Description |
|---|---|---|
| event_id | STRING | Unique event identifier |
| user_id | STRING | User performing the action |
| benefit_id | STRING | Benefit involved |
| event_type | STRING | Type of interaction |
| event_timestamp | TIMESTAMP | Event timestamp |
| session_id | STRING | User session |
| channel | STRING | Interaction channel |

Event taxonomy:

- benefit_impression
- benefit_view
- benefit_click
- coupon_generated
- coupon_redeemed

---

## communications

Represents CRM communications sent to users.

| Column | Type | Description |
|---|---|---|
| communication_id | STRING | Unique communication identifier |
| user_id | STRING | Target user |
| client_id | STRING | Client population |
| benefit_id | STRING | Promoted benefit |
| campaign_id | STRING | Campaign identifier |
| channel | STRING | email, push or sms |
| sent_at | TIMESTAMP | Send timestamp |
| delivered_at | TIMESTAMP | Delivery timestamp |
| opened_at | TIMESTAMP | Open timestamp |
| clicked_at | TIMESTAMP | Click timestamp |

---

## transactions

Represents purchases attributed to benefit usage.

| Column | Type | Description |
|---|---|---|
| transaction_id | STRING | Unique transaction identifier |
| user_id | STRING | Buyer |
| benefit_id | STRING | Benefit used |
| partner_id | STRING | Partner receiving the transaction |
| transaction_timestamp | TIMESTAMP | Purchase timestamp |
| gross_amount | FLOAT | Original purchase amount |
| discount_amount | FLOAT | Discount granted |
| net_amount | FLOAT | Amount paid after discount |