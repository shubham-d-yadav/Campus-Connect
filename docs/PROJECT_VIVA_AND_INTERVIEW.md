# CampusConnect: Project Viva & Technical Defense Master Guide

---

## 1. Project Introduction Pitches (For Faculty Evaluations & Examiners)

### The 30-Second Elevator Pitch
> *"Respected Examiners, CampusConnect is a production-grade Java Full Stack campus event governance platform engineered for Lokmanya Tilak College of Engineering. Built on pure Java EE, Servlets, and JDBC without heavy framework abstractions, it solves event discovery chaos and Google Form overbooking by implementing enterprise connection pooling with HikariCP, pessimistic concurrency row-locking (`SELECT ... FOR UPDATE`), and salted PBKDF2 password cryptography. It gives student chapters like AIMSA and GDG a secure, real-time platform to manage college events with zero seat overbooking."*

---

### The 2-Minute Comprehensive Introduction (Tailored for "Mam" / Project Coordinator)
> *"Good morning, Mam and respected panel members. My project is **CampusConnect**, developed specifically in the Department of CSE (AI & ML) at Lokmanya Tilak College of Engineering.*
> 
> *In our college, event management currently relies on fragmented WhatsApp broadcast groups and Google Forms. This causes two major technical problems:*
> 1. *Students routinely miss announcements because messages get buried.*
> 2. *Google Forms cannot enforce transactional seat limits in real-time, resulting in severe overbooking during high-demand hackathons and computer lab workshops.*
> 
> *To solve this, I designed and implemented CampusConnect using the classic Model-View-Controller architecture with Java 17, Java Servlets 4.0, JSTL, and MySQL, supported by an embedded H2 fallback engine.*
> 
> *Rather than hiding behind heavyweight frameworks like Spring Boot or Hibernate, I built this system using native Java Enterprise standards so I could maintain complete control over performance and security. Specifically, I engineered three critical subsystems:*
> 1. *A **High-Concurrency Seat Reservation Engine** in `RegistrationDAO` using database-level pessimistic locking (`SELECT ... FOR UPDATE`) that mathematically guarantees zero overbooking even when 20+ students click register at the exact same millisecond.*
> 2. *An enterprise **HikariCP Connection Pool** that delivers sub-millisecond connection reuse and scales cleanly to over 100,000 records with bounded server-side pagination.*
> 3. *An **OWASP-Compliant Security Architecture** featuring PBKDF2-HMAC-SHA256 password hashing with 65,536 iterations, synchronizer CSRF tokens, session fixation defense, and formula-injection-safe CSV export for faculty attendance approval.*
> 
> *I have validated the entire platform through an automated test harness covering all 15 security defenses and concurrent load tests. I am excited to demonstrate the code and live execution."*

---

## 2. Walkthrough Script: Which Files to Show Your Examiner First

When your examiner asks: *"Show me your code"*, follow this exact, high-confidence 4-step sequence:

```
    Step 1: RegistrationDAO.java (Line 49)  --> Highlight Pessimistic Concurrency Lock (FOR UPDATE)
    Step 2: SecurityUtil.java    (Line 53)  --> Highlight PBKDF2 Cryptography & CSRF Validation
    Step 3: DBConnection.java    (Line 61)  --> Highlight HikariCP Pool & Dual MySQL/H2 Failover
    Step 4: EventServlet.java    (Line 30)  --> Highlight MVC Request Dispatching & Pagination
```

---

## 3. Top 35 Viva Questions & Model Answers

### Architecture & MVC (Questions 1 – 7)

#### Q1: What is MVC architecture and how did you implement it in CampusConnect?
**Answer:** MVC stands for Model-View-Controller:
* **Model:** JavaBeans (`Event`, `User`, `Registration`) representing domain data and DAOs (`EventDAO`, `RegistrationDAO`, `UserDAO`) handling raw SQL queries.
* **View:** JavaServer Pages (`dashboard.jsp`, `admin/dashboard.jsp`) rendering HTML using Expression Language (`${...}`) and JSTL.
* **Controller:** Java Servlets (`EventServlet`, `LoginServlet`, `AdminEventServlet`) extending `HttpServlet` that receive requests, validate parameters, invoke DAOs, bind objects to `req.setAttribute()`, and forward to JSPs via `RequestDispatcher`.

#### Q2: Why did you choose pure Java Servlets/JDBC instead of Spring Boot or Hibernate?
**Answer:** Two reasons:
1. **Academic Mastery:** Writing native Servlets and JDBC forces a deep understanding of HTTP request-response mechanics, thread lifecycles, and raw SQL optimization without relying on framework "magic".
2. **Resource Efficiency:** A standard Tomcat instance running CampusConnect consumes under 120 MB of RAM, compared to 500+ MB for a Spring Boot stack, making it far lighter for college deployment.

#### Q3: What is the purpose of `web.xml` if you are using `@WebServlet` annotations?
**Answer:** While `@WebServlet` handles endpoint routing, `web.xml` manages global web application configuration: setting session timeout (30 minutes), enforcing `HttpOnly` cookies, registering global filters (`SecurityHeadersFilter`, `AdminAuthFilter`), and defining custom error pages (`404.jsp`, `500.jsp`) to prevent Tomcat stack trace leaks.

#### Q4: What is the difference between `RequestDispatcher.forward()` and `HttpServletResponse.sendRedirect()`?
**Answer:**
* `forward()` executes entirely on the server side in a single request-response cycle; the browser URL does not change.
* `sendRedirect()` sends an HTTP 302 response to the client instructing the browser to issue a completely new HTTP GET request; the browser URL changes.

#### Q5: How do JSPs communicate with Servlets?
**Answer:** The Servlet binds hydrated Java objects into the request scope via `request.setAttribute("events", eventList)` and forwards the request to the JSP. The JSP reads these attributes cleanly using Expression Language (EL), e.g., `${events}`, without using scriptlets.

#### Q6: Why are scriptlets (`<% ... %>`) considered bad practice in modern JSPs?
**Answer:** Scriptlets mix Java business logic into the presentation view, violating separation of concerns. They make HTML difficult to maintain, complicate automated testing, and increase the risk of Cross-Site Scripting (XSS). CampusConnect uses JSTL and EL instead.

#### Q7: What is the lifecycle of a Java Servlet?
**Answer:**
1. **Loading & Instantiation:** Tomcat loads the servlet class and creates an instance.
2. **Initialization:** `init()` is called once.
3. **Request Handling:** `service()` dispatches to `doGet()` or `doPost()` on a separate worker thread for each incoming request.
4. **Destruction:** `destroy()` is called once when the server shuts down.

---

### Concurrency & Performance (Questions 8 – 14)

#### Q8: How does CampusConnect prevent race conditions and overbooking when multiple students register at once?
**Answer:** In `RegistrationDAO.registerUser()`, I execute an explicit database transaction with pessimistic row-level locking:
```sql
SELECT max_participants, status, registration_deadline FROM events WHERE id = ? FOR UPDATE;
```
This instructs the database engine to acquire an exclusive lock on that event row. All other threads attempting to register for that event are queued until the first transaction verifies capacity, inserts the registration, and calls `conn.commit()`.

#### Q9: Why not use Java's `synchronized` keyword instead of `SELECT ... FOR UPDATE`?
**Answer:** The `synchronized` keyword only works across threads in a **single JVM**. In an enterprise production deployment with multiple server nodes or load-balanced Docker containers, Java synchronization cannot coordinate across separate JVMs. `SELECT ... FOR UPDATE` operates at the central database storage engine, guaranteeing concurrency safety across any number of server instances.

#### Q10: What is HikariCP and why is it used?
**Answer:** HikariCP is a high-performance, lightweight JDBC connection pool. Instead of opening a new TCP socket connection for every query (which takes 50–100ms), HikariCP maintains a pool of pre-established connections that can be borrowed in sub-millisecond time ($< 0.5\text{ ms}$), drastically increasing throughput under traffic spikes.

#### Q11: What is the connection pool size and how did you calculate it?
**Answer:** The pool is configured with a maximum of **20 connections**. This is calculated using the formula $\text{Pool Size} = (\text{CPU Cores} \times 2) + \text{Effective Spindle Count}$. For a 4–8 core server, 20 connections maximizes throughput without causing database CPU thread thrashing.

#### Q12: How does the platform handle 100,000+ database records without running out of memory?
**Answer:** By implementing **Bounded Server-Side Pagination**. Instead of loading all rows into memory, `EventDAO` uses `LIMIT ? OFFSET ?` capped at a maximum of 48 records per page. Only 12–48 Java objects exist in memory at any time, keeping heap usage constant regardless of database size.

#### Q13: What composite indexes did you create and why?
**Answer:** I created composite indexes like `idx_events_status_date` on `(status, event_date)` and `idx_reg_event_status` on `(event_id, status)`. These indexes match the exact `WHERE` and `ORDER BY` clauses of our most frequent queries, transforming slow full-table scans into instant B-Tree index lookups.

#### Q14: What is an N+1 query problem and how did you avoid it?
**Answer:** The N+1 problem occurs when a query loads $N$ events and then executes $N$ additional queries to count registrations for each event ($1 + N$ queries). In `EventDAO.getDiscoveredEvents()`, I solved this by using correlated subqueries in a single SQL statement, fetching the events and their attendee counts in **one single database round-trip**.

---

### Database & JDBC (Questions 15 – 21)

#### Q15: Explain your dual-database strategy (MySQL + H2).
**Answer:** MySQL 8.0 is our primary production database. However, during college evaluations or viva presentations, MySQL might not be running on the examiner's laptop. `DBConnection.java` detects this and automatically fails over to an embedded H2 engine in MySQL compatibility mode. It creates tables and seeds sample data in memory, guaranteeing the website runs 100% reliably anywhere with zero setup.

#### Q16: How do you prevent resource leaks in JDBC?
**Answer:** By strictly using **Java `try-with-resources`** blocks for every `Connection`, `PreparedStatement`, and `ResultSet`. Java automatically closes these resources even if an unexpected `SQLException` or runtime exception occurs.

#### Q17: What is the purpose of `setAutoCommit(false)` in your registration workflow?
**Answer:** It marks the boundary of an explicit ACID transaction. It ensures that the row lock, capacity count, and registration insert either all succeed together (`conn.commit()`) or completely roll back (`conn.rollback()`) if any step fails.

#### Q18: What unique constraints exist in the schema?
**Answer:**
1. `users(email)`: Prevents duplicate accounts.
2. `registrations(user_id, event_id)`: Prevents a student from having multiple active registrations for the same event.
3. `saved_events(user_id, event_id)`: Prevents duplicate bookmarks.

#### Q19: What is the difference between `Statement` and `PreparedStatement`?
**Answer:** `Statement` compiles and executes raw SQL strings every time, making it vulnerable to SQL injection. `PreparedStatement` pre-compiles the SQL query template and safely binds parameters as separate data values, making SQL injection impossible and improving execution speed.

#### Q20: How are event dates and deadlines validated?
**Answer:** Both at the application layer and in the DAO. `RegistrationDAO` verifies that `registration_deadline >= CURRENT_DATE` before allowing a registration.

#### Q21: What happens if an event is deleted? What happens to its registrations?
**Answer:** The foreign key constraint `FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE` automatically cascades and deletes all associated registration records, preserving database referential integrity.

---

### Security (Questions 22 – 28)

#### Q22: How are user passwords secured?
**Answer:** Passwords are never stored in plain text. They are hashed using **PBKDF2 with HMAC-SHA256**, using a cryptographically random 16-byte salt and **65,536 iterations** (OWASP standard). Comparisons use `MessageDigest.isEqual()` to prevent timing attacks.

#### Q23: How does your password auto-migration work?
**Answer:** In `UserDAO.authenticate()`, if a user logs in with an old SHA-256 hash or demo plain-text password, the system verifies the password and immediately re-hashes it with salted PBKDF2, updating the database record on the fly.

#### Q24: What is Cross-Site Request Forgery (CSRF) and how did you prevent it?
**Answer:** CSRF occurs when a malicious external website tricks an authenticated user’s browser into submitting an unauthorized request. CampusConnect implements the **Synchronizer Token Pattern**: a 32-byte cryptographic token is generated in the session and embedded as a hidden field in all POST forms. The server verifies this token before executing any state change.

#### Q25: How did you prevent Cross-Site Scripting (XSS)?
**Answer:**
1. All dynamic text inputs are sanitized and HTML entity escaped using `SecurityUtil.escapeHtml()`, converting `<`, `>`, and `&` to safe entities.
2. A strict **Content-Security-Policy (CSP)** header is injected on all HTTP responses via `SecurityHeadersFilter`.

#### Q26: What is Session Fixation and how do you defend against it?
**Answer:** Session Fixation occurs when an attacker forces a victim to use a known session ID. CampusConnect eliminates this by calling `req.changeSessionId()` in `LoginServlet` immediately upon successful authentication, issuing a new `JSESSIONID` cookie to the student.

#### Q27: How does your Role-Based Access Control (RBAC) work?
**Answer:** `AdminAuthFilter` intercepts all requests to `/admin/*`. If an unauthenticated user or a user with role `STUDENT` attempts to access administrative pages, the filter halts the request and redirects them. Additionally, club presidents are bounded so they can only manage events belonging to their assigned club.

#### Q28: What is CSV Formula Injection and how did you stop it?
**Answer:** If an attendee enters `=cmd|' /C calc'!A0` as their name, opening the exported CSV in Microsoft Excel could execute arbitrary commands. In `SecurityUtil.escapeCsv()`, we prepend a single quote (`'`) to any cell beginning with `=`, `+`, `-`, `@`, or `\t`, neutralizing formula execution.

---

### Deployment & Viva Scenarios (Questions 29 – 35)

#### Q29: Where is CampusConnect currently running?
**Answer:** It is currently running on **Apache Tomcat 9.0.95 on localhost:8080**, powered by Eclipse Temurin JDK 17 LTS and backed by local MySQL with automatic H2 fallback.

#### Q30: What is the purpose of the `Dockerfile` in the project?
**Answer:** It defines a multi-stage container build: Stage 1 compiles the Java sources using `javac`; Stage 2 packages the compiled web application onto an official Tomcat 9 runtime image, making the application portable to any cloud container service.

#### Q31: Can this application run on Vercel?
**Answer:** No. Vercel is a serverless platform for static sites and Node.js. It cannot run long-lived Java Servlets, Apache Tomcat, or persistent JDBC connection pools. Cloud deployment requires a container host like Render, AWS ECS, or a VPS.

#### Q32: What happens if a student loses internet during registration?
**Answer:** Because registrations are wrapped in explicit database transactions, if the connection drops before `conn.commit()`, the transaction rolls back cleanly. No partial records or orphaned locks remain.

#### Q33: How does the application support external Google Forms?
**Answer:** Events have a `registration_mode` column (`'INTERNAL'` or `'EXTERNAL_FORM'`). For large college fests requiring multi-day ticket tiers, organizers can provide a Google Form URL. The URL is strictly validated using regex in `SecurityUtil.isValidGoogleFormUrl()` to prevent phishing links.

#### Q34: How did you test the security and performance of the application?
**Answer:** Using an automated PowerShell test harness in `tests/`:
* `test_security_audit.ps1`: Tests 15 security defenses (CSRF, SQLi, XSS, RBAC, session fixation). All 15 tests pass.
* `test_concurrency_capacity.ps1`: Simulates 20 concurrent threads competing for 5 seats to prove zero overbooking.

#### Q35: What would be the very first feature you add in Version 2.0?
**Answer:** Enforcing institutional email domain verification (`@ltce.in`) with automated email OTP verification, followed by dynamic QR code ticket generation for physical attendance scanning at college auditorium entrances.
