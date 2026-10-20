package model;

import java.sql.Timestamp;

/**
 * ClubProfile represents the public and administrative web presence
 * of a campus club (Official Website, Instagram, LinkedIn, Twitter/X, GitHub, Discord).
 */
public class ClubProfile {
    private int id;
    private String clubName;       // Canonical name (e.g., 'GDG on Campus LTCE', 'CSI')
    private String displayName;    // Rich title (e.g., 'CSI LTCE Chapter')
    private String websiteUrl;     // Official portal link
    private String instagramUrl;   // Instagram profile link
    private String linkedinUrl;    // LinkedIn organization link
    private String twitterUrl;     // X / Twitter link
    private String githubUrl;      // GitHub organization link
    private String discordUrl;     // Discord community invite link
    private String description;    // Official club description / mission
    private String tags;           // Focus tags / key areas (comma-separated)
    private Timestamp updatedAt;
    private int updatedBy;

    public ClubProfile() {}

    public ClubProfile(String clubName, String displayName, String websiteUrl, String instagramUrl, String linkedinUrl, String twitterUrl) {
        this.clubName = clubName;
        this.displayName = displayName;
        this.websiteUrl = websiteUrl;
        this.instagramUrl = instagramUrl;
        this.linkedinUrl = linkedinUrl;
        this.twitterUrl = twitterUrl;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getClubName() { return clubName; }
    public void setClubName(String clubName) { this.clubName = clubName; }

    public String getDisplayName() { return (displayName != null && !displayName.trim().isEmpty()) ? displayName : clubName; }
    public void setDisplayName(String displayName) { this.displayName = displayName; }

    public String getWebsiteUrl() { return websiteUrl; }
    public void setWebsiteUrl(String websiteUrl) { this.websiteUrl = sanitizeUrl(websiteUrl); }

    public String getInstagramUrl() { return instagramUrl; }
    public void setInstagramUrl(String instagramUrl) { this.instagramUrl = sanitizeUrl(instagramUrl); }

    public String getLinkedinUrl() { return linkedinUrl; }
    public void setLinkedinUrl(String linkedinUrl) { this.linkedinUrl = sanitizeUrl(linkedinUrl); }

    public String getTwitterUrl() { return twitterUrl; }
    public void setTwitterUrl(String twitterUrl) { this.twitterUrl = sanitizeUrl(twitterUrl); }

    public String getGithubUrl() { return githubUrl; }
    public void setGithubUrl(String githubUrl) { this.githubUrl = sanitizeUrl(githubUrl); }

    public String getDiscordUrl() { return discordUrl; }
    public void setDiscordUrl(String discordUrl) { this.discordUrl = sanitizeUrl(discordUrl); }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getTags() { return tags; }
    public void setTags(String tags) { this.tags = tags; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public int getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(int updatedBy) { this.updatedBy = updatedBy; }

    public boolean hasWebsite() { return isNonEmpty(websiteUrl); }
    public boolean hasInstagram() { return isNonEmpty(instagramUrl); }
    public boolean hasLinkedin() { return isNonEmpty(linkedinUrl); }
    public boolean hasTwitter() { return isNonEmpty(twitterUrl); }
    public boolean hasGithub() { return isNonEmpty(githubUrl); }
    public boolean hasDiscord() { return isNonEmpty(discordUrl); }

    public boolean hasAnyLinks() {
        return hasWebsite() || hasInstagram() || hasLinkedin() || hasTwitter() || hasGithub() || hasDiscord();
    }

    private boolean isNonEmpty(String str) {
        return str != null && !str.trim().isEmpty();
    }

    private String sanitizeUrl(String url) {
        if (url == null) return null;
        String trimmed = url.trim();
        if (trimmed.isEmpty()) return null;
        if (!trimmed.startsWith("http://") && !trimmed.startsWith("https://")) {
            return "https://" + trimmed;
        }
        return trimmed;
    }

    /**
     * Normalizes a raw string club name to a standard lookup key
     */
    public static String normalizeKey(String raw) {
        if (raw == null) return "";
        String lower = raw.trim().toLowerCase();
        if (lower.contains("csi")) return "csi";
        if (lower.contains("aimsa")) return "aimsa";
        if (lower.contains("dssa") || lower.contains("data science")) return "dssa";
        if (lower.contains("vidya")) return "technical vidya";
        if (lower.contains("english")) return "the english club";
        if (lower.contains("gdg")) return "gdg";
        if (lower.contains("gfg") || lower.contains("geeksforgeeks")) return "gfg";
        if (lower.contains("cesa")) return "cesa";
        if (lower.contains("aws")) return "aws";
        if (lower.contains("ecell") || lower.contains("e-cell")) return "ecell";
        if (lower.contains("iic")) return "iic";
        if (lower.contains("placement") || lower.contains("tnp") || lower.contains("t&p")) return "tnp";
        return lower.replaceAll("[^a-z0-9]", "");
    }
}
