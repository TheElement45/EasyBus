package com.easybus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.easybus.model.Admin;
import com.easybus.model.Passenger;
import com.easybus.util.DBConnection;
import com.easybus.util.PasswordUtil;

@WebServlet("/PassengerServlet")
public class PassengerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if ("logout".equals(action)) {
            String from = request.getParameter("from");
            HttpSession existingSession = request.getSession(false);
            if (existingSession != null) {
                existingSession.invalidate();
            }
            if ("admin".equals(from)) {
                response.sendRedirect("admin-login.jsp?loggedOut=1");
            } else {
                response.sendRedirect("index.jsp?loggedOut=1");
            }
            return;
        }

        HttpSession session = request.getSession();
        Passenger passenger = (Passenger) session.getAttribute("loggedPassenger");
        if (passenger == null) {
            session.setAttribute("returnUrl", "PassengerServlet");
            response.sendRedirect("index.jsp?auth=login&error=authRequired");
            return;
        }

        String sql = "SELECT Passenger_ID, Passenger_Name, Passenger_Email, Passenger_PhoneNum, Passenger_Password "
                   + "FROM passenger WHERE Passenger_ID = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, passenger.getPassengerId());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    passenger = mapPassenger(rs);
                    session.setAttribute("loggedPassenger", passenger);
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing session profile.");
        }

        request.setAttribute("passenger", passenger);
        request.getRequestDispatcher("/account-settings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("register".equals(action)) {
            handleRegister(request, response);
        } else if ("login".equals(action)) {
            handleLogin(request, response);
        } else if ("adminLogin".equals(action)) {
            handleAdminLogin(request, response);
        } else if ("updateProfile".equals(action)) {
            handleUpdateProfile(request, response);
        } else {
            response.sendRedirect("index.jsp");
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String fullName = trimOrEmpty(request.getParameter("fullName"));
        String email = trimOrEmpty(request.getParameter("email"));
        String phone = trimOrEmpty(request.getParameter("phone"));
        String password = trimOrEmpty(request.getParameter("password"));
        String confirmPassword = trimOrEmpty(request.getParameter("confirmPassword"));

        if (fullName.isEmpty() || email.isEmpty() || phone.isEmpty() || password.isEmpty()) {
            response.sendRedirect("index.jsp?auth=register&error=invalidInput");
            return;
        }
        if (password.length() < 6) {
            response.sendRedirect("index.jsp?auth=register&error=weakPassword");
            return;
        }
        if (!password.equals(confirmPassword)) {
            response.sendRedirect("index.jsp?auth=register&error=mismatch");
            return;
        }

        String checkEmailSql = "SELECT COUNT(*) FROM passenger WHERE LOWER(Passenger_Email) = LOWER(?)";
        String insertSql = "INSERT INTO passenger (Passenger_Name, Passenger_Email, Passenger_PhoneNum, Passenger_Password) "
                         + "VALUES (?, ?, ?, ?)";
        String hashedPassword = PasswordUtil.hash(password);

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement checkPs = conn.prepareStatement(checkEmailSql)) {
                checkPs.setString(1, email);
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("index.jsp?auth=register&error=duplicateEmail");
                        return;
                    }
                }
            }

            int generatedId = 1;
            try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, fullName);
                ps.setString(2, email);
                ps.setString(3, phone);
                ps.setString(4, hashedPassword);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        generatedId = keys.getInt(1);
                    }
                }
            }

            HttpSession existing = request.getSession(false);
            String returnUrl = existing != null ? consumeReturnUrl(existing, "returnUrl") : null;
            if (existing != null) {
                existing.invalidate();
            }
            HttpSession session = request.getSession(true);
            Passenger passenger = new Passenger(generatedId, fullName, email, phone, "");
            session.setAttribute("loggedPassenger", passenger);

            if (returnUrl != null) {
                response.sendRedirect(returnUrl);
            } else {
                response.sendRedirect("ScheduleServlet?view=passenger&registered=1");
            }
        } catch (SQLException e) {
            System.err.println("[EasyBus] PassengerServlet.handleRegister failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("index.jsp?auth=register&error=db");
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String email = trimOrEmpty(request.getParameter("email"));
        String password = trimOrEmpty(request.getParameter("password"));

        String sql = "SELECT Passenger_ID, Passenger_Name, Passenger_Email, Passenger_PhoneNum, Passenger_Password "
                   + "FROM passenger WHERE LOWER(Passenger_Email) = LOWER(?) LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String stored = rs.getString("Passenger_Password");
                    if (PasswordUtil.matches(password, stored)) {
                        HttpSession existing = request.getSession(false);
                        String returnUrl = existing != null ? consumeReturnUrl(existing, "returnUrl") : null;
                        if (existing != null) {
                            existing.invalidate();
                        }
                        HttpSession session = request.getSession(true);
                        Passenger passenger = mapPassenger(rs);
                        session.setAttribute("loggedPassenger", passenger);

                        if (returnUrl != null) {
                            response.sendRedirect(returnUrl);
                        } else {
                            response.sendRedirect("ScheduleServlet?view=passenger");
                        }
                        return;
                    }
                }
            }
            response.sendRedirect("index.jsp?auth=login&error=invalid");
        } catch (SQLException e) {
            System.err.println("[EasyBus] PassengerServlet.handleLogin failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("index.jsp?auth=login&error=db");
        }
    }

    private void handleAdminLogin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String username = trimOrEmpty(request.getParameter("username"));
        String password = trimOrEmpty(request.getParameter("password"));

        String sql = "SELECT Admin_ID, Admin_Username, Admin_Name, Admin_Email, Admin_Password "
                   + "FROM admin WHERE LOWER(Admin_Username) = LOWER(?) OR LOWER(Admin_Email) = LOWER(?) LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String stored = rs.getString("Admin_Password");
                    if (PasswordUtil.matches(password, stored)) {
                        HttpSession existing = request.getSession(false);
                        String adminReturnUrl = existing != null ? consumeReturnUrl(existing, "adminReturnUrl") : null;
                        if (existing != null) {
                            existing.invalidate();
                        }
                        HttpSession session = request.getSession(true);
                        Admin admin = new Admin(
                                rs.getInt("Admin_ID"),
                                rs.getString("Admin_Username"),
                                rs.getString("Admin_Name"),
                                rs.getString("Admin_Email"),
                                "");
                        session.setAttribute("loggedAdmin", admin);
                        response.sendRedirect(adminReturnUrl != null ? adminReturnUrl : "ScheduleServlet");
                        return;
                    }
                }
            }
            response.sendRedirect("admin-login.jsp?error=invalidAdmin");
        } catch (SQLException e) {
            System.err.println("[EasyBus] PassengerServlet.handleAdminLogin failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("admin-login.jsp?error=db");
        }
    }

    private void handleUpdateProfile(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        Passenger sessionPassenger = (Passenger) session.getAttribute("loggedPassenger");
        if (sessionPassenger == null) {
            session.setAttribute("returnUrl", "PassengerServlet");
            response.sendRedirect("index.jsp?auth=login&error=authRequired");
            return;
        }

        int passengerId = sessionPassenger.getPassengerId();
        String fullName = trimOrEmpty(request.getParameter("profileFullName"));
        String email = trimOrEmpty(request.getParameter("profileEmail"));
        String phone = trimOrEmpty(request.getParameter("profilePhone"));
        String currentPassword = trimOrEmpty(request.getParameter("currentPassword"));
        String newPassword = trimOrEmpty(request.getParameter("newPassword"));
        String confirmPassword = trimOrEmpty(request.getParameter("confirmPassword"));

        if (fullName.isEmpty() || email.isEmpty() || phone.isEmpty()) {
            response.sendRedirect("PassengerServlet?error=invalidInput");
            return;
        }

        boolean updatePassword = !newPassword.isEmpty() || !confirmPassword.isEmpty();
        if (updatePassword) {
            if (newPassword.length() < 6) {
                response.sendRedirect("PassengerServlet?error=weakPassword");
                return;
            }
            if (!newPassword.equals(confirmPassword)) {
                response.sendRedirect("PassengerServlet?error=mismatch");
                return;
            }
        }

        String dupEmailSql = "SELECT COUNT(*) FROM passenger WHERE LOWER(Passenger_Email) = LOWER(?) AND Passenger_ID <> ?";
        String checkSql = "SELECT Passenger_Password FROM passenger WHERE Passenger_ID = ?";
        String sql = updatePassword
                ? "UPDATE passenger SET Passenger_Name = ?, Passenger_Email = ?, Passenger_PhoneNum = ?, Passenger_Password = ? WHERE Passenger_ID = ?"
                : "UPDATE passenger SET Passenger_Name = ?, Passenger_Email = ?, Passenger_PhoneNum = ? WHERE Passenger_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement dupPs = conn.prepareStatement(dupEmailSql)) {
                dupPs.setString(1, email);
                dupPs.setInt(2, passengerId);
                try (ResultSet rs = dupPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("PassengerServlet?error=duplicateEmail");
                        return;
                    }
                }
            }

            String storedPassword = "";
            try (PreparedStatement checkPs = conn.prepareStatement(checkSql)) {
                checkPs.setInt(1, passengerId);
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next()) {
                        storedPassword = rs.getString("Passenger_Password");
                    }
                }
            }

            if (updatePassword && (currentPassword.isEmpty() || !PasswordUtil.matches(currentPassword, storedPassword))) {
                response.sendRedirect("PassengerServlet?error=wrongPassword");
                return;
            }

            String finalStoredPassword = updatePassword ? PasswordUtil.hash(newPassword) : storedPassword;
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, fullName);
                ps.setString(2, email);
                ps.setString(3, phone);
                if (updatePassword) {
                    ps.setString(4, finalStoredPassword);
                    ps.setInt(5, passengerId);
                } else {
                    ps.setInt(4, passengerId);
                }
                ps.executeUpdate();
            }

            Passenger updated = new Passenger(passengerId, fullName, email, phone, "");
            session.setAttribute("loggedPassenger", updated);

            response.sendRedirect("PassengerServlet?updated=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] PassengerServlet.handleUpdateProfile failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("PassengerServlet?error=db");
        }
    }

    private String consumeReturnUrl(HttpSession session, String attributeName) {
        Object raw = session.getAttribute(attributeName);
        session.removeAttribute(attributeName);
        if (raw instanceof String) {
            String url = ((String) raw).trim();
            if (!url.isEmpty()
                    && !url.startsWith("http://")
                    && !url.startsWith("https://")
                    && !url.startsWith("//")
                    && !url.contains("\\")
                    && !url.contains("\r")
                    && !url.contains("\n")) {
                return url;
            }
        }
        return null;
    }

    private Passenger mapPassenger(ResultSet rs) throws SQLException {
        return new Passenger(
                rs.getInt("Passenger_ID"),
                rs.getString("Passenger_Name"),
                rs.getString("Passenger_Email"),
                rs.getString("Passenger_PhoneNum"),
                "");
    }

    private String trimOrEmpty(String value) {
        return value == null ? "" : value.trim();
    }
}
