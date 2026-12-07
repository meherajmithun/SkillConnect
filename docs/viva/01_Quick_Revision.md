# Part 1 — Quick Revision and Project Basics

## Read this first

Project management, software engineering and project-specific questions with short spoken answers. Prepared on 13 October 2026 for revision before the viva on 14 October 2026. This is a broad question bank, not a prediction of every question your faculty may ask.

Read the quick revision sheet first. Then study the starred questions, the WBS, the use-case cards and the worked calculations. Practice each answer aloud in 20-40 seconds. Use the pattern: **definition + SkillConnect example + reason or evidence**. Give your actual team members' names and dates when asked; the repository does not supply them.

**Evidence key:** Implemented = found in source; documented = found in the proposal/planning files; proposed = an example or future target. A feature being implemented does not prove live deployment, stakeholder approval or successful provider integration.

**Technology fact to get right:** The active project uses Flutter/Dart + Node.js/Express + PostgreSQL, with SQLite for local development. The Python/Django source has been retired; README, Makefile and CI use Node. The retained SkillConnect_Project_Proposal.pdf still describes Python as the historical choice. Explain this as an implementation change; distinguish the development model (Scrum), business model (freemium marketplace) and technology stack.

**Validation fact:** The latest fresh `npm test` run passed all 35 Node backend tests, including image upload. `npm run check` passed syntax and formatting checks. This guide did not change product source. Flutter results in project documents are historical; no fresh Flutter run is claimed here. Real-device UAT, public deployment and credential-dependent provider verification remain separate checks.

**Process fact:** WBS.png explicitly labels Agile Scrum and four two-week sprints. Planning documents use relative weeks, role-based owners and proposed ceremonies. There are no recorded named stakeholder approvals, completed interviews, actual velocity or full ceremony logs. Describe Scrum as the documented approach; do not invent evidence of every practice.


## Quick revision: the answers to learn tonight

| Faculty asks | Short answer to practice |
| --- | --- |
| What is SkillConnect? | A local marketplace connecting customers with skilled professionals through discovery, quotations, bookings, reviews and targeted promotions. |
| Which development model? | Agile, using a Scrum-based iterative and incremental plan; our WBS has four two-week sprints. |
| Why does it fit? | We can develop customer and professional journeys in small increments and adjust requirements after feedback. |
| Which business model? | A freemium two-sided marketplace, with paid category-and-area-specific professional promotions. |
| What is SRS? | Software Requirements Specification: the agreed description of scope, behavior, quality needs, interfaces and constraints. |
| What is your SRS evidence? | The proposal plus docs/sprint-1/REQUIREMENTS.md, with FR-01 to FR-17, NFR-01 to NFR-08 and acceptance criteria. It is a baseline, not a signed formal SRS. |
| What is WBS? | A hierarchy breaking project scope into manageable work packages; ours groups work into four sprint phases. |
| Requirements engineering? | Discover needs, analyze and prioritize them, document them, validate them and manage changes. |
| Main actors? | Guest, customer, professional and administrator; email/payment/push services can be supporting external actors. |
| Functional requirement? | A customer can book a professional for a future appointment and track its status. |
| Non-functional requirement? | Booking data must be private to authorized participants; performance and usability also have defined targets. |
| Constraint? | Eight-week planned duration, available team capacity, chosen technology and provider credentials. |
| Limitation? | No escrow/refunds, route distance, live GPS tracking or automatic identity-document verification. |
| Product backlog? | The ordered list of all product work, including features, defects, risks and technical improvements. |
| Sprint backlog? | The sprint goal, selected backlog items and Developers' plan to deliver them. |
| Sprint? | A fixed period for producing useful increments; our plan uses two weeks. |
| Scrum? | An Agile framework for organizing work, inspection and adaptation through accountabilities, events and artifacts. |
| XP? | Extreme Programming emphasizes engineering practices such as automated tests, refactoring and pair programming. |
| Booking states? | Pending -> accepted -> completed; pending can be rejected or cancelled, and accepted can be cancelled by the customer. |
| Exception example? | An overlapping booking is rejected; the customer must choose another appointment. |
| Can anyone review? | Only the owning customer, once per completed booking, with a rating from 1 to 5. |
| Is promotion payment live? | Integration code exists; live operation needs credentials, reachable callbacks and provider testing. Offline demo purchases are simulations. |
| Verification vs validation? | Verification checks the specification; validation checks whether the solution meets user needs. |
| Biggest release gap? | Real client/device UAT, measured production behavior and credential-dependent integration verification. |
| Best honest process answer? | The plan follows Scrum; evidence supports the artifacts and tests, but I will not claim ceremonies or user approvals without records. |


## 01. Project overview and business understanding

### Q001 [CORE] What problem does SkillConnect solve?
Customers struggle to compare local providers, and professionals struggle to reach nearby customers. SkillConnect combines searchable business profiles, requests, bookings, reviews and local promotion in one platform.

### Q002 [CORE] Explain your project in one minute.
SkillConnect helps customers discover and compare professionals by service and area, request quotations, book appointments and review completed work. Professionals manage profiles, availability and promotions. Staff control verification and moderation. The plan uses four Scrum-based sprints.

### Q003 Who are your target users?
Customers needing physical or digital services, independent professionals or small businesses offering them, and marketplace administrators who maintain trust and operations.

### Q004 What is the project's main objective?
Make local service discovery and booking easier while giving professionals a digital business identity and a practical way to attract relevant customers.

### Q005 [CORE] What is your business model?
The proposal defines a freemium two-sided marketplace: basic discovery and professional profiles are free, while professionals pay for time-bound promotions in selected service categories and areas.

### Q006 Development model and business model: what is the difference?
The development model explains how we build software: Agile with Scrum-based sprints. The business model explains how the platform creates value and earns revenue: free core use and paid promotions.

### Q007 What are the three main modules?
Customer: discovery, comparison, quotations, bookings and reviews. Professional: profile, portfolio, availability, replies and promotions. Administrator: catalog management, verification, moderation and reporting.

### Q008 What makes this project different from a simple booking app?
It also supports professional business profiles, portfolios, direct contact and service-and-area-specific promotion. The proposal combines customer convenience with professional business growth.

### Q009 What is a two-sided marketplace?
A platform serving two interdependent groups. SkillConnect needs customers seeking services and professionals providing them; value increases when both groups participate.

### Q010 What is the marketplace cold-start problem?
Customers need enough professionals, while professionals need customer demand. A proposed response is to start with a limited area and service set, recruit providers and measure real demand.

### Q011 What is your MVP?
Guest discovery, customer/professional authentication, profiles, quotations, booking tracking, completed-booking reviews, availability, promotions and administration. Recovery, messaging and advanced integrations are extensions in the requirements baseline.

### Q012 What is inside the project scope?
The software workflows for finding providers, managing service requests and professional visibility, plus staff control and deployment scaffolding. The platform does not itself perform the physical service.

### Q013 What is outside the project scope?
Escrow, refunds, route-based distance, live GPS tracking, automated identity-document verification, provisioning public hosting and a separate native staff application.

### Q014 Which areas, currency and language are used?
The demonstration uses configurable Dhaka areas, BDT and an English interface. Bangla localization is not currently implemented in the documented baseline.

### Q015 What are the promotion packages?
The seeded proposal packages are BDT 100 for 1 day, 300 for 7 days, 500 for 15 days and 800 for 30 days. Administrators can configure prices and durations.

### Q016 What is a project deliverable here?
A verifiable output such as the requirements register, prototype, API, Flutter app, tested booking workflow, release APK or deployment guide.

### Q017 How would you measure business success?
Proposed measures include successful request completion, repeat customers, active professionals, complaint rate and promotion revenue. The repository does not establish real market adoption or profitability.

### Q018 What evidence proves the system is useful?
The implemented journeys and tests demonstrate technical behavior. Actual usefulness still requires user feedback and acceptance; the stakeholder document proposes research but records no completed sessions.


## 02. Development model and alternatives

### Q019 [CORE] Which software development model do you use?
Agile with a Scrum-based iterative and incremental delivery plan. WBS.png labels Agile Scrum, and PLAN.md organizes the project into four two-week sprints.

### Q020 [CORE] Why did you choose this model?
Customer and professional needs may change after seeing the product. Short increments make feedback easier, expose integration problems earlier and let us prioritize the most valuable workflows.

### Q021 [CORE] How does Scrum suit SkillConnect specifically?
We can first clarify requirements and prototype journeys, then deliver authentication and discovery, then booking and promotions, and finally complete release checks. Feedback can change later priorities.

### Q022 What does iterative development mean?
Repeatedly improving a solution. For example, refine the discovery layout after testing whether customers can find the filters and understand profile information.

### Q023 What does incremental development mean?
Adding usable capabilities in pieces. For example, deliver authenticated discovery before adding booking, reviews and promotions.

### Q024 Are Agile and Scrum the same?
Agile is a set of values and principles for adaptive delivery. Scrum is a framework that can put those ideas into practice. XP is another Agile framework with stronger engineering prescriptions.

### Q025 Does the WBS prove you performed full Scrum?
It proves the chosen planning approach. Full Scrum execution would also need evidence of accountabilities, events, useful increments and inspection/adaptation; the repository does not record all of that.

### Q026 [CORE] Why not Waterfall?
Waterfall suits stable, well-understood requirements. SkillConnect has evolving interface and integration needs, so feedback between increments is useful. We still document scope and requirements.

### Q027 When would Waterfall be suitable?
When requirements and acceptance conditions are stable and changes are tightly controlled. It may fit a fixed specification better than an exploratory marketplace product.

### Q028 Why not the Spiral model?
Spiral is explicitly risk-driven and can be useful for major uncertainty. Its repeated risk-analysis structure would add overhead to this small academic project; we manage risks within the sprint plan.

### Q029 What is the V-model?
A development approach connecting specification and design levels to corresponding testing levels. It encourages early test planning, but a strict implementation is less flexible when product needs change.

### Q030 What is the role of prototyping?
Prototypes make flows and design assumptions visible before expensive implementation. SkillConnect has an independent Sprint 1 phone prototype with sample data and a wireframe mode.

### Q031 Is the prototype the final application?
No. The planning prototype illustrates flows locally; the Flutter app has its own implementation, and the live API provides shared multiuser behavior. The offline Flutter demo is another distinct simulation.

### Q032 Is Scrum a project-management framework or a programming technique?
Scrum organizes product development and team coordination. It does not specify language, database or coding methods; engineering practices must be selected separately.

### Q033 Can Scrum and XP be combined?
Yes. Scrum can organize goals and feedback while XP practices strengthen implementation quality. The repository supports automated tests and CI, but does not prove pair programming or test-first history.

### Q034 How do you handle requirements changing between sprints?
Record the change, assess value, effort, dependencies and risk, update requirements and tests, and reorder the backlog. Avoid silently expanding the scope or deadline.
