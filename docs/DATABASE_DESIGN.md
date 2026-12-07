# SkillConnect Database Design

## 1. Database choices

The current schema is defined in `backend/src/schema.js` and the adapter is in `backend/src/db.js`. Local development defaults to SQLite. PostgreSQL is supported for deployment and CI. Both engines use the same logical relational model, but tests should run against each because transaction and DDL behavior can differ.

The schema uses primary keys, foreign keys, unique constraints, check constraints, and indexes for important integrity rules. A `schema_migrations` table records schema versions; the current bootstrap and incremental migration approach is documented in `backend/src/db.js`. Ordered migration tooling is a future improvement described in `DATABASE_IMPLEMENTATION_PLAN.md`.

### In plain language

A database is a set of connected tables, like tidy spreadsheets. A row is one item (for example, one account); a column is one detail (such as email). A relationship links rows between tables. The rules below help prevent mistakes like a review with no booking or two reviews for the same booking.

## 2. Entity relationship diagram

This is a map of the main tables and their connections. `USERS` means accounts; `PROFESSIONALS` holds business pages; `BOOKINGS` holds service appointments. The exact fields are in the source file named above.

```mermaid
erDiagram
  USERS ||--o| PROFESSIONALS : owns
  USERS ||--o{ BOOKINGS : customer
  PROFESSIONALS ||--o{ BOOKINGS : receives
  CATEGORIES ||--o{ BOOKINGS : classifies
  AREAS ||--o{ BOOKINGS : serves
  PROFESSIONALS ||--o{ PROFESSIONAL_CATEGORIES : offers
  CATEGORIES ||--o{ PROFESSIONAL_CATEGORIES : includes
  PROFESSIONALS ||--o{ PROFESSIONAL_AREAS : covers
  AREAS ||--o{ PROFESSIONAL_AREAS : includes
  PROFESSIONALS ||--o{ PORTFOLIO : displays
  PROFESSIONALS ||--o{ SLOTS : publishes
  USERS ||--o{ QUOTES : requests
  PROFESSIONALS ||--o{ QUOTES : receives
  QUOTES ||--o| BOOKINGS : accepted_as
  BOOKINGS ||--o| REVIEWS : reviewed_by
  BOOKINGS ||--o{ BOOKING_RESCHEDULE_REQUESTS : rescheduled
  USERS ||--o{ MESSAGES : sends
  BOOKINGS o|--o{ MESSAGES : discussion
  QUOTES o|--o{ MESSAGES : discussion
  PROFESSIONALS ||--o{ PROMOTIONS : advertises
  PACKAGES ||--o{ PROMOTIONS : prices
  CATEGORIES ||--o{ PROMOTIONS : targets
  AREAS ||--o{ PROMOTIONS : targets
  PROMOTIONS ||--o{ PAYMENTS : paid_by
  USERS ||--o{ NOTIFICATIONS : receives
  USERS ||--o{ REPORTS : submits
  PROFESSIONALS ||--o{ REPORTS : reported
  USERS ||--o{ REFRESH_SESSIONS : authenticates
  USERS ||--o{ CHALLENGES : verifies
  USERS ||--o{ DEVICES : registers
  NOTIFICATIONS ||--o{ PUSH_DELIVERIES : queued_for
  DEVICES ||--o{ PUSH_DELIVERIES : receives
```

The ER diagram is conceptual. The table definitions and field constraints in `backend/src/schema.js` are authoritative. Some links (such as payment lifecycle, messages, and notification delivery) have additional fields and checks not drawn in this simplified diagram.

## 3. Core tables and rules

| Table(s) | Purpose | Important integrity rules |
| --- | --- | --- |
| `users` | Customer/professional accounts and staff flags/roles | Unique username/email; role is customer or professional; staff role is constrained. |
| `professionals` | One business profile per professional account | Unique `user_id`; profile ownership via user FK. |
| `categories`, `areas` | Configurable reference catalogue | Unique names; active category flag; area coordinates. |
| `professional_categories`, `professional_areas` | Many-to-many service/coverage selections | Composite primary keys prevent duplicate associations. |
| `portfolio` | Professional work examples and media path | Portfolio item belongs to a professional; deleting profile cascades. |
| `slots` | Published appointment windows | `ends_at > starts_at`; route validation further limits duration and future horizon. |
| `quotes` | Customer estimate request and professional response | Customer/professional/category/area FKs; revision increments on updated response. |
| `bookings` | Service schedule and lifecycle | Valid statuses; duration 30–480 minutes; unique quote link; schedule index; application checks overlap and permissions. |
| `booking_reschedule_requests` | Proposed new appointment time | Valid request states and linked booking; API checks participation and revalidates on acceptance. |
| `reviews` | Customer feedback on a completed booking | `booking_id` unique; rating 1–5; API enforces owner and completed state. |
| `promotions`, `packages`, `payments` | Scoped promotion and purchase/payment lifecycle | Package duration constrained; payment status constrained; transaction ID unique. |
| `messages` | Quote or booking conversation | A CHECK requires exactly one parent: quote or booking. Participants are enforced in API logic. |
| `notifications`, `devices`, `push_deliveries` | In-app inbox and optional device push queue | Device token unique; one delivery row per notification/device. |
| `reports` | User report and staff resolution | Reporter and reported professional are foreign-key linked. |
| `refresh_sessions`, `challenges`, `rate_limits` | Session revocation, email verification/recovery, request throttling | Expiry/attempt/status checks are partly application-managed. |

### Reading the rule names

- A **primary key** is a row’s unique ID.
- A **foreign key** points to a row in another table, such as a booking’s customer account.
- A **unique rule** prevents duplicates, such as a second review for the same booking.
- A **check rule** only allows sensible values, such as a review rating from 1 to 5.
- A **many-to-many relationship** means each side can connect to many rows on the other side. For example, a professional can offer several services and a service can be offered by many professionals.

## 4. Relationships and normalization notes

- A user can own zero or one professional profile. The API checks account role before exposing professional-only actions.
- Professionals can offer many categories and serve many areas; join tables avoid repeating category/area names in each profile row.
- Bookings and quotes refer to customer and professional records rather than duplicating identity fields as source data. API responses assemble participant names and contact details only for authorized viewers.
- A quote may produce at most one booking (`bookings.quote_id` is unique). The accepted amount and terms are copied to the booking as a historical snapshot.
- A booking may have at most one review (`reviews.booking_id` is unique). This is reinforced by application checks and a DB constraint.
- Message parentage is exclusive: each message belongs to either a quote or a booking, never both or neither.
- Portfolio image content is stored in the media directory, not as a binary SQL column. Database backups alone do not restore the image files.

## 5. Booking overlap and transaction behavior

Pending and accepted bookings reserve time. A new or rescheduled booking checks for an overlapping interval for the same professional. The validation and write occur inside a database transaction. PostgreSQL transactions use a global advisory lock for marketplace writes; SQLite serializes local operations and uses `BEGIN IMMEDIATE`. This protects the project's overlap/idempotency rules at current scale but may constrain concurrent writes.

## 6. ERD generation and maintenance

The Mermaid diagram above renders in compatible Markdown viewers. Update it whenever a table or relationship is added or removed. For exact field definitions, nullability, checks, indexes and SQL dialect differences, review `backend/src/schema.js`; update this document and tests as part of the same schema change.
