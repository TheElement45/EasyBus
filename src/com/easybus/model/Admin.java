package com.easybus.model;

public class Admin {
    private int adminId;
    private String adminUsername;
    private String adminName;
    private String adminEmail;
    private String adminPassword;

    public Admin() {
    }

    public Admin(int adminId, String adminUsername, String adminName,
                 String adminEmail, String adminPassword) {
        this.adminId = adminId;
        this.adminUsername = adminUsername;
        this.adminName = adminName;
        this.adminEmail = adminEmail;
        this.adminPassword = adminPassword;
    }

    public int getAdminId() {
        return adminId;
    }

    public void setAdminId(int adminId) {
        this.adminId = adminId;
    }

    public String getAdminUsername() {
        return adminUsername;
    }

    public void setAdminUsername(String adminUsername) {
        this.adminUsername = adminUsername;
    }

    public String getAdminName() {
        return adminName;
    }

    public void setAdminName(String adminName) {
        this.adminName = adminName;
    }

    public String getAdminEmail() {
        return adminEmail;
    }

    public void setAdminEmail(String adminEmail) {
        this.adminEmail = adminEmail;
    }

    public String getAdminPassword() {
        return adminPassword;
    }

    public void setAdminPassword(String adminPassword) {
        this.adminPassword = adminPassword;
    }

    @Override
    public String toString() {
        return "Admin [adminId=" + adminId
                + ", adminUsername=" + adminUsername
                + ", adminName=" + adminName
                + ", adminEmail=" + adminEmail + "]";
    }
}
