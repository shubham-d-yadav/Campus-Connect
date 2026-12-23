package util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.flywaydb.core.Flyway;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * DBConnection - Production-Grade Database Connection Manager for CampusConnect.
 *
 * Uses HikariCP connection pooling and Flyway versioned schema migrations.
 * - Production mode (default unless CAMPUSCONNECT_ENV=development): requires explicit MySQL
 *   environment variables (MYSQL_URL / DATABASE_URL and MYSQL_USER), retries with bounded backoff,
 *   and fails fast without silent H2 fallback or permanent static-initializer lockouts.
 * - Development mode (CAMPUSCONNECT_ENV=development): tries local MySQL, then falls back to H2.
 */
public class DBConnection {

    private static final String MYSQL_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DEV_MYSQL_URL = "jdbc:mysql://localhost:3306/campusconnect_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&createDatabaseIfNotExist=true";
    private static final String DEV_MYSQL_USER = "root";
    private static final String DEV_MYSQL_PASSWORD = "";

    private static final String H2_DRIVER = "org.h2.Driver";
    private static final String H2_URL = "jdbc:h2:./campusconnect_db;MODE=MySQL;DATABASE_TO_LOWER=TRUE;CASE_INSENSITIVE_IDENTIFIERS=TRUE;AUTO_SERVER=TRUE";
    private static final String H2_USER = "sa";
    private static final String H2_PASSWORD = "";

    private static volatile HikariDataSource dataSource = null;
    private static volatile boolean useFallback = false;
    private static volatile boolean initialized = false;

    static {
        try {
            java.util.TimeZone.setDefault(java.util.TimeZone.getTimeZone("Asia/Kolkata"));
        } catch (Exception ignored) {}
        Runtime.getRuntime().addShutdownHook(new Thread(DBConnection::shutdown, "HikariPool-Shutdown-Hook"));
    }

    public static boolean isStrictProduction() {
        String env = System.getenv("CAMPUSCONNECT_ENV");
        return env == null || !"development".equalsIgnoreCase(env.trim());
    }

    public static String getMysqlUrl() {
        String env = System.getenv("MYSQL_URL");
        if (env == null || env.trim().isEmpty()) env = System.getenv("DATABASE_URL");
        if (env != null && !env.trim().isEmpty()) {
            String trimmed = env.trim();
            if (trimmed.startsWith("mysql://")) {
                trimmed = "jdbc:" + trimmed;
            }
            return trimmed;
        }
        return isStrictProduction() ? null : DEV_MYSQL_URL;
    }

    public static String getMysqlUser() {
        String env = System.getenv("MYSQL_USER");
        if (env != null && !env.trim().isEmpty()) return env.trim();
        return isStrictProduction() ? null : DEV_MYSQL_USER;
    }

    public static String getMysqlPassword() {
        String env = System.getenv("MYSQL_PASSWORD");
        if (env != null) return env;
        return isStrictProduction() ? "" : DEV_MYSQL_PASSWORD;
    }

    public static synchronized void initializeDatabase() throws SQLException {
        if (initialized && dataSource != null && !dataSource.isClosed()) return;

        boolean strictProd = isStrictProduction();
        String mysqlUrl = getMysqlUrl();
        String mysqlUser = getMysqlUser();
        String mysqlPass = getMysqlPassword();

        if (strictProd && (mysqlUrl == null || mysqlUser == null)) {
            throw new SQLException("Production database configuration missing: MYSQL_URL (or DATABASE_URL) and MYSQL_USER environment variables must be set when CAMPUSCONNECT_ENV is not 'development'.");
        }

        if (mysqlUrl != null && mysqlUser != null) {
            SQLException lastEx = null;
            int maxAttempts = strictProd ? 3 : 1;
            long backoffMs = 1000L;

            for (int attempt = 1; attempt <= maxAttempts; attempt++) {
                HikariDataSource ds = null;
                try {
                    Class.forName(MYSQL_DRIVER);
                    HikariConfig mysqlConfig = buildMysqlConfig(mysqlUrl, mysqlUser, mysqlPass);
                    ds = new HikariDataSource(mysqlConfig);
                    try (Connection conn = ds.getConnection()) {
                        runMigrations(ds);
                        ensureInitialAdmin(conn);
                        dataSource = ds;
                        useFallback = false;
                        initialized = true;
                        System.out.println("[CampusConnect] Connected to MySQL via HikariCP and verified Flyway migrations.");
                        return;
                    }
                } catch (Exception e) {
                    if (ds != null) {
                        try { ds.close(); } catch (Exception ignored) {}
                    }
                    lastEx = (e instanceof SQLException) ? (SQLException) e : new SQLException(e.getMessage(), e);
                    if (strictProd && attempt < maxAttempts) {
                        System.err.println("[CampusConnect] MySQL connection attempt " + attempt + "/" + maxAttempts + " failed: " + e.getMessage() + ". Retrying in " + backoffMs + "ms...");
                        try { Thread.sleep(backoffMs); } catch (InterruptedException ie) { Thread.currentThread().interrupt(); break; }
                        backoffMs *= 2;
                    }
                }
            }

            if (strictProd) {
                throw new SQLException("Production MySQL initialization failed after " + maxAttempts + " attempts. Silent H2 fallback is disabled: " + (lastEx != null ? lastEx.getMessage() : "unknown error"), lastEx);
            }
            System.out.println("[CampusConnect] Development MySQL unavailable (" + (lastEx != null ? lastEx.getMessage() : "") + "). Using embedded H2.");
        }

        // Development-only H2 fallback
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
                runMigrations(ds);
                ensureInitialAdmin(conn);
                dataSource = ds;
                useFallback = true;
                initialized = true;
                System.out.println("[CampusConnect] Initialized Development H2 Database via HikariCP and Flyway.");
            }
        } catch (Exception e) {
            throw new SQLException("Development H2 initialization failed: " + e.getMessage(), e);
        }
    }

    private static HikariConfig buildMysqlConfig(String url, String user, String pass) {
        HikariConfig mysqlConfig = new HikariConfig();
        mysqlConfig.setJdbcUrl(url);
        mysqlConfig.setUsername(user);
        mysqlConfig.setPassword(pass);
        mysqlConfig.setDriverClassName(MYSQL_DRIVER);
        mysqlConfig.setMaximumPoolSize(20);
        mysqlConfig.setMinimumIdle(5);
        mysqlConfig.setConnectionTimeout(5000);
        mysqlConfig.setValidationTimeout(2000);
        mysqlConfig.setIdleTimeout(300000);
        mysqlConfig.setMaxLifetime(1800000);
        mysqlConfig.setLeakDetectionThreshold(10000);
        mysqlConfig.setPoolName("CampusConnect-MySQL-Pool");
        mysqlConfig.addDataSourceProperty("cachePrepStmts", "true");
        mysqlConfig.addDataSourceProperty("prepStmtCacheSize", "500");
        mysqlConfig.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
        mysqlConfig.addDataSourceProperty("useServerPrepStmts", "true");
        return mysqlConfig;
    }

    private static void runMigrations(HikariDataSource ds) {
        Flyway flyway = Flyway.configure()
                .dataSource(ds)
                .locations("classpath:db/migration")
                .baselineOnMigrate(true)
                .baselineVersion("1")
                .load();
        flyway.migrate();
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
        return useFallback ? "H2 Embedded (Development Mode)" : "MySQL (Production HikariCP Pool)";
    }

    private static void ensureInitialAdmin(Connection conn) {
        String countSql = "SELECT COUNT(*) FROM users WHERE role IN ('ADMIN', 'FACULTY', 'FACULTY_COORDINATOR')";
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(countSql)) {
            if (rs.next() && rs.getInt(1) > 0) {
                return;
            }
        } catch (SQLException e) {
            System.err.println("[CampusConnect Bootstrap] Failed checking existing admin count: " + e.getMessage());
            return;
        }

        String adminEmail = System.getenv("INITIAL_ADMIN_EMAIL");
        String adminPassword = System.getenv("INITIAL_ADMIN_PASSWORD");
        String adminName = System.getenv("INITIAL_ADMIN_NAME");
        if (adminName == null || adminName.trim().isEmpty()) {
            adminName = "System Administrator";
        }

        if (adminEmail == null || adminEmail.trim().isEmpty() || adminPassword == null || adminPassword.length() < 8) {
            System.err.println("[CampusConnect Bootstrap] No administrator exists in database. Set INITIAL_ADMIN_EMAIL and INITIAL_ADMIN_PASSWORD (min 8 chars) environment variables to create the first admin.");
            return;
        }

        String normalizedEmail = adminEmail.trim().toLowerCase();
        String hashedPassword = SecurityUtil.hashPassword(adminPassword);
        String insertSql = "INSERT INTO users (name, email, password, role, department, academic_year, club_name, slot_type, is_profile_claimed, email_verified) "
                + "VALUES (?, ?, ?, 'ADMIN', 'Administration', 'Faculty Coordinator', NULL, 'SUPER_ADMIN', FALSE, TRUE)";
        try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
            ps.setString(1, adminName.trim());
            ps.setString(2, normalizedEmail);
            ps.setString(3, hashedPassword);
            ps.executeUpdate();
            System.out.println("[CampusConnect Bootstrap] Initial administrator account created for: " + normalizedEmail + " (profile claim & password update required on first login).");
        } catch (SQLException e) {
            System.err.println("[CampusConnect Bootstrap] Failed creating initial admin: " + e.getMessage());
        }
    }
}
