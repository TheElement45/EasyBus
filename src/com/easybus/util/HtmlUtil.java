package com.easybus.util;

/**
 * Shared HTML escaping and display formatting helpers for JSP views and includes.
 */
public final class HtmlUtil {

    private HtmlUtil() {
    }

    /**
     * Escapes HTML special characters to prevent XSS in JSP output and attributes.
     */
    public static String esc(String val) {
        if (val == null) {
            return "";
        }
        return val.replace("&", "&amp;")
                  .replace("<", "&lt;")
                  .replace(">", "&gt;")
                  .replace("\"", "&quot;")
                  .replace("'", "&#39;");
    }

    /**
     * Formats a 24-hour SQL TIME string (HH:mm:ss) as 12-hour AM/PM time.
     */
    public static String formatTime(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return "-";
        }
        String[] parts = raw.trim().split(":");
        if (parts.length < 2) {
            return raw;
        }
        try {
            int hour = Integer.parseInt(parts[0]);
            int min = Integer.parseInt(parts[1]);
            String ampm = (hour >= 12) ? "PM" : "AM";
            int hour12 = hour % 12;
            if (hour12 == 0) {
                hour12 = 12;
            }
            return String.format("%02d:%02d %s", hour12, min, ampm);
        } catch (NumberFormatException e) {
            return raw;
        }
    }
}
