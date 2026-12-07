# SkillConnect Testing Procedures and Results

## 1. Testing approach

Automated checks cover backend rules, HTTP integration, database behavior, Flutter code quality, widgets, authentication, demo behavior, and release-mode configuration. CI is defined in `.github/workflows/ci.yml`. Test passing supports verification of implementation behavior; it does not replace user acceptance testing, production monitoring, or live provider validation.

In simple terms, automated tests repeat the same checks whenever code changes. A test can show that a rule works in the test setup; it cannot prove that every real user will find the app easy or that an outside service is working in production.

### Test levels and locations

| Level | Purpose | Current location/tool |
| --- | --- | --- |
| Backend unit/config | Isolate validation, configuration, and small backend behaviors. | `backend/test/config.test.js`; Node built-in test runner. |
| Backend API/integration | Exercise HTTP routes, roles, database rules, bookings, quotes, uploads, payments and admin flows. | `backend/test/api.test.js`, `catalogue.test.js`, `import.test.js`; Node built-in test runner with isolated databases and mocked external transports. |
| Flutter unit/widget | Exercise API client, authentication, business logic, demo, widgets and UI updates. | `mobile/test/`; `flutter_test`. |
| Static/style checks | Detect JS syntax/format issues and Dart format/analyzer issues. | `npm run check`, `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`. |
| Cross-database | Run backend tests against PostgreSQL as well as SQLite. | `TEST_DATABASE_URL=... npm test`; CI provisions PostgreSQL 16. |
| Build validation | Build live and offline demo Android APK variants. | GitHub Actions Flutter job. |
| UAT/device | Check complete journeys on a real device with representative users. | Planned/manual; no current device acceptance result asserted here. |

## 2. Reproduction procedures

Run from the repository root unless noted. `README.md` has full setup and platform-specific instructions.

If you are new to command-line testing, copy one block at a time into a terminal. Backend commands run from the repository’s top folder. Flutter commands run from the `mobile/` folder. Install the project tools and dependencies first, as described in the README.

### Backend

```sh
npm ci
npm run migrate
npm run check
npm test
```

PostgreSQL test run (after starting/providing a disposable PostgreSQL database):

```sh
TEST_DATABASE_URL='postgres://user:password@localhost:5432/skillconnect' npm test
```

### Flutter

```sh
cd mobile
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

### Manual smoke/UAT scenarios

Use non-production test accounts and a disposable/local database.

1. Start backend and Flutter client; confirm `/api/health/` responds.
2. Browse public categories/areas and search for a professional.
3. Register/sign in as customer and professional; verify roles remain distinct.
4. Request a quote, reply as the professional, and accept its current revision as customer.
5. Create a booking; verify only the provider can accept/reject and only customer can cancel.
6. Confirm overlaps are rejected; complete accepted work and submit one review.
7. Try a foreign account against booking/quote/message routes and confirm access is denied/hidden.
8. Test network loss, invalid input, empty result, loading and retry states.
9. Verify notifications/admin workflows with the appropriate test account.
10. Test SMTP, payment callbacks, FCM and real devices only in their configured test environments; record which are mocked/simulated.

## 3. High-value automated scenarios

The backend suite includes scenarios such as:

- `booking privacy and role enforcement`
- `concurrent overlapping bookings cannot both succeed`
- `customer booking lifecycle and exactly one completed-booking review`
- refresh-token rotation, replay rejection, logout revocation, and concurrent refresh
- published slot ownership, duration, overlap, and booking history
- quote revision, snapshot, idempotent acceptance, and foreign-user privacy
- payment validation/reconciliation and admin role restrictions

The exact source of current tests is `backend/test/api.test.js`. Test names and coverage may change as the code evolves.

## 4. Recorded results and freshness

This table captures the latest detailed results recorded in project documentation located during this documentation update. It does **not** mean these commands were rerun against the current working tree.

| Recorded date/source | Result recorded | Scope and caveat |
| --- | --- | --- |
| 14 Oct 2026, `docs/ROLE_AUDIT_2_1_0.md` | Backend: 44 tests passed on SQLite and isolated PostgreSQL. Flutter analysis: no issues. Flutter default suite: 30 passed, 3 live-only checks skipped. Selected live-settings checks: 16 passed and one demo-only test skipped. | Historical audit for version 2.1.0/build 10; no physical Android device/emulator. Real email, Firebase push and SSLCommerz production transactions were not validated. |
| 13 Oct 2026, `docs/JAVASCRIPT_MIGRATION.md` | Backend: 36 passed on local SQLite and PostgreSQL 18 test runs; JS syntax/Prettier passed; Flutter formatting, analysis, and 16 tests passed. | Superseded by later code and audit; CI uses PostgreSQL 16. |

Current project version in `mobile/pubspec.yaml` is 2.1.6+16. The repository also contains uncommitted working-tree changes; the historical totals above must not be presented as a fresh 2.1.6 result. For a current report, run the commands in this document and record the date, commit, environment, counts, skips, and failures.

## 5. CI procedure

On push and pull request, GitHub Actions installs Node 22 and Flutter, runs JS checks/backend tests on local SQLite and PostgreSQL 16, formats/analyzes/tests Flutter, runs live-build configuration tests, and builds both live and offline-demo Android APK artifacts. CI configuration is evidence of intended automation; check the run for a particular commit before saying that commit passed.

## 6. Reporting template

```text
Date / commit / app version:
Environment (OS, database engine/version, device/emulator):
Command or scenario:
Result (passed / failed / skipped; counts):
Failure summary and issue/reference:
External integrations mocked, simulated, or live:
Known limitations:
```

Keep test procedure, test evidence, CI status, and stakeholder acceptance separate. Do not call a payment simulation a real payment test or a widget test a device acceptance test.
