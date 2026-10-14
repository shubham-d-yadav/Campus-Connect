# CampusConnect: Developer Maintenance & How-To Manual

---

## 1. Developer Runbooks & How-To Index

This guide provides **20 step-by-step developer how-to tutorials** for maintaining, modifying, debugging, and extending the CampusConnect platform without relying on AI assistance.

---

### Guide 1: How to Run the Project Locally from Scratch
1. Ensure Java 17 is installed: `java -version`.
2. Open PowerShell in `D:\Antigravity Workspace\JAVA project`.
3. Execute:
   ```powershell
   .\run.ps1
   ```
4. Access the site in your browser at `http://localhost:8080/CampusConnect/`.

---

### Guide 2: How to Recompile Java Classes Manually
If you edit a Java file in `src/`:
1. Run the build script:
   ```powershell
   .\build.ps1
   ```
2. The script compiles all `.java` files from `src/` into `WebContent/WEB-INF/classes/` with full UTF-8 encoding and classpath dependencies.

---

### Guide 3: How to Package the Project into a WAR Archive
1. Execute:
   ```powershell
   .\package-war.ps1
   ```
2. The packaged archive is generated at `dist/CampusConnect.war`, ready to be dropped into any Apache Tomcat `webapps/` folder.

---

### Guide 4: How to Force MySQL vs. Embedded H2 Mode
* **To use MySQL:** Start your local MySQL service (e.g., via XAMPP or MySQL Workbench). `DBConnection` automatically connects to `localhost:3306/campusconnect_db`.
* **To force Embedded H2:** Stop your MySQL service, or set `MYSQL_URL=invalid` in your environment. On launch, `DBConnection` will output:
  `[CampusConnect] Primary database not reachable... Switching to embedded fallback engine.`

---

### Guide 5: How to Add a New Column to `events`
1. Open `src/model/Event.java`: Add the private field, getter, and setter.
2. Open `src/dao/EventDAO.java`: Update `mapResultSetToEvent()`, `createEvent()`, and `updateEvent()` to include the new column.
3. Open `src/util/DBConnection.java`: Add an `ALTER TABLE events ADD COLUMN IF NOT EXISTS ...` migration statement inside `createTables()`.
4. Open `WebContent/admin/create-event.jsp` and `edit-event.jsp`: Add the form `<input>` element.
5. Recompile with `.\build.ps1`.

---

### Guide 6: How to Create a New Servlet Endpoint
1. Create a new Java class in `src/controller/` (e.g., `NoticeServlet.java`):
   ```java
   package controller;
   import javax.servlet.annotation.WebServlet;
   import javax.servlet.http.*;
   import java.io.IOException;

   @WebServlet("/notices")
   public class NoticeServlet extends HttpServlet {
       @Override
       protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
           req.setAttribute("noticeTitle", "Semester Exam Form Notice");
           req.getRequestDispatcher("/notices.jsp").forward(req, resp);
       }
   }
   ```
2. Recompile with `.\build.ps1`. The endpoint is instantly accessible at `/CampusConnect/notices`.

---

### Guide 7: How to Add a New JSP Page
1. Create the JSP file in `WebContent/` (e.g., `WebContent/notices.jsp`).
2. Include the shared header and footer for consistent styling:
   ```jsp
   <%@ page contentType="text/html;charset=UTF-8" language="java" %>
   <%@ include file="/includes/header.jsp" %>
   <div class="container main-content">
       <h1>Campus Notices</h1>
       <p>${noticeTitle}</p>
   </div>
   <%@ include file="/includes/footer.jsp" %>
   ```

---

### Guide 8: How to Add a New College Club / Student Chapter
1. Add the club logo image (PNG/SVG) to `WebContent/images/clubs/`.
2. Open `WebContent/clubs.jsp`: Add a new club card with the club’s description, faculty advisor, and lead details.
3. If creating a president account for the new club, add a seed entry in `DBConnection.java`:
   ```java
   stmt.executeUpdate("MERGE INTO users (id, name, email, password, role, club_name) KEY(id) VALUES (6, 'New Lead', 'lead@campusconnect.com', '" + SecurityUtil.hashPassword("pass123") + "', 'PRESIDENT', 'New Club Name');");
   ```

---

### Guide 9: How to Add a New Event Category
1. Open `WebContent/admin/create-event.jsp` and `edit-event.jsp`: Add the `<option>` tag to the category select dropdown:
   ```html
   <option value="Sports">Sports & Athletics</option>
   ```
2. Open `WebContent/dashboard.jsp`: Add the filter pill in the category filter bar.

---

### Guide 10: How to Debug a 500 Internal Server Error
1. Check Tomcat logs: Inspect `tomcat/logs/catalina.out` or the active PowerShell console.
2. Look for the top of the stack trace:
   * `NullPointerException` in JSP? Check if an EL attribute was bound properly in the servlet.
   * `SQLException`? Verify database credentials or missing columns.

---

### Guide 11: How to Debug a 404 Not Found Error
1. Check the URL in the browser: Does it include `/CampusConnect/` context path?
2. Check the `@WebServlet` annotation in the controller: Ensure the leading slash `/` is present (e.g., `@WebServlet("/events")`).
3. Check if the JSP file exists in the exact path referenced by `getRequestDispatcher()`.

---

### Guide 12: How to Monitor Active HikariCP Connections
Add diagnostic logging in `DBConnection.java`:
```java
if (dataSource != null) {
    System.out.println("Active: " + dataSource.getHikariPoolMXBean().getActiveConnections() +
                       ", Idle: " + dataSource.getHikariPoolMXBean().getIdleConnections() +
                       ", Total: " + dataSource.getHikariPoolMXBean().getTotalConnections());
}
```

---

### Guide 13: How to Run Automated Security Audit Tests
Open PowerShell and run:
```powershell
powershell -ExecutionPolicy Bypass -File tests/test_security_audit.ps1
```
All 15 security defenses will be tested against the live server.

---

### Guide 14: How to Run Concurrency Capacity Load Tests
Open PowerShell and run:
```powershell
powershell -ExecutionPolicy Bypass -File tests/test_concurrency_capacity.ps1
```
Fires 20 concurrent threads at a 5-seat limit event to verify zero overbooking.

---

### Guide 15: How to Reset Demo User Passwords
Open `src/util/DBConnection.java`. Locate `createTables()`. Modify the password string in the `MERGE INTO users` block:
```java
SecurityUtil.hashPassword("newPassword123")
```
Recompile and restart the server.

---

### Guide 16: How to Update College Branding and Logos
* Replace `WebContent/images/ltce_official_logo.png` with the updated high-resolution crest.
* Update header text in `WebContent/includes/header.jsp`.

---

### Guide 17: How to Modify Session Timeout
Open `WebContent/WEB-INF/web.xml`. Locate `<session-config>`:
```xml
<session-timeout>45</session-timeout> <!-- Duration in minutes -->
```

---

### Guide 18: How to Secure and Sanitize a New Input Field
In your servlet `doPost()`:
```java
String rawInput = req.getParameter("userInput");
String safeHtml = util.SecurityUtil.escapeHtml(rawInput);
String cleanText = util.SecurityUtil.sanitize(rawInput);
```

---

### Guide 19: How to Add a New Role in RBAC
1. Update `src/model/User.java`: Add helper method:
   ```java
   public boolean isFaculty() { return "FACULTY".equalsIgnoreCase(this.role); }
   ```
2. Update `src/filter/AdminAuthFilter.java`: Add the role to the authorized set.

---

### Guide 20: How to Troubleshoot Mobile Responsiveness
1. Open Chrome DevTools (`F12`), toggle Device Toolbar (`Ctrl + Shift + M`), and select **iPhone SE (375px)** or **Android (360px)**.
2. In the Console, check for horizontal overflow by running:
   ```javascript
   document.querySelectorAll('*').forEach(el => {
       if (el.offsetWidth > document.documentElement.offsetWidth) console.log(el);
   });
   ```
3. Ensure all containers in `WebContent/css/style.css` use `max-width: 100%` and `box-sizing: border-box`.
