# CampusConnect: Technology Stack & Architectural Inventory

---

## 1. Master Technology Stack Matrix

| Layer | Technology | Exact Version | Configuration / Location | Primary Role & Responsibility | Architectural Rationale & Trade-offs |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Runtime Environment** | Eclipse Temurin OpenJDK | **17.0.12 LTS** (x64) | System `PATH`, Docker base image | JVM execution environment and bytecode compiler. | Provides long-term stability, strong memory management, and modern Java features while supporting Java EE 8 / Servlet 4.0. |
| **Application Server** | Apache Tomcat | **9.0.95** | `tomcat/bin`, `WebContent/WEB-INF/web.xml` | Servlet 4.0 container, HTTP connector, session lifecycle manager. | Industry-standard enterprise servlet engine. Lightweight footprint compared to full J2EE containers (JBoss/WildFly). |
| **Backend Language** | Java (Core & Enterprise) | **Java 17** | `src/` hierarchy | Business logic, controller routing, data access, and defensive security. | Strongly typed, high concurrency performance, zero dependency bloat. |
| **Servlet Specification** | Java Servlet API | **4.0 (`javax.servlet`)** | `lib/servlet-api.jar` | Request/response lifecycle dispatching via `@WebServlet` and `HttpServlet`. | Native Java EE dispatching without heavyweight application frameworks. |
| **Server-Side Templating** | JavaServer Pages (JSP) | **2.3** | `WebContent/*.jsp`, `lib/jsp-api.jar` | Dynamic HTML view rendering, layout composition, conditional UI logic. | Native servlet compilation; zero client-side hydration delay. |
| **Template Tag Library** | Standard Taglib (JSTL) | **1.2** | `WebContent/WEB-INF/lib/jstl-1.2.jar` | Declarative iteration (`<c:forEach>`) and conditional rendering (`<c:if>`). | Keeps presentation logic clean and prevents messy scriptlets (`<% ... %>`) in modern JSPs. |
| **Connection Pooling** | HikariCP | **5.1.0** | `lib/HikariCP-5.1.0.jar`, `util/DBConnection.java` | High-performance, zero-overhead JDBC connection pooling. | Eliminates TCP handshake overhead; delivers sub-millisecond connection checkout under high concurrency. |
| **Logging Facade** | SLF4J (Simple Binding) | **1.7.36** | `lib/slf4j-api-1.7.36.jar`, `lib/slf4j-simple-1.7.36.jar` | Lightweight logging abstraction required by HikariCP. | Provides clean console diagnostics without external logback/log4j configuration complexity. |
| **Primary Database** | MySQL Connector/J | **8.3.0** | `lib/mysql-connector-j-8.3.0.jar` | Relational database driver for production college deployment. | ACID compliance, row-level locking (`FOR UPDATE`), and composite index query plans. |
| **Fallback Database** | H2 Database Engine | **2.2.224** | `lib/h2-2.2.224.jar` | Zero-configuration embedded database in MySQL compatibility mode. | Guarantees 100% demo resilience during academic presentations even if local MySQL daemon is offline. |
| **Frontend Styling** | Vanilla CSS3 (Custom) | **CSS3 Standard** | `WebContent/css/style.css` (48KB) | Fluid responsive layout (CSS Grid & Flexbox), CSS custom variables. | Zero external CSS framework dependencies (no Bootstrap/Tailwind CDN bottlenecks); instant page render. |
| **Frontend Scripting** | Vanilla JavaScript | **ECMAScript 6+** | `WebContent/js/main.js` | Client-side input validation, modal handling, toast alerts, dropdowns. | Lightweight, zero-transpile client scripting; no bulky Node.js runtime required in production. |
| **Password Cryptography** | PBKDF2 with HMAC-SHA256 | **OWASP 65,536 Iter** | `src/util/SecurityUtil.java` | Cryptographically secure salted password hashing and constant-time check. | Resistant to GPU rainbow-table attacks; includes automated migration from legacy hashes. |
| **Containerization** | Docker | **Multi-stage** | `Dockerfile`, `entrypoint.sh` | Containerized build and execution wrapper for portable cloud hosting. | Standardizes deployment across Linux hosts and cloud container providers. |
| **Automated Testing** | PowerShell Test Harness | **PowerShell 5.1 / 7+** | `tests/*.ps1` | Security audit tests, concurrency capacity benchmarks, throughput tests. | Native scriptable verification of HTTP response codes, headers, and database invariants. |

---

## 2. Explicit Technology Exclusions (What is NOT Used)

To ensure academic and technical transparency, the following frameworks and libraries are **explicitly NOT part of the CampusConnect codebase**:

```
                       Technologies NOT Used in CampusConnect
  +-------------------------------------------------------------------------------+
  |  [X] Spring / Spring Boot     : Avoided to eliminate framework magic & bloat  |
  |  [X] Hibernate / JPA          : Avoided in favor of direct, explainable JDBC  |
  |  [X] React / Angular / Vue    : Avoided; native JSP SSR provides faster FCP   |
  |  [X] Redis / Memcached        : Avoided; HikariCP & DB indexes meet scale targets|
  |  [X] Bootstrap / Tailwind CDN : Avoided to eliminate third-party CDN latency  |
  |  [X] Lombok                   : Avoided; pure standard JavaBeans utilized     |
  +-------------------------------------------------------------------------------+
```

### Why Pure Java EE / Servlet / JDBC Was Chosen Over Spring Boot
1. **Pedagogical Clarity:** Standard Servlets and JDBC expose the fundamental HTTP request-response lifecycle and raw SQL mechanics. In a college project defense, the student can explain every line of code without hiding behind Spring annotations (`@Autowired`, `@RestController`).
2. **Resource Efficiency:** A standard Tomcat instance running CampusConnect consumes under **120 MB of RAM**, whereas a typical Spring Boot + Hibernate stack often demands 400 MB to 700 MB before processing its first request.
3. **Explicit Performance Tuning:** Writing explicit SQL in `EventDAO` and `RegistrationDAO` enables deterministic index utilization and fine-grained pessimistic locking (`FOR UPDATE`), which ORMs often obscure or mishandle under high concurrency.

---

## 3. Frontend Architecture

### HTML & JSP Structure
* **Dynamic Rendering:** JSPs reside directly in `WebContent/` (for public and student views) and `WebContent/admin/` (for organizer views).
* **Modular Includes:** Shared layout elements are factored into `WebContent/includes/header.jsp` (navigation bar, session indicator, CSRF meta tags) and `WebContent/includes/footer.jsp` (institutional copyright, contact desk, legal links).
* **Expression Language (EL):** Used to access request attributes cleanly (e.g., `${event.title}`, `${stats.totalEvents}`).

### Responsive Design Implementation
* The stylesheet `WebContent/css/style.css` employs modern responsive design techniques:
  * **Fluid Viewport Meta Tag:** `<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=5.0">`.
  * **Responsive Grid:** `grid-template-columns: repeat(auto-fill, minmax(320px, 1fr))` ensures event cards wrap seamlessly from 320px mobile screens to 3840px 4K monitors without horizontal overflow.
  * **Zero Horizontal Scroll:** Enforced via `max-width: 100%`, `overflow-x: hidden`, and fluid containers.

### JavaScript Client Logic (`WebContent/js/main.js`)
* **Form Validation:** Validates required fields, password length (minimum 6 characters), and email formats prior to submission.
* **CSRF Token Injection:** Automatically attaches the active session CSRF token to asynchronous fetch requests and form submissions.
* **Interactive UI:** Handles filter dropdown toggles, mobile hamburger navigation, confirmation modals for event deletion, and toast notifications.

---

## 4. Backend Architecture

### Java 17 LTS Language Features
* Compiles against Java 17 LTS while remaining compatible with standard Servlet 4.0 specifications.
* Utilizes `try-with-resources` blocks across all DAO methods to guarantee deterministic closure of `Connection`, `PreparedStatement`, and `ResultSet` handles, preventing resource leaks.

### Java Servlets 4.0
* Configured using standard `@WebServlet` annotations (`/events`, `/dashboard`, `/register`, etc.).
* Enforces HTTP verb separation: `doGet()` handles idempotent data retrieval and page forwarding; `doPost()` handles state-changing mutations (authentication, event creation, registration).

### Filters & Security Pipeline
* **`SecurityHeadersFilter` (`/*`):** Intercepts every incoming request to inject defensive HTTP response headers (CSP, X-Frame-Options, X-Content-Type-Options, Referrer-Policy).
* **`AdminAuthFilter` (`/admin/*`):** Enforces Role-Based Access Control, verifying that the session user possesses either the `ADMIN` or `PRESIDENT` role before allowing access to administrative routes or direct JSP templates.

---

## 5. Database & Persistence Architecture

### Dual-Engine Resilience (`DBConnection.java`)
* **Primary Engine: MySQL 8.0+**
  * Configured via environment variables (`MYSQL_URL`, `MYSQL_USER`, `MYSQL_PASSWORD`) or defaults to `localhost:3306/campusconnect_db`.
  * High-performance driver properties enabled: `cachePrepStmts=true`, `prepStmtCacheSize=250`, `useServerPrepStmts=true`.
* **Fallback Engine: H2 Database 2.2.224**
  * Operates in MySQL compatibility mode (`MODE=MySQL;AUTO_SERVER=TRUE`).
  * If the primary MySQL daemon is unreachable, the system automatically switches to embedded H2, self-seeds table structures and sample college events, ensuring zero demo failure during evaluations.

### Connection Pooling with HikariCP 5.1.0
* **Pool Size:** Maximum 20 connections, Minimum Idle 5 connections.
* **Timeouts:** Connection timeout 3,000ms, Idle timeout 300,000ms (5 mins), Max lifetime 1,800,000ms (30 mins).
* **Leak Detection:** Alert threshold set to 10,000ms to immediately catch unclosed connections in developer logs.
* **Clean Drainage:** JVM Shutdown Hook registered to drain and close the connection pool cleanly on Tomcat shutdown.
