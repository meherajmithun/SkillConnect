# Part 4 — Testing, Architecture, and Viva Questions

## 14. Testing, quality assurance and acceptance

### Q221 [CORE] What is the difference between verification and validation?
Verification checks conformance to specified requirements. Validation checks fitness for intended user needs. Permission tests verify rules; customer/professional acceptance sessions help validate the product.

### Q222 QA and testing: how do they differ?
Quality assurance improves the process used to prevent defects. Testing evaluates behavior and detects defects. Reviews, standards and traceability complement executable checks.

### Q223 What is unit testing?
Testing a small component in isolation, such as a validator. Not every backend test is a unit test; HTTP/database workflow tests are broader integration tests.

### Q224 What is integration testing here?
Testing collaborating components, such as API routes, authentication, database transactions and notification creation during a booking workflow.

### Q225 What is system testing?
Checking the complete integrated application's behavior. For SkillConnect, use the real Flutter client against the selected backend for customer, professional and administrator journeys.

### Q226 [CORE] What is User Acceptance Testing?
Intended users evaluate whether the system supports agreed tasks and business needs. Recorded customer, professional and staff sign-off remains open in the project documents.

### Q227 What is regression testing?
Rechecking existing behavior after changes. A booking or backend migration change should preserve request ownership, state transitions, reviews and payment idempotency.

### Q228 What is smoke testing?
A short check that essential functions work well enough for deeper testing: app starts, API health works, login succeeds and discovery loads.

### Q229 What is black-box testing?
Testing externally visible behavior without relying on internal structure. Try valid/invalid booking requests and check responses and resulting state.

### Q230 What is white-box testing?
Testing with knowledge of implementation structure, such as branches and exception paths. It can help expose untested payment or scheduling branches.

### Q231 Give boundary-value tests from this project.
Ratings 1 and 5 should pass; 0 and 6 should fail. Appointment durations use 30-480 minutes. Also test expired codes, maximum message length and past appointment times.

### Q232 What is negative testing?
Trying invalid or forbidden actions: foreign booking access, duplicate reviews, stale quotation acceptance, overlapping appointments and tampered payment amounts.

### Q233 [CORE] What are the current observed test results?
The latest Node backend run passed all 35 tests; syntax and formatting checks also passed. This guide did not rerun Flutter or exercise real providers/devices. Passing local tests does not prove production readiness.

### Q234 Do mocked payment/push tests prove live integration works?
No. They test our response handling and rules. Real provider checks require configured credentials, network delivery, reachable callbacks and real target devices.

### Q235 What are release acceptance criteria?
Agreed critical journeys pass, major defects are resolved or explicitly accepted, deployment/configuration is checked and handover evidence exists. Release acceptance is broader than building an APK.

### Q236 What should a defect report contain?
Environment/revision, reproduction steps, expected and actual result, severity, evidence and owner. Reproduce failures and record the successful verification after a correction rather than keeping stale defect status.


## 15. Risks, constraints, limitations and change control

### Q237 [CORE] Constraint and limitation: what is the difference?
A constraint restricts choices, such as an eight-week plan or unavailable credentials. A limitation describes a current capability boundary, such as no escrow or live GPS tracking.

### Q238 [CORE] What are your main constraints?
The academic timeline, available team/device capacity, selected technology, hosting resources and external email/payment/push credentials. Actual budget and team size are not recorded.

### Q239 [CORE] What are your project's limitations?
No escrow/refunds, route distance, live GPS tracking or automated identity-document verification. Offline demo data is per-device, and production integrations/UAT require additional evidence.

### Q240 Risk and issue: how do they differ?
A risk is an uncertain event that may affect objectives. An issue is already happening. Possible provider delays are a risk; an observed failing test becomes an issue until resolved and verified.

### Q241 What is a risk register?
A list of risks, likelihood, impact, owner and response. PLAN.md identifies unvalidated needs, missing devices/credentials, unknown capacity, setup differences and documentation drift.

### Q242 What is risk exposure?
A prioritization estimate based on likelihood and impact. A simple ordinal score can be probability rating times impact rating; it is a planning aid, not a measured financial loss.

### Q243 What are four risk-response strategies?
Avoid, mitigate, transfer and accept. Use manual confirmation to mitigate gateway dependency, test overlap rules to reduce booking risk and explicitly accept a deferred optional feature.

### Q244 Mitigation and contingency: how do they differ?
Mitigation reduces likelihood or impact before the problem occurs. Contingency defines what to do if it occurs, such as using the offline demo when live connectivity fails during the viva.

### Q245 How would you manage a faculty-requested feature tomorrow?
Clarify the need, compare it with current scope and estimate impact. Record it as a change/backlog item with priority; do not promise an untested addition just to satisfy the request immediately.

### Q246 What is a change request?
A recorded proposal changing agreed scope or behavior, with rationale, impact and decision. Adding refunds affects payments, data, administration, tests and operations.

### Q247 What is configuration management?
Controlling versions of source, documents, settings and builds. Git history, dependency locks, migrations and APK version codes help connect a release to its evidence.

### Q248 What is scope validation?
Obtaining formal acceptance of completed deliverables from authorized stakeholders. Internal tests and a prototype do not substitute for documented acceptance.

### Q249 What is a single point of failure here?
A single hosted backend/database or unsupervised worker could stop an essential service. Production recovery, backups and monitoring are needed; the repository does not establish high availability.

### Q250 What is a practical fallback for tomorrow's viva?
Prepare the offline demo for both roles and explain its local simulations. Keep the WBS, requirements and known limits available so connectivity failure does not prevent discussion.


## 16. Architecture and implementation defense

### Q251 [CORE] What is your current architecture?
A Flutter client communicates through a Node.js/Express JSON REST API with PostgreSQL for deployment or SQLite locally. The browser staff console uses protected APIs; optional SMTP, SSLCommerz and FCM are external integrations.

### Q252 [CORE] Why does the proposal say Python while package.json says Node?
The retained proposal is historical and originally selected Python. The active backend was migrated to JavaScript/Node.js; the README, setup and CI now reflect that. The product requirements and Flutter API contract were preserved.

### Q253 Why Flutter?
It provides one Dart UI codebase with Android, iOS and web support. The repository includes these platform targets, but iOS signing and real-device verification require separate setup.

### Q254 Why was Django selected originally?
It provides authentication support, an ORM, migrations and an admin interface; DRF provides API tools. These suit a relational marketplace with role checks and administrative workflows.

### Q255 What does the newer Node backend use?
Node.js/Express routes, JWT authentication, explicit SQL access for SQLite/PostgreSQL, a browser admin console and integrations for email, images, payments and push.

### Q256 Why PostgreSQL, and why SQLite locally?
PostgreSQL supports a server-based relational deployment; SQLite is easy for local development/testing. Configurable support does not prove the production workload has been tested.

### Q257 What are the main database entities?
Users, professionals, categories, areas, portfolio items, quotes, bookings, reviews, slots, packages, promotions, notifications, reports, messages, payments and device/push records.

### Q258 Explain important database relationships.
One professional profile belongs to one user; professionals serve many categories/areas. A booking links a customer and professional, a review belongs to one booking, and an accepted quotation links to one booking.

### Q259 Why use foreign keys and unique constraints?
Foreign keys preserve valid relationships. Unique booking-review and quotation-booking links reinforce one-review and one-accepted-booking rules even if application logic is retried.

### Q260 [CORE] How do you prevent duplicate or partial work?
Use transactions, validation and uniqueness/idempotency checks. Quotation acceptance and promotion activation preserve one result when repeated; broader concurrency and failure recovery still need production evaluation.

### Q261 How are tokens handled?
Access JWTs authenticate API requests; refresh tokens renew sessions and rotate. Flutter stores tokens through secure storage. Password reset revokes sessions; logout revokes refresh use, not necessarily every already issued access token immediately.

### Q262 How is distance calculated?
From coordinates using geographical distance, not road routing or live GPS tracking. The Flutter search uses the selected area's center; the newer API accepts a supplied coordinate pair.

### Q263 What ranking algorithm is used?
Recommended sorting combines rating, profile-quality signals, a bounded sponsorship boost and distance penalty. The newer Node formula is deterministic; it is not machine learning.

### Q264 How does private messaging update?
The Flutter screen polls about every 15 seconds while active, with refresh and pagination. It pauses in the background; this is not a WebSocket chat implementation.

### Q265 What is the difference between live mode and offline demo mode?
Live mode shares data through the API/database. Offline mode saves sample data on one device, simulates providers and payments, and cannot connect customers on different phones.

### Q266 What is needed for production deployment?
Configure the active Node backend with HTTPS/PostgreSQL/secrets/persistent media, verify the real client and providers, measure deployment behavior and obtain acceptance. Source, passing local tests and APKs alone do not provision hosting.


## 17. Faculty follow-ups and difficult questions

### Q267 [CORE] If you say Agile, why do your sprints look like Waterfall phases?
The WBS is a high-level academic roadmap. A Scrum implementation should still analyze, build and test within development sprints, deliver usable increments and revisit earlier decisions rather than enforce one-way phases.

### Q268 [CORE] If Sprint 1 is only planning, is that strict Scrum?
A planning-only sprint is a limitation of this roadmap. Scrum expects usable product increments; we can describe the plan as Scrum-based and improve it by delivering an early working vertical slice.

### Q269 Why do Sprint 2/3 features already exist in Sprint 1 documents?
The planning package was prepared against an existing implementation. It documents and traces that code; it does not claim those later-phase features were newly built during Sprint 1.

### Q270 [CORE] Did you really interview users?
The repository does not record completed interviews. Requirements were prepared from documents/code, and a stakeholder research plan proposes sessions. I should distinguish assumptions from validated findings.

### Q271 [CORE] Did you actually perform UAT?
Recorded customer/professional/staff sign-off is still open. Automated tests, an APK build and a faculty demonstration are different forms of evidence and do not automatically complete UAT.

### Q272 Is the app online or offline?
The live app requires a reachable backend for shared data. The faculty-demo APK provides a separate interactive offline store. The mode and its limitations should be visible during the demonstration.

### Q273 Are the demonstration providers real?
No. Seeded provider details and work examples are illustrative. Demo contact and payment behavior are simulations and should not be presented as real commercial activity.

### Q274 Are you taking payments for the physical service?
The integration concerns professional promotions. Service-booking escrow, payment settlement and refunds are outside the implemented scope.

### Q275 Is paid promotion guaranteed to place someone first?
No. Sponsorship is scoped and bounded in recommended ranking. Rating and distance remain relevant, and dedicated rating/distance sorts remain available.

### Q276 Does email verification verify professional competence?
No. Email verification proves control of an email address. The professional badge is a separate staff decision and does not guarantee competence or service results.

### Q277 What if a professional marks poor work completed?
Completion follows the implemented professional-controlled state rule. Customer confirmation, dispute workflows and evidence-based settlement are potential improvements; reports/moderation do not equal a complete dispute system.

### Q278 Can you guarantee no fake reviews?
The system limits reviews to owned completed bookings and one per booking. That reduces simple abuse but cannot guarantee that collusion or dishonest service records never occur.

### Q279 Can you guarantee no payment or booking duplication?
Specific operations have transactional and idempotency protections and tests. I would explain those guarantees' scope rather than claim every request or all distributed failure cases are impossible.

### Q280 Why not add every feature before release?
Each feature adds work, dependencies and test needs. Prioritize a dependable core journey within capacity, then evaluate optional work through feedback and backlog decisions.

### Q281 What is your biggest technical weakness?
Production scalability and provider checks are incomplete. The Node backend serializes writes broadly and loads discovery data before filtering, so it needs benchmarking before larger-scale operation. Local tests passing is useful but limited evidence.

### Q282 What is your biggest project-management weakness?
Named ownership, real schedule/capacity, stakeholder approval and actual Scrum execution records are missing. Assigning and recording these would strengthen accountability and evidence.

### Q283 What would you do differently next time?
Validate user assumptions earlier, record decisions and sprint evidence as work happens, deliver small usable slices and keep documentation/CI synchronized with architecture changes.

### Q284 [CORE] What is your final project defense?
The project demonstrates a useful local marketplace design with implemented core workflows and substantial rule-testing evidence. Its documented Scrum-based plan is suitable for feedback-driven development; production readiness and acceptance require the remaining concrete checks.
