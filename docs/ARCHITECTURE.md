# CampusConnect: System Architecture & Design Patterns

---

## 1. Architectural Philosophy: The Classic MVC Pattern

CampusConnect is architected on the classic **Model-View-Controller (MVC Architecture Model 2)** design pattern implemented natively using Java Enterprise Edition standards:

```
                                      +------------------------------------+
                                      |          Browser / Client          |
                                      +------------------------------------+
                                           | HTTP Request        ^ HTML
                                           |                     | Response
                                           v                     |
                                      +------------------------------------+
                                      |         Filter Pipeline            |
                                      |  (SecurityHeaders & AdminAuth)     |
                                      +------------------------------------+
                                           | Filtered Request
                                           v
    +----------------------------------------------------------------------------------------------------+
    | CONTROLLER LAYER (Servlets)                                                                        |
    |  - Intercepts HTTP GET / POST                                                                      |
    |  - Extracts & sanitizes parameters                                                                 |
    |  - Validates CSRF tokens & session roles                                                           |
    |  - Invokes DAO business logic                                                                      |
    |  - Binds data to Request Scope (`req.setAttribute()`)                                               |
    +----------------------------------------------------------------------------------------------------+
               |                                                                   |
               | Calls DAO Methods                                                 | Forwards via Dispatcher
               v                                                                   v
    +-----------------------------+                               +------------------------------------+
    | MODEL LAYER (DAOs & Beans)  |                               | VIEW LAYER (JSPs & JSTL)           |
    |  - JavaBeans (`Event`, etc.)|                               |  - `dashboard.jsp`, `index.jsp`    |
    |  - DAOs (`EventDAO`, etc.)  |                               |  - Modular `header.jsp` & `footer` |
    |  - HikariCP Connection Pool |                               |  - Expression Language (`${...}`)  |
    |  - Pessimistic Row Locking  |                               |  - Zero raw Java scriptlets        |
    +-----------------------------+                               +------------------------------------+
               |
               | JDBC SQL Queries
               v
    +-----------------------------+
    | PERSISTENCE LAYER           |
    |  - MySQL 8.0+ (Production)  |
    |  - H2 Engine (Demo Fallback)|
    +-----------------------------+
```

---

## 2. Request Lifecycle: Complete Execution Trace

To understand how every HTTP transaction flows through CampusConnect, trace an incoming request to browse events (`GET /CampusConnect/events?category=Technical&page=1`):

```mermaid
sequenceDiagram
    autonumber
    actor User as Student Browser
    participant TC as Tomcat Connector (Port 8080)
    participant SF as SecurityHeadersFilter
    participant ES as EventServlet (Controller)
    participant CP as HikariCP Connection Pool
    participant DB as Database (MySQL / H2)
    participant ED as EventDAO (Data Access)
    participant JSP as events.jsp (View)

    User->>TC: GET /events?category=Technical&page=1
    TC->>SF: Pass HttpServletRequest & Response
    Note over SF: Injects CSP, X-Frame-Options, X-Content-Type-Options
    SF->>ES: doFilter() -> EventServlet.doGet()
    Note over ES: Extracts category="Technical", page=1, userId from session
    ES->>ED: getDiscoveredEventsCount("Technical", ...)
    ED->>CP: Borrow Connection
    CP->>DB: Execute SELECT COUNT(*) ...
    DB-->>ED: Returns total count (e.g., 24)
    ED->>CP: Release Connection
    ES->>ED: getDiscoveredEvents("Technical", page=1, limit=12)
    ED->>CP: Borrow Connection
    ED->>DB: SELECT * FROM events WHERE ... LIMIT 12 OFFSET 0
    DB-->>ED: ResultSet rows
    Note over ED: Hydrates List<Event> JavaBeans
    ED->>CP: Release Connection back to HikariCP Pool
    Note over ES: Computes totalPages = ceil(24 / 12) = 2<br/>Binds: req.setAttribute("events", list)<br/>Binds: req.setAttribute("currentPage", 1)
    ES->>JSP: RequestDispatcher.forward(req, resp)
    Note over JSP: Evaluates EL expressions: ${events}, ${currentPage}<br/>Generates final HTML markup
    JSP-->>User: HTTP 200 OK with Rendered HTML
```

---

## 3. Separation of Concerns: Non-Negotiable Architectural Rules

CampusConnect strictly enforces three architectural firewalls to maintain maintainability and clean boundaries:

### Rule 1: Servlets NEVER write HTML markup directly
* **Bad Practice:** Using `PrintWriter out = resp.getWriter(); out.println("<html><body><h1>Events</h1></body></html>");`.
* **CampusConnect Practice:** Servlets only perform controller tasks: parameter extraction, validation, service invocation, and forwarding (`req.getRequestDispatcher("/dashboard.jsp").forward(req, resp);`).

### Rule 2: JSPs NEVER execute raw database queries or scriptlets
* **Bad Practice:** Using `<% Connection conn = DriverManager.getConnection(...); %>` inside a JSP.
* **CampusConnect Practice:** JSPs are strictly read-only view templates. They receive hydrated model objects from the request scope and iterate over them using declarative JSTL (`<c:forEach items="${events}" var="event">`).

### Rule 3: DAOs NEVER interact with HTTP Sessions or Responses
* **Bad Practice:** Passing `HttpServletRequest` or `HttpSession` into `EventDAO.java`.
* **CampusConnect Practice:** DAOs accept only plain Java primitives and model objects (e.g., `int userId`, `String category`, `Event event`). They have zero knowledge of HTTP or web containers, making them independently unit-testable.

---

## 4. Key Design Patterns Implemented in Codebase

| Design Pattern | Location in Codebase | Specific Purpose |
| :--- | :--- | :--- |
| **Model-View-Controller (MVC)** | `controller/`, `model/`, `WebContent/*.jsp` | Decouples business logic, UI presentation, and routing. |
| **Data Access Object (DAO)** | `dao/EventDAO`, `dao/RegistrationDAO`, `dao/UserDAO` | Encapsulates all SQL execution, connection borrowing, and object hydration. |
| **Intercepting Filter** | `filter/SecurityHeadersFilter`, `filter/AdminAuthFilter` | Pre-processes requests and post-processes responses globally without modifying individual servlets. |
| **Singleton / Static Manager** | `util/DBConnection` | Coordinates single instance of `HikariDataSource` across the application lifecycle. |
| **Transfer Object / JavaBean** | `model/Event`, `model/User`, `model/Registration` | Encapsulates tabular database rows into strongly-typed Java objects with serializable getters and setters. |
| **Synchronizer Token Pattern** | `util/SecurityUtil`, `LoginServlet`, `RegisterServlet` | Prevents Cross-Site Request Forgery (CSRF) on state-altering HTTP POST requests. |

---

## 5. Connection Pooling & Dual-Database Resilience Architecture

To balance enterprise scalability with academic presentation resilience, CampusConnect incorporates a **Dual-Engine Persistence Strategy** coordinated by `DBConnection.java`:

```
                                  [ DBConnection.initializeDatabase() ]
                                                    |
                                    +---------------+---------------+
                                    |                               |
                                    v                               v
                         [ Try Primary: MySQL ]           [ Fallback: Embedded H2 ]
                         - URL: localhost:3306            - Mode: MySQL Compatibility
                         - HikariCP Pool (Max: 20)        - URL: jdbc:h2:./campusconnect_db
                         - Driver: com.mysql.cj.jdbc      - Driver: org.h2.Driver
                         - Cloud Env: MYSQL_URL           - Auto-creates seed data
                                    |                               |
                                    +---------------+---------------+
                                                    |
                                                    v
                                    [ HikariDataSource Initialized ]
                                                    |
                               +--------------------+--------------------+
                               |                                         |
                               v                                         v
                     [ EventDAO Query ]                      [ RegistrationDAO Lock ]
                     - Borrow conn in 0.2ms                  - Borrow conn in 0.2ms
                     - Execute statement                     - Execute SELECT ... FOR UPDATE
                     - Deterministic try-with-resources      - Explicit commit & rollback
                     - Return conn to pool                   - Return conn to pool
```

### Automatic Failover Lifecycle
1. On application startup, `DBConnection` attempts to connect to MySQL using credentials supplied via environment variables (`MYSQL_URL`, `MYSQL_USER`, `MYSQL_PASSWORD`) or defaults to `root@localhost:3306`.
2. If MySQL responds within the 3,000ms connection timeout, the MySQL HikariCP pool is established as the active primary data source.
3. If the MySQL service is stopped or unreachable (e.g., student running the project on a laptop without MySQL installed), `DBConnection` catches the `SQLException`, logs an informational diagnostic notice, and initializes an embedded H2 database in MySQL compatibility mode.
4. Embedded H2 automatically runs `CREATE TABLE IF NOT EXISTS` statements and seeds default academic events (AIMSA, GDG, CESA), ensuring that the application remains **100% operational and interactive during viva demonstrations**.
