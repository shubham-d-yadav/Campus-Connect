# CampusConnect: Master Technical Documentation Suite

---

## 1. Documentation Index

Welcome to the definitive technical documentation suite for **CampusConnect**, developed for **Lokmanya Tilak College of Engineering (LTCE)**, Navi Mumbai.

This master guide links to all 12 specialized architectural and engineering documents:

| Document | File Path | Focus Area & Key Contents |
| :--- | :--- | :--- |
| **1. Project Overview** | [`docs/PROJECT_OVERVIEW.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/PROJECT_OVERVIEW.md) | Mission, problem statement, college context (LTCE), user personas, feature implementation matrix, and pilot rollout strategy. |
| **2. Tech Stack** | [`docs/TECH_STACK.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/TECH_STACK.md) | Exact technology inventory, version matrix, component roles, explicit framework exclusions (no Spring/Hibernate), and architectural rationale. |
| **3. Architecture** | [`docs/ARCHITECTURE.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/ARCHITECTURE.md) | Model-View-Controller (MVC) pattern, complete request lifecycle sequence diagram, separation of concerns, and connection pool architecture. |
| **4. File-by-File Guide** | [`docs/FILE_BY_FILE_GUIDE.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/FILE_BY_FILE_GUIDE.md) | Exhaustive directory tree and file-by-file audit of every Servlet, DAO, Model, Filter, Utility, JSP, and configuration script. |
| **5. Database Guide** | [`docs/DATABASE_GUIDE.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/DATABASE_GUIDE.md) | Complete ERD, DDL schemas, composite indexes, pessimistic row locking (`SELECT ... FOR UPDATE`), and backup/restore runbooks. |
| **6. User Flows** | [`docs/USER_FLOWS.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/USER_FLOWS.md) | 22 detailed execution flows with end-to-end request traces, parameter validation, and database state transitions. |
| **7. Security Guide** | [`docs/SECURITY_GUIDE.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/SECURITY_GUIDE.md) | PBKDF2 hashing, session fixation defense, synchronizer CSRF tokens, RBAC filters, XSS entity escaping, and SQL injection prevention. |
| **8. Deployment Guide** | [`docs/DEPLOYMENT_GUIDE.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/DEPLOYMENT_GUIDE.md) | Honest hosting discovery (local Tomcat vs cloud reality), WAR packaging, Dockerfile breakdown, and production cloud blueprint. |
| **9. Performance & Scalability** | [`docs/PERFORMANCE_AND_SCALABILITY.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/PERFORMANCE_AND_SCALABILITY.md) | Concurrency load test benchmarks (zero overbooking), bounded server-side pagination, HikariCP sizing math, and 100k scaling roadmap. |
| **10. Maintenance Guide** | [`docs/MAINTENANCE_GUIDE.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/MAINTENANCE_GUIDE.md) | 20 developer how-to runbooks covering local execution, recompilation, adding columns, debugging 500/404 errors, and security testing. |
| **11. Known Limitations** | [`docs/KNOWN_LIMITATIONS.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/KNOWN_LIMITATIONS.md) | Honest technical debt, engineering trade-offs (email verification, QR codes, WebSockets), and recommended Version 2.0 roadmap. |
| **12. Viva & Interview Defense** | [`docs/PROJECT_VIVA_AND_INTERVIEW.md`](file:///D:/Antigravity%20Workspace/JAVA%20project/docs/PROJECT_VIVA_AND_INTERVIEW.md) | 30-second and 2-minute project elevator pitches, examiner code walkthrough scripts, and top 35 technical viva questions & answers. |

---

## 2. High-Level Architecture Snapshot

```mermaid
flowchart TD
    subgraph Client ["Client Tier (Browser)"]
        UI["Student & Organizer UI<br/>(JSP / HTML5 / CSS3 / Vanilla JS)"]
    end

    subgraph Container ["Tomcat 9 Servlet Container (Port 8080)"]
        Filters["Security Filter Chain<br/>- SecurityHeadersFilter (CSP, X-Frame)<br/>- AdminAuthFilter (RBAC)"]
        Controllers["MVC Controller Layer (Java Servlets)<br/>- EventServlet / AdminEventServlet<br/>- LoginServlet / RegisterServlet<br/>- RegistrationServlet"]
    end

    subgraph Service ["Business & Persistence Tier"]
        DAOs["Data Access Layer (JDBC DAOs)<br/>- EventDAO<br/>- RegistrationDAO (Pessimistic Lock)<br/>- UserDAO (PBKDF2 Cryptography)"]
        Pool["HikariCP Connection Pool (Max: 20)"]
    end

    subgraph Storage ["Database Tier"]
        MySQL[("MySQL 8.0 Primary<br/>(Production Engine)")]
        H2[("Embedded H2 Fallback<br/>(Zero-Config Viva Mode)")]
    end

    UI -->|HTTP Requests| Filters
    Filters --> Controllers
    Controllers --> DAOs
    DAOs --> Pool
    Pool -->|Primary| MySQL
    Pool -.->|Failover| H2

    style UI fill:#e1f5fe,stroke:#0288d1,stroke-width:2px
    style Filters fill:#fff9c4,stroke:#fbc02d,stroke-width:2px
    style Controllers fill:#e8f5e9,stroke:#388e3c,stroke-width:2px
    style DAOs fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px
    style Pool fill:#ffe0b2,stroke:#f57c00,stroke-width:2px
    style MySQL fill:#c8e6c9,stroke:#2e7d32,stroke-width:2px
    style H2 fill:#ffcdd2,stroke:#c62828,stroke-width:2px
```

---

## 3. Quick-Start Developer Cheat Sheet

### Start Local Development Server
```powershell
.\run.ps1
```
* Access Application: `http://localhost:8080/CampusConnect/`
* Chief Admin: `admin@campusconnect.com` / `admin123` (Principal Dr. Subhash Shinde)
* Faculty Super Admin: `hod.aiml@campusconnect.com` / `admin123` (Dr. Chaitrali Chaudhari)
* Faculty Coordinator: `faculty.coord@campusconnect.com` / `admin123` (Prof. Arti Ochani)
* Student Demo: `student@campusconnect.com` / `student123`
* Password Recovery: `/forgot-password` (Cryptographic 6-digit OTP with 15-min TTL & Viva Simulation Mode)
* President Onboarding: `/president/claim-profile` (First-time profile claiming & password personalization)
* Leadership Succession: `/admin/handover` (Digital handover nomination & Faculty authorization)
* GDG Lead: `gdg.president@campusconnect.com` / `gdg123`
* AIMSA Lead: `aimsa.president@campusconnect.com` / `aimsa123`
* CESA Lead: `cesa.president@campusconnect.com` / `cesa123`
* DSSA Lead: `dssa.president@campusconnect.com` / `dssa123`
* CSI Lead: `csi.president@campusconnect.com` / `csi123`
* GFG Lead: `gfg.president@campusconnect.com` / `gfg123`
* E-CELL Lead: `ecell.president@campusconnect.com` / `ecell123`
* Technical Vidya: `techvidya.president@campusconnect.com` / `techvidya123`
* The English Club: `english.president@campusconnect.com` / `english123`
* IIC Lead: `iic.president@campusconnect.com` / `iic123`
* T&P Lead: `tnp.lead@campusconnect.com` / `tnp123`

### Run Automated Security Audit Verification
```powershell
powershell -ExecutionPolicy Bypass -File tests/test_security_audit.ps1
```
* **Status:** 15 out of 15 Tests Passed (100% Green).

### Run Concurrency Capacity Stress Test
```powershell
powershell -ExecutionPolicy Bypass -File tests/test_concurrency_capacity.ps1
```
* **Status:** 20 Concurrent Threads against 5 Seats $\rightarrow$ Exactly 5 Confirmed, 15 Rejected, 0 Overbooking.

### Package Standalone WAR File
```powershell
.\package-war.ps1
```
* **Output:** `dist/CampusConnect.war`.
