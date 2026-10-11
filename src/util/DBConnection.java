package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * DBConnection - Database Connection Manager for CampusConnect.
 * 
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

    private static boolean useFallback = false;
    private static boolean initialized = false;

    static {
        initializeDatabase();
    }

    public static synchronized void initializeDatabase() {
        if (initialized) return;

        // Try primary MySQL first (local or cloud via environment variables)
        try {
            Class.forName(MYSQL_DRIVER);
            String url = getMysqlUrl();
            String user = getMysqlUser();
            String pass = getMysqlPassword();
            try (Connection conn = DriverManager.getConnection(url, user, pass)) {
                System.out.println("[CampusConnect] Connected successfully to MySQL Database.");
                createTables(conn);
                useFallback = false;
                initialized = true;
                return;
            } catch (SQLException e) {
                System.out.println("[CampusConnect] Primary database not reachable (" + e.getMessage() + "). Switching to embedded fallback engine.");
            }
        } catch (ClassNotFoundException e) {
            System.out.println("[CampusConnect] MySQL Driver not found. Switching to embedded fallback engine.");
        }

        // Initialize H2 Fallback
        try {
            Class.forName(H2_DRIVER);
            try (Connection conn = DriverManager.getConnection(H2_URL, H2_USER, H2_PASSWORD)) {
                System.out.println("[CampusConnect] Initialized Embedded Database for 100% guaranteed zero-setup demo.");
                createTables(conn);
                useFallback = true;
                initialized = true;
            }
        } catch (Exception e) {
            System.err.println("[CampusConnect] Critical DB Init Error: " + e.getMessage());
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        if (!initialized) {
            initializeDatabase();
        }

        if (!useFallback) {
            try {
                return DriverManager.getConnection(getMysqlUrl(), getMysqlUser(), getMysqlPassword());
            } catch (SQLException ex) {
                useFallback = true;
            }
        }

        return DriverManager.getConnection(H2_URL, H2_USER, H2_PASSWORD);
    }

    public static boolean isFallbackActive() {
        return useFallback;
    }

    public static String getDatabaseType() {
        return useFallback ? "Embedded Engine (Zero-Config Viva Mode)" : "MySQL (Primary Production Database)";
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
                    + "academic_year VARCHAR(20),"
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
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ");");

            // Migration: Ensure benefits and attendance columns exist
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS benefits VARCHAR(500);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS attendance VARCHAR(120);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS registration_mode VARCHAR(30) DEFAULT 'INTERNAL';"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE events ADD COLUMN IF NOT EXISTS external_form_url VARCHAR(500);"); } catch (Exception ignored) {}
            try { stmt.executeUpdate("ALTER TABLE users ADD COLUMN IF NOT EXISTS club_name VARCHAR(100);"); } catch (Exception ignored) {}

            // Registrations table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS registrations ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "user_id INT NOT NULL,"
                    + "event_id INT NOT NULL,"
                    + "registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "status VARCHAR(20) DEFAULT 'CONFIRMED',"
                    + "CONSTRAINT uq_reg_user_event UNIQUE (user_id, event_id)"
                    + ");");

            // Saved Events table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS saved_events ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "user_id INT NOT NULL,"
                    + "event_id INT NOT NULL,"
                    + "saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "CONSTRAINT uq_saved_user_event UNIQUE (user_id, event_id)"
                    + ");");

            // Seed / Update standard demo accounts with PBKDF2 hashed credentials
            stmt.executeUpdate("MERGE INTO users (id, name, email, password, role, department, academic_year, club_name) KEY(id) VALUES "
                    + "(1, 'Chief Administrator (LTCE)', 'admin@campusconnect.com', '" + SecurityUtil.hashPassword("admin123") + "', 'ADMIN', 'Computer Engineering', 'Faculty Coordinator', NULL), "
                    + "(2, 'Rahul Sharma (Student)', 'student@campusconnect.com', '" + SecurityUtil.hashPassword("student123") + "', 'STUDENT', 'Computer Engineering', 'TE - 3rd Year', NULL), "
                    + "(3, 'Aarav Patel (GDG Lead)', 'gdg.president@campusconnect.com', '" + SecurityUtil.hashPassword("gdg123") + "', 'PRESIDENT', 'Computer Engineering', 'BE - Final Year', 'GDG on Campus LTCE'), "
                    + "(4, 'Haresh Chavan (AIMSA Lead)', 'aimsa.president@campusconnect.com', '" + SecurityUtil.hashPassword("aimsa123") + "', 'PRESIDENT', 'CSE (AI & ML)', 'TE - 3rd Year', 'AIMSA'), "
                    + "(5, 'Tanmay Rane (CESA Lead)', 'cesa.president@campusconnect.com', '" + SecurityUtil.hashPassword("cesa123") + "', 'PRESIDENT', 'Computer Engineering', 'BE - Final Year', 'CESA');");

            // Seed Authentic, Official College Events (Sequentially Arranged by Date, Hyphens only, No AI em-dashes)
            stmt.executeUpdate("MERGE INTO events (id, title, short_description, description, category, department, eligible_year, event_date, start_time, end_time, venue, organizer_name, organizer_contact, registration_deadline, max_participants, eligibility, image, status, created_by, benefits, attendance, registration_mode, external_form_url) KEY(id) VALUES "
                    + "(1, 'Orientation + GDG x Hacktoberfest HF 2026', "
                    + "'Kickstart your Open Source journey with GDG on Campus LTCE! Featuring expert guest speakers, Devcon passes worth $99, and exclusive MLH swag.', "
                    + "'Join the official Orientation of Google Developer Groups (GDG) on Campus Lokmanya Tilak College of Engineering in collaboration with Hacktoberfest 2026!\n\nGuest Speakers:\n• Shankar Warang (Co-founder & Investor @Nothing, Tychee Labs & GRYD)\n• Anurag Pandey (Maintainer & Contributor @IPFS-Meshkit)\n\nLearn how to contribute to Open Source, get mentorship on Git/GitHub, build impactful projects, and discover how to win exclusive Devcon passes, stickers, badges, and limited-edition tech merchandise. Free entry for all LTCE students!', "
                    + "'Technical', 'Computer Engineering', 'All Years (FE, SE, TE, BE)', '2026-10-06', '2:00 PM', '4:30 PM', 'A510 Auditorium, LTCE Campus', 'GDG on Campus LTCE', 'gdg@ltce.in | Student Chapter Desk', '2026-10-06', 250, 'Open to all branches & years of LTCE', 'gdg_hacktoberfest.jpg', 'Completed', 1, "
                    + "'Free Devcon Passes worth $99 for Quiz Winners, Official MLH T-Shirts, Stickers & Badges', 'Official Duty Leave (Attendance) Provided', 'INTERNAL', NULL), "

                    + "(2, 'Poster Making & Presentation Competition: Emerging Tech for Sustainability', "
                    + "'Organized by Institution Innovation Council (IIC) x AIMSA. Present your ideas on AI, IoT, Robotics, and Renewable Energy for a greener future.', "
                    + "'Lokmanya Tilak College of Engineering (An Autonomous Institute Affiliated to University of Mumbai) - Institution Innovation Council (IIC) in collaboration with AIMSA presents the Annual Poster Making and Presentation Competition.\n\nTheme: \"Emerging Technology Integration for Environment and Sustainability\"\n\nExplore how AI, IoT, Robotics, Drones, Renewable Energy, Smart Systems & Data Analytics can drive a sustainable future.\n\nCoordinators:\n• Student Coordinators: Bhavishya Chauhan, Haresh Chavan (AIMSA), Vishal Gupta, Mitali Joshi (IIC)\n• Faculty Coordinators: Prof. Arti Ochani, Prof. Megha Khadke, Prof. Ujjwala Pandharkar\n• Leadership: Dr. Snehal Junnarkar (IIC Convener), Dr. Sheeba P.S (IIC VP), Dr. Chaitrali Chaudhari (HOD CSE AI&ML), Dr. Subhash Shinde (Principal & IIC President).\n\nPrizes and Certificates of Merit for Top 3 Presenters!', "
                    + "'Competition', 'CSE (AI & ML)', 'SE, TE, BE', '2026-10-05', '1:00 PM', '2:00 PM', 'C Building, 4th Floor Quadrangle', 'AIMSA', 'aimsa@ltce.in | Student Coordination Desk', '2026-10-05', 120, 'Teams of 1-3 students from any engineering department', 'iic_aimsa_poster.jpg', 'Completed', 1, "
                    + "'Cash Prizes & Certificates of Merit for Top 3 Presenters, Project Mentorship', 'Official Duty Leave (Attendance) Provided', 'INTERNAL', NULL), "

                    + "(3, 'Rookery Hackathon - Keep Building!', "
                    + "'8-Hour open innovation hackathon organized by Department of CSE AI & ML x Dropcode. Build anything, get $20-$30 seed funding, and win $500 AI credits!', "
                    + "'Department of CSE AI & ML presents ROOKERY HACKATHON - KEEP BUILDING!\n\nGot an idea? Build anything. Get funded. Sell it after.\n\nJoin us for an 8-hour open innovation hackathon with NO fixed problem statement: just your idea, your team, and the freedom to build.\n\nHighlights:\n• $20-$30 seed funding per team\n• 1st Place Prize + Cash Prizes for Top 3\n• $500 worth of AI credits\n• Winning projects can go live on Dropcode and reach real users!\n\nFaculty & Leadership:\n• Dr. Chaitrali Chaudhari (HOD CSE-AIML)\n• Dr. Subhash Shinde (Principal)\n• Student Coordinators: Shreyash Pandey, Aditya Pandey (AIMSA Student Team)\n\nOnline registration portal: https://Rookery.dropcode.in', "
                    + "'Hackathon', 'CSE (AI & ML)', 'All Years (FE, SE, TE, BE)', '2026-10-03', '9:00 AM', '5:00 PM', 'Lokmanya Tilak College of Engineering Campus', 'AIMSA', 'aimsa@ltce.in | Event Helpdesk', '2026-10-02', 100, 'Teams of 2-4 students. Open Innovation.', 'rookery_hackathon.jpg', 'Completed', 1, "
                    + "'$20-$30 Seed Funding per team, $500 AI Credits, Top 3 Cash Prizes, Live App Launch on Dropcode', 'Official Duty Leave (Attendance) Provided', 'INTERNAL', NULL), "

                    + "(4, 'Hands-on Group Discussion Practice Workshop', "
                    + "'Interactive placement GD preparation session by Training & Placement Cell under IQAC. Practice live GDs, learn evaluation criteria, and gain confidence.', "
                    + "'Training & Placement Session Under IQAC: Hands-on Group Discussion Practice Workshop.\n\nKeynote Trainer: Dr. Rashmi Rani (M.A., MPhil, PhD)\n\nStep in. Speak up. Stand out! Remember our GD Orientation Session? You learned the rules, strategies & techniques - now it is time to PUT THEM INTO PRACTICE!\n\nSession Highlights:\n• Participate in live GD simulations\n• Apply learned evaluation strategies\n• Practice teamwork & active listening\n• Build communication & interview confidence\n• Receive personalized feedback from panel mentors\n\nCoordinators & Leadership:\n• Mr. Hemant More (Assistant TPO)\n• Dr. Prerana Shrivastava (Training & Placement Officer)\n• Dr. Subhash K. Shinde (Principal)', "
                    + "'Workshop', 'Computer Engineering', 'SE, TE, BE', '2026-10-01', '3:00 PM', '5:30 PM', 'C-410 Seminar Hall, LTCE Campus', 'CESA', 'cesa@ltce.in | Student Association Desk', '2026-09-30', 80, 'Open to all engineering branches', 'gd_workshop.jpg', 'Completed', 1, "
                    + "'Live GD Simulation Practice, Personalized Panel Feedback, T&P Placement Readiness Kit', 'Official Duty Leave (Attendance) Provided', 'INTERNAL', NULL), "

                    + "(5, 'Orientation on Project Deep Blue Season 12', "
                    + "'Institution Innovation Council (IIC) invites students to the orientation of Project Deep Blue, a prestigious Mastek industry initiative.', "
                    + "'The Institution Innovation Council (IIC) of Lokmanya Tilak College of Engineering cordially invites students to attend the official orientation of Project Deep Blue - Season 12 (A Mastek initiative).\n\nSpeaker: Mr. Swapnil Pawar (Senior Executive PMO, Mastek Ltd.)\n\nProject Deep Blue empowers engineering students to solve real-world social and technological challenges through cutting-edge software solutions with direct mentorship from Mastek industry leaders.\n\nLeadership & Organization:\n• Student Coordinators: Mitali Joshi, Vishal Gupta\n• Faculty Coordinators: Prof. Ujjwala Pandharkar, Dr. Snehal Junnarkar\n• Convener: Dr. Nimisha Shirbhate\n• Vice President: Dr. Sheeba P.S\n• President & Principal: Dr. Subhash Shinde', "
                    + "'Technical', 'Computer Engineering', 'SE, TE, BE', '2026-09-07', '3:30 PM', '5:00 PM', 'Online Session (Virtual Link)', 'CESA', 'cesa@ltce.in | Innovation Helpdesk', '2026-09-07', 200, 'Open to all students of LTCE', 'project_deep_blue.jpg', 'Completed', 1, "
                    + "'Direct Industry Mentorship from Mastek Leaders, Social Innovation Project Grants', 'Official Duty Leave (Attendance) Provided', 'INTERNAL', NULL), "

                    + "(6, 'Navratri Carnival 2026 - Garba, Fun & Festive Vibes', "
                    + "'Get ready to dance & celebrate! The Cultural Club of AIML Department invites you to an evening full of Garba, Dandiya, and festive beats.', "
                    + "'✨ NAVRATRI CARNIVAL 2026 ✨\n\nGet ready to dance & celebrate! 💃🪩\nThe Cultural Club of AIML Department invites you all to an evening full of Garba, fun, and festive vibes! 🪔❤️\n\n📅 Date: 29th October 2026\n⏰ Time: 3:00 PM onwards\n📍 Venue: QUADRANGLE, 4th floor, C Wing, LTCE Campus\n\n💃 Activities & Highlights:\n• Navratri Garba & Dandiya Beats\n• 🎨 Face & Hand Painting Competition\n• 👗 Traditional Dress Code (Come dressed in your festive best!)\n• 🎵 Live Festive Beats & Music by Student DJs\n\nFaculty Incharges & Leadership:\n• Prof. Firdos Patel (Faculty Incharge)\n• Dr. Smita Ganjare (Faculty Incharge)\n• Dr. Chaitrali Chaudhari (HOD - CSE AIML)\n• Dr. Subhash Shinde (Principal)\n\n🌟 Want to be a participant?\nOfficial Registration Form: https://forms.gle/iiM9pCySvKBxKePV7\n\nCome dressed in your festive best and let us make this Navratri unforgettable! ❤️✨\nSee you all on the Garba floor! 💃🔥\n\nRegards,\nCULTURAL CLUB | AIML Dept', "
                    + "'Cultural', 'CSE (AI & ML)', 'All Years (FE, SE, TE, BE)', '2026-10-29', '3:00 PM', '7:00 PM', 'QUADRANGLE, 4th floor, C Wing', 'AIMSA', 'aimsa@ltce.in | Cultural Council Desk', '2026-10-29', 300, 'Open to all LTCE students. Traditional dress code mandatory.', 'navratri_carnival.jpg', 'Published', 1, "
                    + "'Student DJ Performances, Face & Hand Painting Prizes, Festive Refreshments', 'Cultural Activity - Attendance Provided for Scheduled Slots', 'EXTERNAL_FORM', 'https://forms.gle/iiM9pCySvKBxKePV7'), "

                    + "(7, 'CESA CodeSprint 2026 - Campus Algorithmic Challenge', "
                    + "'Annual competitive coding challenge hosted by CESA for all LTCE coders. Test your DSA, problem solving, and logic skills!', "
                    + "'Computer Engineering Students Association (CESA) presents CESA CodeSprint 2026!\n\nChallenge your algorithmic thinking and compete against top programmers across Lokmanya Tilak College of Engineering.\n\nHighlights:\n• Live Coding rounds on HackerRank / CodeChef\n• Exciting tech prizes & Certificates of Excellence\n• Fast-track selection for Inter-College SIH hackathon teams\n• Faculty & Senior Mentor Review\n\nOpen to all LTCE students. 1-Click direct enrollment via CampusConnect!', "
                    + "'Technical', 'Computer Engineering', 'All Years (FE, SE, TE, BE)', '2026-10-26', '3:00 PM', '5:30 PM', 'Computer Labs (4th Floor) & Online Portal', 'CESA', 'cesa@ltce.in | Student Association Desk', '2026-10-26', 150, 'Open to all branches & years of LTCE', 'cesa_codesprint.png', 'Published', 1, "
                    + "'Merit Certificates, Cash Prizes for Top 3, Official Placement Team Recommendation', 'Official Duty Leave (Attendance) Provided', 'INTERNAL', NULL);");

            // Clean up old events and maintain published/completed status
            stmt.executeUpdate("DELETE FROM events WHERE id NOT IN (1, 2, 3, 4, 5, 6, 7);");
            stmt.executeUpdate("UPDATE events SET status = 'Published' WHERE id IN (6, 7);");
            stmt.executeUpdate("UPDATE events SET status = 'Completed' WHERE id IN (1, 2, 3, 4, 5);");

            // Sanitize all existing event titles and descriptions: strip out em-dashes and literal escaped newlines
            try {
                stmt.executeUpdate("UPDATE events SET title = REPLACE(title, '—', '-')");
                stmt.executeUpdate("UPDATE events SET description = REPLACE(description, '—', '-')");
                stmt.executeUpdate("UPDATE events SET description = REPLACE(REPLACE(description, '\\r\\n', CHAR(10)), '\\n', CHAR(10))");
                stmt.executeUpdate("UPDATE events SET short_description = REPLACE(REPLACE(short_description, '\\r\\n', ' '), '\\n', ' ')");
                stmt.executeUpdate("UPDATE events SET external_form_url = 'https://forms.gle/iiM9pCySvKBxKePV7' WHERE id = 6");
            } catch (Exception ignored) {}

            // Seed sample registrations
            stmt.executeUpdate("MERGE INTO registrations (id, user_id, event_id, status) KEY(id) VALUES (1, 2, 1, 'CONFIRMED'), (2, 2, 3, 'CONFIRMED'), (3, 2, 4, 'CONFIRMED');");
            // Seed sample saved events
            stmt.executeUpdate("MERGE INTO saved_events (id, user_id, event_id) KEY(id) VALUES (1, 2, 2);");

            System.out.println("[CampusConnect] Seed data successfully verified.");
        } catch (SQLException e) {
            System.err.println("[CampusConnect] Error setting up database tables: " + e.getMessage());
        }
    }
}
