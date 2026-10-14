# CampusConnect: User Flows & Execution Traces

---

## 1. Overview of Campus Workflows

CampusConnect supports **22 distinct user execution flows** across three distinct security roles (Students, Club Presidents, and Chief Administrators). Each flow details the exact sequence of HTTP requests, controller routing, DAO queries, and view rendering.

---

## 2. Public & Student User Flows (Flows 1 – 14)

### Flow 1: Unauthenticated Event Browsing & Searching
1. **Trigger:** Visitor accesses `GET /CampusConnect/events` or `GET /CampusConnect/dashboard`.
2. **Controller:** `EventServlet.doGet()` intercepts request.
3. **Execution:**
   * Reads optional query parameter `search` (e.g., `"Hacktoberfest"`).
   * Checks session: `currentUser` is null. Passes `currentUserId = null` to DAO.
   * Calls `eventDAO.getDiscoveredEventsCount(search, null, null, null)`.
   * Calls `eventDAO.getDiscoveredEvents(search, null, null, null, "upcoming", null, 1, 12)`.
4. **View:** Forwards to `dashboard.jsp`. Header displays "Login" and "Register" buttons. Event cards display "Login to Register".

---

### Flow 2: Multi-Criteria Event Filtering
1. **Trigger:** Student filters by Category = `"Technical"`, Department = `"CSE (AI & ML)"`, Year = `"TE"`.
2. **Controller:** `EventServlet.doGet()` parses `category`, `department`, and `year`.
3. **DAO:** `EventDAO` dynamically builds SQL query appending `AND LOWER(e.category) = LOWER(?)`, `AND LOWER(e.department) = LOWER(?)`, etc.
4. **Result:** Binds matching subset to request. `dashboard.jsp` renders filtered event cards with active filter pills.

---

### Flow 3: Viewing Comprehensive Event Logistics
1. **Trigger:** Student clicks "View Details" on an event card (`GET /CampusConnect/event-details?id=2`).
2. **Controller:** `EventDetailsServlet.doGet()` validates integer `id = 2`.
3. **Execution:**
   * Fetches full event record via `eventDAO.getEventById(2, userId)`.
   * Queries real-time attendee count, remaining seats, duty leave eligibility, and benefits.
4. **View:** Renders `event-details.jsp` showing venue, coordinators (Dr. Chaitrali Chaudhari, Prof. Arti Ochani), time slots, and registration action button.

---

### Flow 4: Student Account Registration
1. **Trigger:** Prospective student submits registration form at `POST /CampusConnect/register`.
2. **Validation:**
   * `SecurityUtil.isValidCsrfToken(req)` verifies form token against session token.
   * `SecurityUtil.isValidEmail(email)` verifies structure.
   * Enforces password length $\ge 6$ characters.
3. **DAO:** `userDAO.emailExists(email)` verifies uniqueness.
4. **Hashing:** `SecurityUtil.hashPassword(password)` hashes credential using **PBKDF2 with HMAC-SHA256 (65,536 iterations)**.
5. **Persistence:** `userDAO.register(user)` stores record with default role `'STUDENT'`.
6. **Redirect:** Redirects to `/login?registered=success`.

---

### Flow 5: Student Authentication & Session Establishment
1. **Trigger:** Student posts credentials to `POST /CampusConnect/login`.
2. **Verification:**
   * Checks CSRF token.
   * Validates Origin/Referer via `SecurityUtil.isSameOrigin(req)`.
   * Calls `userDAO.authenticate(email, password)`.
3. **Session Fixation Defense:**
   * Calls `req.changeSessionId()` to immediately invalidate the pre-authentication session cookie and issue a cryptographically fresh `JSESSIONID`.
4. **State:** Stores `User` object in `session.setAttribute("currentUser", user)`.
5. **Redirect:** Safely redirects to `/dashboard` (or validated internal return URL).

---

### Flow 6: Transparent Legacy Password Migration
1. **Context:** Student registers during legacy demo phase with plain-text or SHA-256 password.
2. **Trigger:** Student logs in at `POST /CampusConnect/login`.
3. **Detection:** `SecurityUtil.verifyPassword()` detects match with legacy SHA-256 or plaintext string.
4. **Auto-Upgrade:** `SecurityUtil.needsPasswordUpgrade(storedHash)` returns `true`.
5. **Update:** `UserDAO.authenticate()` immediately executes `upgradePassword(userId, SecurityUtil.hashPassword(password))`. The database row is upgraded to PBKDF2 without user inconvenience.

---

### Flow 7: Instant Registration for Capacity-Governed Event
1. **Trigger:** Student clicks "Confirm Registration" (`POST /CampusConnect/register-event?eventId=1`).
2. **Controller:** `RegistrationServlet.doPost()` verifies student session and CSRF token.
3. **Lock & Verify:** Calls `registrationDAO.registerUser(userId, 1)`.
   * Acquires row-level lock on event 1 (`SELECT ... FOR UPDATE`).
   * Validates deadline $>=$ today and status is `'Published'`.
   * Verifies remaining capacity ($\text{current} < \text{max}$).
   * Inserts row into `registrations` with status `'CONFIRMED'`.
   * Commits transaction.
4. **Redirect:** Redirects to `/my-registrations?success=registered`.

---

### Flow 8: Duplicate Registration Prevention
1. **Trigger:** Student attempts to register twice for the same event.
2. **DAO:** Inside the transactional block, `SELECT id, status FROM registrations WHERE user_id = ? AND event_id = ?` finds an existing confirmed record.
3. **Result:** Transaction rolls back; `registerUser()` returns status code `0`.
4. **User Feedback:** Redirects with error message: `"You are already registered for this event."`

---

### Flow 9: Race Condition & Overbooking Prevention
1. **Scenario:** 20 students click "Register" concurrently when only 2 seats remain.
2. **Mechanism:**
   * Thread 1 acquires `SELECT ... FOR UPDATE` lock on event 1. Threads 2–20 wait in queue at the database engine level.
   * Thread 1 checks: Count = 98, Max = 100. Inserts registration. Commits.
   * Thread 2 acquires lock. Count = 99, Max = 100. Inserts registration. Commits.
   * Thread 3 acquires lock. Count = 100, Max = 100. Capacity reached! Rolls back. Returns `-1`.
   * Threads 4–20 similarly evaluate capacity as full and return `-1`.
3. **Outcome:** Exactly 2 seats allocated, 18 requests gracefully rejected with `"Event capacity has been reached"`. **Zero overbooking**.

---

### Flow 10: External Google Form Registration Redirection
1. **Scenario:** Student registers for Navratri Carnival (`registration_mode = 'EXTERNAL_FORM'`).
2. **Verification:** Event card displays "Register on Google Form" button.
3. **Safety:** URL is pre-validated via `SecurityUtil.isValidGoogleFormUrl(url)` to prevent malicious phishing redirections.
4. **Action:** Opens verified Google Form (`forms.gle/...`) in a secure new browser tab (`target="_blank" rel="noopener noreferrer"`).

---

### Flow 11: Registration Cancellation
1. **Trigger:** Student clicks "Cancel Registration" in `/my-registrations`.
2. **Controller:** `RegistrationServlet.doPost()` validates CSRF token.
3. **DAO:** `registrationDAO.cancelRegistration(userId, eventId)` updates status to `'CANCELLED'`.
4. **Seat Recycling:** The seat immediately becomes available for other students because seat count queries explicitly filter `WHERE status != 'CANCELLED'`.

---

### Flow 12: Bookmarking & Saving Events
1. **Trigger:** Student clicks "Bookmark" icon on an event card.
2. **Controller:** `RegistrationServlet.doPost()` calls `eventDAO.saveEvent(userId, eventId)`.
3. **Persistence:** Inserts record into `saved_events` table.
4. **Retrieval:** Event instantly appears in student’s `/saved-events` portal.

---

### Flow 13: Accessing Personal Registration History
1. **Trigger:** Student navigates to `GET /CampusConnect/my-registrations`.
2. **Controller:** Retrieves active registrations via `registrationDAO.getUserRegistrations(userId, page, 20)`.
3. **View:** Renders `my-registrations.jsp` displaying event dates, venues, duty leave slips, and cancel actions.

---

### Flow 14: Secure Logout
1. **Trigger:** User clicks "Logout" (`GET /CampusConnect/logout`).
2. **Execution:** `LoginServlet.doGet()` retrieves existing session, calls `session.invalidate()`, and discards cookie bindings.
3. **Redirect:** Redirects to `/login?logout=success`.

---

## 3. Organizer & Club President Workflows (Flows 15 – 18)

### Flow 15: Club President Dashboard Access
1. **Trigger:** Club Lead (e.g., `aimsa.president@campusconnect.com`) logs in.
2. **Authorization:** Role is verified as `'PRESIDENT'`. Club is identified as `'AIMSA'`.
3. **Controller:** `AdminEventServlet.doGet()` calls `eventDAO.getEventsByClub("AIMSA")` and `eventDAO.getDashboardStatsForClub("AIMSA")`.
4. **View:** Displays AIMSA-specific metrics: total AIMSA events, active registrations, and upcoming workshop dates.

---

### Flow 16: Publishing a New Campus Event
1. **Trigger:** Club Lead submits event form at `POST /CampusConnect/admin/create-event`.
2. **Processing:**
   * Multipart parser handles uploaded poster image, saving file to `WebContent/images/` with sanitized filename.
   * Validates event date (must not be in the past) and registration deadline.
   * Sanitizes title and descriptions via `SecurityUtil.sanitize()`.
3. **DAO:** `eventDAO.createEvent(event)` persists record with `status = 'Published'`.
4. **Broadcast:** Event immediately surfaces in college-wide discovery catalog.

---

### Flow 17: Modifying an Existing Event
1. **Trigger:** Club Lead edits venue or timing at `POST /CampusConnect/admin/edit-event`.
2. **Boundary Enforcement:** `AdminEventServlet` verifies that the target event belongs strictly to the logged-in user’s club (`user.canManageClub(event.getOrganizerName())`).
3. **Update:** `eventDAO.updateEvent(event)` updates details in database.

---

### Flow 18: Exporting Attendee Manifest to CSV
1. **Trigger:** Club Lead clicks "Export CSV" for an event (`GET /CampusConnect/admin/export-registrations?eventId=2`).
2. **Authorization:** Checks club ownership.
3. **Sanitization:** Each field (student name, roll number, department, year, email) is filtered through `SecurityUtil.escapeCsv()` to neutralize spreadsheet formula injection vulnerabilities (`=`, `+`, `-`, `@`).
4. **Response:** Streams formatted CSV directly to browser with headers:
   `Content-Type: text/csv; charset=UTF-8`
   `Content-Disposition: attachment; filename="registrations_event_2.csv"`

---

## 4. Administrative & Governance Workflows (Flows 19 – 22)

### Flow 19: Cross-Club Institutional Analytics
1. **Trigger:** Chief Administrator logs in at `/admin/dashboard`.
2. **Execution:** `AdminEventServlet` loads college-wide statistics across all clubs (AIMSA, GDG, CESA, IIC, T&P).
3. **Governance:** Admin can review attendee engagement metrics and department-wise participation ratios.

---

### Flow 20: Event Deletion & Audit Removal
1. **Trigger:** Admin clicks "Delete Event" (`POST /CampusConnect/admin/delete-event?id=5`).
2. **Execution:** Verifies CSRF token and `ADMIN` role authority.
3. **DAO:** `eventDAO.deleteEvent(5)` cascades and purges registrations and saved records.

---

### Flow 21: Unauthenticated Admin Route Interception
1. **Scenario:** Malicious actor or unauthenticated user visits `http://localhost:8080/CampusConnect/admin/dashboard` or `.../admin/dashboard.jsp`.
2. **Interception:** `AdminAuthFilter.doFilter()` intercepts request before servlet or JSP execution.
3. **Evaluation:** `session == null || session.getAttribute("currentUser") == null` is true.
4. **Defense:** Immediately halts request pipeline and issues HTTP 302 redirect to `/login?redirect=/CampusConnect/admin/dashboard`. Direct JSP leakage is prevented.

---

### Flow 22: CSRF Attack Neutralization
1. **Scenario:** Malicious external site attempts forged POST submission to `/register-event` without valid token.
2. **Interception:** `SecurityUtil.isValidCsrfToken(req)` evaluates token. Token mismatch detected.
3. **Defense:** Controller halts processing, refuses state mutation, and issues HTTP 403 Forbidden or redirects with `error=csrf_invalid`.
