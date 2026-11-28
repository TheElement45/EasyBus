package com.easybus.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * SHA-256 password hashing and verification helper for EasyBus accounts.
 */
public final class PasswordUtil {

    private PasswordUtil() {
    }

    /**
     * Returns the lowercase 64-character SHA-256 hex digest of the given input.
     */
    public static String hash(String raw) {
        if (raw == null) {
            return "";
        }
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(raw.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(digest.length * 2);
            for (byte b : digest) {
                hex.append(String.format("%02x", b & 0xff));
            }
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 algorithm unavailable", e);
        }
    }

    /**
     * Verifies a plaintext password against a stored SHA-256 hex digest (with legacy plaintext fallback).
     */
    public static boolean matches(String raw, String stored) {
        if (raw == null || stored == null) {
            return false;
        }
        if (stored.matches("^[0-9a-fA-F]{64}$")) {
            return hash(raw).equalsIgnoreCase(stored);
        }
        return raw.equals(stored);
    }
}
