# Part 5 — Reference Appendices

## Appendix A. Exact WBS reference

The following transcribes the supplied WBS.png. Weeks are planned relative weeks, not proof of actual completion dates.

| Sprint / weeks | WBS | Work package |
| --- | --- | --- |
| 1 / 1-2 | 1.1 | Requirement Analysis |
| 1 / 1-2 | 1.2 | Project Planning |
| 1 / 1-2 | 1.3 | Stakeholder Identification |
| 1 / 1-2 | 1.4 | User Flow & Wireframes |
| 1 / 1-2 | 1.5 | UI Design & Prototype |
| 1 / 1-2 | 1.6 | Development Environment Setup |
| 2 / 3-4 | 2.1 | User Registration & Login |
| 2 / 3-4 | 2.2 | Customer Module |
| 2 / 3-4 | 2.2.1 | Search & Filter |
| 2 / 3-4 | 2.2.2 | Professional Profiles |
| 2 / 3-4 | 2.2.3 | Quote Request |
| 2 / 3-4 | 2.3 | Professional Module |
| 2 / 3-4 | 2.3.1 | Profile & Portfolio |
| 2 / 3-4 | 2.3.2 | Availability Management |
| 2 / 3-4 | 2.4 | Database & API Integration |
| 3 / 5-6 | 3.1 | Service Booking & Tracking |
| 3 / 5-6 | 3.2 | Ratings & Reviews |
| 3 / 5-6 | 3.3 | Area-Based Promotion |
| 3 / 5-6 | 3.4 | Admin Management & Verification |
| 3 / 5-6 | 3.5 | Notifications & Integration |
| 4 / 7-8 | 4.1 | Unit & Integration Testing |
| 4 / 7-8 | 4.2 | System Testing |
| 4 / 7-8 | 4.3 | User Acceptance Testing |
| 4 / 7-8 | 4.4 | Bug Fixing & Refinement |
| 4 / 7-8 | 4.5 | Deployment |
| 4 / 7-8 | 4.6 | Documentation |

![Supplied WBS diagram](../../WBS.png)


## Appendix B. Requirements and traceability cards

This summary preserves the existing IDs. For the full acceptance criteria, consult docs/sprint-1/REQUIREMENTS.md. Active implementation evidence is in backend/src and backend/test; earlier Python artifacts are historical.

| ID | Requirement | WBS / evidence |
| --- | --- | --- |
| FR-01 | Guest browsing | 2.2; discovery screens and public API |
| FR-02 | Register and sign in | 2.1; serializers/auth routes; JWT tests |
| FR-03 | Search and filter | 2.2.1; discovery API and screens |
| FR-04 | Assess and compare profiles | 2.2.2; profile/compare screens |
| FR-05 | Request and answer quotes | 2.2.3; quote routes and ownership tests |
| FR-06 | Maintain business/portfolio | 2.3.1; profile/upload rules |
| FR-07 | Manage availability | 2.3.2; availability and request validators |
| FR-08 | Book and track service | 3.1; lifecycle/privacy/scheduling tests |
| FR-09 | Review completed service | 3.2; review and moderation tests |
| FR-10 | Promote by service/area | 3.3; payment scope/expiry/snapshot tests |
| FR-11 | Administer marketplace | 3.4; staff-only management |
| FR-12 | Updates and issue reports | 3.5; notification/report scoping |
| FR-13 | Business performance | 3; own/staff analytics |
| FR-14 | Recover/verify email | Extension; account code/session tests |
| FR-15 | Appointments/accept estimates | Extension; slots/revision/idempotency |
| FR-16 | Private request messaging | Extension; participant/read-receipt tests |
| FR-17 | Optional external integrations | 3-4; payment/push mocked tests |

| ID | Quality expectation | Measurement or gap |
| --- | --- | --- |
| NFR-01 | Authorization and privacy | Foreign-access and privilege checks |
| NFR-02 | Mobile usability | Main flows at 360 and 1000 logical px |
| NFR-03 | Accessibility | Labels/focus/targets; full audit open |
| NFR-04 | Data integrity | States, uniqueness and overlaps; load open |
| NFR-05 | Recoverable failure | Useful errors, retries, scoped idempotency |
| NFR-06 | Reproducible development | Setup/migrate/seed/check; clean install open |
| NFR-07 | Performance | Proposed <1 sec discovery; unbenchmarked |
| NFR-08 | Deployment configuration | HTTPS/DB/secrets; public deployment unproven |

Representative trace: FR-08 -> WBS 3.1 -> backend/src/marketplace.js and db.js -> Flutter activity/calendar -> booking lifecycle/privacy/overlap tests in backend/test/api.test.js -> real-user acceptance still required.


## Appendix C. Four fully described use cases

### UC-01: Book a professional
**Primary actor:** Customer. **Supporting participant:** Professional. **Trigger:** Customer selects Book. **Preconditions:** Authenticated customer; offered category and served area; provider accepting work.

**Main flow:** Select provider/service/area; select future appointment and duration; enter address/details; submit; backend validates rules and reservation conflicts; create one pending booking; notify professional; display the request in Activity.

**Alternatives:** If schedule_enabled is true, choose a published matching slot. If accepting an estimate, provide the current quote revision and copy agreed price/terms into the linked booking.

**Exceptions:** Past time, invalid duration, unavailable provider, wrong service/area, wrong slot, overlap or stale quote. Reject without a partial booking. **Success postcondition:** Pending booking and its reserved interval exist. **Failure postcondition:** No new booking from that failed attempt.

### UC-02: Request and accept a quotation
**Primary actor:** Customer. **Other participant:** Professional. **Trigger:** Customer needs an estimate. **Preconditions:** Customer authenticated; valid offered service and served area; provider available.

**Main flow:** Customer describes work and submits; professional receives a notification and replies with amount/terms; customer reads the current estimate; customer chooses a time/address and accepts; backend creates a linked pending booking with a price/terms snapshot.

**Exceptions:** Empty details, outsider access, unanswered quote, stale revision or appointment conflict. **Alternative:** Customer can leave a quote unaccepted. **Success postcondition:** One linked booking; quote reply frozen. **Retry:** Return the existing linked booking rather than create another.

### UC-03: Review completed work
**Primary actor:** Customer. **Trigger:** Customer reviews completed service. **Preconditions:** Customer owns the completed booking; no review exists for it.

**Main flow:** Open completed booking; enter rating 1-5 and comment; submit; backend checks completion/ownership/uniqueness; save review; visible review contributes to public rating.

**Exceptions:** Incomplete/foreign booking, duplicate review, invalid rating or missing required content. **Staff action:** Hide an inappropriate review; public ratings exclude it. **Success postcondition:** Exactly one review for that booking.

### UC-04: Purchase local promotion
**Primary actor:** Professional. **Supporting actors:** Administrator for manual confirmation, or configured payment gateway. **Preconditions:** Professional owns the profile; valid package/category/area.

**Main flow:** Select package and promotion scope; backend snapshots price/duration and records pending purchase; staff confirms received payment or backend validates hosted checkout; record start/expiry; label and boost only matching searches while active.

**Exceptions:** Missing gateway credentials, failed/tampered/risky payment, cancelled purchase or expired promotion. **Retry:** Confirmation cannot extend an already activated promotion. **Success postcondition:** One paid active promotion for the agreed scope and duration. Offline demo activation is a simulation.


## Appendix D. State and interaction sketches

### Booking state transitions
Pending -> Accepted -> Completed. Pending -> Rejected. Pending -> Cancelled. Accepted -> Cancelled. The professional accepts/rejects/completes; the customer cancels pending/accepted. Completed, rejected and cancelled are terminal.

### Promotion state transitions
Pending -> Paid after confirmation. Pending -> Cancelled through the administrative workflow. Paid promotions become inactive when their expiry is reached; expiry need not change their stored status. Payment-attempt states and promotion states are different.

### A booking's component interaction
Customer -> Flutter booking form -> API request with access token -> authentication/ownership checks -> schedule validation within transaction -> booking + notification saved -> JSON response -> Activity updated. Professional later changes status through another authorized request.

### Context diagram in words
Customer and professional interact with the app; staff interact with the admin console. The app/admin communicate with the API, which uses the database/media and optional email/payment/push services. Physical work happens outside the software boundary.

### DFD, ERD and UML: quick distinctions
A DFD models how data moves and is transformed; an ERD models entities and relationships; UML use-case diagrams model actors/goals, sequence diagrams model interactions and state diagrams model lifecycle transitions. No formal full set of these diagrams is claimed by this guide.


## Appendix E. Backlog and sprint preparation examples

These are proposed examples, not recorded historical sprint commitments. Do not present estimates, owners or outcomes here as completed team work.

| Candidate backlog item | Priority rationale | Acceptance evidence |
| --- | --- | --- |
| Verify migration end-to-end in Flutter | Preserve client/server compatibility | Real journey and uploaded-image display pass |
| Validate release-image behavior on devices | Complement passing API tests | Actual image selection/upload/display checklist |
| Execute real client/server journeys | Verify integration | Customer/professional/admin checklist with revision |
| Hold stakeholder acceptance sessions | Validate assumptions | Anonymized observations and named decisions |
| Verify optional provider integrations | Reduce external risk | Sandbox callback/device/email records |
| Benchmark discovery under stated load | Validate NFR-07 | Dataset, device/network, repetitions and timing |
| Reduce broad write serialization | Future throughput | Integrity retained with concurrency evidence |
| Add Bangla localization | Proposed user need | Translated flows reviewed and layout checked |

Example sprint goal: **Provide a dependable, clearly labeled faculty demonstration of the core service-request journey.**

Example selected work: verify migration against the real Flutter client; check image selection/upload/display; exercise search -> quote -> booking -> completion -> review with both roles; record remaining limitations; prepare offline fallback. Select only work fitting actual capacity.

Example Definition of Ready: actor/value understood; acceptance criteria and failures clear; API/data effects known; dependencies available or explicitly simulated; item small enough to deliver.

Example Definition of Done: agreed behavior works; critical negative checks pass; code reviewed; selected client/backend integrate; affected documentation updated; known limitations recorded; increment usable. Human acceptance must be recorded separately when required.

Example Daily Scrum note: completed quote ownership checks; next verify the real-device booking/review journey; blocker is device availability. This is a sample format, not a record of an actual ceremony.

Example retrospective action: add a document/CI impact check for runtime changes, with a named owner and a check in the next review.


## Appendix F. Worked project-management calculations

All numbers below are teaching examples. They are not actual SkillConnect costs, durations, velocity or earned-value records.

### PERT
For an integration task, optimistic O = 2 days, most likely M = 4 days, pessimistic P = 8 days. Expected duration = (2 + 4*4 + 8)/6 = **4.33 days**. Standard deviation = (P-O)/6 = **1 day**; variance = **1 day squared**.

### Critical path and float
Suppose A (requirements, 2 days) -> B (API, 4 days) -> D (integration, 2 days). In parallel after A, C (UI, 3 days) also precedes D. Path A-B-D = **8 days**; A-C-D = **7 days**. Critical path is A-B-D. C has **1 day total float** under these assumptions and no resource restrictions.

### Capacity and velocity
Suppose three people each have 10 working days and 60% planned feature capacity. Capacity = 3*10*0.60 = **18 person-days**. If the team completed 18, 22 and 20 points in prior sprints, average velocity = **20 points/sprint**. An 80-point remaining backlog suggests **four sprints** under unchanged conditions; this is a forecast, not a guarantee.

### Earned value
Suppose PV = 50,000 budget units, EV = 40,000 and AC = 45,000. Schedule variance SV = EV-PV = **-10,000**; cost variance CV = EV-AC = **-5,000**. SPI = 0.80 and CPI = 0.89: less budgeted work completed than planned, with inefficient cost use. Negative SV is not directly days late.

If total budget BAC = 100,000 and current cost efficiency is expected to continue, EAC = BAC/CPI = **112,500**; ETC = EAC-AC = **67,500**. Different forecasting assumptions need different EAC formulas.

### Risk score
On a 1-5 scale, likelihood 4 and impact 5 yield **20**. Compare with likelihood 2 and impact 3 yielding **6**. These ordinal scores prioritize discussion; they are not statistical expected losses.

### Promotion duration
A paid seven-day promotion gets one recorded start and expiry separated by seven days. Repeating confirmation preserves those times. A package price edit later does not change the already snapshotted purchase.


## Appendix G. Useful extra viva concepts

| Concept | Short answer with project relevance |
| --- | --- |
| Project vs product | Project is a temporary delivery effort; SkillConnect as a product can continue evolving after the academic project ends. |
| Charter | High-level authorization, objective, scope, stakeholders and boundaries; the proposal helps describe these but is not evidence of a signed charter. |
| Scope statement | Explicitly records included/excluded outcomes and acceptance boundaries. |
| WBS vs OBS | WBS decomposes work; an Organizational Breakdown Structure organizes responsibility. |
| Gantt vs network diagram | Gantt emphasizes time placement; a network emphasizes dependency relationships. |
| Lead and lag | Lead overlaps dependent work; lag delays the next activity after its predecessor. |
| Resource leveling | Adjust schedules to fit resource limits, potentially extending duration. |
| Resource smoothing | Adjust work within available float while preserving the required finish date. |
| Burnup | Shows completed work alongside total scope, making scope changes visible. |
| Kanban | A flow-oriented approach using visible work and work-in-progress limits; Scrum organizes work in sprints. |
| Throughput | Number of completed items per time period. |
| Lead time vs cycle time | Lead time spans request to delivery; cycle time spans starting active work to finishing. |
| Budget vs cost | Budget is the planned allowance; cost is actual resource expenditure. |
| Communication plan | Defines who needs which information, when and through which channel. |
| Escalation | Raise a blocker to the role able to resolve it, with clear impact and requested decision. |
| Severity vs priority | Severity is impact; priority is order of action. A demo-blocking defect may deserve urgent attention. |
| Risk owner vs action owner | Risk owner tracks overall exposure; action owner executes a particular response. |
| Residual risk | Risk remaining after the planned response. |
| Acceptance vs deployment | Acceptance approves outcomes; deployment installs/releases software. One does not automatically prove the other. |
| CI vs continuous delivery vs deployment | CI checks integrated changes; delivery keeps releases ready; continuous deployment automatically releases qualifying changes. Existing CI does not prove production deployment. |
| Backup vs rollback | Backup preserves recoverable data; rollback returns software/configuration to an earlier state. DB changes may need separate recovery planning. |
| Audit trail | Recorded who/what/when for important changes; full compliance-grade auditing is not proved here. |
| Technical feasibility vs market viability | Working code shows technical progress; real demand and sustainable economics require separate evidence. |
| Idempotency | Repeating an operation preserves its intended result; quote acceptance and promotion confirmation have scoped protections. |
| ACID | Atomicity, Consistency, Isolation and Durability; transactions support reliable multi-step data updates. |
| Normalization | Organize data to reduce duplication and update anomalies; category/area join tables model many-to-many relationships. |
| REST | Resource-oriented HTTP API design; the app exchanges JSON with routes for professionals, quotes and bookings. |
| CORS | Browser rules for cross-origin requests; it is not a substitute for authentication/authorization. |
| TLS/HTTPS | Protect transport confidentiality/integrity; it does not alone authorize a user's action. |
| Stakeholder vs actor | Stakeholder is affected by the product; actor interacts with it. Faculty can be a stakeholder without being an app actor. |


## Appendix H. Evidence, references and honesty checklist

### Local sources inspected
WBS.png; historical proposal originally named SkillConnect_2_Page_Proposal_Python.pdf and now retained as SkillConnect_Project_Proposal.pdf; README.md; docs/sprint-1/REQUIREMENTS.md, PLAN.md, STAKEHOLDERS.md, DESIGN.md and FLOWS_WIREFRAMES.md; docs/API.md, PROPOSAL_COVERAGE.md, FACULTY_DEMO.md, APP_UPDATES.md, RELEASE_1_1_1_VALIDATION.md and JAVASCRIPT_MIGRATION.md; package.json; backend/package.json; Makefile; .github/workflows/ci.yml; backend/src app, config, auth, db, schema, marketplace, admin, uploads, payments and legacy import; backend/test; mobile/lib API, demo, screens and mobile/test. The retired Python source was inspected early in the analysis, before the concurrent migration removed it.

The analysis used the working tree, including its concurrent Node migration, not just the latest Git commit. Product source was not modified to prepare this guide. Final fresh backend observation: 35 passed / 0 failed; npm check passed. No fresh Flutter suite, public deployment, provider test or user acceptance session is claimed.

### Primary references for checking terminology
- [Scrum Guide: official definition and terminology](https://scrumguides.org/scrum-guide.html). See the guide when checking accountabilities, events and artifact commitments; project examples here are adaptations, not proof of Scrum compliance.
- [Agile Manifesto principles](https://agilemanifesto.org/principles). Supports adaptive delivery, useful software and regular reflection; SkillConnect examples are based on local project evidence.
- [Agile Alliance: Extreme Programming](https://agilealliance.org/glossary/xp/). Reference for XP values and engineering practices; actual use must be demonstrated separately.
- [NASA WBS guidance](https://www.nasa.gov/ocfo/ppc-corner/ppc-guidance-documents/). General reference for scope decomposition; the four-sprint SkillConnect WBS is the supplied local artifact.
- [NASA systems engineering requirements appendix](https://www.nasa.gov/reference/system-engineering-handbook-appendix/). Reference for requirements and verification matrices.
- [NASA verification and validation plan outline](https://www.nasa.gov/reference/appendix-i-verification-and-validation-plan-outline/). Supports the distinction between specification conformance and intended-user expectations.

### Before you speak, check these claims
Use actual names/dates for team work. Distinguish planned sprints from recorded execution. Say which backend is running. Distinguish historical tests from the fresh observation. Explain the offline demo as local simulation. Do not claim live payments, real push, conducted interviews, production uptime or completed UAT without evidence.

### Your final practice routine
First 20 minutes: quick revision, project pitch and model choice. Next 30: SRS, requirements, use cases and exceptions. Next 30: WBS, backlog, Scrum and XP. Next 20: calculations, testing and difficult follow-ups. Last 10: rehearse the customer/professional journey and an honest explanation of remaining gaps. Adjust time to your preparation needs.
