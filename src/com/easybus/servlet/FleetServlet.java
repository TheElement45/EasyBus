package com.easybus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.easybus.model.Bus;
import com.easybus.model.Driver;
import com.easybus.util.DBConnection;

@WebServlet("/FleetServlet")
public class FleetServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int VIP_COACH_SEATS = 22;
    private static final String[] DEFAULT_VIP_SEATS = {
            "1A", "1B", "1C",
            "2A", "2B", "2C",
            "3A", "3B", "3C",
            "4A", "4B", "4C",
            "5A", "5B", "5C",
            "6A", "6B", "6C",
            "7A", "7B", "7C", "7D"
    };

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        if (session.getAttribute("loggedAdmin") == null) {
            redirectToAdminLogin(request, response);
            return;
        }

        List<Bus> busList = new ArrayList<>();
        List<Driver> driverList = new ArrayList<>();
        Map<Integer, Driver> busDriverMap = new HashMap<>();
        Map<Integer, Integer> busTripCountMap = new HashMap<>();
        Map<Integer, Integer> driverTripCountMap = new HashMap<>();
        Map<Integer, Integer> busActiveBookingCountMap = new HashMap<>();
        Map<Integer, Integer> driverActiveBookingCountMap = new HashMap<>();

        String busSql = "SELECT Bus_ID, Bus_Number, Total_Seat FROM bus ORDER BY Bus_ID ASC";
        String driverSql = "SELECT Driver_ID, Driver_Name, Driver_LicenseNum, Driver_PhoneNum FROM driver ORDER BY Driver_ID ASC";
        String assignSql = "SELECT t.Bus_ID, d.Driver_ID, d.Driver_Name, d.Driver_LicenseNum, d.Driver_PhoneNum "
                         + "FROM trip t JOIN driver d ON t.Driver_ID = d.Driver_ID "
                         + "WHERE t.Trip_Status <> 'Cancelled' "
                         + "ORDER BY t.Date ASC, t.Departure_Time ASC, t.Trip_ID ASC";
        String busCountSql = "SELECT Bus_ID, COUNT(*) AS cnt FROM trip GROUP BY Bus_ID";
        String driverCountSql = "SELECT Driver_ID, COUNT(*) AS cnt FROM trip GROUP BY Driver_ID";
        String busActiveBookSql = "SELECT t.Bus_ID, COUNT(b.Booking_ID) AS cnt "
                                + "FROM trip t JOIN booking b ON b.Trip_ID = t.Trip_ID "
                                + "WHERE b.Booking_Status <> 'Cancelled' GROUP BY t.Bus_ID";
        String driverActiveBookSql = "SELECT t.Driver_ID, COUNT(b.Booking_ID) AS cnt "
                                   + "FROM trip t JOIN booking b ON b.Trip_ID = t.Trip_ID "
                                   + "WHERE b.Booking_Status <> 'Cancelled' GROUP BY t.Driver_ID";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(busSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    busList.add(new Bus(
                            rs.getInt("Bus_ID"),
                            rs.getString("Bus_Number"),
                            rs.getInt("Total_Seat")));
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(driverSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    driverList.add(new Driver(
                            rs.getInt("Driver_ID"),
                            rs.getString("Driver_Name"),
                            rs.getString("Driver_LicenseNum"),
                            rs.getString("Driver_PhoneNum")));
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(assignSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    busDriverMap.put(rs.getInt("Bus_ID"), new Driver(
                            rs.getInt("Driver_ID"),
                            rs.getString("Driver_Name"),
                            rs.getString("Driver_LicenseNum"),
                            rs.getString("Driver_PhoneNum")));
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(busCountSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    busTripCountMap.put(rs.getInt("Bus_ID"), rs.getInt("cnt"));
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(driverCountSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    driverTripCountMap.put(rs.getInt("Driver_ID"), rs.getInt("cnt"));
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(busActiveBookSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    busActiveBookingCountMap.put(rs.getInt("Bus_ID"), rs.getInt("cnt"));
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(driverActiveBookSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    driverActiveBookingCountMap.put(rs.getInt("Driver_ID"), rs.getInt("cnt"));
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample fleet.");
            busList.add(new Bus(1, "ABC1234", 22));
            busList.add(new Bus(2, "XYZ5678", 22));
            busList.add(new Bus(3, "DEF9012", 22));
            busList.add(new Bus(4, "VJE 9021", 22));

            Driver d1 = new Driver(1, "Ahmad", "LIC-1001", "012-3456789");
            Driver d2 = new Driver(2, "Razak", "LIC-1002", "013-9876543");
            Driver d3 = new Driver(3, "Lim", "LIC-1003", "016-2233445");
            driverList.add(d1);
            driverList.add(d2);
            driverList.add(d3);

            busDriverMap.put(1, d1);
            busDriverMap.put(2, d2);
            busDriverMap.put(3, d3);
        }

        request.setAttribute("busList", busList);
        request.setAttribute("driverList", driverList);
        request.setAttribute("busDriverMap", busDriverMap);
        request.setAttribute("busTripCountMap", busTripCountMap);
        request.setAttribute("driverTripCountMap", driverTripCountMap);
        request.setAttribute("busActiveBookingCountMap", busActiveBookingCountMap);
        request.setAttribute("driverActiveBookingCountMap", driverActiveBookingCountMap);
        request.getRequestDispatcher("/fleet-registration.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getSession().getAttribute("loggedAdmin") == null) {
            response.sendRedirect("admin-login.jsp?error=adminAuth");
            return;
        }

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("addBus".equals(action)) {
            handleAddBus(request, response);
        } else if ("updateBus".equals(action)) {
            handleUpdateBus(request, response);
        } else if ("removeBus".equals(action) || "remove".equals(action)) {
            handleRemoveBus(request, response);
        } else if ("addDriver".equals(action)) {
            handleAddDriver(request, response);
        } else if ("updateDriver".equals(action)) {
            handleUpdateDriver(request, response);
        } else if ("removeDriver".equals(action)) {
            handleRemoveDriver(request, response);
        } else {
            response.sendRedirect("FleetServlet");
        }
    }

    private void handleAddBus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String busPlate = trimOrEmpty(request.getParameter("busPlateNum"));
        int seatCapacity = VIP_COACH_SEATS;

        if (busPlate.isEmpty()) {
            response.sendRedirect("FleetServlet?error=invalidBus");
            return;
        }

        String dupSql = "SELECT COUNT(*) FROM bus WHERE LOWER(Bus_Number) = LOWER(?)";
        String insertBusSql = "INSERT INTO bus (Bus_Number, Total_Seat) VALUES (?, ?)";
        String seatSql = "INSERT INTO seat (Seat_Number, Seat_Status, Bus_ID) VALUES (?, 'Available', ?)";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement dupPs = conn.prepareStatement(dupSql)) {
                dupPs.setString(1, busPlate);
                try (ResultSet rs = dupPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("FleetServlet?error=duplicateBus");
                        return;
                    }
                }
            }

            int newBusId = 0;
            try (PreparedStatement ps = conn.prepareStatement(insertBusSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, busPlate);
                ps.setInt(2, seatCapacity);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        newBusId = keys.getInt(1);
                    }
                }
            }

            if (newBusId > 0) {
                try (PreparedStatement seatPs = conn.prepareStatement(seatSql)) {
                    for (String s : DEFAULT_VIP_SEATS) {
                        seatPs.setString(1, s);
                        seatPs.setInt(2, newBusId);
                        seatPs.addBatch();
                    }
                    seatPs.executeBatch();
                }
            }

            response.sendRedirect("FleetServlet?busAdded=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] FleetServlet.handleAddBus failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("FleetServlet?error=db");
        }
    }

    private void handleUpdateBus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int busId = parseIntOrDefault(request.getParameter("busId"), 0);
        String busPlate = trimOrEmpty(request.getParameter("busPlateNum"));
        int seatCapacity = VIP_COACH_SEATS;

        if (busId <= 0 || busPlate.isEmpty()) {
            response.sendRedirect("FleetServlet?error=invalidBus");
            return;
        }

        String dupSql = "SELECT COUNT(*) FROM bus WHERE LOWER(Bus_Number) = LOWER(?) AND Bus_ID <> ?";
        String updateSql = "UPDATE bus SET Bus_Number = ?, Total_Seat = ? WHERE Bus_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement dupPs = conn.prepareStatement(dupSql)) {
                dupPs.setString(1, busPlate);
                dupPs.setInt(2, busId);
                try (ResultSet rs = dupPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("FleetServlet?error=duplicateBus");
                        return;
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, busPlate);
                ps.setInt(2, seatCapacity);
                ps.setInt(3, busId);
                ps.executeUpdate();
            }
            response.sendRedirect("FleetServlet?busUpdated=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] FleetServlet.handleUpdateBus failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("FleetServlet?error=db");
        }
    }

    private void handleRemoveBus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int busId = parseIntOrDefault(request.getParameter("busId"), 0);
        String activeCheckSql = "SELECT COUNT(*) FROM trip t JOIN booking b ON b.Trip_ID = t.Trip_ID "
                              + "WHERE t.Bus_ID = ? AND b.Booking_Status <> 'Cancelled'";
        String sql = "DELETE FROM bus WHERE Bus_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement checkPs = conn.prepareStatement(activeCheckSql)) {
                checkPs.setInt(1, busId);
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("FleetServlet?error=busHasBookings");
                        return;
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, busId);
                ps.executeUpdate();
            }
            response.sendRedirect("FleetServlet?busRemoved=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] FleetServlet.handleRemoveBus failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("FleetServlet?error=db");
        }
    }

    private void handleAddDriver(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String driverName = trimOrEmpty(request.getParameter("driverName"));
        String licenseNum = trimOrEmpty(request.getParameter("licenseNum"));
        String contactPhone = trimOrEmpty(request.getParameter("contactPhone"));

        if (driverName.isEmpty() || licenseNum.isEmpty() || contactPhone.isEmpty()) {
            response.sendRedirect("FleetServlet?error=invalidDriver");
            return;
        }

        String dupSql = "SELECT COUNT(*) FROM driver WHERE LOWER(Driver_LicenseNum) = LOWER(?)";
        String sql = "INSERT INTO driver (Driver_Name, Driver_LicenseNum, Driver_PhoneNum) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement dupPs = conn.prepareStatement(dupSql)) {
                dupPs.setString(1, licenseNum);
                try (ResultSet rs = dupPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("FleetServlet?error=duplicateLicense");
                        return;
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, driverName);
                ps.setString(2, licenseNum);
                ps.setString(3, contactPhone);
                ps.executeUpdate();
            }
            response.sendRedirect("FleetServlet?driverAdded=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] FleetServlet.handleAddDriver failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("FleetServlet?error=db");
        }
    }

    private void handleUpdateDriver(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int driverId = parseIntOrDefault(request.getParameter("driverId"), 0);
        String driverName = trimOrEmpty(request.getParameter("driverName"));
        String licenseNum = trimOrEmpty(request.getParameter("licenseNum"));
        String contactPhone = trimOrEmpty(request.getParameter("contactPhone"));

        if (driverId <= 0 || driverName.isEmpty() || licenseNum.isEmpty() || contactPhone.isEmpty()) {
            response.sendRedirect("FleetServlet?error=invalidDriver");
            return;
        }

        String dupSql = "SELECT COUNT(*) FROM driver WHERE LOWER(Driver_LicenseNum) = LOWER(?) AND Driver_ID <> ?";
        String sql = "UPDATE driver SET Driver_Name = ?, Driver_LicenseNum = ?, Driver_PhoneNum = ? WHERE Driver_ID = ?";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement dupPs = conn.prepareStatement(dupSql)) {
                dupPs.setString(1, licenseNum);
                dupPs.setInt(2, driverId);
                try (ResultSet rs = dupPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("FleetServlet?error=duplicateLicense");
                        return;
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, driverName);
                ps.setString(2, licenseNum);
                ps.setString(3, contactPhone);
                ps.setInt(4, driverId);
                ps.executeUpdate();
            }
            response.sendRedirect("FleetServlet?driverUpdated=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] FleetServlet.handleUpdateDriver failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("FleetServlet?error=db");
        }
    }

    private void handleRemoveDriver(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int driverId = parseIntOrDefault(request.getParameter("driverId"), 0);
        String activeCheckSql = "SELECT COUNT(*) FROM trip t JOIN booking b ON b.Trip_ID = t.Trip_ID "
                              + "WHERE t.Driver_ID = ? AND b.Booking_Status <> 'Cancelled'";
        String sql = "DELETE FROM driver WHERE Driver_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement checkPs = conn.prepareStatement(activeCheckSql)) {
                checkPs.setInt(1, driverId);
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("FleetServlet?error=driverHasBookings");
                        return;
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, driverId);
                ps.executeUpdate();
            }
            response.sendRedirect("FleetServlet?driverRemoved=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] FleetServlet.handleRemoveDriver failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("FleetServlet?error=db");
        }
    }

    private void redirectToAdminLogin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String target = "FleetServlet";
        String query = request.getQueryString();
        if (query != null && !query.isEmpty()) {
            target = target + "?" + query;
        }
        request.getSession().setAttribute("adminReturnUrl", target);
        response.sendRedirect("admin-login.jsp?error=adminAuth");
    }

    private int parseIntOrDefault(String value, int defaultVal) {
        if (value == null || value.trim().isEmpty()) {
            return defaultVal;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    private String trimOrEmpty(String value) {
        return value == null ? "" : value.trim();
    }
}
