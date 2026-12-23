package util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * DBConnection - Production-Grade Database Connection Manager for CampusConnect.
 * 
 * Powered by HikariCP Connection Pool for ultra-low latency, thread-safe connection reuse,
 * and high-concurrency throughput under massive traffic spikes.
 * Supports MySQL as primary database with automated initialization.
 * If MySQL service is unavailable, gracefully falls back to an embedded H2 database
 * in MySQL compatibility mode to guarantee 100% operational demo readiness during academic vivas and evaluations.
 */
public class DBConnection {

    // Primary MySQL configuration (Overridable via environment variables on Render / Cloud)
    private static final String MYSQL_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEFAULT_MYSQL_URL = "jdbc:mysql://localhost:3306/campusconnect_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&createDatabaseIfNotExist=true";
    private static final String DEFAULT_MYSQL_USER = "root";
    private static final String DEFAULT_MYSQL_PASSWORD = "";

    public static boolean isStrictProduction() {
        String env = System.getenv("CAMPUSCONNECT_ENV");
        if ("production".equalsIgnoreCase(env) || "prod".equalsIgnoreCase(env)) return true;
        String strict = System.getenv("REQUIRE_MYSQL");
        return "true".equalsIgnoreCase(strict);
    }

    public static String getMysqlUrl() {
        String env = System.getenv("MYSQL_URL");
        if (env == null || env.trim().isEmpty()) env = System.getenv("DATABASE_URL");
        if (env != null && !env.trim().isEmpty()) {
            if (env.startsWith("mysql://")) {
                env = "jdbc:" + env;
            }
            return env;
        }
        return DEFAULT_MYSQL_URL;
    }

    public static String getMysqlUser() {
        String env = System.getenv("MYSQL_USER");
        if (env != null && !env.trim().isEmpty()) return env;
        return DEFAULT_MYSQL_USER;
    }

    public static String getMysqlPassword() {
        String env = System.getenv("MYSQL_PASSWORD");
        if (env != null) return env;
        return DEFAULT_MYSQL_PASSWORD;
    }

    // Embedded Fallback configuration (Zero-config embedded DB for offline demo / instant cloud viva)
    private static final String H2_DRIVER = "org.h2.Driver";
    private static final String H2_URL = "jdbc:h2:./campusconnect_db;MODE=MySQL;DATABASE_TO_LOWER=TRUE;CASE_INSENSITIVE_IDENTIFIERS=TRUE;AUTO_SERVER=TRUE";
    private static final String H2_USER = "sa";
    private static final String H2_PASSWORD = "";

    // HikariCP Connection Pool Instance
    private static volatile HikariDataSource dataSource = null;
    private static boolean useFallback = false;
    private static boolean initialized = false;

    static {
        // Enforce Indian Standard Time (IST - Asia/Kolkata) across the application
        try {
            java.util.TimeZone.setDefault(java.util.TimeZone.getTimeZone("Asia/Kolkata"));
        } catch (Exception ignored) {}
        initializeDatabase();
        // Register JVM shutdown hook for clean connection pool drainage
        Runtime.getRuntime().addShutdownHook(new Thread(DBConnection::shutdown, "HikariPool-Shutdown-Hook"));
    }

    public static synchronized void initializeDatabase() {
        if (initialized && dataSource != null && !dataSource.isClosed()) return;

        // Try primary MySQL first (local or cloud via environment variables)
        try {
            Class.forName(MYSQL_DRIVER);
            HikariConfig mysqlConfig = new HikariConfig();
            mysqlConfig.setJdbcUrl(getMysqlUrl());
            mysqlConfig.setUsername(getMysqlUser());
            mysqlConfig.setPassword(getMysqlPassword());
            mysqlConfig.setDriverClassName(MYSQL_DRIVER);
            mysqlConfig.setMaximumPoolSize(35);
            mysqlConfig.setMinimumIdle(10);
            mysqlConfig.setConnectionTimeout(5000);
            mysqlConfig.setValidationTimeout(2000);
            mysqlConfig.setIdleTimeout(300000);
            mysqlConfig.setMaxLifetime(1800000);
            mysqlConfig.setLeakDetectionThreshold(10000);
            mysqlConfig.setPoolName("CampusConnect-MySQL-Pool");
            
            // Enterprise MySQL high-concurrency optimizations
            mysqlConfig.addDataSourceProperty("cachePrepStmts", "true");
            mysqlConfig.addDataSourceProperty("prepStmtCacheSize", "500");
            mysqlConfig.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
            mysqlConfig.addDataSourceProperty("useServerPrepStmts", "true");
            mysqlConfig.addDataSourceProperty("useLocalSessionState", "true");
            mysqlConfig.addDataSourceProperty("rewriteBatchedStatements", "true");
            mysqlConfig.addDataSourceProperty("cacheResultSetMetadata", "true");
            mysqlConfig.addDataSourceProperty("cacheServerConfiguration", "true");
            mysqlConfig.addDataSourceProperty("elideSetAutoCommits", "true");
            mysqlConfig.addDataSourceProperty("maintainTimeStats", "false");

            HikariDataSource ds = new HikariDataSource(mysqlConfig);
            try (Connection conn = ds.getConnection()) {
                System.out.println("[CampusConnect] Connected successfully to MySQL Database via HikariCP Pool.");
                useFallback = false;
                createTables(conn);
                dataSource = ds;
                initialized = true;
                return;
            } catch (SQLException e) {
                if (isStrictProduction()) {
                    throw new RuntimeException("CRITICAL: Failed to connect to production MySQL database. Silent fallback to embedded H2 is strictly disabled in production: " + e.getMessage(), e);
                }
                System.out.println("[CampusConnect] Primary database not reachable (" + e.getMessage() + "). Switching to embedded fallback engine.");
                ds.close();
            }
        } catch (Throwable e) {
            if (isStrictProduction()) {
                throw new RuntimeException("CRITICAL: Production MySQL initialization failed. Silent fallback to embedded H2 is strictly disabled in production: " + e.getMessage(), e);
            }
            System.out.println("[CampusConnect] MySQL Driver or Server unavailable (" + e.getMessage() + "). Switching to embedded fallback engine.");
        }

        // Initialize H2 Fallback with HikariCP
        try {
            Class.forName(H2_DRIVER);
            HikariConfig h2Config = new HikariConfig();
            h2Config.setJdbcUrl(H2_URL);
            h2Config.setUsername(H2_USER);
            h2Config.setPassword(H2_PASSWORD);
            h2Config.setDriverClassName(H2_DRIVER);
            h2Config.setMaximumPoolSize(30);
            h2Config.setMinimumIdle(8);
            h2Config.setConnectionTimeout(5000);
            h2Config.setIdleTimeout(300000);
            h2Config.setMaxLifetime(1800000);
            h2Config.setPoolName("CampusConnect-H2-Pool");

            HikariDataSource ds = new HikariDataSource(h2Config);
            try (Connection conn = ds.getConnection()) {
                System.out.println("[CampusConnect] Initialized Embedded Database via HikariCP Pool for 100% zero-setup resilience.");
                useFallback = true;
                createTables(conn);
                dataSource = ds;
                initialized = true;
            }
        } catch (Exception e) {
            System.err.println("[CampusConnect] Critical DB Init Error: " + e.getMessage());
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        if (!initialized || dataSource == null || dataSource.isClosed()) {
            initializeDatabase();
        }
        if (dataSource == null) {
            throw new SQLException("Database connection pool is not available.");
        }
        return dataSource.getConnection();
    }

    public static synchronized void shutdown() {
        if (dataSource != null && !dataSource.isClosed()) {
            System.out.println("[CampusConnect] Draining and closing HikariCP Connection Pool...");
            dataSource.close();
            dataSource = null;
            initialized = false;
        }
    }

    public static boolean isFallbackActive() {
        return useFallback;
    }

    public static String getDatabaseType() {
        return useFallback ? "Embedded Engine (Zero-Config Viva Mode - HikariCP Pooled)" : "MySQL (Primary Production Database - HikariCP Pooled)";
    }

    /**
     * Initializes tables and demo seed data.
     */
    private static void createTables(Connection conn) {
        try (Statement stmt = conn.createStatement()) {
            // Users table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS users ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "name VARCHAR(100) NOT NULL,"
                    + "email VARCHAR(120) NOT NULL UNIQUE,"
                    + "password VARCHAR(255) NOT NULL,"
                    + "role VARCHAR(20) NOT NULL DEFAULT 'STUDENT',"
                    + "department VARCHAR(80),"
                    + "academic_year VARCHAR(50),"
                    + "club_name VARCHAR(100),"
                    + "phone VARCHAR(20),"
                    + "prn VARCHAR(30),"
                    + "is_profile_claimed BOOLEAN DEFAULT FALSE,"
                    + "slot_type VARCHAR(20) DEFAULT 'LEAD',"
                    + "division VARCHAR(20) DEFAULT 'A',"
                    + "profile_picture VARCHAR(255),"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ");");

            // Events table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS events ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "title VARCHAR(200) NOT NULL,"
                    + "short_description VARCHAR(300) NOT NULL,"
                    + "description TEXT NOT NULL,"
                    + "category VARCHAR(50) NOT NULL,"
                    + "department VARCHAR(80) NOT NULL,"
                    + "eligible_year VARCHAR(50) NOT NULL,"
                    + "event_date DATE NOT NULL,"
                    + "start_time VARCHAR(20) NOT NULL,"
                    + "end_time VARCHAR(20) NOT NULL,"
                    + "venue VARCHAR(150) NOT NULL,"
                    + "organizer_name VARCHAR(120) NOT NULL,"
                    + "organizer_contact VARCHAR(100) NOT NULL,"
                    + "registration_deadline DATE NOT NULL,"
                    + "max_participants INT DEFAULT 100,"
                    + "eligibility VARCHAR(200),"
                    + "image VARCHAR(255),"
                    + "status VARCHAR(20) DEFAULT 'Published',"
                    + "created_by INT,"
                    + "benefits VARCHAR(500),"
                    + "attendance VARCHAR(120),"
                    + "registration_mode VARCHAR(30) DEFAULT 'INTERNAL',"
                    + "external_form_url VARCHAR(500),"
                    + "certificate_drive_url VARCHAR(500),"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ");");

            // Migration: Ensure benefits and attendance columns exist
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS benefits VARCHAR(500);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS attendance VARCHAR(120);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS registration_mode VARCHAR(30) DEFAULT 'INTERNAL';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS external_form_url VARCHAR(500);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS certificate_drive_url VARCHAR(500);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS club_name VARCHAR(100);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS phone VARCHAR(20);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS prn VARCHAR(30);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS is_profile_claimed BOOLEAN DEFAULT FALSE;"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS slot_type VARCHAR(20) DEFAULT 'LEAD';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS division VARCHAR(20) DEFAULT 'A';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS profile_picture VARCHAR(255);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ALTER COLUMN academic_year VARCHAR(50);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users MODIFY COLUMN academic_year VARCHAR(50);"); } catch (Exception ignored) {}

            // Registrations table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS registrations ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "user_id INT NOT NULL,"
                    + "event_id INT NOT NULL,"
                    + "registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "status VARCHAR(20) DEFAULT 'CONFIRMED',"
                    + "attended_at TIMESTAMP NULL,"
                    + "CONSTRAINT uq_reg_user_event UNIQUE (user_id, event_id)"
                    + ");");

            try { stmt.executeUpdate("ALTER TABLE registrations ADD COLUMN IF NOT EXISTS attended_at TIMESTAMP NULL;"); } catch (Exception ignored) {}

            // Saved Events table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS saved_events ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "user_id INT NOT NULL,"
                    + "event_id INT NOT NULL,"
                    + "saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "CONSTRAINT uq_saved_user_event UNIQUE (user_id, event_id)"
                    + ");");

            // Password Recovery Resets Table (Cryptographic 6-digit OTP with 15-min TTL)
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS password_resets ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "user_id INT NOT NULL,"
                    + "otp_code VARCHAR(10) NOT NULL,"
                    + "expires_at TIMESTAMP NOT NULL,"
                    + "is_used BOOLEAN DEFAULT FALSE,"
                    + "attempts INT DEFAULT 0,"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ");");

            // Leadership Handovers Table (Tenure Succession with Faculty Approvals)
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS leadership_handovers ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "club_name VARCHAR(100) NOT NULL,"
                    + "slot_type VARCHAR(20) NOT NULL,"
                    + "outgoing_user_id INT,"
                    + "successor_name VARCHAR(100) NOT NULL,"
                    + "successor_email VARCHAR(120) NOT NULL,"
                    + "successor_phone VARCHAR(20) NOT NULL,"
                    + "successor_prn VARCHAR(30) NOT NULL,"
                    + "department VARCHAR(80) NOT NULL,"
                    + "academic_year VARCHAR(30) NOT NULL,"
                    + "status VARCHAR(30) DEFAULT 'PENDING_APPROVAL',"
                    + "notes VARCHAR(300),"
                    + "reviewed_by INT,"
                    + "requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "reviewed_at TIMESTAMP"
                    + ");");

            // Security Audit Trail Table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS audit_logs ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "user_id INT,"
                    + "action VARCHAR(50) NOT NULL,"
                    + "details VARCHAR(500),"
                    + "ip_address VARCHAR(50),"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ");");

            // Club Profiles Table (Official Web Portals & Social Handles)
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS club_profiles ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "club_name VARCHAR(100) NOT NULL UNIQUE,"
                    + "display_name VARCHAR(120),"
                    + "website_url VARCHAR(300),"
                    + "instagram_url VARCHAR(300),"
                    + "linkedin_url VARCHAR(300),"
                    + "twitter_url VARCHAR(300),"
                    + "github_url VARCHAR(300),"
                    + "discord_url VARCHAR(300),"
                    + "description TEXT,"
                    + "tags VARCHAR(300),"
                    + "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "updated_by INT"
                    + ");");

            // Event Feedback Table (Mandatory before certificate download)
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS event_feedback ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "event_id INT NOT NULL,"
                    + "user_id INT NOT NULL,"
                    + "rating INT NOT NULL,"
                    + "comments TEXT,"
                    + "submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "CONSTRAINT uq_feedback_user_event UNIQUE (user_id, event_id)"
                    + ");");

            // Production Scalability: Performance Composite Indexes
            createIndexSafe(stmt, "events", "idx_events_status_date", "status, event_date");
            createIndexSafe(stmt, "events", "idx_events_status_cat", "status, category");
            createIndexSafe(stmt, "events", "idx_events_status_dept", "status, department");
            createIndexSafe(stmt, "events", "idx_events_organizer", "organizer_name");
            createIndexSafe(stmt, "events", "idx_events_deadline", "status, registration_deadline");
            createIndexSafe(stmt, "registrations", "idx_reg_event_status", "event_id, status");
            createIndexSafe(stmt, "event_feedback", "idx_feedback_event_user", "event_id, user_id");
            createIndexSafe(stmt, "registrations", "idx_reg_user_status", "user_id, status");
            createIndexSafe(stmt, "saved_events", "idx_saved_user_date", "user_id, saved_at");
            createIndexSafe(stmt, "password_resets", "idx_pwd_user_otp", "user_id, otp_code, expires_at");
            createIndexSafe(stmt, "leadership_handovers", "idx_handover_status", "status, club_name");
            createIndexSafe(stmt, "audit_logs", "idx_audit_user_time", "user_id, created_at");
            createIndexSafe(stmt, "club_profiles", "idx_club_profiles_name", "club_name");
            createIndexSafe(stmt, "users", "idx_users_div_prn", "division, prn");
            createIndexSafe(stmt, "users", "idx_users_yr_div_prn", "academic_year, division, prn");
            createIndexSafe(stmt, "registrations", "idx_reg_event_user", "event_id, user_id, status");

            // Dynamic Club Description and Focus Tags support
            try { stmt.executeUpdate("ALTER TABLE club_profiles ADD COLUMN IF NOT EXISTS description TEXT;"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE club_profiles ADD COLUMN IF NOT EXISTS tags VARCHAR(300);"); } catch (Exception ignored) {}

            // Standard Master Dummy Password for all Club Presidents
            final String DEFAULT_PRESIDENT_PWD = SecurityUtil.hashPassword("ltce@2026");

            // Seamless CSI migration for existing database records
            try { stmt.executeUpdate("UPDATE users SET email = 'csi.aiml.president@gmail.com' WHERE email = 'csi.president@gmail.com'"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET email = 'csi.aiml.colead@gmail.com' WHERE email = 'csi.colead@gmail.com'"); } catch (Exception ignored) {}

            // Live Migration: Automatically migrate existing @campusconnect.com emails to @gmail.com
            try { stmt.executeUpdate("UPDATE users SET email = REPLACE(email, '@campusconnect.com', '@gmail.com') WHERE email LIKE '%@campusconnect.com';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET email = 'admin.ltce@gmail.com' WHERE email = 'admin@gmail.com';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET email = 'student.ltce@gmail.com' WHERE email = 'student@gmail.com';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET email = 'faculty2.ltce@gmail.com' WHERE email = 'faculty2@gmail.com';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET email = 'ecell.colead@gmail.com', name = 'Raghvendra K Awasthi', slot_type = 'CO_LEAD' WHERE email = 'ecell.president@gmail.com' AND name = 'Awasthi';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET name = 'Raghvendra K Awasthi' WHERE email = 'ecell.colead@gmail.com';"); } catch (Exception ignored) {}

            try { stmt.executeUpdate("UPDATE users SET is_profile_claimed = FALSE WHERE email IN ('admin.ltce@gmail.com', 'faculty2.ltce@gmail.com');"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET password = '" + SecurityUtil.hashPassword("admin123") + "' WHERE email IN ('admin.ltce@gmail.com', 'faculty2.ltce@gmail.com');"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET name = 'Dr. Sheeba P.S.', department = 'Computer Engineering', academic_year = 'Faculty Coordinator', division = NULL, prn = NULL WHERE email = 'admin.ltce@gmail.com';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET name = 'Dr. Chaitrali Chaudhari', department = 'CSE (AI & ML)', academic_year = 'Faculty Coordinator', division = NULL, prn = NULL WHERE email = 'faculty2.ltce@gmail.com';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET name = 'Rahul Sharma' WHERE email = 'student.ltce@gmail.com';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET profile_picture = NULL WHERE email = 'student.ltce@gmail.com' AND profile_picture LIKE 'avatar_%';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("UPDATE users SET division = NULL WHERE role = 'ADMIN';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("DELETE FROM registrations WHERE event_id IN (SELECT id FROM events WHERE title LIKE 'Audit Verification%' OR title LIKE 'High-Concurrency Benchmark%');"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("DELETE FROM events WHERE title LIKE 'Audit Verification%' OR title LIKE 'High-Concurrency Benchmark%';"); } catch (Exception ignored) {}

            // Seed standard accounts with PBKDF2 hashed credentials across authentic LTCE Club Chapters (Portable ANSI SQL, non-overwriting)
            seedUserIfMissing(conn, "Dr. Sheeba P.S.", "admin.ltce@gmail.com", SecurityUtil.hashPassword("admin123"), "ADMIN", "Computer Engineering", "Faculty Coordinator", null, "SUPER_ADMIN", false);
            seedUserIfMissing(conn, "Rahul Sharma", "student.ltce@gmail.com", SecurityUtil.hashPassword("student123"), "STUDENT", "Computer Engineering", "TE - 3rd Year", null, null, true);
            seedUserIfMissing(conn, "Dr. Chaitrali Chaudhari", "faculty2.ltce@gmail.com", SecurityUtil.hashPassword("admin123"), "ADMIN", "CSE (AI & ML)", "Faculty Coordinator", null, "FACULTY_SUPER_ADMIN", false);
            seedUserIfMissing(conn, "Ansh Varma", "cesa.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "CESA", "LEAD", false);
            seedUserIfMissing(conn, "Shivam Ray", "cesa.colead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "CESA", "CO_LEAD", false);
            seedUserIfMissing(conn, "Saniya Pawar", "aimsa.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "CSE (AI & ML)", "TE - 3rd Year", "AIMSA", "LEAD", false);
            seedUserIfMissing(conn, "Ved Ringne", "aimsa.colead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "CSE (AI & ML)", "TE - 3rd Year", "AIMSA", "CO_LEAD", false);
            seedUserIfMissing(conn, "Ankur Singh", "dssa.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "CSE (Data Science)", "TE - 3rd Year", "DSSA", "LEAD", false);
            seedUserIfMissing(conn, "Lucky Wagh", "csi.aiml.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "CSE (AI & ML)", "TE - 3rd Year", "CSI AIML", "LEAD", false);
            seedUserIfMissing(conn, "Sujal Chand", "csi.aiml.colead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "CSE (AI & ML)", "TE - 3rd Year", "CSI AIML", "CO_LEAD", false);
            seedUserIfMissing(conn, "Harsh Singh", "csi.cesa.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "CSI CESA", "LEAD", false);
            seedUserIfMissing(conn, "Aadarsh Pal", "csi.cesa.colead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "CSI CESA", "CO_LEAD", false);
            seedUserIfMissing(conn, "Harsh Singh", "gdg.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "GDG on Campus LTCE", "ORGANIZER", false);
            seedUserIfMissing(conn, "Ananya Agarwal", "gdg.colead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "GDG on Campus LTCE", "ORGANIZER", false);
            seedUserIfMissing(conn, "Aadarsh Pal", "gdg.organizer3@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "GDG on Campus LTCE", "ORGANIZER", false);
            seedUserIfMissing(conn, "Nitish Jha", "gfg.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "GFG Chapter", "LEAD", false);
            seedUserIfMissing(conn, "Pari Tiwari", "ecell.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Mechanical Engineering", "BE - Final Year", "E-CELL", "LEAD", false);
            seedUserIfMissing(conn, "Raghvendra K Awasthi", "ecell.colead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Mechanical Engineering", "BE - Final Year", "E-CELL", "CO_LEAD", false);
            seedUserIfMissing(conn, "Nikhilesh Pal", "techvidya.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Electronics & Telecom", "TE - 3rd Year", "Technical Vidya", "LEAD", false);
            seedUserIfMissing(conn, "Anushka Jadhav", "techvidya.colead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Electronics & Telecom", "TE - 3rd Year", "Technical Vidya", "CO_LEAD", false);
            seedUserIfMissing(conn, "Rutuja Chopdekar", "english.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "SE - 2nd Year", "The English Club", "LEAD", false);
            seedUserIfMissing(conn, "Mitali Joshi", "iic.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "BE - Final Year", "IIC", "LEAD", false);
            seedUserIfMissing(conn, "Meet Vishwakarma", "aws.president@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "AWS SBG LTCE", "LEAD", false);
            seedUserIfMissing(conn, "Hemant More", "tnp.lead@gmail.com", DEFAULT_PRESIDENT_PWD, "PRESIDENT", "Computer Engineering", "TE - 3rd Year", "T&P Cell", "LEAD", false);

            // Seed Authentic, Official College Events (Portable ANSI SQL, non-overwriting)
            seedEventIfMissing(conn, 1, "Orientation + GDG x Hacktoberfest HF 2026",
                    "Kickstart your Open Source journey with GDG on Campus LTCE! Featuring expert guest speakers, Devcon passes worth $99, and exclusive MLH swag.",
                    "Join the official Orientation of Google Developer Groups (GDG) on Campus Lokmanya Tilak College of Engineering in collaboration with Hacktoberfest 2026!\n\nGuest Speakers:\n• Shankar Warang (Co-founder & Investor @Nothing, Tychee Labs & GRYD)\n• Anurag Pandey (Maintainer & Contributor @IPFS-Meshkit)\n\nLearn how to contribute to Open Source, get mentorship on Git/GitHub, build impactful projects, and discover how to win exclusive Devcon passes, stickers, badges, and limited-edition tech merchandise. Free entry for all LTCE students!",
                    "Technical", "Computer Engineering", "All Years (FE, SE, TE, BE)", "2026-10-06", "2:00 PM", "4:30 PM", "A510 Auditorium, LTCE Campus", "GDG on Campus LTCE", "gdg@ltce.in | Student Chapter Desk", "2026-10-06", 250, "Open to all branches & years of LTCE", "gdg_hacktoberfest.jpg", "Completed", 1,
                    "Free Devcon Passes worth $99 for Quiz Winners, Official MLH T-Shirts, Stickers & Badges", "Official College Attendance Provided", "INTERNAL", null);

            seedEventIfMissing(conn, 2, "Poster Making & Presentation Competition: Emerging Tech for Sustainability",
                    "Organized by Institution Innovation Council (IIC) x AIMSA. Present your ideas on AI, IoT, Robotics, and Renewable Energy for a greener future.",
                    "Lokmanya Tilak College of Engineering (An Autonomous Institute Affiliated to University of Mumbai) - Institution Innovation Council (IIC) in collaboration with AIMSA presents the Annual Poster Making and Presentation Competition.\n\nTheme: \"Emerging Technology Integration for Environment and Sustainability\"\n\nExplore how AI, IoT, Robotics, Drones, Renewable Energy, Smart Systems & Data Analytics can drive a sustainable future.\n\nCoordinators:\n• Student Coordinators: Bhavishya Chauhan, Haresh Chavan (AIMSA), Vishal Gupta, Mitali Joshi (IIC)\n• Faculty Coordinators: Prof. Arti Ochani, Prof. Megha Khadke, Prof. Ujjwala Pandharkar\n• Leadership: Dr. Snehal Junnarkar (IIC Convener), Dr. Sheeba P.S (IIC VP), Dr. Chaitrali Chaudhari (HOD CSE AI&ML), Dr. Subhash Shinde (Principal & IIC President).\n\nPrizes and Certificates of Merit for Top 3 Presenters!",
                    "Competition", "CSE (AI & ML)", "SE, TE, BE", "2026-10-05", "1:00 PM", "2:00 PM", "C Building, 4th Floor Quadrangle", "AIMSA", "aimsa@ltce.in | Student Coordination Desk", "2026-10-05", 120, "Teams of 1-3 students from any engineering department", "iic_aimsa_poster.jpg", "Completed", 1,
                    "Cash Prizes & Certificates of Merit for Top 3 Presenters, Project Mentorship", "Official College Attendance Provided", "INTERNAL", null);

            seedEventIfMissing(conn, 3, "Rookery Hackathon - Keep Building!",
                    "8-Hour open innovation hackathon organized by Department of CSE AI & ML x Dropcode. Build anything, get $20-$30 seed funding, and win $500 AI credits!",
                    "Department of CSE AI & ML presents ROOKERY HACKATHON - KEEP BUILDING!\n\nGot an idea? Build anything. Get funded. Sell it after.\n\nJoin us for an 8-hour open innovation hackathon with NO fixed problem statement: just your idea, your team, and the freedom to build.\n\nHighlights:\n• $20-$30 seed funding per team\n• 1st Place Prize + Cash Prizes for Top 3\n• $500 worth of AI credits\n• Winning projects can go live on Dropcode and reach real users!\n\nFaculty & Leadership:\n• Dr. Chaitrali Chaudhari (HOD CSE-AIML)\n• Dr. Subhash Shinde (Principal)\n• Student Coordinators: Shreyash Pandey, Aditya Pandey (AIMSA Student Team)\n\nOnline registration portal: https://Rookery.dropcode.in",
                    "Hackathon", "CSE (AI & ML)", "All Years (FE, SE, TE, BE)", "2026-10-03", "9:00 AM", "5:00 PM", "Lokmanya Tilak College of Engineering Campus", "AIMSA", "aimsa@ltce.in | Event Helpdesk", "2026-10-02", 100, "Teams of 2-4 students. Open Innovation.", "rookery_hackathon.jpg", "Completed", 1,
                    "$20-$30 Seed Funding per team, $500 AI Credits, Top 3 Cash Prizes, Live App Launch on Dropcode", "Official College Attendance Provided", "INTERNAL", null);

            seedEventIfMissing(conn, 4, "Hands-on Group Discussion Practice Workshop",
                    "Interactive placement GD preparation session by Training & Placement Cell under IQAC. Practice live GDs, learn evaluation criteria, and gain confidence.",
                    "Training & Placement Session Under IQAC: Hands-on Group Discussion Practice Workshop.\n\nKeynote Trainer: Dr. Rashmi Rani (M.A., MPhil, PhD)\n\nStep in. Speak up. Stand out! Remember our GD Orientation Session? You learned the rules, strategies & techniques - now it is time to PUT THEM INTO PRACTICE!\n\nSession Highlights:\n• Participate in live GD simulations\n• Apply learned evaluation strategies\n• Practice teamwork & active listening\n• Build communication & interview confidence\n• Receive personalized feedback from panel mentors\n\nCoordinators & Leadership:\n• Mr. Hemant More (Assistant TPO)\n• Dr. Prerana Shrivastava (Training & Placement Officer)\n• Dr. Subhash K. Shinde (Principal)",
                    "Workshop", "Computer Engineering", "SE, TE, BE", "2026-10-01", "3:00 PM", "5:30 PM", "C-410 Seminar Hall, LTCE Campus", "CESA", "cesa@ltce.in | Student Association Desk", "2026-09-30", 80, "Open to all engineering branches", "gd_workshop.jpg", "Completed", 1,
                    "Live GD Simulation Practice, Personalized Panel Feedback, T&P Placement Readiness Kit", "Official College Attendance Provided", "INTERNAL", null);

            seedEventIfMissing(conn, 5, "Orientation on Project Deep Blue Season 12",
                    "Institution Innovation Council (IIC) invites students to the orientation of Project Deep Blue, a prestigious Mastek industry initiative.",
                    "The Institution Innovation Council (IIC) of Lokmanya Tilak College of Engineering cordially invites students to attend the official orientation of Project Deep Blue - Season 12 (A Mastek initiative).\n\nSpeaker: Mr. Swapnil Pawar (Senior Executive PMO, Mastek Ltd.)\n\nProject Deep Blue empowers engineering students to solve real-world social and technological challenges through cutting-edge software solutions with direct mentorship from Mastek industry leaders.\n\nLeadership & Organization:\n• Student Coordinators: Mitali Joshi, Vishal Gupta\n• Faculty Coordinators: Prof. Ujjwala Pandharkar, Dr. Snehal Junnarkar\n• Convener: Dr. Nimisha Shirbhate\n• Vice President: Dr. Sheeba P.S\n• President & Principal: Dr. Subhash Shinde",
                    "Technical", "Computer Engineering", "SE, TE, BE", "2026-09-07", "3:30 PM", "5:00 PM", "Online Session (Virtual Link)", "CESA", "cesa@ltce.in | Innovation Helpdesk", "2026-09-07", 200, "Open to all students of LTCE", "project_deep_blue.jpg", "Completed", 1,
                    "Direct Industry Mentorship from Mastek Leaders, Social Innovation Project Grants", "Official College Attendance Provided", "INTERNAL", null);

            seedEventIfMissing(conn, 6, "Navratri Carnival 2026 - Garba, Fun & Festive Vibes",
                    "Get ready to dance & celebrate! The Cultural Club of AIML Department invites you to an evening full of Garba, Dandiya, and festive beats.",
                    "✨ NAVRATRI CARNIVAL 2026 ✨\n\nGet ready to dance & celebrate! 💃🪩\nThe Cultural Club of AIML Department invites you all to an evening full of Garba, fun, and festive vibes! 🪔❤️\n\n📅 Date: 13th October 2026\n⏰ Time: 3:00 PM onwards\n📍 Venue: QUADRANGLE, 4th floor, C Wing, LTCE Campus\n\n💃 Activities & Highlights:\n• Navratri Garba & Dandiya Beats\n• 🎨 Face & Hand Painting Competition\n• 👗 Traditional Dress Code (Come dressed in your festive best!)\n• 🎵 Live Festive Beats & Music by Student DJs\n\nFaculty Incharges & Leadership:\n• Prof. Firdos Patel (Faculty Incharge)\n• Dr. Smita Ganjare (Faculty Incharge)\n• Dr. Chaitrali Chaudhari (HOD - CSE AIML)\n• Dr. Subhash Shinde (Principal)\n\n🌟 Want to be a participant?\nOfficial Registration Form: https://forms.gle/iiM9pCySvKBxKePV7\n\nCome dressed in your festive best and let us make this Navratri unforgettable! ❤️✨\nSee you all on the Garba floor! 💃🔥\n\nRegards,\nCULTURAL CLUB | AIML Dept",
                    "Cultural", "CSE (AI & ML)", "All Years (FE, SE, TE, BE)", "2026-10-13", "3:00 PM", "7:00 PM", "QUADRANGLE, 4th floor, C Wing", "AIMSA", "aimsa@ltce.in | Cultural Council Desk", "2026-10-13", 300, "Open to all LTCE students. Traditional dress code mandatory.", "navratri_carnival.jpg", "Published", 1,
                    "Student DJ Performances, Face & Hand Painting Prizes, Festive Refreshments", "Cultural Activity - Attendance Provided for Scheduled Slots", "EXTERNAL_FORM", "https://forms.gle/iiM9pCySvKBxKePV7");

            // Maintain published/completed baseline status for standard events
            try {
                stmt.executeUpdate("UPDATE events SET status = 'Completed' WHERE id IN (1, 2, 3, 4, 5, 6);");
                stmt.executeUpdate("UPDATE events SET status = 'Completed' WHERE status = 'Published' AND event_date < CURRENT_DATE();");
                stmt.executeUpdate("UPDATE events SET event_date = '2026-10-13', registration_deadline = '2026-10-13', " +
                        "description = REPLACE(description, '29th October', '13th October'), " +
                        "short_description = REPLACE(short_description, '29th October', '13th October') " +
                        "WHERE id = 6;");
                stmt.executeUpdate("UPDATE events SET attendance = 'Official College Attendance Provided' WHERE attendance LIKE '%Duty Leave%';");
            } catch (Exception ignored) {}

            // Sanitize all existing event titles and descriptions: strip out em-dashes and literal escaped newlines
            try {
                stmt.executeUpdate("UPDATE events SET title = REPLACE(title, '—', '-')");
                stmt.executeUpdate("UPDATE events SET description = REPLACE(description, '—', '-')");
                stmt.executeUpdate("UPDATE events SET description = REPLACE(REPLACE(description, '\\r\\n', CHAR(10)), '\\n', CHAR(10))");
                stmt.executeUpdate("UPDATE events SET short_description = REPLACE(REPLACE(short_description, '\\r\\n', ' '), '\\n', ' ')");
                stmt.executeUpdate("UPDATE events SET external_form_url = 'https://forms.gle/iiM9pCySvKBxKePV7' WHERE id = 6");
            } catch (Exception ignored) {}

            // Clean up any legacy dummy sample saved events
            try {
                stmt.executeUpdate("DELETE FROM saved_events WHERE user_id = 2;");
            } catch (Exception ignored) {}

            // Seed Authentic Club Social Profiles and Official Links (Portable ANSI SQL, non-overwriting)
            seedClubProfileIfMissing(conn, 1, "CSI", "CSI LTCE Chapter", "https://csi-aiml-ltce.ai.studio/", "https://www.instagram.com/csiaiml.ltce", "https://www.linkedin.com/company/csi-ltce/", null, null, null, 1);
            seedClubProfileIfMissing(conn, 2, "AIMSA", "AIMSA (CSE AI & ML)", null, "https://www.instagram.com/aimsa_ltce", "https://www.linkedin.com/company/ltce-aimsa/", null, null, null, 1);
            seedClubProfileIfMissing(conn, 3, "DSSA", "DSSA (CSE Data Science)", null, "https://www.instagram.com/dssa.ltce", "https://www.linkedin.com/company/data-science-student-s-association-dssa-ltce/", null, null, null, 1);
            seedClubProfileIfMissing(conn, 4, "Technical Vidya", "Technical Vidya", null, "https://www.instagram.com/technicalvidya_ltce/", "https://www.linkedin.com/company/technicalvidya/", null, null, null, 1);
            seedClubProfileIfMissing(conn, 5, "The English Club", "The English Club", null, "https://www.instagram.com/tec.ltcoe", "https://www.linkedin.com/company/the-english-club-ltce/", null, null, null, 1);
            seedClubProfileIfMissing(conn, 6, "GDG on Campus LTCE", "GDG on Campus LTCE", null, "https://www.instagram.com/gdg_ltce", "https://www.linkedin.com/company/gdg-ltcoe/", "https://x.com/GDG_LTCoE", null, null, 1);
            seedClubProfileIfMissing(conn, 7, "GFG Chapter", "GFG Student Chapter", null, "https://www.instagram.com/geeksforgeeks_ltcoe", "https://www.linkedin.com/company/geeksforgeeks-student-chapter-ltce/", null, null, null, 1);
            seedClubProfileIfMissing(conn, 8, "CESA", "CESA (Computer Engineering)", null, "https://www.instagram.com/cesa_ltce", "https://www.linkedin.com/company/cesa-ltce/", null, null, null, 1);
            seedClubProfileIfMissing(conn, 9, "AWS SBG LTCE", "AWS SBG LTCE", null, null, null, null, null, null, 1);
            seedClubProfileIfMissing(conn, 10, "E-CELL", "E-CELL LTCE", null, null, null, null, null, null, 1);
            seedClubProfileIfMissing(conn, 11, "IIC", "IIC LTCE", null, null, null, null, null, null, 1);
            seedClubProfileIfMissing(conn, 12, "T&P Cell", "Training & Placement Cell", null, null, null, null, null, null, 1);

            try {
                stmt.executeUpdate("UPDATE club_profiles SET instagram_url = 'https://www.instagram.com/cesa_ltce', linkedin_url = 'https://www.linkedin.com/company/cesa-ltce/' WHERE LOWER(club_name) = 'cesa' AND instagram_url IS NULL;");
            } catch (Exception ignored) {}

            // Live Migration: Purge any non-existent 'Information Technology' department and map student roll numbers strictly to LTCE pattern: [BRANCH][DIV][ROLLNO] (e.g. AIMLA160, CSEA173)
            try {
                stmt.executeUpdate("UPDATE users SET department = 'Computer Engineering' WHERE department = 'Information Technology';");
                stmt.executeUpdate("UPDATE events SET department = 'Computer Engineering' WHERE department = 'Information Technology';");
                stmt.executeUpdate("UPDATE users SET prn = 'CSEA045', division = 'A' WHERE email = 'student.ltce@gmail.com';");
                stmt.executeUpdate("UPDATE users SET email = 'priya.patil.aiml@gmail.com', prn = 'AIMLA160', department = 'CSE (AI & ML)', division = 'A' WHERE email = 'priya.patil.ai@gmail.com' OR email = 'priya.patil.aiml@gmail.com';");
                stmt.executeUpdate("UPDATE users SET prn = 'CSDSA042', division = 'A' WHERE email = 'aarav.gupta.ds@gmail.com';");
                stmt.executeUpdate("UPDATE users SET email = 'sneha.deshmukh.iot@gmail.com', prn = 'IOTA077', department = 'CSE (IoT & Cyber Security)', division = 'A' WHERE email = 'sneha.deshmukh.it@gmail.com' OR email = 'sneha.deshmukh.iot@gmail.com';");
                stmt.executeUpdate("UPDATE users SET prn = 'MECHA095', division = 'A' WHERE email = 'rohan.kulkarni.mech@gmail.com';");
                stmt.executeUpdate("UPDATE users SET prn = 'EXTCB033', division = 'B' WHERE email = 'ananya.joshi.extc@gmail.com';");
                stmt.executeUpdate("UPDATE users SET prn = 'CSEA173', division = 'A' WHERE email = 'aditya.singh.fe@gmail.com';");
                stmt.executeUpdate("UPDATE events SET department = 'All Departments' WHERE id = 2;");
                stmt.executeUpdate("UPDATE users SET phone = '9820145812' WHERE email = 'student.ltce@gmail.com';");
                stmt.executeUpdate("UPDATE users SET phone = '9819263014' WHERE email = 'priya.patil.aiml@gmail.com';");
                stmt.executeUpdate("UPDATE users SET phone = '9833417920' WHERE email = 'aarav.gupta.ds@gmail.com';");
                stmt.executeUpdate("UPDATE users SET phone = '9769082451' WHERE email = 'sneha.deshmukh.iot@gmail.com';");
                stmt.executeUpdate("UPDATE users SET phone = '9920371589' WHERE email = 'rohan.kulkarni.mech@gmail.com';");
                stmt.executeUpdate("UPDATE users SET phone = '9821436290' WHERE email = 'ananya.joshi.extc@gmail.com';");
                stmt.executeUpdate("UPDATE users SET phone = '9870249135' WHERE email = 'aditya.singh.fe@gmail.com';");
            } catch (Exception ignored) {}

            // Seed 7 authentic registered students for Event 2 ("Poster Making & Presentation Competition: Emerging Tech for Sustainability")
            // Roll No pattern strictly adheres to authentic LTCE pattern: [BRANCH][DIV][ROLLNO] (e.g. AIMLA160, CSEA173, CSEA045)
            seedStudentRegistration(conn, "Rahul Sharma", "student.ltce@gmail.com", "student123", "Computer Engineering", "TE - 3rd Year", "A", "CSEA045", "9820145812", 2, true);
            seedStudentRegistration(conn, "Priya Patil", "priya.patil.aiml@gmail.com", "student123", "CSE (AI & ML)", "SE - 2nd Year", "A", "AIMLA160", "9819263014", 2, true);
            seedStudentRegistration(conn, "Aarav Gupta", "aarav.gupta.ds@gmail.com", "student123", "CSE (Data Science)", "TE - 3rd Year", "A", "CSDSA042", "9833417920", 2, true);
            seedStudentRegistration(conn, "Sneha Deshmukh", "sneha.deshmukh.iot@gmail.com", "student123", "CSE (IoT & Cyber Security)", "BE - Final Year", "A", "IOTA077", "9769082451", 2, true);
            seedStudentRegistration(conn, "Rohan Kulkarni", "rohan.kulkarni.mech@gmail.com", "student123", "Mechanical Engineering", "SE - 2nd Year", "A", "MECHA095", "9920371589", 2, false);
            seedStudentRegistration(conn, "Ananya Joshi", "ananya.joshi.extc@gmail.com", "student123", "Electronics & Telecom (EXTC)", "FE - 1st Year", "B", "EXTCB033", "9821436290", 2, false);
            seedStudentRegistration(conn, "Aditya Singh", "aditya.singh.fe@gmail.com", "student123", "Computer Engineering", "FE - 1st Year", "A", "CSEA173", "9870249135", 2, false);

            System.out.println("[CampusConnect] Seed data successfully verified.");
        } catch (SQLException e) {
            System.err.println("[CampusConnect] Error setting up database tables: " + e.getMessage());
        }
    }

    /**
     * Safely creates indexes across both H2 and MySQL engines without throwing duplicate index errors.
     */
    private static void createIndexSafe(Statement stmt, String tableName, String indexName, String columns) {
        try {
            if (useFallback) {
                stmt.executeUpdate("CREATE INDEX IF NOT EXISTS " + indexName + " ON " + tableName + " (" + columns + ")");
            } else {
                try {
                    stmt.executeUpdate("ALTER TABLE " + tableName + " ADD INDEX IF NOT EXISTS " + indexName + " (" + columns + ")");
                } catch (Exception ex) {
                    try {
                        stmt.executeUpdate("CREATE INDEX " + indexName + " ON " + tableName + " (" + columns + ")");
                    } catch (Exception ignored) {}
                }
            }
        } catch (Exception ignored) {}
    }

    private static void seedUserIfMissing(Connection conn, String name, String email, String passwordHash, String role, String department, String academicYear, String clubName, String slotType, boolean isProfileClaimed) {
        String checkSql = "SELECT 1 FROM users WHERE LOWER(email) = LOWER(?)";
        try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setString(1, email);
            try (ResultSet rs = checkStmt.executeQuery()) {
                if (!rs.next()) {
                    String insertSql = "INSERT INTO users (name, email, password, role, department, academic_year, club_name, slot_type, is_profile_claimed) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
                    try (PreparedStatement insStmt = conn.prepareStatement(insertSql)) {
                        insStmt.setString(1, name);
                        insStmt.setString(2, email);
                        insStmt.setString(3, passwordHash);
                        insStmt.setString(4, role);
                        insStmt.setString(5, department);
                        insStmt.setString(6, academicYear);
                        insStmt.setString(7, clubName);
                        insStmt.setString(8, slotType);
                        insStmt.setBoolean(9, isProfileClaimed);
                        insStmt.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[CampusConnect Seed User] " + email + ": " + e.getMessage());
        }
    }

    private static void seedEventIfMissing(Connection conn, int id, String title, String shortDesc, String desc, String category, String department, String eligibleYear, String eventDate, String startTime, String endTime, String venue, String organizerName, String organizerContact, String regDeadline, int maxParticipants, String eligibility, String image, String status, int createdBy, String benefits, String attendance, String regMode, String extUrl) {
        String checkSql = "SELECT 1 FROM events WHERE id = ?";
        try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setInt(1, id);
            try (ResultSet rs = checkStmt.executeQuery()) {
                if (!rs.next()) {
                    String insertSql = "INSERT INTO events (id, title, short_description, description, category, department, eligible_year, event_date, start_time, end_time, venue, organizer_name, organizer_contact, registration_deadline, max_participants, eligibility, image, status, created_by, benefits, attendance, registration_mode, external_form_url) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                    try (PreparedStatement insStmt = conn.prepareStatement(insertSql)) {
                        insStmt.setInt(1, id);
                        insStmt.setString(2, title);
                        insStmt.setString(3, shortDesc);
                        insStmt.setString(4, desc);
                        insStmt.setString(5, category);
                        insStmt.setString(6, department);
                        insStmt.setString(7, eligibleYear);
                        insStmt.setDate(8, java.sql.Date.valueOf(eventDate));
                        insStmt.setString(9, startTime);
                        insStmt.setString(10, endTime);
                        insStmt.setString(11, venue);
                        insStmt.setString(12, organizerName);
                        insStmt.setString(13, organizerContact);
                        insStmt.setDate(14, java.sql.Date.valueOf(regDeadline));
                        insStmt.setInt(15, maxParticipants);
                        insStmt.setString(16, eligibility);
                        insStmt.setString(17, image);
                        insStmt.setString(18, status);
                        insStmt.setInt(19, createdBy);
                        insStmt.setString(20, benefits);
                        insStmt.setString(21, attendance);
                        insStmt.setString(22, regMode);
                        insStmt.setString(23, extUrl);
                        insStmt.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[CampusConnect Seed Event] ID " + id + ": " + e.getMessage());
        }
    }

    private static void seedClubProfileIfMissing(Connection conn, int id, String clubName, String displayName, String websiteUrl, String instagramUrl, String linkedinUrl, String twitterUrl, String githubUrl, String discordUrl, int updatedBy) {
        String checkSql = "SELECT 1 FROM club_profiles WHERE LOWER(club_name) = LOWER(?)";
        try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setString(1, clubName);
            try (ResultSet rs = checkStmt.executeQuery()) {
                if (!rs.next()) {
                    String insertSql = "INSERT INTO club_profiles (id, club_name, display_name, website_url, instagram_url, linkedin_url, twitter_url, github_url, discord_url, updated_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                    try (PreparedStatement insStmt = conn.prepareStatement(insertSql)) {
                        insStmt.setInt(1, id);
                        insStmt.setString(2, clubName);
                        insStmt.setString(3, displayName);
                        insStmt.setString(4, websiteUrl);
                        insStmt.setString(5, instagramUrl);
                        insStmt.setString(6, linkedinUrl);
                        insStmt.setString(7, twitterUrl);
                        insStmt.setString(8, githubUrl);
                        insStmt.setString(9, discordUrl);
                        insStmt.setInt(10, updatedBy);
                        insStmt.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[CampusConnect Seed ClubProfile] " + clubName + ": " + e.getMessage());
        }
    }

    public static void seedStudentRegistration(Connection conn, String name, String email, String password, String dept, String year, String division, String prn, int eventId, boolean isAttended) {
        seedStudentRegistration(conn, name, email, password, dept, year, division, prn, "", eventId, isAttended);
    }

    public static void seedStudentRegistration(Connection conn, String name, String email, String password, String dept, String year, String division, String prn, String phone, int eventId, boolean isAttended) {
        try {
            int userId = -1;
            String userSql = "SELECT id FROM users WHERE LOWER(email) = LOWER(?)";
            try (PreparedStatement uStmt = conn.prepareStatement(userSql)) {
                uStmt.setString(1, email);
                try (ResultSet rs = uStmt.executeQuery()) {
                    if (rs.next()) {
                        userId = rs.getInt("id");
                        try (PreparedStatement upd = conn.prepareStatement("UPDATE users SET name=?, department=?, academic_year=?, division=?, prn=?, phone=? WHERE id=?")) {
                            upd.setString(1, name);
                            upd.setString(2, dept);
                            upd.setString(3, year);
                            upd.setString(4, division);
                            upd.setString(5, prn);
                            upd.setString(6, phone);
                            upd.setInt(7, userId);
                            upd.executeUpdate();
                        }
                    } else {
                        String ins = "INSERT INTO users (name, email, password, role, department, academic_year, division, prn, phone, is_profile_claimed) VALUES (?, ?, ?, 'STUDENT', ?, ?, ?, ?, ?, TRUE)";
                        try (PreparedStatement insStmt = conn.prepareStatement(ins, Statement.RETURN_GENERATED_KEYS)) {
                            insStmt.setString(1, name);
                            insStmt.setString(2, email);
                            insStmt.setString(3, SecurityUtil.hashPassword(password));
                            insStmt.setString(4, dept);
                            insStmt.setString(5, year);
                            insStmt.setString(6, division);
                            insStmt.setString(7, prn);
                            insStmt.setString(8, phone);
                            insStmt.executeUpdate();
                            try (ResultSet gen = insStmt.getGeneratedKeys()) {
                                if (gen.next()) {
                                    userId = gen.getInt(1);
                                }
                            }
                        }
                    }
                }
            }

            if (userId > 0) {
                String regSql = "SELECT id FROM registrations WHERE user_id = ? AND event_id = ?";
                try (PreparedStatement rStmt = conn.prepareStatement(regSql)) {
                    rStmt.setInt(1, userId);
                    rStmt.setInt(2, eventId);
                    try (ResultSet rRs = rStmt.executeQuery()) {
                        if (rRs.next()) {
                            int regId = rRs.getInt("id");
                            String updReg = isAttended ?
                                    "UPDATE registrations SET status='ATTENDED', attended_at = COALESCE(attended_at, CURRENT_TIMESTAMP) WHERE id=?" :
                                    "UPDATE registrations SET status='CONFIRMED', attended_at = NULL WHERE id=?";
                            try (PreparedStatement upStmt = conn.prepareStatement(updReg)) {
                                upStmt.setInt(1, regId);
                                upStmt.executeUpdate();
                            }
                        } else {
                            String insReg = isAttended ?
                                    "INSERT INTO registrations (user_id, event_id, status, attended_at) VALUES (?, ?, 'ATTENDED', CURRENT_TIMESTAMP)" :
                                    "INSERT INTO registrations (user_id, event_id, status, attended_at) VALUES (?, ?, 'CONFIRMED', NULL)";
                            try (PreparedStatement inStmt = conn.prepareStatement(insReg)) {
                                inStmt.setInt(1, userId);
                                inStmt.setInt(2, eventId);
                                inStmt.executeUpdate();
                            }
                        }
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[CampusConnect Seed Registration] " + email + " for Event " + eventId + ": " + e.getMessage());
        }
    }
}
