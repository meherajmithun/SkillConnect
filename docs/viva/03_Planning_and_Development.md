# Part 3 — Planning and Development

## 09. WBS and scope decomposition

### Q135 [CORE] What is a Work Breakdown Structure?
A hierarchical decomposition of project scope into manageable work packages. It helps organize deliverables, assign responsibility, estimate effort and check coverage.

### Q136 [CORE] Explain your project's WBS.
SkillConnect is decomposed into Sprint 1 planning/UI, Sprint 2 core development, Sprint 3 booking/advanced features and Sprint 4 testing/deployment/documentation, covering planned weeks 1-8.

### Q137 What are the levels of your WBS?
Root: SkillConnect. Next level: four sprint phases. Lower levels: work packages such as customer module, then search/filter, professional profiles and quotation request.

### Q138 What is a work package?
A manageable lowest-level unit of WBS scope that can be estimated and checked. WBS 2.2.3 is quotation request; its activities can include UI, API and tests.

### Q139 What is the 100% rule?
The WBS should cover all agreed project scope, including supporting work, without overlap or missing work. Changes must be reflected in scope coverage and planning.

### Q140 [CORE] What belongs to Sprint 1?
Requirements analysis, project planning, stakeholder identification, user flows/wireframes, UI design/prototype and development environment setup: WBS 1.1-1.6.

### Q141 [CORE] What belongs to Sprint 2?
Registration/login, customer search/profiles/quotes, professional profile/portfolio/availability and database/API integration: WBS 2.1-2.4 with customer/professional subpackages.

### Q142 [CORE] What belongs to Sprint 3?
Booking/tracking, ratings/reviews, area-based promotion, admin management/verification and notifications/integration: WBS 3.1-3.5.

### Q143 [CORE] What belongs to Sprint 4?
Unit/integration testing, system testing, UAT, bug fixing/refinement, deployment and documentation: WBS 4.1-4.6.

### Q144 Is your WBS a fully deliverable-oriented WBS?
It is mainly organized by sprint phase and activity groups. It is useful for academic planning, but can be improved by defining explicit deliverables and acceptance criteria for each leaf.

### Q145 WBS and Gantt chart: what is the difference?
WBS describes scope decomposition. A Gantt chart places activities on a timeline with durations and dependencies. The WBS's week labels do not replace a detailed schedule.

### Q146 WBS and product backlog: what is the difference?
WBS structures total project work. The backlog is an evolving ordered list of product work. A backlog item can map to a WBS package without being identical to it.

### Q147 What is a WBS dictionary?
A description of each work package's scope, output, owner, acceptance criteria, assumptions and exclusions. It makes short WBS labels operationally clear.

### Q148 Give a WBS dictionary example.
WBS 3.2: deliver completed-booking reviews; backend/mobile roles implement it; acceptance requires one owned completed-booking rating and correct moderation behavior. Dependencies are authentication and booking completion.

### Q149 Can the WBS change?
Yes, through an agreed scope change. Adding localization should create or modify work packages and update estimates, dependencies and the backlog rather than disappear inside unrelated tasks.

### Q150 Does grouping testing in Sprint 4 mean no earlier testing?
No. Every increment should be checked as it is built. Sprint 4 includes broader integration, system, UAT and release checks; postponing all testing would weaken Agile delivery.


## 10. Schedule, estimation and project controls

### Q151 [CORE] What is the planned project duration?
Eight weeks divided into four two-week sprints. These are relative planning periods; actual dates, individual commitments and full team capacity are not supplied.

### Q152 What is effort, compared with duration?
Effort measures work, such as eight person-days. Duration measures elapsed time. Parallel work, dependencies and delays mean eight person-days do not automatically equal eight calendar days.

### Q153 What is your Sprint 1 effort estimate?
PLAN.md estimates eight focused person-days, with two days reserved for review delays/fixes in a ten-working-day single-person schedule. It is an initial estimate, not actual recorded effort.

### Q154 What is a milestone?
A significant review or completion point, normally with zero duration in a schedule. Examples are approving the requirements baseline, demonstrating booking end-to-end and accepting a release.

### Q155 What is a dependency chain here?
Identity and profiles support service requests; bookings support completion; completion supports valid reviews. Promotion activation also depends on payment confirmation.

### Q156 What is the critical path?
The longest dependency path determining minimum project duration. A real critical path requires an activity network and estimates; our WBS alone does not establish it.

### Q157 What is float or slack?
The time an activity can slip without delaying a specified milestone or project finish. An activity with zero total float is normally critical in a simple deterministic schedule.

### Q158 What is PERT estimation?
A three-point estimate using optimistic, most likely and pessimistic durations. Expected duration = (O + 4M + P)/6; the appendix gives a clearly hypothetical example.

### Q159 What are story points?
A relative estimate of complexity, effort and uncertainty. They are not universal hours and are meaningful within a team's estimation approach.

### Q160 What is planning poker?
A collaborative estimation technique where team members reveal estimates and discuss differences. It can expose uncertainty, but the repository does not record its use.

### Q161 What is velocity?
Completed story points per sprint under a consistent team definition. It supports forecasting, not comparing individual performance. SkillConnect has no recorded historical velocity.

### Q162 What is the iron triangle?
Scope, time and cost/resources are interdependent. With a fixed academic deadline and limited capacity, prioritize scope while preserving essential quality and security.

### Q163 What is scope creep?
Uncontrolled additions without an agreed adjustment to resources, schedule or priorities. Adding escrow or live tracking before the viva would create unplanned scope.

### Q164 What are crashing and fast-tracking?
Crashing adds resources to shorten critical work; fast-tracking overlaps activities that were sequential. Both can increase cost or risk and require realistic dependencies.

### Q165 What are earned value metrics?
PV is budgeted planned work, EV is budgeted completed work and AC is actual cost. CPI = EV/AC; SPI = EV/PV. These are academic control concepts, not measured SkillConnect figures.

### Q166 What is project closure?
Confirm accepted scope, hand over artifacts and operations instructions, record unresolved issues and lessons, and close responsibilities. A runnable demo alone does not equal accepted production handover.


## 11. Product backlog, stories and prioritization

### Q167 [CORE] What is a product backlog?
The ordered list of work needed to improve a product. SkillConnect items can include features, defects, research, documentation, integrations and technical debt.

### Q168 [CORE] What is a sprint backlog?
The sprint goal, selected product backlog items and the Developers' plan to deliver them. It is more than a fixed task list and is updated as work is learned.

### Q169 Product backlog and sprint backlog: who manages them?
The Product Owner is accountable for product backlog management. Developers manage their sprint delivery plan. The project documents identify role-based owners but do not name actual people.

### Q170 What is a user story?
A concise expression of user value, commonly 'As a [user], I want [capability], so that [benefit].' It needs discussion and acceptance criteria to guide implementation.

### Q171 [CORE] Give a SkillConnect user story.
As a customer, I want to filter electricians by area and rating so that I can find a suitable nearby provider. Acceptance checks should cover matching results, empty results and invalid filters.

### Q172 Give a professional user story.
As a professional, I want to pause new requests so that I can manage workload. Acceptance requires new requests to fail while previous bookings remain visible.

### Q173 Give an administrator user story.
As an administrator, I want to hide an inappropriate review so that public information remains useful. Hidden reviews must also stop contributing to public rating calculations.

### Q174 What is an epic?
A broad piece of value split into smaller items. 'Service booking' can split into schedule selection, request creation, acceptance/rejection, completion, cancellation and notifications.

### Q175 Epic, story and task: how do they differ?
An epic groups substantial value, a story describes a smaller user outcome, and tasks describe implementation work. For booking, tasks can cover an API rule, a Flutter form and tests.

### Q176 What is backlog refinement?
Clarifying items, splitting large work, defining acceptance criteria, examining dependencies and improving estimates. It is ongoing work, not a separately required formal Scrum event.

### Q177 How do you prioritize the backlog?
Consider user value, risk, dependencies and capacity. Identity and request integrity come before optional integrations; real-user acceptance and provider checks deserve priority before production release.

### Q178 What does INVEST mean?
Independent, Negotiable, Valuable, Estimable, Small and Testable. It is a useful story-quality checklist, not proof that every repository item already follows it.

### Q179 What is Definition of Ready?
A team's optional checklist for understanding work before starting: actor, goal, acceptance, error handling and dependencies. It is not a mandatory artifact in the Scrum Guide.

### Q180 [CORE] Definition of Done and acceptance criteria: what is the difference?
Acceptance criteria describe an item's expected behavior; Definition of Done sets shared quality conditions for an increment. A review story's criteria are distinct from review, tests, integration and documentation checks.

### Q181 What are technical debt backlog items?
Work needed to reduce future maintenance cost or risk. Examples are aligning documentation/CI with the chosen backend and improving broad transaction locking or discovery-query efficiency.

### Q182 What should happen to unfinished sprint work?
It is not counted as Done. Return/reconsider it in the product backlog and replan based on remaining work and priority; do not silently claim a completed increment.

### Q183 Can a backlog contain bugs and research?
Yes. Product improvement includes fixing defects, learning about user needs and reducing technical uncertainty, not only adding visible features.

### Q184 Is a sample backlog an actual commitment?
No. The appendix's next-sprint backlog is a proposed preparation tool. Actual commitments require the chosen scope, available people, priorities and agreed acceptance conditions.


## 12. Scrum, sprints and team practice

### Q185 [CORE] What is Scrum in one sentence?
A lightweight framework for developing complex products through a small team, short feedback cycles and useful increments.

### Q186 What are the Scrum pillars?
Transparency, inspection and adaptation. For SkillConnect: expose real status, review working journeys and change the plan when evidence reveals problems.

### Q187 What are the five Scrum values?
Commitment, focus, openness, respect and courage. A practical example is openly reporting an incomplete test or integration rather than overstating readiness.

### Q188 [CORE] What are the Scrum accountabilities?
Product Owner, Scrum Master and Developers. The repository names planning roles but does not establish actual assigned Scrum personnel.

### Q189 What does the Product Owner do?
Owns product value and backlog ordering. For this project, that means deciding whether release integrity, user feedback or an additional feature deserves priority.

### Q190 What does the Scrum Master do?
Helps establish Scrum and improve team effectiveness. Examples include facilitating useful events and helping remove blockers; this is not simply assigning programming tasks.

### Q191 What do Developers do?
Build the increment, maintain the sprint plan and shared quality. In this project the work includes backend, Flutter, tests, design and integration tasks.

### Q192 [CORE] What is a sprint and how long is yours?
A fixed development period. The documented SkillConnect plan chooses two weeks, with four sprints over eight weeks.

### Q193 What are the Scrum events?
The Sprint contains Sprint Planning, Daily Scrum, Sprint Review and Sprint Retrospective. Refinement supports the work but is not a separate formal event.

### Q194 What happens in Sprint Planning?
Agree the sprint's purpose, select feasible work and plan delivery. A proposed release sprint could focus on a dependable faculty demonstration and documented known gaps.

### Q195 What is the Daily Scrum?
A 15-minute Developers' event to inspect progress toward the sprint goal and adapt the plan. It is not primarily a manager's status meeting.

### Q196 What happens in a Sprint Review?
Inspect the outcome with stakeholders and discuss future adaptation. SkillConnect can demonstrate customer/professional journeys and collect decisions about the next backlog priorities.

### Q197 What happens in a Sprint Retrospective?
Inspect how the team worked and identify improvements. For example, prevent documentation drift by including affected documents in each change's completion checks.

### Q198 [CORE] Review and retrospective: how do they differ?
Review examines the product and future direction with stakeholders. Retrospective examines team process and quality practices to improve the next sprint.

### Q199 What are the Scrum artifacts and commitments?
Product Backlog with Product Goal; Sprint Backlog with Sprint Goal; Increment with Definition of Done. Each pairs a visible artifact with a focus for inspection.

### Q200 What is a Product Goal for SkillConnect?
A proposed goal is to make local professional discovery and service requests useful and trustworthy for both marketplace sides. The repository does not record an agreed Scrum Product Goal statement.

### Q201 [CORE] What is a Sprint Goal example?
For Sprint 2: enable customers to find professionals and submit valid private quotation requests. It focuses on an outcome rather than only completing unrelated tasks.

### Q202 What is an increment?
A usable, integrated addition to the product meeting the Definition of Done. Planning documents support delivery, but a planning-only sprint does not itself demonstrate a usable product increment.

### Q203 Can work change during a sprint?
The delivery plan can adapt as understanding changes, while protecting the sprint goal. New requests require discussion about impact and priority rather than uncontrolled additions.

### Q204 Can a sprint be cancelled?
The Product Owner can cancel it if its goal becomes obsolete. Ordinary bugs or difficulty are normally handled by adaptation, not automatic cancellation.

### Q205 What is a burndown chart?
A chart of remaining work over time. It can show progress, but it is optional and may hide added scope; no actual SkillConnect burndown is recorded.

### Q206 How would you apply Scrum honestly to a small academic team?
Use clear roles, short goals, visible work, frequent checks and real review decisions. If one person holds several responsibilities or events were informal, describe that accurately instead of claiming perfect Scrum compliance.


## 13. XP and engineering practices

### Q207 [CORE] What is XP?
Extreme Programming is an Agile approach emphasizing disciplined software engineering and close feedback to improve software quality.

### Q208 [CORE] Scrum and XP: how do they differ?
Scrum emphasizes organizing product work and adaptation. XP gives stronger guidance about coding and feedback practices. They can be combined without being interchangeable.

### Q209 What are XP's five values?
Communication, simplicity, feedback, courage and respect. In SkillConnect, understandable rules and honest test evidence support these values.

### Q210 Name important XP practices.
Automated testing, test-first development, pair programming, continuous integration, refactoring, simple design, small releases and collective ownership.

### Q211 [CORE] What is Test-Driven Development?
Write a failing test, implement enough behavior to pass it, then refactor. A duplicate-review test is useful, but test-first development cannot be inferred merely from the presence of tests.

### Q212 What is pair programming?
Two developers work together, commonly with driver and navigator responsibilities. It can help review subtle booking/payment logic; there is no record proving it was used here.

### Q213 What is refactoring?
Improving internal structure while preserving observable behavior. Extracting shared ownership validation can reduce duplication if behavior tests still pass.

### Q214 What is continuous integration?
Frequently integrating changes and automatically checking them. The current GitHub Actions workflow checks the Node backend with SQLite and PostgreSQL, and runs Flutter checks/builds. Workflow configuration alone does not prove a remote run passed.

### Q215 What is simple design?
Build what current requirements need, keep it understandable and remove unnecessary complexity. It does not mean ignoring security, concurrency or future maintenance.

### Q216 What is collective code ownership?
The team can improve any part of the code using agreed checks and standards. It requires coordination, review and accountability, not uncontrolled editing.

### Q217 What are small releases?
Frequent limited improvements that can be evaluated. The repository's APK/demo revisions demonstrate small release changes, though they do not prove a complete XP process.

### Q218 What is sustainable pace?
A workload the team can maintain without long-term exhaustion and declining quality. Preserve essential checks and reduce optional scope rather than repeatedly relying on emergency work.

### Q219 What XP-related practices are evidenced here?
Automated tests, code formatting/checks and an existing CI workflow are present. The source does not prove pair programming, an on-site customer or a consistent TDD history.

### Q220 Why might XP practices help this project?
Booking states, authorization and payment replay are easy to break during changes. Fast automated feedback and careful refactoring help protect those rules.
