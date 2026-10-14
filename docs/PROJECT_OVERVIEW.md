# CampusConnect: Project Overview & Academic Mission

---

## 1. Executive Summary

**CampusConnect** is an enterprise-grade, Java Full Stack campus event discovery, registration, and governance platform engineered specifically for **Lokmanya Tilak College of Engineering (LTCE)**, Navi Mumbai. 

Developed under the Department of **Computer Science and Engineering (Artificial Intelligence and Machine Learning)**, the platform replaces fragmented, noisy communication channels (such as WhatsApp broadcast groups and informal notices) with a unified, role-governed digital clearinghouse for college student chapters, technical clubs, departmental bodies, and administrative councils.

---

## 2. Institutional Context: Lokmanya Tilak College of Engineering (LTCE)

* **Institution:** Lokmanya Tilak College of Engineering (Autonomous Institute Affiliated to the University of Mumbai).
* **Location:** Sector 4, Vikas Nagar, Koparkhairane, Navi Mumbai, Maharashtra 400709.
* **Incubation Department:** Department of CSE (Artificial Intelligence & Machine Learning).
* **Head of Department (CSE AI & ML):** Dr. Chaitrali Chaudhari.
* **Principal & Institutional Leadership:** Dr. Subhash K. Shinde.
* **Institutional Student Bodies Supported:**
  * **AIMSA** — Artificial Intelligence & Machine Learning Student Association
  * **GDG on Campus LTCE** — Google Developer Groups on Campus
  * **CESA** — Computer Engineering Student Association
  * **IIC** — Institution’s Innovation Council
  * **T&P / IQAC** — Training & Placement Cell under Internal Quality Assurance Cell
  * **Cultural Club** — Departmental cultural councils & fest committees

---

## 3. The Core Problems CampusConnect Solves

Prior to CampusConnect, event organization and student participation at LTCE suffered from five severe systemic bottlenecks:

| Pre-Platform Bottleneck | Real-World Campus Consequence | CampusConnect Engineered Solution |
| :--- | :--- | :--- |
| **1. WhatsApp Channel Fragmentation** | Announcements are buried under hundreds of chat messages across unofficial semester, division, and club WhatsApp groups. Students miss hackathon deadlines and technical workshops. | **Unified Discovery Portal**: Centralized, filterable event dashboard with category, department, year, and search indexing. |
| **2. Uncontrolled Seat Allocation & Overbooking** | Google Forms lack real-time concurrency controls. A workshop with a 60-seat computer lab limit routinely receives 120+ responses, leading to on-the-day student friction. | **ACID Pessimistic Row Locking (`SELECT ... FOR UPDATE`)**: High-concurrency seat reservation engine that guarantees zero overbooking even during registration rushes. |
| **3. Tedious Duty Leave (Attendance) Verification** | Club leads manually copy names and roll numbers from disparate forms to spreadsheet drafts for Faculty Incharges, resulting in days of delay for official student duty leaves. | **Role-Based CSV Attendee Export**: One-click, formula-injection-sanitized CSV export of confirmed attendees strictly scoped to authorized organizers. |
| **4. Lack of Cross-Department Discovery** | Students in Mechanical, Civil, or Electrical rarely learn of AI/ML or Computer Engineering hackathons and seminars until after registration closes. | **College-Wide Catalog with Eligibility Filters**: Universal catalog visible across branches with explicit eligibility indicators (FE, SE, TE, BE). |
| **5. High Deployment & Operational Cost** | Third-party event management SaaS platforms impose paid subscriptions, third-party data tracking, and external dependencies. | **Pure Java EE / Servlet / JDBC Architecture**: Zero external SaaS licensing cost, zero framework bloat, deployable on standard internal college servers. |

---

## 4. User Personas & Access Boundaries

CampusConnect enforces three distinct security personas via Role-Based Access Control (RBAC):

```
       +-------------------------------------------------------------+
       |                      User Personas                          |
       +-------------------------------------------------------------+
                                      |
         +----------------------------+----------------------------+
         |                            |                            |
         v                            v                            v
  [ 1. Student ]             [ 2. Club Lead ]             [ 3. Chief Admin ]
  - Browse & Search          - Manage Own Club Events      - College-wide Overview
  - Filter by Dept/Year      - View Live Headcounts        - Manage Any Event
  - Instant Registration     - Export Attendee CSVs        - Cross-Club Analytics
  - Save / Bookmark Events   - Dedicated Dashboard         - Account Governance
  - Personal History         - Enforce Seat Limits         - Full Audit Control
```

### Persona 1: Student
* **Credentials:** Registered student account (e.g., `student@campusconnect.com`).
* **Capabilities:**
  * Explore published, upcoming, and completed college events.
  * Filter events dynamically by Category (Technical, Cultural, Workshop, Hackathon, Competition), Department (CSE, CSE-AIML, IT, etc.), and Academic Year (FE, SE, TE, BE).
  * One-click instant registration for capacity-governed internal events.
  * Direct launch to verified external Google Forms for specialized multi-day festival workflows (e.g., Navratri Carnival).
  * Save/bookmark events of interest to a private saved events repository.
  * Cancel existing registrations with automatic seat recalculation.
  * View personal registration history and event timing details.

### Persona 2: Club President / Organizer
* **Credentials:** Role `PRESIDENT` linked to a designated institutional club name (e.g., `AIMSA`, `GDG on Campus LTCE`, `CESA`).
* **Capabilities:**
  * Dedicated organizer administration dashboard (`/admin/dashboard`).
  * Publish new college events complete with title, rich description, venue, date, time slots, maximum participant limits, attendance eligibility, and poster image uploads.
  * Support for dual registration modes: **Internal Native Registration** or **Verified Google Form Link**.
  * Edit and update existing event logistics.
  * Access real-time attendee manifests with confirmed registration counts.
  * Export attendee records to formula-injection-safe CSV format for submission to Faculty Coordinators and HODs.
  * Strictly bounded by organizational domain: Club leads cannot edit or export events organized by competing or distinct clubs.

### Persona 3: Chief Platform Administrator / Faculty Coordinator
* **Credentials:** Role `ADMIN` (e.g., `admin@campusconnect.com`).
* **Capabilities:**
  * Comprehensive institutional control over all college events across all departments and clubs.
  * Global analytics dashboard with total event counts, active registrations, user base metrics, and club performance.
  * Authority to edit, publish, conclude, or delete any event across the entire institution.
  * College-wide attendee tracking and audit oversight.

---

## 5. Feature Implementation Matrix

| Module / Feature | Code Status | Verification Evidence in Codebase |
| :--- | :--- | :--- |
| **User Authentication & PBKDF2 Hashing** | ✅ **Implemented** | `SecurityUtil.hashPassword()`, `UserDAO.authenticate()` |
| **Automatic Legacy Password Upgrade** | ✅ **Implemented** | `UserDAO.upgradePassword()`, auto-triggers on login |
| **Session Fixation Defense** | ✅ **Implemented** | `LoginServlet` calls `req.changeSessionId()` upon login |
| **Role-Based Access Control (RBAC)** | ✅ **Implemented** | `AdminAuthFilter.doFilter()`, `User.canManageEvents()` |
| **Event Catalog & Deterministic Sorting** | ✅ **Implemented** | `EventDAO.getDiscoveredEvents()`, `EventServlet.doGet()` |
| **Bounded Server-Side Pagination** | ✅ **Implemented** | `EventDAO` (`LIMIT ? OFFSET ?`), Page sizes 12 and 20 |
| **Pessimistic Concurrency Seat Locking** | ✅ **Implemented** | `RegistrationDAO.registerUser()` (`SELECT ... FOR UPDATE`) |
| **Zero-Overbooking Verification** | ✅ **Implemented** | Verified via `tests/test_concurrency_capacity.ps1` |
| **Synchronizer CSRF Protection** | ✅ **Implemented** | `SecurityUtil.isValidCsrfToken()`, tokens embedded in all forms |
| **HTTP Security Headers** | ✅ **Implemented** | `SecurityHeadersFilter` (CSP, X-Frame-Options, HSTS, etc.) |
| **Formula-Safe CSV Attendee Export** | ✅ **Implemented** | `AdminEventServlet`, `SecurityUtil.escapeCsv()` |
| **Dual DB Engine (MySQL + Embedded H2)** | ✅ **Implemented** | `DBConnection.java` with automatic runtime failover |
| **High-Throughput HikariCP Connection Pool** | ✅ **Implemented** | `DBConnection` with `HikariDataSource` (Pool size: 20) |
| **External Google Form URL Sanitization** | ✅ **Implemented** | `SecurityUtil.isValidGoogleFormUrl()` |
| **Responsive Mobile Layout (320px–4k)** | ✅ **Implemented** | `WebContent/css/style.css` (Viewport-safe, fluid CSS Grid) |
| **Email Verification & SMTP OTP** | ⚠️ **Not Implemented** | Accounts activate immediately upon registration |
| **Self-Service "Forgot Password" Workflow** | ⚠️ **Not Implemented** | Requires administrative password reset |
| **Live QR Code Ticket Scanning at Venue** | ⚠️ **Planned** | Attendance currently managed via CSV export |
| **WebSocket Live Counter Updates** | ⚠️ **Planned** | Seats update on page reload / navigation |

---

## 6. Pilot Rollout vs. College-Wide Rollout Strategy

```mermaid
flowchart LR
    A["Phase 1: CSE (AI & ML) Pilot"] --> B["Phase 2: Department Evaluation"]
    B --> C["Phase 3: Central Server Deployment"]
    C --> D["Phase 4: College-Wide LTCE Rollout"]

    style A fill:#e1f5fe,stroke:#0288d1,stroke-width:2px
    style B fill:#fff9c4,stroke:#fbc02d,stroke-width:2px
    style C fill:#e8f5e9,stroke:#388e3c,stroke-width:2px
    style D fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px
```

### Phase 1: Pilot Deployment (Department of CSE AI & ML)
1. **Target User Base:** ~350–500 students in Second Year (SE), Third Year (TE), and Final Year (BE) of CSE (AI & ML).
2. **Participating Bodies:** AIMSA, GDG on Campus LTCE, Departmental Cultural Council.
3. **Infrastructure:** Local departmental server or managed cloud instance running Apache Tomcat 9 and MySQL.
4. **Primary Objectives:** Measure registration response times during hackathon openings, validate attendee CSV export workflows with faculty incharges, and gather student UX feedback.

### Phase 2: Prerequisites for College-Wide Rollout
Before scaling to the entire 3,000+ student body of Lokmanya Tilak College of Engineering across Computer, Mechanical, Electrical, and Electronics departments:
1. **Official Server Provisioning:** Migration to LTCE central IT infrastructure or dedicated cloud host with persistent NVMe storage.
2. **Institutional Email Integration:** Domain validation enforcing `@ltce.in` email format.
3. **Database Scaling:** MySQL dedicated database instance with automated daily binary backups and query cache optimization.
4. **Faculty Incharge Portal:** Specialized review tier allowing Faculty Advisors to approve event proposals prior to publication.
