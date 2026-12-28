# CampusConnect Test Suite

All feature and security tests read credentials from environment variables. **Never commit real passwords or secrets.**

## Required Environment Variables (Names Only)

For running the 13 feature/security tests (`tests/test_*.py`, `tests/test_*.ps1`) and `tests/SeedTestFixtures.java`:
- `CAMPUSCONNECT_ENV` (`development` for local H2; omit or `production` for MySQL)
- `TEST_ADMIN_EMAIL`, `TEST_ADMIN_PASSWORD`, `TEST_ADMIN_NAME`
- `TEST_STUDENT_EMAIL`, `TEST_STUDENT_PASSWORD`
- `TEST_FACULTY_EMAIL`, `TEST_FACULTY_PASSWORD`, `TEST_FACULTY_NAME`
- `TEST_PRESIDENT_EMAIL`, `TEST_PRESIDENT_PASSWORD`

For load testing (`tests/load/k6_campusconnect.js`, `tests/load/run_local_load_tests.py`):
- `CAMPUSCONNECT_BASE_URL` (default `http://localhost:8080/CampusConnect`)
- `LOAD_EVENT_ID`, `LOAD_USER_PASSWORD` (for `k6`)

## 1. How to Seed Test Fixtures Locally

Start Tomcat in development mode, wait for `/health` to return `200`, then compile and run `SeedTestFixtures`:

```powershell
$env:CAMPUSCONNECT_ENV = "development"
javac -cp "WebContent/WEB-INF/classes;lib/*;WebContent/WEB-INF/lib/*" tests/SeedTestFixtures.java
java -cp "tests;WebContent/WEB-INF/classes;lib/*;WebContent/WEB-INF/lib/*" SeedTestFixtures
```

## 2. How to Run All 13 Feature & Security Tests

```powershell
python tests/test_certificates_and_feedback.py
python tests/test_dynamic_roster_filters.py
python tests/test_explore_events_and_save.py
python tests/test_faculty_profile.py
python tests/test_fe_filter_and_cutoff_audit.py
python tests/test_mobile_responsive_and_panes.py
python tests/test_pdf_roster_sync.py
python tests/test_profile_and_settings.py
python tests/test_role_specific_avatars.py
python tests/test_roster_sorting_and_scroll.py
powershell -ExecutionPolicy Bypass -File tests/test_print_roster.ps1
powershell -ExecutionPolicy Bypass -File tests/test_concurrency_capacity.ps1
powershell -ExecutionPolicy Bypass -File tests/test_security_audit.ps1
```

## 3. Phase 1–5 Audit & CI Suites

- `tests/test_phase1_security_blockers.py`
- `tests/test_phase2_data_and_auth.py`
- `tests/Phase3UnitTests.java` & `tests/test_phase3_abuse_and_access.py`
- `tests/Phase4SecurityAndConcurrencyTests.java` & `tests/test_phase4_ci.py` (run in GitHub Actions against `mysql:8.0`)
- `tests/Phase5ExplainAndScaleTest.java`, `tests/test_phase5_sessions.py`, `tests/load/k6_campusconnect.js`, `tests/load/run_local_load_tests.py`
