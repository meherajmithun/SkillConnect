# Part 2 — Requirements and Use Cases

## 03. SRS and requirements specification

### Q035 [CORE] What is SRS?
Software Requirements Specification. It documents what a system must do, its quality expectations, external interfaces, constraints and acceptance conditions so stakeholders can review a shared baseline.

### Q036 [CORE] Where is your project's SRS?
The repository has a proposal and docs/sprint-1/REQUIREMENTS.md containing scope, FR/NFR IDs, acceptance criteria and traceability. This is the available requirements baseline; a separately approved formal SRS is not shown.

### Q037 What should a complete SRS contain?
Purpose and scope, stakeholders, overall description, assumptions, functional requirements, quality requirements, interfaces, data rules, use cases, constraints, acceptance criteria and traceability.

### Q038 Why is an SRS necessary?
It reduces misunderstanding, controls scope and provides a basis for design and testing. A booking requirement should state valid actors and transitions so implementation and evaluation agree.

### Q039 What are the characteristics of a good requirement?
It should be clear, necessary, feasible, consistent, testable and traceable. Prefer one specific obligation over vague claims such as 'the application must be fast.'

### Q040 What is an ambiguous requirement?
A statement with multiple interpretations. 'Show nearby professionals' is ambiguous until we define the reference location, distance method and filtering behavior.

### Q041 What is an atomic requirement?
A requirement addressing one identifiable obligation. Separate registration, password reset and email verification so each can be implemented and tested independently.

### Q042 What is a verifiable requirement?
One with an objective check. 'Only the owning customer may review a completed booking once' can be checked through success, foreign-user, duplicate and incomplete-booking tests.

### Q043 What is a requirements baseline?
A reviewed version used as a reference for development and controlled changes. SkillConnect has a prepared baseline; named stakeholder approval is still an open item.

### Q044 What is a requirement ID?
A stable identifier such as FR-08 for booking and tracking. It links a requirement to design, code, tests, backlog items and changes.

### Q045 [CORE] What is a Requirements Traceability Matrix?
An RTM links requirements to their implementation and validation evidence. Example: FR-09 -> review serializer/route -> completed-booking and duplicate-review tests -> WBS 3.2.

### Q046 What is forward traceability?
Following a requirement into design, implementation and tests. It helps show that every agreed requirement is delivered and checked.

### Q047 What is backward traceability?
Following code or a test back to its requirement or justified change. It helps detect unnecessary scope and explain why a feature exists.

### Q048 SRS and design document: how do they differ?
SRS states required behavior and quality. Design explains how components, data structures and interfaces achieve it. In this repository, REQUIREMENTS.md and DESIGN.md have different purposes.

### Q049 SRS and WBS: how do they differ?
SRS defines the required product. WBS decomposes the work needed to deliver it. A review requirement becomes design, implementation and testing work under WBS 3.2 and Sprint 4 checks.

### Q050 Does Agile mean no SRS or documentation?
No. Agile values useful documentation alongside working software. SkillConnect needs written access rules, booking states and payment requirements because mistakes can affect users and data.

### Q051 What are external interface requirements?
Requirements about interaction with users, devices and other systems. SkillConnect has Flutter screens, a JSON REST API, image uploads and optional email, payment and push interfaces.

### Q052 How would you improve the current SRS?
Obtain stakeholder review, resolve open assumptions, define measured service levels, complete interface/error details and maintain a fuller requirement-to-test matrix. Do not replace evidence gaps with invented approvals.


## 04. Requirements engineering and stakeholder work

### Q053 [CORE] What is requirements engineering?
The systematic process of eliciting, analyzing, specifying, validating and managing stakeholder needs and system requirements throughout the project.

### Q054 [CORE] How did you identify requirements for this project?
The documented analysis uses the proposal, supplied WBS, existing documents, source and tests. Stakeholder interviews are proposed, but no completed interview findings are recorded.

### Q055 What is elicitation?
Discovering stakeholder needs through methods such as interviews, observation, workshops, document analysis and prototypes. In SkillConnect, document and code analysis provide the existing evidence.

### Q056 Which elicitation methods would be useful here?
Interview customers and professionals, observe provider-search behavior, review complaint handling with staff and run prototype tasks. These would validate assumptions about trust, pricing and availability.

### Q057 What does your stakeholder research plan propose?
Three customers, three professionals and one administrator, with 20-30 minute sessions. This is a proposed formative sample, not completed research or a representative market survey.

### Q058 What is requirements analysis?
Checking needs for conflicts, duplication, feasibility, priority and dependencies. For example, decide how customer booking freedom interacts with a professional's published-slot restrictions.

### Q059 Give a conflict between stakeholders.
A professional may want maximum paid visibility, while customers want quality results. SkillConnect limits the sponsorship boost, labels sponsored profiles and retains rating and distance sorting.

### Q060 What is requirements negotiation?
Resolving conflicting needs into an agreed, feasible decision. For example, support manual promotion payment confirmation when live gateway setup cannot fit the initial delivery constraints.

### Q061 [CORE] What is requirements validation?
Checking that requirements are understandable, consistent, feasible and reflect stakeholder needs. Reviews, prototype walkthroughs and acceptance scenarios help; passing code tests alone cannot prove user agreement.

### Q062 What is requirements management?
Maintaining IDs, versions, priorities, dependencies and change history. A booking-rule change should update its requirement, affected API/UI, tests and backlog entry together.

### Q063 What is MoSCoW prioritization?
Must, Should, Could and Won't for the relevant time period. SkillConnect's register uses Must and Should, plus Extension as a scope label; Extension is not a standard MoSCoW category.

### Q064 What is an assumption?
Something believed true until confirmed. Examples include English UI being acceptable, Dhaka demonstration areas being suitable and manual promotion confirmation remaining usable.

### Q065 What is a dependency?
Something work relies on. Reviews depend on completed bookings; booking ownership depends on authentication; live push depends on Firebase/APNs configuration.

### Q066 What is feasibility analysis?
Assessing whether a proposal is achievable technically, operationally, economically and within the schedule. Existing code demonstrates some technical feasibility; live operation and business viability still need validation.

### Q067 What is RACI?
Responsible performs the work; Accountable owns the decision; Consulted provides input; Informed receives updates. The stakeholder document assigns these roles without naming team members.

### Q068 What is stakeholder analysis?
Identifying who is affected, their needs, influence and involvement. Customers, professionals, administrators, the sponsor and faculty need different review activities.

### Q069 How would you handle a new Bangla-language requirement?
Clarify languages and affected screens, estimate localization and testing work, assess the deadline, obtain a priority decision and update the backlog. It is a proposed change, not an existing feature.

### Q070 What is an acceptance criterion? Give one.
A specific condition for accepting work. Given an owned completed booking, the customer may submit one rating from 1 to 5; duplicate or foreign-booking reviews are rejected.


## 05. Functional requirements and business rules

### Q071 [CORE] What is a functional requirement?
A required behavior or capability. SkillConnect must let a customer search professionals by category and area, request a quotation and create a valid booking.

### Q072 List the main functional requirements.
Registration/login, guest search, profile comparison, quote request/reply, business and portfolio editing, availability, booking tracking, reviews, promotions, administration, notifications and reports.

### Q073 Can guests use the system?
Guests can browse catalogs, search and inspect public profiles. Protected actions such as creating bookings or quotation requests require authentication and the appropriate role.

### Q074 How are customer and professional accounts different?
Customers initiate service requests and review completed work. Professionals manage their business information, availability, quotation replies, booking decisions and promotions.

### Q075 Can a user register as an administrator?
Public registration must not grant staff privileges. Backend checks prevent role/staff escalation; administrative access is provisioned through trusted operational procedures.

### Q076 What search options are implemented?
Service category, area, text, minimum rating and availability filters, with recommended, rating and distance sorting. Coordinates support distance filtering; Flutter uses the selected area's location.

### Q077 How does profile comparison work?
The Flutter interface lets customers compare selected professional profiles, up to three. Relevant information includes ratings, experience, starting price, availability and profile evidence.

### Q078 How do quotation requests work?
A customer selects an offered service and served area and describes the work. Only the requested professional can reply with a positive estimate and included-work terms.

### Q079 [CORE] What happens when a customer accepts a quotation?
The system verifies the current quotation revision, records a snapshot of price and terms and creates one linked booking. The booking still requires professional acceptance.

### Q080 What is the booking lifecycle?
A new booking is pending. The professional can accept or reject pending work and complete accepted work. The customer can cancel pending or accepted work; terminal states cannot be reopened.

### Q081 What does professional availability mean?
A professional can pause new requests. This does not remove previously accepted work. Published appointment slots can also restrict booking times when scheduling is enabled.

### Q082 [CORE] What are the review rules?
Only the owning customer can review a completed booking, once, with a rating from 1 to 5. Staff can hide a review; hidden reviews are excluded from public rating calculations.

### Q083 How do promotions work?
A professional selects a package, category and area. Purchase snapshots price and duration; payment confirmation starts the promotion. Sponsorship applies only to matching searches while active.

### Q084 How does professional verification work?
Authorized staff decide whether to mark a professional verified. The professional cannot self-verify. The badge represents a staff decision, not an automatic guarantee of service quality.

### Q085 What can administrators do?
Manage users, service/area catalogs and packages; verify professionals, moderate reviews, monitor requests and resolve reports. The active implementation uses a Node browser admin console with staff-protected APIs.

### Q086 What notifications and messaging exist?
Request changes and messages create in-app notifications. Private conversations belong to booking or quotation participants. Native push requires separate provider setup and device permission.

### Q087 What account-recovery functions exist?
Email verification and password reset use expiring single-use codes, attempt limits and session revocation after reset. Console email and offline demo codes are development simulations.

### Q088 What is a business rule, compared with a feature?
A feature is a capability, such as reviewing services. A business rule controls when it is allowed, such as one review only after an owned booking is completed.


## 06. Non-functional requirements

### Q089 [CORE] What is a non-functional requirement?
A quality expectation or operating condition. Examples are privacy, security, responsiveness, accessibility, reliability and reproducible deployment.

### Q090 [CORE] Give three non-functional requirements from this project.
Restrict private requests to authorized participants; preserve valid booking/payment data under failures; provide usable mobile layouts and clear error recovery. Performance also has a proposed measurable target.

### Q091 How does the project address security?
Passwords are hashed, JWTs authenticate requests, role/ownership checks protect operations and the client stores tokens securely. Production configuration needs HTTPS, restricted origins and protected secrets.

### Q092 Authentication and authorization: what is the difference?
Authentication confirms who a user is. Authorization decides what that user may do. A logged-in customer must still be denied access to another customer's private booking.

### Q093 What is your performance requirement?
NFR-07 proposes discovery responses within one second across 20 warm seeded-local requests. That target was not benchmarked in the planning baseline and is not a production performance guarantee.

### Q094 What is reliability in SkillConnect?
Requests should preserve consistent data and recover predictably. Duplicate quotation acceptance returns the same booking; payment confirmation must not extend an already activated promotion.

### Q095 What is availability as a software quality?
The ability of the service to be accessible when needed. It differs from a professional's work availability. No measured production uptime SLA is established in the repository.

### Q096 What is usability?
How easily users can complete goals and recover from mistakes. SkillConnect's tasks include finding a provider, requesting a quote and locating its status with understandable labels.

### Q097 What accessibility needs are documented?
Labeled inputs, visible keyboard focus, status text in addition to color, at least 44px prototype touch targets and a goal of AA text contrast. A complete accessibility audit remains open.

### Q098 What is maintainability?
How easily software can be understood, changed and checked. Modules, readable API contracts, requirement IDs, migrations and automated tests support it; stale documents weaken it.

### Q099 What is scalability? Is it proved?
Handling increased users and workload without unacceptable degradation. PostgreSQL support provides a deployment option, but large-scale capacity is unproven; the newer backend also has broad write serialization and in-memory filtering.

### Q100 What is data integrity?
Keeping data accurate and relationships valid. Foreign keys, unique booking-review relationships, state validation and transactional booking/payment operations help enforce SkillConnect's rules.

### Q101 How do you test a non-functional requirement?
Use measurable checks: foreign-user access tests for privacy, timed discovery requests for performance, narrow-screen tasks for usability and concurrent booking tests for integrity.

### Q102 Functional or non-functional: 'only participants can read messages'?
It is a functional access-control rule supporting the non-functional privacy objective. Classification can overlap; define the observable behavior and test it clearly.


## 07. Use cases, actors and modeling

### Q103 [CORE] What is a use case?
A description of how an actor interacts with the system to achieve a goal. 'Book a professional' includes its trigger, preconditions, main flow, alternatives and outcome.

### Q104 [CORE] Who are the actors in SkillConnect?
Guest, customer, professional and administrator are human actors. Payment gateway, email service and push provider can be supporting external actors when those integrations are used.

### Q105 What is a primary actor?
The actor pursuing the goal. A customer is the primary actor for requesting a quotation; the professional participates when replying.

### Q106 What is a supporting actor?
An external participant providing a service to the system. SSLCommerz supports promotion checkout; it is not the professional initiating the purchase.

### Q107 What is the system boundary?
The boundary defining what SkillConnect implements. Customer/professional applications and backend workflows are inside; physical service delivery and external provider systems are outside.

### Q108 Give five main customer use cases.
Search professionals, compare profiles, request a quotation, book and track a service, and review completed work. Messaging and reporting support these journeys.

### Q109 Give five professional use cases.
Maintain a profile, manage portfolio and availability, reply to a quotation, accept/complete bookings, and purchase targeted promotion.

### Q110 Give four administrator use cases.
Verify professionals, manage catalogs/packages, moderate reviews and resolve reports. Staff can also monitor marketplace activity and confirm manual promotion payments.

### Q111 [CORE] Explain the booking use case briefly.
A signed-in customer selects a professional, service, area, future time and address. The backend validates ownership rules and availability, creates a pending booking and notifies the professional.

### Q112 What is a precondition?
A condition that must already hold before a use case starts. For booking, the actor must have a customer account and the selected professional/service must be available for the request.

### Q113 What is a postcondition?
A condition after the use case finishes. Successful booking leaves one pending request with the correct participants and appointment reservation; failure leaves no partial booking.

### Q114 What is an alternative flow?
A valid variation from the main flow. A customer can book directly or accept a replied quotation; both lead to a booking, but quotation acceptance carries agreed price/terms.

### Q115 What is an exception flow?
A failure or blocked path. If the selected time overlaps a reservation, reject booking and explain that the customer must choose another appointment.

### Q116 What is UML include?
A relationship where one use case incorporates another's behavior. A proposed model could have booking include schedule validation. Treat login as a precondition if the user is already authenticated.

### Q117 What is UML extend?
A conditional addition at an extension point. A proposed 'Show sponsored results' behavior can extend discovery when matching paid active promotions exist. This is modeling guidance, not an existing UML artifact.

### Q118 Use case, user story and sequence diagram: how do they differ?
A use case details an actor-system flow; a user story states value concisely; a sequence diagram shows message order between components. They describe related work at different levels.


## 08. Exceptions and failure handling

### Q119 [CORE] What do you mean by an exception?
An unexpected runtime failure or a use-case failure path. In SkillConnect, invalid input, unauthorized access, unavailable providers and failed external services need predictable handling.

### Q120 How are validation failures handled?
The backend rejects invalid requests with explanatory errors; the Flutter API converts error responses into ApiException for the UI. An unsuccessful request must not silently create partial records.

### Q121 What happens when a guest tries to book?
Authentication is required for protected API actions. The interface should guide the guest to sign in; the backend still enforces the rule if the UI is bypassed.

### Q122 What happens when a professional is unavailable?
New service requests are rejected with a clear availability message. Existing work remains accessible; the customer can choose another provider or try again later.

### Q123 [CORE] What if two customers book the same time?
The active Node backend validates conflicts inside serialized write transactions. PostgreSQL uses a transaction advisory lock; SQLite queues operations with immediate transactions. Concurrent tests exercise conflicts, but production load still needs evaluation.

### Q124 What if the quotation changed before acceptance?
The customer submits the quotation revision. A stale revision is rejected so the customer must refresh and accept the current estimate; old pricing is not silently substituted.

### Q125 What if the customer presses Accept estimate twice?
Acceptance is idempotent: the already linked booking is returned. A unique quotation-to-booking relationship and transaction checks help avoid duplication.

### Q126 What if someone reviews an incomplete booking?
The backend rejects the request. Review creation requires the owning customer and a completed booking; a duplicate review is also blocked.

### Q127 What if an outsider reads private messages?
Participant checks deny access. Private conversation information is not made available merely because a user knows or guesses its booking/quotation identifier.

### Q128 What if the payment browser says success?
A browser return alone cannot activate a promotion. The backend must independently verify provider status, transaction/validation identifiers, currency and the expected amount.

### Q129 What if a payment callback is received twice?
Confirmation must be idempotent. An already activated promotion is not extended again; repeated callbacks should preserve the original recorded activation.

### Q130 What if an email code expires or is guessed repeatedly?
Codes expire after 15 minutes and lock after five wrong attempts. Resending invalidates earlier codes; successful use consumes the code.

### Q131 What if the live server is unreachable?
The Flutter app keeps its layout visible and presents connection/retry guidance. The separate offline demo supports local sample workflows but does not synchronize real customer/professional data.

### Q132 What if native push fails?
In-app notifications remain available. The worker tracks each device, retries failed deliveries and removes invalid tokens. At-least-once delivery means a crash can still cause duplicates.

### Q133 What if an image upload is invalid?
The backend rejects invalid image content and unauthorized changes. The latest image-upload test passes for a valid image and checks invalid files and foreign deletion. This is API evidence, not a complete real-device release check.

### Q134 Which HTTP statuses should you understand?
200 success, 201 created, 204 success without a body, 400 invalid request, 401 missing/invalid authentication, 403 forbidden, 404 missing or hidden resource, 429 rate limit and 500 server failure.
