package util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.*;

/**
 * ClubQuotaManager strictly regulates the maximum number of Presidents/Co-Leads
 * permissible per club chapter to prevent unauthorized accounts or slot inflation.
 */
public class ClubQuotaManager {

    // Quotas: Single-lead clubs (Max 1) vs Dual-lead chapters (Max 2)
    private static final Map<String, Integer> CLUB_QUOTAS = new HashMap<>();

    static {
        // Multi-lead chapters (CESA=2, AIMSA=2, GDG=3 Organizers, etc.)
        CLUB_QUOTAS.put("cesa", 2);
        CLUB_QUOTAS.put("aimsa", 2);
        CLUB_QUOTAS.put("gdg", 3);
        CLUB_QUOTAS.put("csiaiml", 2);
        CLUB_QUOTAS.put("csicesa", 2);
        CLUB_QUOTAS.put("csi", 2);
        CLUB_QUOTAS.put("technicalvidya", 2);
        CLUB_QUOTAS.put("techvidya", 2);

        // Single-lead chapters (Lead only = 1)
        CLUB_QUOTAS.put("dssa", 1);
        CLUB_QUOTAS.put("gfg", 1);
        CLUB_QUOTAS.put("ecell", 1);
        CLUB_QUOTAS.put("theenglishclub", 1);
        CLUB_QUOTAS.put("english", 1);
        CLUB_QUOTAS.put("iic", 1);
        CLUB_QUOTAS.put("aws", 1);
        CLUB_QUOTAS.put("tnp", 1);
    }

    public static String normalizeCode(String clubName) {
        if (clubName == null) return "";
        return clubName.toLowerCase().replaceAll("[^a-z0-9]", "");
    }

    public static int getMaxSlots(String clubName) {
        String code = normalizeCode(clubName);
        for (Map.Entry<String, Integer> entry : CLUB_QUOTAS.entrySet()) {
            if (code.contains(entry.getKey())) {
                return entry.getValue();
            }
        }
        return 1; // Default strict limit: 1 lead
    }

    public static boolean isDualSlotClub(String clubName) {
        return getMaxSlots(clubName) >= 2;
    }

    public static boolean matchesClub(String c1, String c2) {
        if (c1 == null || c2 == null) return false;
        String n1 = normalizeCode(c1);
        String n2 = normalizeCode(c2);
        return n1.equals(n2) || (n1.length() >= 3 && n2.contains(n1)) || (n2.length() >= 3 && n1.contains(n2));
    }

    /**
     * Checks if a new president can be appointed for the specified club and slot.
     */
    public static boolean canAssignSlot(String clubName, String slotType) {
        if (clubName == null || clubName.trim().isEmpty()) return false;
        String requestedSlot = (slotType != null && slotType.equalsIgnoreCase("CO_LEAD")) ? "CO_LEAD" : "LEAD";

        if (requestedSlot.equals("CO_LEAD") && !isDualSlotClub(clubName)) {
            return false; // Single-lead clubs do not permit co-leads
        }

        String sql = "SELECT club_name FROM users WHERE role = 'PRESIDENT' AND slot_type = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, requestedSlot);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String existingClub = rs.getString("club_name");
                    if (matchesClub(existingClub, clubName)) {
                        return false; // Slot already occupied
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("[ClubQuotaManager.canAssignSlot] " + e.getMessage());
        }
        return true;
    }

    /**
     * Returns the active president count currently registered in the database for this club.
     */
    public static int getActiveCount(String clubName) {
        if (clubName == null) return 0;
        int count = 0;
        String sql = "SELECT club_name FROM users WHERE role = 'PRESIDENT'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String existingClub = rs.getString("club_name");
                if (matchesClub(existingClub, clubName)) {
                    count++;
                }
            }
        } catch (Exception e) {
            System.err.println("[ClubQuotaManager.getActiveCount] " + e.getMessage());
        }
        return count;
    }
}
