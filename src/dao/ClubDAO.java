package dao;

import model.ClubProfile;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * ClubDAO provides persistence and querying for club profiles,
 * including official websites, social handles, and verification statuses.
 */
public class ClubDAO {

    /**
     * Retrieves all club profiles mapped by both canonical name and normalized lookup key.
     */
    public Map<String, ClubProfile> getAllClubProfilesMap() {
        Map<String, ClubProfile> map = new HashMap<>();
        String sql = "SELECT id, club_name, display_name, website_url, instagram_url, linkedin_url, twitter_url, github_url, discord_url, description, tags, updated_at, updated_by FROM club_profiles";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                ClubProfile cp = mapRow(rs);
                if (cp.getClubName() != null) {
                    map.put(cp.getClubName(), cp);
                    map.put(cp.getClubName().toLowerCase(), cp);
                    map.put(ClubProfile.normalizeKey(cp.getClubName()), cp);
                }
            }
        } catch (SQLException e) {
            System.err.println("[ClubDAO.getAllClubProfilesMap] " + e.getMessage());
        }
        return map;
    }

    /**
     * Retrieves a list of all distinct club profiles.
     */
    public List<ClubProfile> getAllClubProfiles() {
        List<ClubProfile> list = new ArrayList<>();
        String sql = "SELECT id, club_name, display_name, website_url, instagram_url, linkedin_url, twitter_url, github_url, discord_url, description, tags, updated_at, updated_by FROM club_profiles ORDER BY id ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ClubDAO.getAllClubProfiles] " + e.getMessage());
        }
        return list;
    }

    /**
     * Finds a club profile by name or normalized key.
     */
    public ClubProfile getClubProfile(String clubName) {
        if (clubName == null || clubName.trim().isEmpty()) return null;
        String normalized = ClubProfile.normalizeKey(clubName);

        String sql = "SELECT id, club_name, display_name, website_url, instagram_url, linkedin_url, twitter_url, github_url, discord_url, description, tags, updated_at, updated_by FROM club_profiles WHERE LOWER(club_name) = LOWER(?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, clubName.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[ClubDAO.getClubProfile] " + e.getMessage());
        }

        // Fallback: search all and match by normalized key
        Map<String, ClubProfile> all = getAllClubProfilesMap();
        return all.get(normalized);
    }

    /**
     * Upserts (inserts or updates) a club profile.
     */
    public boolean saveOrUpdateProfile(ClubProfile profile, int updatedBy) {
        if (profile == null || profile.getClubName() == null || profile.getClubName().trim().isEmpty()) {
            return false;
        }

        String checkSql = "SELECT id FROM club_profiles WHERE LOWER(club_name) = LOWER(?)";
        String updateSql = "UPDATE club_profiles SET display_name=?, website_url=?, instagram_url=?, linkedin_url=?, twitter_url=?, github_url=?, discord_url=?, description=?, tags=?, updated_at=CURRENT_TIMESTAMP, updated_by=? WHERE id=?";
        String insertSql = "INSERT INTO club_profiles (club_name, display_name, website_url, instagram_url, linkedin_url, twitter_url, github_url, discord_url, description, tags, updated_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            Integer existingId = null;
            try (PreparedStatement checkPs = conn.prepareStatement(checkSql)) {
                checkPs.setString(1, profile.getClubName().trim());
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next()) {
                        existingId = rs.getInt("id");
                    }
                }
            }

            // Also check by normalized key if not matched directly
            if (existingId == null) {
                ClubProfile existing = getClubProfile(profile.getClubName());
                if (existing != null && existing.getId() > 0) {
                    existingId = existing.getId();
                }
            }

            if (existingId != null) {
                try (PreparedStatement updatePs = conn.prepareStatement(updateSql)) {
                    updatePs.setString(1, profile.getDisplayName());
                    updatePs.setString(2, profile.getWebsiteUrl());
                    updatePs.setString(3, profile.getInstagramUrl());
                    updatePs.setString(4, profile.getLinkedinUrl());
                    updatePs.setString(5, profile.getTwitterUrl());
                    updatePs.setString(6, profile.getGithubUrl());
                    updatePs.setString(7, profile.getDiscordUrl());
                    updatePs.setString(8, profile.getDescription());
                    updatePs.setString(9, profile.getTags());
                    updatePs.setInt(10, updatedBy);
                    updatePs.setInt(11, existingId);
                    return updatePs.executeUpdate() > 0;
                }
            } else {
                try (PreparedStatement insertPs = conn.prepareStatement(insertSql)) {
                    insertPs.setString(1, profile.getClubName().trim());
                    insertPs.setString(2, profile.getDisplayName());
                    insertPs.setString(3, profile.getWebsiteUrl());
                    insertPs.setString(4, profile.getInstagramUrl());
                    insertPs.setString(5, profile.getLinkedinUrl());
                    insertPs.setString(6, profile.getTwitterUrl());
                    insertPs.setString(7, profile.getGithubUrl());
                    insertPs.setString(8, profile.getDiscordUrl());
                    insertPs.setString(9, profile.getDescription());
                    insertPs.setString(10, profile.getTags());
                    insertPs.setInt(11, updatedBy);
                    return insertPs.executeUpdate() > 0;
                }
            }
        } catch (SQLException e) {
            System.err.println("[ClubDAO.saveOrUpdateProfile] " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private ClubProfile mapRow(ResultSet rs) throws SQLException {
        ClubProfile cp = new ClubProfile();
        cp.setId(rs.getInt("id"));
        cp.setClubName(rs.getString("club_name"));
        cp.setDisplayName(rs.getString("display_name"));
        cp.setWebsiteUrl(rs.getString("website_url"));
        cp.setInstagramUrl(rs.getString("instagram_url"));
        cp.setLinkedinUrl(rs.getString("linkedin_url"));
        cp.setTwitterUrl(rs.getString("twitter_url"));
        cp.setGithubUrl(rs.getString("github_url"));
        cp.setDiscordUrl(rs.getString("discord_url"));
        try {
            cp.setDescription(rs.getString("description"));
            cp.setTags(rs.getString("tags"));
        } catch (Exception ignored) {}
        try {
            cp.setUpdatedAt(rs.getTimestamp("updated_at"));
            cp.setUpdatedBy(rs.getInt("updated_by"));
        } catch (Exception ignored) {}
        return cp;
    }
}
