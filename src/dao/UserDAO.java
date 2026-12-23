package dao;

import model.User;
import util.DBConnection;
import util.SecurityUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * UserDAO handles authentication, role scoping, profile claiming,
 * and secure credential lifecycle operations.
 */
public class UserDAO {

    public static String resolveEmailAlias(String email) {
        if (email == null) return "";
        return email.trim().toLowerCase(java.util.Locale.ROOT);
    }

    /**
     * Authenticates a user by normalized email (plain equality for index usage) and PBKDF2 verification.
     */
    public User authenticate(String email, String password) {
        if (email == null || password == null) return null;

        String lookupEmail = resolveEmailAlias(email);
        String sql = "SELECT * FROM users WHERE email = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, lookupEmail);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("password");
                    boolean valid = SecurityUtil.verifyPassword(password, storedHash);

                    if (valid) {
                        if (SecurityUtil.needsPasswordUpgrade(storedHash)) {
                            upgradePassword(rs.getInt("id"), SecurityUtil.hashPassword(password));
                        }
                        return mapUserFromResultSet(rs);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.authenticate] " + e.getMessage());
        }
        return null;
    }

    private void upgradePassword(int userId, String newHash) {
        String sql = "UPDATE users SET password = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newHash);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[UserDAO.upgradePassword] " + e.getMessage());
        }
    }

    public boolean emailExists(String email) {
        if (email == null) return false;
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, resolveEmailAlias(email));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.emailExists] " + e.getMessage());
        }
        return false;
    }

    public boolean emailExistsExcludingUser(String email, int userId) {
        if (email == null) return false;
        String sql = "SELECT 1 FROM users WHERE email = ? AND id <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, resolveEmailAlias(email));
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.emailExistsExcludingUser] " + e.getMessage());
        }
        return false;
    }

    public boolean register(User user) {
        return registerWithVerification(user, null, null, user.isEmailVerified());
    }

    public boolean registerWithVerification(User user, String tokenHash, Timestamp expiresAt, boolean emailVerified) {
        String sql = "INSERT INTO users (name, email, password, role, department, academic_year, club_name, phone, prn, is_profile_claimed, slot_type, email_verified, verification_token_hash, verification_expires_at, session_version) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, user.getName());
            ps.setString(2, resolveEmailAlias(user.getEmail()));
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getRole() != null ? user.getRole() : "STUDENT");
            ps.setString(5, user.getDepartment());
            ps.setString(6, user.getYear());
            ps.setString(7, user.getClubName());
            ps.setString(8, user.getPhone());
            ps.setString(9, user.getPrn());
            ps.setBoolean(10, user.isProfileClaimed());
            ps.setString(11, user.getSlotType());
            ps.setBoolean(12, emailVerified);
            ps.setString(13, tokenHash);
            ps.setTimestamp(14, expiresAt);

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        user.setId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.register] " + e.getMessage());
        }
        return false;
    }

    /**
     * Verifies a student's email using a single-use SHA-256 hashed verification token.
     * Returns the verified userId if valid and unexpired, or null otherwise.
     */
    public Integer verifyEmailToken(String rawToken) {
        if (rawToken == null || rawToken.trim().isEmpty()) return null;
        String tokenHash = SecurityUtil.hashToken(rawToken.trim());
        String selectSql = "SELECT id, verification_expires_at FROM users WHERE verification_token_hash = ? AND email_verified = FALSE";
        String updateSql = "UPDATE users SET email_verified = TRUE, verification_token_hash = NULL, verification_expires_at = NULL WHERE id = ? AND email_verified = FALSE";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(selectSql)) {
            ps.setString(1, tokenHash);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int userId = rs.getInt("id");
                    Timestamp exp = rs.getTimestamp("verification_expires_at");
                    if (exp == null || exp.before(new Timestamp(System.currentTimeMillis()))) {
                        return null;
                    }
                    try (PreparedStatement upd = conn.prepareStatement(updateSql)) {
                        upd.setInt(1, userId);
                        if (upd.executeUpdate() == 1) {
                            return userId;
                        }
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.verifyEmailToken] " + e.getMessage());
        }
        return null;
    }

    public User getUserById(int userId) {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapUserFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.getUserById] " + e.getMessage());
        }
        return null;
    }

    public User getUserByEmail(String email) {
        if (email == null) return null;
        String lookupEmail = resolveEmailAlias(email);
        String sql = "SELECT * FROM users WHERE email = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, lookupEmail);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapUserFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.getUserByEmail] " + e.getMessage());
        }
        return null;
    }

    /**
     * Completes first-time president profile setup: updates real name, contact, PRN, and sets private password.
     */
    public boolean claimPresidentProfile(int userId, String name, String email, String phone, String prn, String hashedPassword) {
        String sql = "UPDATE users SET name = ?, email = ?, phone = ?, prn = ?, password = ?, is_profile_claimed = TRUE WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, email.trim().toLowerCase());
            ps.setString(3, phone);
            ps.setString(4, prn);
            ps.setString(5, hashedPassword);
            ps.setInt(6, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.claimPresidentProfile] " + e.getMessage());
            return false;
        }
    }

    public boolean updatePassword(int userId, String hashedPassword) {
        String sql = "UPDATE users SET password = ?, must_reset_password = FALSE, session_version = session_version + 1 WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, hashedPassword);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.updatePassword] " + e.getMessage());
            return false;
        }
    }

    public int getSessionVersion(int userId) {
        String sql = "SELECT session_version FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.getSessionVersion] " + e.getMessage());
        }
        return -1;
    }

    public boolean demoteToStudent(int userId) {
        String sql = "UPDATE users SET role = 'STUDENT', club_name = NULL, slot_type = NULL WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.demoteToStudent] " + e.getMessage());
            return false;
        }
    }

    /**
     * Appoints or promotes a student to Club President / Co-Lead.
     */
    public boolean assignPresidentRole(String name, String email, String phone, String prn, String dept, String year, String clubName, String slotType, String hashedPassword) {
        // If user already exists by email, promote them
        User existing = getUserByEmail(email);
        if (existing != null) {
            String sql = "UPDATE users SET name = ?, phone = ?, prn = ?, department = ?, academic_year = ?, role = 'PRESIDENT', club_name = ?, slot_type = ?, is_profile_claimed = TRUE WHERE id = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, name);
                ps.setString(2, phone);
                ps.setString(3, prn);
                ps.setString(4, dept);
                ps.setString(5, year);
                ps.setString(6, clubName);
                ps.setString(7, slotType);
                ps.setInt(8, existing.getId());
                return ps.executeUpdate() > 0;
            } catch (SQLException e) {
                System.err.println("[UserDAO.assignPresidentRole (update)] " + e.getMessage());
                return false;
            }
        } else {
            // Create fresh account
            User newUser = new User();
            newUser.setName(name);
            newUser.setEmail(email);
            newUser.setPhone(phone);
            newUser.setPrn(prn);
            newUser.setDepartment(dept);
            newUser.setYear(year);
            newUser.setRole("PRESIDENT");
            newUser.setClubName(clubName);
            newUser.setSlotType(slotType);
            newUser.setPassword(hashedPassword);
            newUser.setProfileClaimed(false); // New successor can still customize on first login
            return register(newUser);
        }
    }

    public boolean updateProfile(int userId, String name, String department, String year) {
        String sql = "UPDATE users SET name = ?, department = ?, academic_year = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, department);
            ps.setString(3, year);
            ps.setInt(4, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.updateProfile] " + e.getMessage());
            return false;
        }
    }

    /**
     * Saves a 6-digit OTP code with strict expiration timestamp.
     */
    public boolean savePasswordResetOtp(int userId, String otpCode, int expiryMinutes) {
        // Invalidate older unused OTPs for this user first
        String invalidateSql = "UPDATE password_resets SET is_used = TRUE WHERE user_id = ? AND is_used = FALSE";
        String insertSql = "INSERT INTO password_resets (user_id, otp_code, expires_at, is_used) VALUES (?, ?, ?, FALSE)";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement psInv = conn.prepareStatement(invalidateSql)) {
                psInv.setInt(1, userId);
                psInv.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                Timestamp expiresAt = new Timestamp(System.currentTimeMillis() + (long) expiryMinutes * 60 * 1000);
                ps.setInt(1, userId);
                ps.setString(2, SecurityUtil.hashOtp(otpCode));
                ps.setTimestamp(3, expiresAt);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.savePasswordResetOtp] " + e.getMessage());
            return false;
        }
    }

    /**
     * Verifies hashed OTP code for user email and atomically marks it single-use.
     * Returns userId if valid and unexpired, null otherwise.
     */
    public Integer verifyResetOtp(String email, String otpCode) {
        if (email == null || otpCode == null) return null;
        String sql = "SELECT pr.id as reset_id, pr.user_id, pr.otp_code, pr.expires_at, pr.attempts "
                   + "FROM password_resets pr JOIN users u ON pr.user_id = u.id "
                   + "WHERE u.email = ? AND pr.is_used = FALSE ORDER BY pr.id DESC LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, resolveEmailAlias(email));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int resetId = rs.getInt("reset_id");
                    int userId = rs.getInt("user_id");
                    String storedOtpHash = rs.getString("otp_code");
                    Timestamp expiresAt = rs.getTimestamp("expires_at");
                    int attempts = rs.getInt("attempts");

                    // Check expiration
                    if (expiresAt.before(new Timestamp(System.currentTimeMillis()))) {
                        return null; // Expired
                    }

                    // Max 5 attempts protection
                    if (attempts >= 5) {
                        return null; // Brute force blocked
                    }

                    if (SecurityUtil.verifyOtpHash(otpCode.trim(), storedOtpHash)) {
                        // Atomically consume OTP so it is strictly single-use
                        String consumeSql = "UPDATE password_resets SET is_used = TRUE WHERE id = ? AND is_used = FALSE";
                        try (PreparedStatement psConsume = conn.prepareStatement(consumeSql)) {
                            psConsume.setInt(1, resetId);
                            if (psConsume.executeUpdate() == 1) {
                                return userId;
                            }
                        }
                    } else {
                        // Increment failed attempt counter
                        String incSql = "UPDATE password_resets SET attempts = attempts + 1 WHERE id = ?";
                        try (PreparedStatement psInc = conn.prepareStatement(incSql)) {
                            psInc.setInt(1, resetId);
                            psInc.executeUpdate();
                        }
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.verifyResetOtp] " + e.getMessage());
        }
        return null;
    }

    public void markResetOtpUsed(int userId) {
        String sql = "UPDATE password_resets SET is_used = TRUE WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[UserDAO.markResetOtpUsed] " + e.getMessage());
        }
    }

    public List<User> getPresidentsByClub(String clubName) {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role = 'PRESIDENT' AND LOWER(club_name) LIKE ? ORDER BY slot_type ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + clubName.trim().toLowerCase() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapUserFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.getPresidentsByClub] " + e.getMessage());
        }
        return list;
    }

    private User mapUserFromResultSet(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setName(rs.getString("name"));
        user.setEmail(rs.getString("email"));
        user.setPassword(rs.getString("password"));
        user.setRole(rs.getString("role"));
        user.setDepartment(rs.getString("department"));
        user.setYear(rs.getString("academic_year"));
        user.setClubName(rs.getString("club_name"));
        try { user.setDivision(rs.getString("division")); } catch (Exception ignored) {}
        try { user.setProfilePicture(rs.getString("profile_picture")); } catch (Exception ignored) {}
        try { user.setPhone(rs.getString("phone")); } catch (Exception ignored) {}
        try { user.setPrn(rs.getString("prn")); } catch (Exception ignored) {}
        try { user.setProfileClaimed(rs.getBoolean("is_profile_claimed")); } catch (Exception ignored) {}
        try { user.setSlotType(rs.getString("slot_type")); } catch (Exception ignored) {}
        try { user.setEmailVerified(rs.getBoolean("email_verified")); } catch (Exception ignored) {}
        try { user.setSessionVersion(rs.getInt("session_version")); } catch (Exception ignored) {}
        try { user.setMustResetPassword(rs.getBoolean("must_reset_password")); } catch (Exception ignored) {}
        try { user.setCreatedAt(rs.getTimestamp("created_at")); } catch (Exception ignored) {}
        return user;
    }

    public List<User> getAllFacultyCoordinators() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role = 'ADMIN' OR slot_type LIKE '%FACULTY%' ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapUserFromResultSet(rs));
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.getAllFacultyCoordinators] " + e.getMessage());
        }
        return list;
    }

    public boolean createFacultyCoordinator(String name, String email, String phone, String department, String designation, String clubName, String password) {
        if (email == null || email.trim().isEmpty() || name == null || name.trim().isEmpty()) return false;
        String normalizedEmail = email.trim().toLowerCase();
        User existing = getUserByEmail(normalizedEmail);
        String hashedPassword = (password != null && !password.trim().isEmpty()) 
                ? SecurityUtil.hashPassword(password.trim()) 
                : SecurityUtil.hashPassword("Welcome@LTCE2026");
        String desig = (designation != null && !designation.trim().isEmpty()) ? designation.trim() : "Faculty Coordinator";
        String dept = (department != null && !department.trim().isEmpty()) ? department.trim() : "Faculty Administration";
        String assignedClub = (clubName != null && !clubName.trim().isEmpty() && !"ALL".equalsIgnoreCase(clubName)) ? clubName.trim() : null;

        if (existing != null) {
            String sql = "UPDATE users SET name = ?, phone = ?, department = ?, academic_year = ?, role = 'ADMIN', slot_type = 'FACULTY_COORDINATOR', club_name = ?, password = ?, is_profile_claimed = TRUE WHERE id = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, name.trim());
                ps.setString(2, phone != null ? phone.trim() : "");
                ps.setString(3, dept);
                ps.setString(4, desig);
                ps.setString(5, assignedClub);
                ps.setString(6, hashedPassword);
                ps.setInt(7, existing.getId());
                return ps.executeUpdate() > 0;
            } catch (SQLException e) {
                System.err.println("[UserDAO.createFacultyCoordinator (update)] " + e.getMessage());
                return false;
            }
        } else {
            String sql = "INSERT INTO users (name, email, password, role, department, academic_year, club_name, phone, slot_type, is_profile_claimed) "
                       + "VALUES (?, ?, ?, 'ADMIN', ?, ?, ?, ?, 'FACULTY_COORDINATOR', TRUE)";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, name.trim());
                ps.setString(2, normalizedEmail);
                ps.setString(3, hashedPassword);
                ps.setString(4, dept);
                ps.setString(5, desig);
                ps.setString(6, assignedClub);
                ps.setString(7, phone != null ? phone.trim() : "");
                return ps.executeUpdate() > 0;
            } catch (SQLException e) {
                System.err.println("[UserDAO.createFacultyCoordinator (insert)] " + e.getMessage());
                return false;
            }
        }
    }

    public boolean removeFacultyCoordinator(int userId, int requestingAdminId) {
        if (userId <= 0 || userId == requestingAdminId) return false;
        User target = getUserById(userId);
        if (target == null || ("admin.ltce@gmail.com".equalsIgnoreCase(target.getEmail()) || "admin@campusconnect.com".equalsIgnoreCase(target.getEmail()))) {
            return false; // Root super admin cannot be revoked
        }
        String sql = "UPDATE users SET role = 'STUDENT', slot_type = NULL, club_name = NULL WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.removeFacultyCoordinator] " + e.getMessage());
            return false;
        }
    }

    public static String hashPassword(String password) {
        if (password == null || password.isEmpty()) return "";
        return SecurityUtil.hashPassword(password);
    }

    public boolean updateUserProfile(int userId, String name, String phone, String department, String academicYear, String division, String prn, String profilePicture) {
        StringBuilder sql = new StringBuilder("UPDATE users SET name = ?, phone = ?, department = ?, academic_year = ?, division = ?, prn = ?");
        boolean updatePic = (profilePicture != null);
        if (updatePic) {
            sql.append(", profile_picture = ?");
        }
        sql.append(" WHERE id = ?");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setString(1, (name != null) ? name.trim() : "");
            ps.setString(2, (phone != null) ? phone.trim() : "");
            ps.setString(3, (department != null) ? department.trim() : "");
            ps.setString(4, (academicYear != null) ? academicYear.trim() : "");
            ps.setString(5, (division != null && !division.trim().isEmpty()) ? division.trim().toUpperCase() : null);
            ps.setString(6, (prn != null) ? prn.trim() : "");
            int idx = 7;
            if (updatePic) {
                ps.setString(idx++, profilePicture.trim().isEmpty() ? null : profilePicture.trim());
            }
            ps.setInt(idx, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.updateUserProfile] " + e.getMessage());
            return false;
        }
    }

    public boolean updateProfilePicture(int userId, String profilePicture) {
        String sql = "UPDATE users SET profile_picture = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, (profilePicture != null && !profilePicture.trim().isEmpty()) ? profilePicture.trim() : null);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.updateProfilePicture] " + e.getMessage());
            return false;
        }
    }

    public boolean changeUserPassword(int userId, String currentPassword, String newPassword) {
        if (currentPassword == null || newPassword == null || newPassword.length() < 8) {
            return false;
        }
        User user = getUserById(userId);
        if (user == null) return false;
        if (!SecurityUtil.verifyPassword(currentPassword, user.getPassword())) {
            return false;
        }
        String newHash = SecurityUtil.hashPassword(newPassword);
        String sql = "UPDATE users SET password = ?, must_reset_password = FALSE, session_version = session_version + 1 WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newHash);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[UserDAO.changeUserPassword] " + e.getMessage());
            return false;
        }
    }

    public int countRecentUploads(int userId, int hours) {
        String sql = "SELECT COUNT(*) FROM user_uploads WHERE user_id = ? AND created_at >= ?";
        Timestamp cutoff = new Timestamp(System.currentTimeMillis() - hours * 3600L * 1000L);
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setTimestamp(2, cutoff);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.countRecentUploads] " + e.getMessage());
        }
        return 0;
    }

    public void recordUpload(int userId, String storageKey, long sizeBytes) {
        String sql = "INSERT INTO user_uploads (user_id, storage_key, size_bytes) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, storageKey);
            ps.setLong(3, sizeBytes);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[UserDAO.recordUpload] " + e.getMessage());
        }
    }

}
