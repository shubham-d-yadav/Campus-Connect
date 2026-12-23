package util;

import java.time.Instant;
import java.util.Map;

/**
 * Structured JSON logger for production observability (log aggregation friendly, zero secrets).
 */
public final class AppLogger {

    private AppLogger() {}

    public static void info(String event, String message) {
        log("INFO", event, message, null);
    }

    public static void warn(String event, String message) {
        log("WARN", event, message, null);
    }

    public static void error(String event, String message) {
        log("ERROR", event, message, null);
    }

    public static void log(String level, String event, String message, Map<String, Object> fields) {
        StringBuilder sb = new StringBuilder(160);
        sb.append("{\"ts\":\"").append(Instant.now().toString()).append("\"");
        sb.append(",\"level\":\"").append(escape(level)).append("\"");
        sb.append(",\"event\":\"").append(escape(event)).append("\"");
        sb.append(",\"message\":\"").append(escape(message)).append("\"");
        if (fields != null) {
            for (Map.Entry<String, Object> e : fields.entrySet()) {
                sb.append(",\"").append(escape(e.getKey())).append("\":");
                Object v = e.getValue();
                if (v == null) {
                    sb.append("null");
                } else if (v instanceof Number || v instanceof Boolean) {
                    sb.append(v.toString());
                } else {
                    sb.append("\"").append(escape(String.valueOf(v))).append("\"");
                }
            }
        }
        sb.append("}");
        if ("ERROR".equalsIgnoreCase(level)) {
            System.err.println(sb.toString());
        } else {
            System.out.println(sb.toString());
        }
    }

    private static String escape(String s) {
        if (s == null) return "";
        StringBuilder out = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"': out.append("\\\""); break;
                case '\\': out.append("\\\\"); break;
                case '\n': out.append("\\n"); break;
                case '\r': out.append("\\r"); break;
                case '\t': out.append("\\t"); break;
                default:
                    if (c < 0x20) {
                        out.append(String.format("\\u%04x", (int) c));
                    } else {
                        out.append(c);
                    }
            }
        }
        return out.toString();
    }
}
