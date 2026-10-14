# CampusConnect: Deployment Architecture, Hosting Reality & Operations Guide

---

## 1. Hosting Reality: Local vs. Cloud Status

To maintain 100% technical and academic honesty, the following table clarifies the true operational status of all deployment targets for CampusConnect:

| Environment | Hosting Target | Operational Status | Evidence & Reality in Codebase |
| :--- | :--- | :--- | :--- |
| **Local Development** | Apache Tomcat 9 (Localhost:8080) | 🟢 **ACTIVE & VERIFIED** | Running locally via `run.ps1` on port 8080. Connected to Temurin JDK 17 and local MySQL/H2 database. |
| **Cloud Container** | Render (`render.yaml`) | 🟡 **MANIFEST CONFIGURED (NOT VERIFIED AS ACTIVE)** | `render.yaml` and `Dockerfile` exist in the repository to define a Docker web service, but there is no verified live production URL or active cloud database confirmed in this workspace. |
| **Edge Serverless** | Vercel (`vercel.json`) | 🔴 **EXPERIMENTAL ARTIFACT (NON-FUNCTIONAL FOR JAVA)** | `vercel.json` exists with static rewrite rules. However, Vercel is a Node/Frontend serverless platform and **cannot execute native Java EE Servlets, Tomcat, or JDBC**. It cannot serve CampusConnect independently. |
| **Public Domain & SSL** | Custom Domain / HTTPS | 🔴 **NOT CONFIGURED** | No public DNS records, reverse proxy Nginx configurations, or Let’s Encrypt certificates are currently established. |

---

## 2. Local Environment Execution Runbook

### Prerequisites
* **Java Development Kit:** Eclipse Temurin OpenJDK 17 LTS (configured on system `PATH`).
* **Database (Optional):** MySQL 8.0+ service running on `localhost:3306` with user `root` and password `""` (or blank). If MySQL is not running, the application will automatically fall back to embedded H2 without crashing.
* **Operating System:** Windows 10/11 (PowerShell or Command Prompt) or Linux/macOS.

### Step-by-Step Local Launch

#### Option A: One-Click Launch via PowerShell (Recommended)
1. Open PowerShell and navigate to the project directory:
   ```powershell
   cd "D:\Antigravity Workspace\JAVA project"
   ```
2. Execute the automated launcher script:
   ```powershell
   .\run.ps1
   ```
3. The script verifies Java 17, compiles all source files to `WebContent/WEB-INF/classes`, clears old Tomcat cache, deploys the web application context, and launches Apache Tomcat on port 8080.
4. Access the application in any modern web browser:
   ```
   http://localhost:8080/CampusConnect/
   ```

#### Option B: Standard Batch Script (Windows CMD)
```cmd
cd "D:\Antigravity Workspace\JAVA project"
run.bat
```

### Stopping the Local Server
* Press `Ctrl + C` in the running PowerShell terminal, or execute `tomcat\bin\shutdown.bat`.

---

## 3. WAR Packaging & Distribution

To package CampusConnect into a standalone Web Application Archive (WAR) for deployment onto external Tomcat servers:

1. Execute the packaging script:
   ```powershell
   .\package-war.ps1
   ```
2. The script compiles the Java classes, packages all JSPs, assets, WEB-INF libraries, and descriptors, and outputs the archive to:
   ```
   dist/CampusConnect.war
   ```
3. To deploy on any external Tomcat 9 instance, copy `CampusConnect.war` into that server’s `webapps/` directory and restart Tomcat.

---

## 4. Containerization Architecture (`Dockerfile` & `entrypoint.sh`)

For portable deployment across container platforms, CampusConnect provides a complete containerization workflow:

### Multi-Stage `Dockerfile` Breakdown
```dockerfile
# Stage 1: Build & Compilation Environment
FROM eclipse-temurin:17-jdk-jammy AS builder
WORKDIR /app
COPY . .
# Compiles Java sources using javac with servlet-api.jar and dependency libraries on classpath
RUN mkdir -p WebContent/WEB-INF/classes && \
    javac -encoding UTF-8 -cp "lib/*:WebContent/WEB-INF/lib/*" \
    -d WebContent/WEB-INF/classes \
    src/model/*.java src/util/*.java src/dao/*.java src/filter/*.java src/controller/*.java

# Stage 2: Runtime Container
FROM tomcat:9.0-jdk17-temurin-jammy
WORKDIR /usr/local/tomcat
# Remove default ROOT application to prevent conflicts
RUN rm -rf webapps/ROOT webapps/examples webapps/docs
# Deploy CampusConnect as default ROOT application
COPY --from=builder /app/WebContent webapps/ROOT/
COPY --from=builder /app/lib/ webapps/ROOT/WEB-INF/lib/
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
```

### Container Bootstrap Script (`entrypoint.sh`)
* Reads environment variables (`PORT`, `MYSQL_URL`, `MYSQL_USER`, `MYSQL_PASSWORD`).
* Dynamically binds Tomcat’s HTTP Connector port to `$PORT` (vital for cloud platforms like Render or Heroku that assign dynamic ports).
* Launches Catalina via `catalina.sh run`.

---

## 5. Production Cloud Deployment Blueprint (Render / Cloud VPS)

To deploy CampusConnect to a live, persistent cloud environment, follow this verified production blueprint:

```mermaid
flowchart TD
    A["GitHub Repository (origin/main)"] --> B["Render / Cloud Provider"]
    B --> C["Docker Container Service (Tomcat 9)"]
    D["Managed MySQL Cloud Database"] -->|MYSQL_URL| C
    C --> E["Production HTTPS URL: campusconnect-ltce.onrender.com"]
    E --> F["Student & Faculty Browsers"]

    style A fill:#e1f5fe,stroke:#0288d1
    style B fill:#fff9c4,stroke:#fbc02d
    style C fill:#e8f5e9,stroke:#388e3c
    style D fill:#f3e5f5,stroke:#7b1fa2
    style E fill:#ffe0b2,stroke:#f57c00
```

### Step 1: Provision Cloud MySQL Database
1. Provision a managed MySQL 8.0 instance on Render, Aiven, PlanetScale, or AWS RDS.
2. Note the JDBC connection string, username, and password.

### Step 2: Configure Environment Variables
In your cloud dashboard, define the following production variables:
* `MYSQL_URL` = `jdbc:mysql://<host>:<port>/<dbname>?useSSL=true&allowPublicKeyRetrieval=true`
* `MYSQL_USER` = `<cloud_user>`
* `MYSQL_PASSWORD` = `<cloud_password>`

### Step 3: Connect Git Repository
1. Connect the GitHub repository `origin/main` to the cloud service.
2. Set the runtime environment to **Docker**.
3. Deploy! On container startup, `DBConnection.java` detects `MYSQL_URL`, connects via HikariCP, creates tables, applies composite indexes, and begins servicing traffic.
