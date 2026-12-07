# SkillConnect Project Documentation

This is the maintained documentation index for the SkillConnect software engineering project. It connects the lab submissions to the current implementation and records where to find requirements, design, data, implementation, testing, and user instructions.

## New to the project? Start here

1. Read the short [project overview](../README.md#skillconnect) to learn what the app does.
2. Want to **run the app**? Follow the step-by-step [README setup](../README.md#run-locally-in-vs-code).
3. Want to **use the app**? Follow the [user guide](USER_GUIDE.md).
4. Want to **understand how it is built**? Read [system design](SYSTEM_DESIGN.md), then [database design](DATABASE_DESIGN.md).
5. Preparing a **course report or viva**? Use the [requirements baseline](sprint-1/REQUIREMENTS.md), [testing results](TESTING_AND_RESULTS.md), [WBS and sprint plan](sprint-1/PLAN.md), and [SWE viva guide](viva/SkillConnect_SWE_Viva_Guide.md).

### A few words used in these documents

| Word | Simple meaning |
| --- | --- |
| App/client | The screens a customer or professional uses on a phone or browser. |
| Backend/server | The program that receives app requests and applies the rules. |
| API | The agreed way the app asks the server to do something, such as search or create a booking. |
| Database | Organized storage for accounts, profiles, bookings, and other records. |
| Authentication | Checking who signed in. |
| Authorization | Checking what that signed-in person is allowed to see or change. |
| Test | A repeatable check that a feature behaves as expected. |
| Deployment | Running the system on a server people can reach. |

## Project baseline

SkillConnect helps people find local service professionals. Customers search, request prices, book appointments, and leave reviews. Professionals manage a business page and service requests. Staff manage accounts and content. The app is built with Flutter/Dart; its server uses Node.js/Express; project records are stored in a database. Local development uses SQLite, while PostgreSQL is available for deployment and automated checks. Staff use a separate browser page.

The lab SRS and overview are preserved under [`lab-reports/`](lab-reports/). Their technology stack describes the original plan (Python and PostgreSQL); implementation later changed the backend to JavaScript/Node.js and added SQLite for local use. The original documents remain unedited. Current behavior and technology are described in this documentation and the code.

## Documentation map

| Topic | Maintained source |
| --- | --- |
| Requirements and acceptance criteria | [Sprint 1 requirements baseline](sprint-1/REQUIREMENTS.md) |
| Lab SRS submission | [Experiment 03 SRS](lab-reports/SkillConnect_SRS_Lab03.docx) |
| SDLC selection and project overview | [Lab 02 SDLC report](lab-reports/SkillConnect_SDLC_Approach_Lab02.pdf), [project overview](lab-reports/SkillConnect_Project_Overview.pdf) |
| WBS and sprint plan | [WBS.png](../WBS.png), [Sprint 1 plan](sprint-1/PLAN.md) |
| System architecture and implementation | [System design and implementation](SYSTEM_DESIGN.md) |
| Database design and ER diagram | [Database design](DATABASE_DESIGN.md) |
| Test procedures and recorded results | [Testing and results](TESTING_AND_RESULTS.md) |
| User instructions and feature walkthroughs | [User guide](USER_GUIDE.md), [run/setup README](../README.md) |
| API endpoint reference | [API documentation](API.md) |
| Proposal-to-code scope check | [Proposal coverage](PROPOSAL_COVERAGE.md) |
| Project status and future work | [Project state summary](PROJECT_STATE_SUMMARY.md), [improvement roadmap](IMPROVEMENT_ROADMAP.md) |
| Viva study material | [SWE viva guide](viva/SkillConnect_SWE_Viva_Guide.md) |

## Source of truth and maintenance

- Requirements should be changed in `sprint-1/REQUIREMENTS.md`; update acceptance criteria and source/test traceability with each behavior change.
- Update architecture, database, implementation, and user docs when their corresponding code or setup changes.
- Record test outcomes with date, commit or version, environment, command, result, and skipped checks. A test plan is not a test result.
- Keep the lab submissions as historical evidence. If a planned requirement or technology changes, record the implementation decision separately instead of editing the submitted report.
- Use the repository README for executable setup commands. Use `docs/API.md` for endpoint contracts.

## Current validation evidence

The latest detailed in-repository validation record located for this documentation set is the 14 October 2026 audit: backend tests passed on SQLite and isolated PostgreSQL; Flutter analysis reported no issues; 30 Flutter tests passed and three live-only checks were skipped; selected live-settings checks were also recorded. These are historical results, not validation of the current working tree. See [testing and results](TESTING_AND_RESULTS.md) for scope and caveats.
