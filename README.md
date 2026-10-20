# CampusConnect

### Centralized Campus Events & Student Opportunities Portal
**Lokmanya Tilak College of Engineering (LTCE), Navi Mumbai**  
*Department of Computer Science & Engineering (Artificial Intelligence & Machine Learning)*  
*Academic Mini-Project Submission / Institutional Evaluation*

---

## 1. Project Overview & Problem Statement

At Lokmanya Tilak College of Engineering, event notices, hackathon alerts, and workshop registrations are traditionally dispersed across dozens of informal WhatsApp groups (class chats, student chapter groups, council announcements, and batch lists).

### Problems Addressed
1. **Information Fragmentation:** Important notices, rulebooks, and registration deadlines are quickly buried under conversational chat noise.
2. **Organizer Overhead:** Club leads and faculty coordinators spend hours repeatedly copy-pasting the same notice across 15+ groups.
3. **Missed Opportunities:** Students often miss eligibility-critical hackathons or placement seminars because they were not added to specific informal groups.
4. **Registration Overbooking & Disconnection:** Third-party forms frequently result in duplicate signups, lack seat capacity enforcement, and require manual spreadsheet collation.

### The Solution
CampusConnect provides an institutional web platform functioning as the **Single Source of Truth** for college opportunities. Organizers publish an event once, and students discover, filter, and register with verified college credentials and instant digital attendance passes.

---

## 2. Project Architecture & Code Segregation

The application strictly follows the classic **Model-View-Controller (MVC)** design pattern with clear physical separation of concerns across four primary directories:

```
Campus-Connect/
│
├── src/                    ──▶ [BACKEND / BUSINESS LOGIC LAYER]
│   ├── controller/         ──▶ Java Servlets handling HTTP routing, sessions, & CSRF
│   ├── dao/                ──▶ Data Access Objects with parameterized JDBC queries
│   ├── model/              ──▶ JavaBeans / Entity POJOs (User, Event, Registration)
│   ├── filter/             ──▶ Security filters (RBAC authorization, security headers)
│   └── util/               ──▶ HikariCP connection pool & PBKDF2 cryptography utilities
│
├── WebContent/             ──▶ [FRONTEND / PRESENTATION LAYER]
│   ├── admin/              ──▶ Administrative & Club President JSP interfaces
│   ├── css/                ──▶ Modular, responsive institutional stylesheets
│   ├── js/                 ──▶ Client-side validation & filter interactions
│   ├── images/             ──▶ Official LTCE badges, club logos, and event posters
│   ├── includes/           ──▶ Reusable JSP partials (header.jsp, footer.jsp)
│   ├── WEB-INF/            ──▶ Deployment descriptor (web.xml) & runtime JARs
│   └── *.jsp               ──▶ Dynamic user views (dashboard, event-details, passes)
│
├── database/               ──▶ [DATABASE SCRIPTS]
│   └── schema.sql          ──▶ Normalized relational DDL, composite indexes, & seed data
│
└── tests/                  ──▶ [AUTOMATED TEST & BENCHMARK SUITE]
    ├── test_security_audit.ps1        ──▶ 15-control security & RBAC verification
    ├── test_concurrency_capacity.ps1  ──▶ High-concurrency race condition benchmark
    └── test_browse_throughput.ps1     ──▶ Browse, search, & pagination latency benchmark
```

---

## 3. Technology Stack

| Layer | Technology | Version | Purpose / Academic Role |
| :--- | :--- | :--- | :--- |
| **Backend Language** | Java (JDK) | 17 LTS | Core server-side business logic, models, and controllers |
| **Server Runtime** | Apache Tomcat | 9.0 (javax.servlet) | Standard Java EE Servlet container & HTTP web server |
| **MVC Controller** | Java Servlets | 4.0 API | Request dispatching, session fixation defense, and CSRF validation |
| **Frontend Views** | JavaServer Pages (JSP) & JSTL | 2.3 / 1.2 | Server-side HTML rendering with XSS entity escaping |
| **Styling & Layout** | HTML5 / CSS3 | Modern CSS | Mobile-first responsive UI, institutional LTCE theme |
| **Client Scripting** | JavaScript (Vanilla) | ES6+ | Real-time search debounce, double-click lock, print modal |
| **Database Engine** | MySQL (Primary) | 8.0+ | Relational storage with foreign keys and composite indexing |
| **Fallback Engine** | H2 Database (Embedded) | 2.2.x | Zero-setup offline fallback in MySQL compatibility mode for vivas |
| **Connection Pooling** | HikariCP | 5.1.0 | High-performance pooled connection reuse (20 max connections) |
| **Security / Crypto** | PBKDF2 with HMAC-SHA256 | Java Native | Salted password hashing and secure token generation |

---

## 4. Database Schema Design

The relational database (`campusconnect_db`) is normalized to 3NF with foreign keys and indexing:

| Table | Primary Key | Key Columns | Relationships / Constraints |
| :--- | :--- | :--- | :--- |
| **`users`** | `id` (INT) | `name`, `email`, `password`, `role`, `department`, `academic_year`, `club_name` | `email` is `UNIQUE`. Roles: `STUDENT`, `PRESIDENT`, `ADMIN`. |
| **`events`** | `id` (INT) | `title`, `description`, `category`, `department`, `event_date`, `max_participants`, `status`, `registration_mode` | FK `created_by` $\rightarrow$ `users.id`. Status: `Published`, `Completed`, `Draft`. |
| **`registrations`** | `id` (INT) | `user_id`, `event_id`, `registered_at`, `status` | FK to `users` and `events`. `UNIQUE(user_id, event_id)` prevents duplicates. |
| **`saved_events`** | `id` (INT) | `user_id`, `event_id`, `saved_at` | FK to `users` and `events`. `UNIQUE(user_id, event_id)` for personal bookmarks. |

### Performance Indexes
* `idx_events_status_date`: Composite index on `(status, event_date)` for fast upcoming event feeds.
* `idx_events_status_cat`: Composite index on `(status, category)` for instant category filtering.
* `idx_reg_event_status`: Covering index on `(event_id, status)` for sub-millisecond capacity counting.

---

## 5. User Roles & Capabilities

### 1. Student Access
* **Browse & Filter:** Search events by keyword, branch (CSE AI&ML, Computer, IT, etc.), academic year (FE, SE, TE, BE), and category.
* **1-Click Registration:** Authenticated registration with zero repetitive data entry.
* **Pass Management:** View confirmed passes in "My Registrations" with printable entry passes.
* **Bookmark Events:** Save upcoming sessions for quick access.

### 2. Club President Access (GDG, AIMSA, CESA, etc.)
* **Club Scoped Portal:** Manage events and view metrics restricted exclusively to their student body (enforced via server-side IDOR checks).
* **Attendee Tracking:** View live rosters of registered participants for their events.
* **CSV Export:** One-click attendance download formatted with anti-formula injection safeguards.

### 3. Chief Administrator Access (Faculty / Institutional Head)
* **College-Wide Oversight:** Manage all events and monitor campus-wide student participation analytics.
* **Role Governance:** Oversee student chapter leadership accounts and audit platform security.

---

## 6. Scalability & Security Architecture

1. **Connection Pooling (HikariCP):** Sized with 20 maximum connections, 5 idle connections, and 3000ms timeout to prevent socket exhaustion under burst traffic.
2. **Pessimistic Row-Level Locking:** During registration storms, `SELECT ... FOR UPDATE` exclusively locks the event row at the database level. Capacity checks are atomic, guaranteeing **zero seat overbooking**.
3. **Server-Side Bounded Pagination:** Event feeds use `LIMIT ? OFFSET ?` with deterministic tie-breakers (`id DESC`), preventing memory bloat on large catalogs.
4. **15 Verified Security Controls (100% Pass Rate):**
   * Synchronizer CSRF tokens on all state-changing `POST` requests.
   * Salted PBKDF2 password hashing (no plain-text passwords).
   * Session fixation defense (session regeneration on login).
   * Strict Role-Based Access Control (RBAC) preventing privilege escalation.
   * Defensive output escaping against XSS.
   * Open redirect prevention and login brute-force throttling.

---

## 7. Setup & Execution Guide

### Prerequisites
* Java JDK 17 (or JDK 11+)
* Git & PowerShell (or Windows Command Prompt)
* MySQL Server (optional: if MySQL is not detected, embedded H2 engine initializes automatically)

### Steps to Run

1. **Clone the Repository:**
   ```bash
   git clone https://github.com/shubham25-droid/Campus-Connect.git
   cd Campus-Connect
   ```

2. **Build and Deploy to Local Tomcat:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\build.ps1
   ```
   *(Or run `build.bat` on Command Prompt)*

3. **Launch the Server:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\run.ps1
   ```
   *(Or run `run.bat` on Command Prompt)*

4. **Access in Web Browser:**
   Open: **`http://localhost:8080/CampusConnect/`**

---

## 8. Environment Configuration & Evaluation Accounts

### Production Environment Variables
To run in production mode with a remote MySQL database and real email delivery, configure the following environment variables:

| Variable | Description | Example / Default |
| :--- | :--- | :--- |
| `CAMPUSCONNECT_ENV` | Environment mode (`production` enforces strict MySQL; disables fallback) | `production` |
| `REQUIRE_MYSQL` | Strict database enforcement (`true` prevents fallback to embedded H2) | `true` |
| `MYSQL_URL` / `DATABASE_URL` | JDBC connection string to MySQL 8.x database | `jdbc:mysql://host:3306/campusconnect_db` |
| `MYSQL_USER` | MySQL database username | `campus_admin` |
| `MYSQL_PASSWORD` | MySQL database password | `[REDACTED_SECRET]` |
| `SMTP_HOST` | Outbound SMTP host for OTPs & alerts | `smtp.gmail.com` |
| `SMTP_PORT` | Outbound SMTP port | `587` |
| `SMTP_USER` | Notification sender email address | `institutional.desk@gmail.com` |
| `SMTP_PASS` | SMTP application-specific password | `[REDACTED_APP_KEY]` |

### Development & Viva Evaluation Accounts
For local offline presentations and academic evaluations, the application automatically provisions initial baseline accounts if they do not already exist in the database:

| Role | Initial Email | Access Scope | Password Lifecycle |
| :--- | :--- | :--- | :--- |
| **Faculty Super Admin** | `admin.ltce@gmail.com` | Institutional Control & College Analytics | Initialized with default salt hash; update upon initial deployment |
| **Student Representative** | `student.ltce@gmail.com` | Event Discovery, Verified 1-Click Passes | Default test student pass holder |
| **AIMSA President** | `aimsa.president@gmail.com` | Scoped to CSE (AI & ML) Department Events | Requires mandatory profile claim & private password setup on first login |
| **GDG Lead** | `gdg.president@gmail.com` | Scoped to GDG on Campus LTCE Events | Requires mandatory profile claim & private password setup on first login |
| **CESA President** | `cesa.president@gmail.com` | Scoped to Computer Engineering Association Events | Requires mandatory profile claim & private password setup on first login |

> **Security Note:** In strict production (`CAMPUSCONNECT_ENV=production`), password recovery simulation is automatically disabled, OTPs are redacted from server logs, and mandatory identity claiming is enforced for all club leadership accounts.

---

## 9. Automated Testing & Verification Suite

All tests can be executed directly from PowerShell:

```powershell
# 1. Run full 15-control security and RBAC audit
powershell -ExecutionPolicy Bypass -File .\tests\test_security_audit.ps1

# 2. Run high-concurrency race condition benchmark (20 simultaneous registrations for 5 seats)
powershell -ExecutionPolicy Bypass -File .\tests\test_concurrency_capacity.ps1

# 3. Run event discovery throughput and latency benchmark (100 requests)
powershell -ExecutionPolicy Bypass -File .\tests\test_browse_throughput.ps1
```

---

## 10. Authentic College Events Seeded

The platform comes pre-seeded with authentic Lokmanya Tilak College of Engineering activities:

1. **Orientation + GDG x Hacktoberfest 2026** — *Google Developer Groups on Campus LTCE (Auditorium A510)*
2. **Poster Presentation: Emerging Tech for Sustainability** — *IIC $\times$ AIMSA (C-Building Quadrangle)*
3. **Rookery Hackathon: Keep Building!** — *CSE (AI & ML) Department $\times$ Dropcode*
4. **Hands-on Group Discussion Practice Workshop** — *Training & Placement Cell under IQAC $\times$ CESA*
5. **Orientation on Project Deep Blue Season 12** — *Institution Innovation Council $\times$ Mastek*
6. **Navratri Carnival 2026** — *Cultural Club, CSE (AI & ML) Department (Google Form Registration)*

---

*Lokmanya Tilak College of Engineering &bull; Sector 4, Vikas Nagar, Koparkhairane, Navi Mumbai, Maharashtra 400709*
