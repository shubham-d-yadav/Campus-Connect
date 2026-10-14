# CampusConnect: Database Architecture, Schema & Indexing Guide

---

## 1. Relational Database Overview

CampusConnect utilizes an enterprise relational schema designed to guarantee ACID transaction guarantees, strict relational integrity, and high-throughput query performance under heavy student registration traffic.

The database supports two operational engines via `util.DBConnection`:
1. **Primary Production Engine:** **MySQL 8.0+** (or MariaDB 10.5+).
2. **Offline Fallback Engine:** **H2 Database 2.2.224** running in MySQL compatibility mode.

---

## 2. Entity-Relationship Model (ERD)

```mermaid
erDiagram
    USERS ||--o{ REGISTRATIONS : "places"
    USERS ||--o{ SAVED_EVENTS : "bookmarks"
    USERS ||--o{ EVENTS : "creates (Admin/President)"
    EVENTS ||--o{ REGISTRATIONS : "receives"
    EVENTS ||--o{ SAVED_EVENTS : "included_in"

    USERS {
        int id PK
        varchar name
        varchar email UK
        varchar password
        varchar role
        varchar department
        varchar academic_year
        varchar club_name
        timestamp created_at
    }

    EVENTS {
        int id PK
        varchar title
        varchar short_description
        text description
        varchar category
        varchar department
        varchar eligible_year
        date event_date
        varchar start_time
        varchar end_time
        varchar venue
        varchar organizer_name
        varchar organizer_contact
        date registration_deadline
        int max_participants
        varchar eligibility
        varchar image
        varchar status
        int created_by FK
        varchar benefits
        varchar attendance
        varchar registration_mode
        varchar external_form_url
        timestamp created_at
        timestamp updated_at
    }

    REGISTRATIONS {
        int id PK
        int user_id FK
        int event_id FK
        timestamp registered_at
        varchar status
    }

    SAVED_EVENTS {
        int id PK
        int user_id FK
        int event_id FK
        timestamp saved_at
    }
```

---

## 3. Exhaustive Table DDL Specifications

### Table 1: `users`
Stores student accounts, club president credentials, and platform administrators.

```sql
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'STUDENT',
    department VARCHAR(80),
    academic_year VARCHAR(20),
    club_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

* **Constraints:**
  * `email`: `UNIQUE` constraint guarantees no duplicate student accounts can be registered.
  * `role`: Permitted values: `'STUDENT'`, `'PRESIDENT'`, `'ADMIN'`.
  * `club_name`: Assigned strictly to users with role `'PRESIDENT'` (e.g., `'AIMSA'`, `'GDG on Campus LTCE'`).

---

### Table 2: `events`
Stores published campus events, workshops, hackathons, and cultural fests.

```sql
CREATE TABLE IF NOT EXISTS events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    short_description VARCHAR(300) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(50) NOT NULL,
    department VARCHAR(80) NOT NULL,
    eligible_year VARCHAR(50) NOT NULL,
    event_date DATE NOT NULL,
    start_time VARCHAR(20) NOT NULL,
    end_time VARCHAR(20) NOT NULL,
    venue VARCHAR(150) NOT NULL,
    organizer_name VARCHAR(120) NOT NULL,
    organizer_contact VARCHAR(100) NOT NULL,
    registration_deadline DATE NOT NULL,
    max_participants INT DEFAULT 100,
    eligibility VARCHAR(200),
    image VARCHAR(255),
    status VARCHAR(20) DEFAULT 'Published',
    created_by INT,
    benefits VARCHAR(500),
    attendance VARCHAR(120),
    registration_mode VARCHAR(30) DEFAULT 'INTERNAL',
    external_form_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
);
```

* **Key Field Roles:**
  * `status`: Permitted values: `'Published'`, `'Completed'`, `'Draft'`.
  * `registration_mode`:
    * `'INTERNAL'`: High-concurrency native registration with seat limits.
    * `'EXTERNAL_FORM'`: Redirection to official Google Forms (e.g., multi-day fests).
  * `max_participants`: Enforces hard capacity limits in internal registrations.

---

### Table 3: `registrations`
Records student reservations for events with unique integrity constraints.

```sql
CREATE TABLE IF NOT EXISTS registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'CONFIRMED',
    CONSTRAINT uq_reg_user_event UNIQUE (user_id, event_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
);
```

* **Constraints:**
  * `CONSTRAINT uq_reg_user_event UNIQUE (user_id, event_id)`: Enforces database-level guarantee that a student can never have more than one active record for an event.
  * `status`: Permitted values: `'CONFIRMED'`, `'CANCELLED'`.

---

### Table 4: `saved_events`
Stores student bookmarks for quick retrieval.

```sql
CREATE TABLE IF NOT EXISTS saved_events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_saved_user_event UNIQUE (user_id, event_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
);
```

---

## 4. Performance Composite Index Inventory

To ensure sub-10ms query execution across 100,000+ stored rows, CampusConnect implements targeted composite indexes:

| Table | Index Name | Columns Indexed | Query Optimized |
| :--- | :--- | :--- | :--- |
| `events` | `idx_events_status_date` | `(status, event_date)` | Default catalog sorting: retrieves published upcoming events. |
| `events` | `idx_events_status_cat` | `(status, category)` | Filters catalog by event category (e.g., Technical, Hackathon). |
| `events` | `idx_events_status_dept` | `(status, department)` | Filters catalog by academic department (e.g., CSE AI&ML). |
| `events` | `idx_events_organizer` | `(organizer_name)` | Club president dashboard queries for club-specific events. |
| `events` | `idx_events_deadline` | `(status, registration_deadline)` | Finds events approaching registration close. |
| `registrations` | `idx_reg_event_status` | `(event_id, status)` | Fast seat count evaluation (`COUNT(*) WHERE event_id = ? AND status != 'CANCELLED'`). |
| `registrations` | `idx_reg_user_status` | `(user_id, status)` | Student personal registration history retrieval (`/my-registrations`). |
| `saved_events` | `idx_saved_user_date` | `(user_id, saved_at)` | Bookmarked events dashboard sorted by save date. |

---

## 5. Pessimistic Concurrency Locking (`SELECT ... FOR UPDATE`)

When 50 students attempt to register for the final 2 remaining seats of a hackathon simultaneously, ordinary read-then-write logic causes **race conditions and severe overbooking**.

CampusConnect solves this entirely at the database transaction layer in `RegistrationDAO.java`:

```sql
-- Step 1: Open explicit ACID transaction
START TRANSACTION;

-- Step 2: Acquire exclusive pessimistic row lock on the event
SELECT max_participants, status, registration_deadline 
FROM events 
WHERE id = 3 
FOR UPDATE;

-- Step 3: Count confirmed seats (guaranteed consistent snapshot)
SELECT COUNT(*) 
FROM registrations 
WHERE event_id = 3 AND status != 'CANCELLED';

-- Step 4: Evaluate condition: If count < max_participants, insert record
INSERT INTO registrations (user_id, event_id, status) VALUES (12, 3, 'CONFIRMED');

-- Step 5: Commit transaction and release row lock
COMMIT;
```

* **Why this works:** The `FOR UPDATE` clause instructs the MySQL InnoDB storage engine to acquire an exclusive write lock on that single event row. Other concurrent transactions attempting to read or lock the same event row must wait in queue. Capacity evaluation and seat reservation occur as an atomic operation.

---

## 6. Database Operations & Runbook

### Taking a Complete Backup (`mysqldump`)
```bash
mysqldump -u root -p campusconnect_db > backup_campusconnect_$(date +%Y%m%d).sql
```

### Restoring from Backup
```bash
mysql -u root -p campusconnect_db < backup_campusconnect_20261012.sql
```

### Resetting to Fresh Initial State
1. Stop Apache Tomcat.
2. Connect to MySQL: `mysql -u root -p`
3. Execute:
   ```sql
   DROP DATABASE IF EXISTS campusconnect_db;
   CREATE DATABASE campusconnect_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
4. Start Apache Tomcat. `DBConnection` will automatically recreate all tables, composite indexes, and demo college events upon launch.
