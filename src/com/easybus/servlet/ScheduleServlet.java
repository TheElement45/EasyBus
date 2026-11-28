package com.easybus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.easybus.model.Bus;
import com.easybus.model.Driver;
import com.easybus.model.Passenger;
import com.easybus.model.Route;
import com.easybus.model.Trip;
import com.easybus.util.DBConnection;

@WebServlet("/ScheduleServlet")
public class ScheduleServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int VIP_COACH_SEATS = 22;
    private static final Set<String> VALID_TRIP_STATUSES = new HashSet<>(
            Arrays.asList("Available", "Full", "Delayed", "Cancelled"));

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String view = request.getParameter("view");

        if ("passenger".equals(view)) {
            showPassengerSchedules(request, response);
        } else if ("tracking".equals(view)) {
            showTracking(request, response);
        } else if ("add".equals(view)) {
            showAddSchedule(request, response);
        } else if ("edit".equals(view)) {
            showEditSchedule(request, response);
        } else {
            showAdminSchedules(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("add".equals(action)) {
            handleAddSchedule(request, response);
        } else if ("update".equals(action)) {
            handleUpdateSchedule(request, response);
        } else if ("delete".equals(action)) {
            handleDeleteSchedule(request, response);
        } else {
            response.sendRedirect("ScheduleServlet");
        }
    }

    private void showPassengerSchedules(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String from = trimOrEmpty(request.getParameter("from"));
        String to = trimOrEmpty(request.getParameter("to"));
        String date = trimOrEmpty(request.getParameter("date"));
        String pax = trimOrEmpty(request.getParameter("pax"));
        if (pax.isEmpty()) {
            pax = "1";
        }

        List<Trip> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT t.Trip_ID, t.Departure_Time, t.Arrival_Time, t.Fare, t.Date, "
              + "t.Bus_ID, t.Route_ID, t.Driver_ID, t.Trip_Status, "
              + "b.Bus_Number, b.Total_Seat, r.Departure_City, r.Arrival_City, r.Estimate_Time, d.Driver_Name, "
              + "(SELECT COUNT(*) FROM booking bk WHERE bk.Trip_ID = t.Trip_ID AND bk.Booking_Status <> 'Cancelled') AS Booked_Count "
              + "FROM trip t "
              + "JOIN bus b ON t.Bus_ID = b.Bus_ID "
              + "JOIN route r ON t.Route_ID = r.Route_ID "
              + "JOIN driver d ON t.Driver_ID = d.Driver_ID "
              + "WHERE 1=1");

        List<String> params = new ArrayList<>();
        if (!from.isEmpty()) {
            sql.append(" AND (LOWER(r.Departure_City) LIKE ? OR LOWER(?) LIKE CONCAT('%', LOWER(r.Departure_City), '%'))");
            params.add("%" + from.toLowerCase() + "%");
            params.add(from.toLowerCase());
        }
        if (!to.isEmpty()) {
            sql.append(" AND (LOWER(r.Arrival_City) LIKE ? OR LOWER(?) LIKE CONCAT('%', LOWER(r.Arrival_City), '%'))");
            params.add("%" + to.toLowerCase() + "%");
            params.add(to.toLowerCase());
        }
        if (!date.isEmpty()) {
            sql.append(" AND t.Date = ?");
            params.add(date);
        } else {
            sql.append(" AND t.Date >= CURDATE()");
        }
        sql.append(" ORDER BY t.Date ASC, t.Departure_Time ASC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setString(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTrip(rs));
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample schedules.");
            list = buildSampleTrips();
        }

        request.setAttribute("scheduleList", list);
        request.setAttribute("from", from);
        request.setAttribute("to", to);
        request.setAttribute("date", date);
        request.setAttribute("pax", pax);
        request.getRequestDispatcher("/schedules.jsp").forward(request, response);
    }

    private void showTracking(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int selectedTripId = parseIntOrDefault(request.getParameter("tripId"), 0);
        Passenger loggedPassenger = (Passenger) request.getSession().getAttribute("loggedPassenger");

        List<Map<String, String>> tripOptions = new ArrayList<>();
        Set<Integer> bookedTripIds = new HashSet<>();

        String sql = "SELECT t.Trip_ID, t.Departure_Time, t.Arrival_Time, t.Date, t.Trip_Status, "
                   + "b.Bus_Number, r.Departure_City, r.Arrival_City, r.Estimate_Time, "
                   + "d.Driver_Name, d.Driver_PhoneNum "
                   + "FROM trip t "
                   + "JOIN bus b ON t.Bus_ID = b.Bus_ID "
                   + "JOIN route r ON t.Route_ID = r.Route_ID "
                   + "JOIN driver d ON t.Driver_ID = d.Driver_ID "
                   + "ORDER BY t.Date ASC, t.Trip_ID ASC";

        String bookedSql = "SELECT DISTINCT Trip_ID FROM booking WHERE Passenger_ID = ? AND Booking_Status <> 'Cancelled'";

        try (Connection conn = DBConnection.getConnection()) {
            if (loggedPassenger != null) {
                try (PreparedStatement bps = conn.prepareStatement(bookedSql)) {
                    bps.setInt(1, loggedPassenger.getPassengerId());
                    try (ResultSet brs = bps.executeQuery()) {
                        while (brs.next()) {
                            bookedTripIds.add(brs.getInt("Trip_ID"));
                        }
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int id = rs.getInt("Trip_ID");
                    tripOptions.add(buildTrackingTripMap(
                            id,
                            rs.getString("Departure_City"),
                            rs.getString("Arrival_City"),
                            rs.getString("Bus_Number"),
                            rs.getString("Driver_Name"),
                            rs.getString("Driver_PhoneNum"),
                            rs.getString("Departure_Time"),
                            rs.getString("Arrival_Time"),
                            rs.getString("Estimate_Time"),
                            rs.getString("Date"),
                            rs.getString("Trip_Status"),
                            bookedTripIds.contains(id)));
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample trip tracking.");
        }

        if (tripOptions.isEmpty()) {
            tripOptions.add(buildTrackingTripMap(1, "Kuala Lumpur", "Johor Bahru", "ABC1234",
                    "Ahmad", "012-3456789", "08:00:00", "12:00:00", "4 Hours", "2026-12-10", "Available", true));
            tripOptions.add(buildTrackingTripMap(2, "Melaka", "Johor Bahru", "XYZ5678",
                    "Razak", "013-9876543", "10:30:00", "13:30:00", "3 Hours", "2026-12-11", "Available", false));
            tripOptions.add(buildTrackingTripMap(3, "Kuala Lumpur", "Penang", "DEF9012",
                    "Lim", "016-2233445", "09:15:00", "14:15:00", "5 Hours", "2026-12-12", "Available", false));
        }

        // Prioritize passenger's booked trips first in the dropdown
        List<Map<String, String>> orderedOptions = new ArrayList<>();
        for (Map<String, String> opt : tripOptions) {
            if ("true".equals(opt.get("isBookedByUser"))) {
                orderedOptions.add(opt);
            }
        }
        for (Map<String, String> opt : tripOptions) {
            if (!"true".equals(opt.get("isBookedByUser"))) {
                orderedOptions.add(opt);
            }
        }

        Map<String, String> selectedTrip = orderedOptions.get(0);
        if (selectedTripId > 0) {
            for (Map<String, String> t : orderedOptions) {
                if (String.valueOf(selectedTripId).equals(t.get("tripId"))) {
                    selectedTrip = t;
                    break;
                }
            }
        }

        request.setAttribute("tripOptions", orderedOptions);
        request.setAttribute("selectedTrip", selectedTrip);
        request.getRequestDispatcher("/tracking.jsp").forward(request, response);
    }

    private void showAddSchedule(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getSession().getAttribute("loggedAdmin") == null) {
            redirectToAdminLogin(request, response);
            return;
        }

        loadScheduleFormLookups(request);
        attachScheduleDraft(request, "add", 0);
        request.getRequestDispatcher("/add-schedule.jsp").forward(request, response);
    }

    private void showEditSchedule(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getSession().getAttribute("loggedAdmin") == null) {
            redirectToAdminLogin(request, response);
            return;
        }

        int tripId = parseIntOrDefault(request.getParameter("tripId"), 0);
        if (tripId <= 0) {
            response.sendRedirect("ScheduleServlet?error=notFound");
            return;
        }
        Trip trip = null;
        boolean dbError = false;

        String sql = "SELECT t.Trip_ID, t.Departure_Time, t.Arrival_Time, t.Fare, t.Date, "
                   + "t.Bus_ID, t.Route_ID, t.Driver_ID, t.Trip_Status, "
                   + "b.Bus_Number, b.Total_Seat, r.Departure_City, r.Arrival_City, r.Estimate_Time, d.Driver_Name, "
                   + "(SELECT COUNT(*) FROM booking bk WHERE bk.Trip_ID = t.Trip_ID AND bk.Booking_Status <> 'Cancelled') AS Booked_Count "
                   + "FROM trip t "
                   + "JOIN bus b ON t.Bus_ID = b.Bus_ID "
                   + "JOIN route r ON t.Route_ID = r.Route_ID "
                   + "JOIN driver d ON t.Driver_ID = d.Driver_ID "
                   + "WHERE t.Trip_ID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tripId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    trip = mapTrip(rs);
                }
            }
        } catch (SQLException e) {
            dbError = true;
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample schedule.");
        }

        if (trip == null) {
            if (!dbError) {
                response.sendRedirect("ScheduleServlet?error=notFound");
                return;
            }
            trip = buildSampleTrips().get(0);
        }

        loadScheduleFormLookups(request);
        attachScheduleDraft(request, "edit", trip.getTripId());
        request.setAttribute("trip", trip);
        request.getRequestDispatcher("/edit-schedule.jsp").forward(request, response);
    }

    private void showAdminSchedules(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getSession().getAttribute("loggedAdmin") == null) {
            redirectToAdminLogin(request, response);
            return;
        }

        String q = trimOrEmpty(request.getParameter("q"));
        List<Trip> list = new ArrayList<>();
        int totalBuses = 0;
        int availableCount = 0;
        int otherCount = 0;
        int pendingBookingsCount = 0;
        StringBuilder plates = new StringBuilder();

        StringBuilder tripSql = new StringBuilder(
                "SELECT t.Trip_ID, t.Departure_Time, t.Arrival_Time, t.Fare, t.Date, "
              + "t.Bus_ID, t.Route_ID, t.Driver_ID, t.Trip_Status, "
              + "b.Bus_Number, b.Total_Seat, r.Departure_City, r.Arrival_City, r.Estimate_Time, d.Driver_Name, "
              + "(SELECT COUNT(*) FROM booking bk WHERE bk.Trip_ID = t.Trip_ID AND bk.Booking_Status <> 'Cancelled') AS Booked_Count "
              + "FROM trip t "
              + "JOIN bus b ON t.Bus_ID = b.Bus_ID "
              + "JOIN route r ON t.Route_ID = r.Route_ID "
              + "JOIN driver d ON t.Driver_ID = d.Driver_ID");

        if (!q.isEmpty()) {
            tripSql.append(" WHERE LOWER(b.Bus_Number) LIKE ? OR LOWER(r.Departure_City) LIKE ? "
                         + "OR LOWER(r.Arrival_City) LIKE ? OR LOWER(t.Trip_Status) LIKE ? "
                         + "OR LOWER(d.Driver_Name) LIKE ? OR CAST(t.Date AS CHAR) LIKE ? "
                         + "OR CAST(t.Trip_ID AS CHAR) LIKE ?");
        }
        tripSql.append(" ORDER BY CASE WHEN t.Date >= CURDATE() THEN 0 ELSE 1 END, t.Date ASC, t.Departure_Time ASC, t.Trip_ID DESC");

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(tripSql.toString())) {
                if (!q.isEmpty()) {
                    String pattern = "%" + q.toLowerCase() + "%";
                    for (int i = 1; i <= 7; i++) {
                        ps.setString(i, pattern);
                    }
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(mapTrip(rs));
                    }
                }
            }

            try (PreparedStatement busPs = conn.prepareStatement("SELECT Bus_Number FROM bus ORDER BY Bus_ID ASC");
                 ResultSet busRs = busPs.executeQuery()) {
                while (busRs.next()) {
                    totalBuses++;
                    if (plates.length() > 0) {
                        plates.append(", ");
                    }
                    plates.append(busRs.getString("Bus_Number"));
                }
            }

            try (PreparedStatement statPs = conn.prepareStatement("SELECT Trip_Status, COUNT(*) AS cnt FROM trip GROUP BY Trip_Status");
                 ResultSet statRs = statPs.executeQuery()) {
                while (statRs.next()) {
                    String st = statRs.getString("Trip_Status");
                    int cnt = statRs.getInt("cnt");
                    if ("Available".equalsIgnoreCase(st)) {
                        availableCount += cnt;
                    } else {
                        otherCount += cnt;
                    }
                }
            }

            try (PreparedStatement pendPs = conn.prepareStatement("SELECT COUNT(*) FROM booking WHERE Booking_Status = 'Pending'");
                 ResultSet pendRs = pendPs.executeQuery()) {
                if (pendRs.next()) {
                    pendingBookingsCount = pendRs.getInt(1);
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample schedules.");
            list = buildSampleTrips();
            totalBuses = 4;
            pendingBookingsCount = 2;
            plates.append("ABC1234, XYZ5678, DEF9012, VJE 9021");
            for (Trip t : list) {
                if ("Available".equalsIgnoreCase(t.getTripStatus())) {
                    availableCount++;
                } else {
                    otherCount++;
                }
            }
        }

        request.setAttribute("scheduleList", list);
        request.setAttribute("totalBuses", totalBuses);
        request.setAttribute("busPlatesList", plates.toString());
        request.setAttribute("availableSchedules", availableCount);
        request.setAttribute("otherSchedules", otherCount);
        request.setAttribute("pendingBookingsCount", pendingBookingsCount);
        request.setAttribute("q", q);
        request.getRequestDispatcher("/schedule-list.jsp").forward(request, response);
    }

    private void handleAddSchedule(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (request.getSession().getAttribute("loggedAdmin") == null) {
            response.sendRedirect("admin-login.jsp?error=adminAuth");
            return;
        }

        int busId = parseIntOrDefault(request.getParameter("busId"), 0);
        int driverId = parseIntOrDefault(request.getParameter("driverId"), 0);
        String depLocation = trimOrEmpty(request.getParameter("departureLocation"));
        String arrLocation = trimOrEmpty(request.getParameter("arrivalLocation"));
        String depDate = trimOrEmpty(request.getParameter("departureDate"));
        String depTimeRaw = trimOrEmpty(request.getParameter("departureTime"));
        String arrTimeRaw = trimOrEmpty(request.getParameter("arrivalTime"));
        Double fare = parsePositiveFare(request.getParameter("ticketPrice"));
        String status = normalizeTripStatus(request.getParameter("busStatus"));

        if (busId <= 0 || driverId <= 0 || depLocation.isEmpty() || arrLocation.isEmpty()
                || depDate.isEmpty() || depTimeRaw.isEmpty() || arrTimeRaw.isEmpty() || fare == null) {
            saveScheduleDraft(request.getSession(), "add", 0, request);
            response.sendRedirect("ScheduleServlet?view=add&error=invalid");
            return;
        }
        if (depLocation.equalsIgnoreCase(arrLocation)) {
            saveScheduleDraft(request.getSession(), "add", 0, request);
            response.sendRedirect("ScheduleServlet?view=add&error=sameCity");
            return;
        }

        String depTime = normalizeTime(depTimeRaw, "08:00:00");
        String arrTime = normalizeTime(arrTimeRaw, "12:00:00");
        String estimateTime = calculateEstimateTime(depTime, arrTime);

        String insertTrip = "INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status) "
                          + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            if (!"Cancelled".equalsIgnoreCase(status)) {
                String conflict = checkScheduleConflict(conn, depDate, depTime, arrTime, busId, driverId, 0);
                if (conflict != null) {
                    saveScheduleDraft(request.getSession(), "add", 0, request);
                    response.sendRedirect("ScheduleServlet?view=add&error=" + conflict);
                    return;
                }
            }

            int routeId = findOrCreateRoute(conn, depLocation, arrLocation, estimateTime);

            try (PreparedStatement ps = conn.prepareStatement(insertTrip)) {
                ps.setString(1, depTime);
                ps.setString(2, arrTime);
                ps.setDouble(3, fare);
                ps.setString(4, depDate);
                ps.setInt(5, busId);
                ps.setInt(6, routeId);
                ps.setInt(7, driverId);
                ps.setString(8, status);
                ps.executeUpdate();
            }
            request.getSession().removeAttribute("scheduleFormDraft");
            response.sendRedirect("ScheduleServlet?added=1");
        } catch (SQLException e) {
            saveScheduleDraft(request.getSession(), "add", 0, request);
            response.sendRedirect("ScheduleServlet?view=add&error=db");
        }
    }

    private void handleUpdateSchedule(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (request.getSession().getAttribute("loggedAdmin") == null) {
            response.sendRedirect("admin-login.jsp?error=adminAuth");
            return;
        }

        int tripId = parseIntOrDefault(request.getParameter("tripId"), 0);
        int busId = parseIntOrDefault(request.getParameter("busId"), 0);
        int driverId = parseIntOrDefault(request.getParameter("driverId"), 0);
        String depLocation = trimOrEmpty(request.getParameter("departureLocation"));
        String arrLocation = trimOrEmpty(request.getParameter("arrivalLocation"));
        String depDate = trimOrEmpty(request.getParameter("departureDate"));
        String depTimeRaw = trimOrEmpty(request.getParameter("departureTime"));
        String arrTimeRaw = trimOrEmpty(request.getParameter("arrivalTime"));
        Double fare = parsePositiveFare(request.getParameter("ticketPrice"));
        String status = normalizeTripStatus(request.getParameter("busStatus"));

        if (tripId <= 0 || busId <= 0 || driverId <= 0 || depLocation.isEmpty() || arrLocation.isEmpty()
                || depDate.isEmpty() || depTimeRaw.isEmpty() || arrTimeRaw.isEmpty() || fare == null) {
            saveScheduleDraft(request.getSession(), "edit", tripId, request);
            response.sendRedirect("ScheduleServlet?view=edit&tripId=" + tripId + "&error=invalid");
            return;
        }
        if (depLocation.equalsIgnoreCase(arrLocation)) {
            saveScheduleDraft(request.getSession(), "edit", tripId, request);
            response.sendRedirect("ScheduleServlet?view=edit&tripId=" + tripId + "&error=sameCity");
            return;
        }

        String depTime = normalizeTime(depTimeRaw, "08:00:00");
        String arrTime = normalizeTime(arrTimeRaw, "12:00:00");
        String estimateTime = calculateEstimateTime(depTime, arrTime);

        String bookedCountSql = "SELECT COUNT(*) FROM booking WHERE Trip_ID = ? AND Booking_Status <> 'Cancelled'";
        String updateTrip = "UPDATE trip SET Departure_Time = ?, Arrival_Time = ?, Fare = ?, Date = ?, "
                          + "Bus_ID = ?, Route_ID = ?, Driver_ID = ?, Trip_Status = ? WHERE Trip_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            int activeBooked = 0;
            try (PreparedStatement countPs = conn.prepareStatement(bookedCountSql)) {
                countPs.setInt(1, tripId);
                try (ResultSet rs = countPs.executeQuery()) {
                    if (rs.next()) {
                        activeBooked = rs.getInt(1);
                    }
                }
            }

            if ("Available".equalsIgnoreCase(status) && activeBooked >= VIP_COACH_SEATS) {
                saveScheduleDraft(request.getSession(), "edit", tripId, request);
                response.sendRedirect("ScheduleServlet?view=edit&tripId=" + tripId + "&error=tripFull");
                return;
            }

            if (!"Cancelled".equalsIgnoreCase(status)) {
                String conflict = checkScheduleConflict(conn, depDate, depTime, arrTime, busId, driverId, tripId);
                if (conflict != null) {
                    saveScheduleDraft(request.getSession(), "edit", tripId, request);
                    response.sendRedirect("ScheduleServlet?view=edit&tripId=" + tripId + "&error=" + conflict);
                    return;
                }
            }

            int routeId = findOrCreateRoute(conn, depLocation, arrLocation, estimateTime);

            try (PreparedStatement ps = conn.prepareStatement(updateTrip)) {
                ps.setString(1, depTime);
                ps.setString(2, arrTime);
                ps.setDouble(3, fare);
                ps.setString(4, depDate);
                ps.setInt(5, busId);
                ps.setInt(6, routeId);
                ps.setInt(7, driverId);
                ps.setString(8, status);
                ps.setInt(9, tripId);
                ps.executeUpdate();
            }
            request.getSession().removeAttribute("scheduleFormDraft");
            if ("Cancelled".equalsIgnoreCase(status) && activeBooked > 0) {
                response.sendRedirect("ScheduleServlet?updated=1&cancelledTripId=" + tripId + "&affectedBookings=" + activeBooked);
            } else {
                response.sendRedirect("ScheduleServlet?updated=1");
            }
        } catch (SQLException e) {
            saveScheduleDraft(request.getSession(), "edit", tripId, request);
            response.sendRedirect("ScheduleServlet?view=edit&tripId=" + tripId + "&error=db");
        }
    }

    private void handleDeleteSchedule(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (request.getSession().getAttribute("loggedAdmin") == null) {
            response.sendRedirect("admin-login.jsp?error=adminAuth");
            return;
        }

        int tripId = parseIntOrDefault(request.getParameter("tripId"), 0);
        String checkBookingsSql = "SELECT COUNT(*) FROM booking WHERE Trip_ID = ? AND Booking_Status <> 'Cancelled'";
        String sql = "DELETE FROM trip WHERE Trip_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement checkPs = conn.prepareStatement(checkBookingsSql)) {
                checkPs.setInt(1, tripId);
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("ScheduleServlet?error=hasBookings");
                        return;
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, tripId);
                ps.executeUpdate();
            }
            response.sendRedirect("ScheduleServlet?deleted=1");
        } catch (SQLException e) {
            response.sendRedirect("ScheduleServlet?error=db");
        }
    }

    private void redirectToAdminLogin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String target = "ScheduleServlet";
        String query = request.getQueryString();
        if (query != null && !query.isEmpty()) {
            target = target + "?" + query;
        }
        request.getSession().setAttribute("adminReturnUrl", target);
        response.sendRedirect("admin-login.jsp?error=adminAuth");
    }

    private String normalizeTripStatus(String rawStatus) {
        String trimmed = trimOrEmpty(rawStatus);
        for (String valid : VALID_TRIP_STATUSES) {
            if (valid.equalsIgnoreCase(trimmed)) {
                return valid;
            }
        }
        return "Available";
    }

    private String checkScheduleConflict(Connection conn, String depDate, String depTime, String arrTime,
            int busId, int driverId, int excludeTripId) throws SQLException {
        int newStart = toMinutes(depTime);
        int newEnd = toMinutes(arrTime);
        if (newEnd <= newStart) {
            newEnd += 24 * 60;
        }

        StringBuilder sql = new StringBuilder(
                "SELECT Trip_ID, Departure_Time, Arrival_Time, Bus_ID, Driver_ID "
              + "FROM trip WHERE Date = ? AND Trip_Status <> 'Cancelled'");
        if (excludeTripId > 0) {
            sql.append(" AND Trip_ID <> ?");
        }

        try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setString(1, depDate);
            if (excludeTripId > 0) {
                ps.setInt(2, excludeTripId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int existingBus = rs.getInt("Bus_ID");
                    int existingDriver = rs.getInt("Driver_ID");
                    if (existingBus != busId && existingDriver != driverId) {
                        continue;
                    }
                    int exStart = toMinutes(rs.getString("Departure_Time"));
                    int exEnd = toMinutes(rs.getString("Arrival_Time"));
                    if (exEnd <= exStart) {
                        exEnd += 24 * 60;
                    }
                    if (newStart < exEnd && exStart < newEnd) {
                        if (existingBus == busId) {
                            return "busConflict";
                        }
                        return "driverConflict";
                    }
                }
            }
        }
        return null;
    }

    private int toMinutes(String timeStr) {
        if (timeStr == null || timeStr.trim().isEmpty()) {
            return 0;
        }
        try {
            String[] parts = timeStr.trim().split(":");
            return Integer.parseInt(parts[0]) * 60 + Integer.parseInt(parts[1]);
        } catch (Exception e) {
            return 0;
        }
    }

    private void loadScheduleFormLookups(HttpServletRequest request) {
        List<Bus> busList = new ArrayList<>();
        List<Driver> driverList = new ArrayList<>();
        List<Route> routeList = new ArrayList<>();
        boolean dbError = false;

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement("SELECT Bus_ID, Bus_Number, Total_Seat FROM bus ORDER BY Bus_ID ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    busList.add(new Bus(rs.getInt("Bus_ID"), rs.getString("Bus_Number"), rs.getInt("Total_Seat")));
                }
            }
            try (PreparedStatement ps = conn.prepareStatement("SELECT Driver_ID, Driver_Name, Driver_LicenseNum, Driver_PhoneNum FROM driver ORDER BY Driver_ID ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    driverList.add(new Driver(rs.getInt("Driver_ID"), rs.getString("Driver_Name"),
                            rs.getString("Driver_LicenseNum"), rs.getString("Driver_PhoneNum")));
                }
            }
            try (PreparedStatement ps = conn.prepareStatement("SELECT Route_ID, Departure_City, Arrival_City, Estimate_Time FROM route ORDER BY Route_ID ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    routeList.add(new Route(rs.getInt("Route_ID"), rs.getString("Departure_City"),
                            rs.getString("Arrival_City"), rs.getString("Estimate_Time")));
                }
            }
        } catch (SQLException e) {
            dbError = true;
            if (request.getAttribute("dbWarning") == null) {
                request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample fleet options.");
            }
        }

        if (dbError) {
            if (busList.isEmpty()) {
                busList.add(new Bus(1, "ABC1234", VIP_COACH_SEATS));
                busList.add(new Bus(2, "XYZ5678", VIP_COACH_SEATS));
                busList.add(new Bus(3, "DEF9012", VIP_COACH_SEATS));
                busList.add(new Bus(4, "VJE 9021", VIP_COACH_SEATS));
            }
            if (driverList.isEmpty()) {
                driverList.add(new Driver(1, "Ahmad", "LIC-1001", "012-3456789"));
                driverList.add(new Driver(2, "Razak", "LIC-1002", "013-9876543"));
                driverList.add(new Driver(3, "Lim", "LIC-1003", "016-2233445"));
            }
            if (routeList.isEmpty()) {
                routeList.add(new Route(1, "Kuala Lumpur", "Johor Bahru", "4 Hours"));
                routeList.add(new Route(2, "Melaka", "Johor Bahru", "3 Hours"));
                routeList.add(new Route(3, "Kuala Lumpur", "Penang", "5 Hours"));
            }
        }

        request.setAttribute("busList", busList);
        request.setAttribute("driverList", driverList);
        request.setAttribute("routeList", routeList);
    }

    private void saveScheduleDraft(HttpSession session, String mode, int tripId, HttpServletRequest request) {
        Map<String, String> draft = new HashMap<>();
        draft.put("mode", mode);
        draft.put("tripId", String.valueOf(tripId));
        draft.put("busId", trimOrEmpty(request.getParameter("busId")));
        draft.put("driverId", trimOrEmpty(request.getParameter("driverId")));
        draft.put("departureLocation", trimOrEmpty(request.getParameter("departureLocation")));
        draft.put("arrivalLocation", trimOrEmpty(request.getParameter("arrivalLocation")));
        draft.put("departureDate", trimOrEmpty(request.getParameter("departureDate")));
        draft.put("departureTime", trimOrEmpty(request.getParameter("departureTime")));
        draft.put("arrivalTime", trimOrEmpty(request.getParameter("arrivalTime")));
        draft.put("ticketPrice", trimOrEmpty(request.getParameter("ticketPrice")));
        draft.put("busStatus", trimOrEmpty(request.getParameter("busStatus")));
        session.setAttribute("scheduleFormDraft", draft);
    }

    @SuppressWarnings("unchecked")
    private void attachScheduleDraft(HttpServletRequest request, String mode, int tripId) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return;
        }
        Object raw = session.getAttribute("scheduleFormDraft");
        session.removeAttribute("scheduleFormDraft");
        if (raw instanceof Map<?, ?>) {
            Map<String, String> draft = (Map<String, String>) raw;
            if (mode.equals(draft.get("mode")) && String.valueOf(tripId).equals(draft.get("tripId"))) {
                request.setAttribute("formDraft", draft);
            }
        }
    }

    private Map<String, String> buildTrackingTripMap(int id, String depCity, String arrCity, String busNum,
            String driverName, String driverPhone, String depTime, String arrTime, String estTime,
            String tripDate, String rawStatus, boolean isBookedByUser) {

        Map<String, String> m = new HashMap<>();
        m.put("tripId", String.valueOf(id));
        m.put("depCity", depCity != null ? depCity : "");
        m.put("arrCity", arrCity != null ? arrCity : "");
        m.put("busNumber", busNum != null ? busNum : "");
        m.put("driverName", driverName != null ? driverName : "");
        m.put("driverPhone", driverPhone != null ? driverPhone : "012-3456789");
        m.put("depTime", depTime != null ? depTime : "08:00:00");
        m.put("arrTime", arrTime != null ? arrTime : "12:00:00");
        m.put("estTime", (estTime != null && !estTime.isEmpty()) ? estTime : "4 Hours");
        m.put("tripDate", tripDate != null ? tripDate : "");
        m.put("status", rawStatus != null ? rawStatus : "Available");
        m.put("isBookedByUser", String.valueOf(isBookedByUser));

        String highwaySub = "PLUS Express Highway";
        String checkpointCity = "Highway Checkpoint";
        if ("Penang".equalsIgnoreCase(arrCity)) {
            highwaySub = "PLUS Highway (E1 Northbound)";
            checkpointCity = "Ipoh Corridor";
        } else if ("Johor Bahru".equalsIgnoreCase(arrCity) && "Kuala Lumpur".equalsIgnoreCase(depCity)) {
            highwaySub = "PLUS Highway (E2 Southbound)";
            checkpointCity = "Ayer Keroh";
        } else if ("Melaka".equalsIgnoreCase(depCity)) {
            highwaySub = "PLUS Highway (Melaka - JB)";
            checkpointCity = "Pagoh R&R";
        }

        LocalDate parsedDate = null;
        if (tripDate != null && !tripDate.isEmpty()) {
            try {
                parsedDate = LocalDate.parse(tripDate.trim());
            } catch (Exception ignored) {
                parsedDate = null;
            }
        }
        LocalTime depLocalTime = parseLocalTimeOrNull(depTime);
        LocalTime arrLocalTime = parseLocalTimeOrNull(arrTime);
        LocalDate today = LocalDate.now();
        LocalTime nowTime = LocalTime.now();
        boolean isOvernight = depLocalTime != null && arrLocalTime != null && !arrLocalTime.isAfter(depLocalTime);
        boolean isCompletedTrip = parsedDate != null && (parsedDate.isBefore(today)
                || (parsedDate.isEqual(today) && arrLocalTime != null && !isOvernight && nowTime.isAfter(arrLocalTime)));
        boolean isFutureTrip = parsedDate != null && (parsedDate.isAfter(today)
                || (parsedDate.isEqual(today) && depLocalTime != null && nowTime.isBefore(depLocalTime)));

        String originLabel = (depCity != null && !depCity.isEmpty()) ? depCity : "Origin";
        String destLabel = (arrCity != null && !arrCity.isEmpty()) ? arrCity : "Destination";

        String liveStatusLabel;
        String badgeClass;
        String statusTextClass;
        String speedDisplay;
        String showLivePulse;
        String transitHeadline;
        String markerPos;

        if ("Cancelled".equalsIgnoreCase(rawStatus)) {
            liveStatusLabel = "Cancelled";
            badgeClass = "bg-red-500/15 text-red-200 border-red-500/40";
            statusTextClass = "text-red-400";
            speedDisplay = "0";
            showLivePulse = "false";
            markerPos = "start";
            checkpointCity = originLabel + " Terminal (Held)";
            transitHeadline = "Cancelled / Held";
        } else if (isCompletedTrip) {
            liveStatusLabel = "Completed";
            badgeClass = "bg-blue-500/20 text-blue-300 border-blue-500/40";
            statusTextClass = "text-blue-300";
            speedDisplay = "0";
            showLivePulse = "false";
            markerPos = "end";
            checkpointCity = destLabel + " Terminal";
            transitHeadline = "Completed · Arrived at " + destLabel;
        } else if (isFutureTrip) {
            if ("Delayed".equalsIgnoreCase(rawStatus)) {
                liveStatusLabel = "Delayed";
                badgeClass = "bg-amber-500/15 text-amber-200 border-amber-500/40";
                statusTextClass = "text-amber-400";
                transitHeadline = "Delayed Before Departure";
            } else {
                liveStatusLabel = "Scheduled";
                badgeClass = "bg-blue-500/20 text-blue-300 border-blue-500/40";
                statusTextClass = "text-blue-300";
                transitHeadline = "Scheduled · Awaiting Departure";
            }
            speedDisplay = "0";
            showLivePulse = "false";
            markerPos = "start";
            checkpointCity = originLabel + " Terminal";
        } else if ("Delayed".equalsIgnoreCase(rawStatus)) {
            liveStatusLabel = "Delayed";
            badgeClass = "bg-amber-500/15 text-amber-200 border-amber-500/40";
            statusTextClass = "text-amber-400";
            speedDisplay = "64";
            showLivePulse = "true";
            markerPos = "mid";
            transitHeadline = "Delayed (" + checkpointCity + ")";
        } else {
            liveStatusLabel = "On Time";
            badgeClass = "bg-emerald-500/20 text-emerald-400 border-emerald-500/40";
            statusTextClass = "text-emerald-400";
            speedDisplay = "82";
            showLivePulse = "true";
            markerPos = "mid";
            transitHeadline = "In Transit (" + checkpointCity + ")";
        }

        m.put("highwaySub", highwaySub);
        m.put("checkpointCity", checkpointCity);
        m.put("liveStatusLabel", liveStatusLabel);
        m.put("badgeClass", badgeClass);
        m.put("statusTextClass", statusTextClass);
        m.put("speedDisplay", speedDisplay);
        m.put("showLivePulse", showLivePulse);
        m.put("transitHeadline", transitHeadline);
        m.put("markerPos", markerPos);
        return m;
    }

    private LocalTime parseLocalTimeOrNull(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return null;
        }
        try {
            return LocalTime.parse(raw.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private int findOrCreateRoute(Connection conn, String depCity, String arrCity, String estimateTime)
            throws SQLException {
        String findSql = "SELECT Route_ID FROM route WHERE LOWER(Departure_City) = LOWER(?) AND LOWER(Arrival_City) = LOWER(?) LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(findSql)) {
            ps.setString(1, depCity);
            ps.setString(2, arrCity);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("Route_ID");
                }
            }
        }

        String insertSql = "INSERT INTO route (Departure_City, Arrival_City, Estimate_Time) VALUES (?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, depCity);
            ps.setString(2, arrCity);
            ps.setString(3, estimateTime);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return 1;
    }

    private Trip mapTrip(ResultSet rs) throws SQLException {
        Trip trip = new Trip(
                rs.getInt("Trip_ID"),
                rs.getString("Departure_Time"),
                rs.getString("Arrival_Time"),
                rs.getDouble("Fare"),
                rs.getString("Date"),
                rs.getInt("Bus_ID"),
                rs.getInt("Route_ID"),
                rs.getInt("Driver_ID"),
                rs.getString("Trip_Status"),
                rs.getString("Bus_Number"),
                rs.getString("Departure_City"),
                rs.getString("Arrival_City"),
                rs.getString("Driver_Name"));
        int booked = rs.getInt("Booked_Count");
        trip.setTotalSeat(VIP_COACH_SEATS);
        trip.setBookedSeatCount(booked);
        trip.setAvailableSeatCount(Math.max(0, VIP_COACH_SEATS - booked));
        trip.setEstimateTime(rs.getString("Estimate_Time"));
        return trip;
    }

    private List<Trip> buildSampleTrips() {
        List<Trip> samples = new ArrayList<>();
        Trip t1 = new Trip(1, "08:00:00", "12:00:00", 35.00, "2026-12-10", 1, 1, 1,
                "Available", "ABC1234", "Kuala Lumpur", "Johor Bahru", "Ahmad");
        t1.setTotalSeat(VIP_COACH_SEATS);
        t1.setBookedSeatCount(2);
        t1.setAvailableSeatCount(20);
        samples.add(t1);

        Trip t2 = new Trip(2, "10:30:00", "13:30:00", 18.00, "2026-12-11", 2, 2, 2,
                "Available", "XYZ5678", "Melaka", "Johor Bahru", "Razak");
        t2.setTotalSeat(VIP_COACH_SEATS);
        t2.setBookedSeatCount(1);
        t2.setAvailableSeatCount(21);
        samples.add(t2);

        Trip t3 = new Trip(3, "09:15:00", "14:15:00", 45.00, "2026-12-12", 3, 3, 3,
                "Available", "DEF9012", "Kuala Lumpur", "Penang", "Lim");
        t3.setTotalSeat(VIP_COACH_SEATS);
        t3.setBookedSeatCount(1);
        t3.setAvailableSeatCount(21);
        samples.add(t3);
        return samples;
    }

    private String normalizeTime(String time, String defaultTime) {
        if (time.isEmpty()) {
            return defaultTime;
        }
        return time.length() == 5 ? time + ":00" : time;
    }

    private String calculateEstimateTime(String depTime, String arrTime) {
        try {
            String[] depParts = depTime.split(":");
            String[] arrParts = arrTime.split(":");
            int depMinutes = Integer.parseInt(depParts[0]) * 60 + Integer.parseInt(depParts[1]);
            int arrMinutes = Integer.parseInt(arrParts[0]) * 60 + Integer.parseInt(arrParts[1]);
            int diff = arrMinutes - depMinutes;
            if (diff <= 0) {
                diff += 24 * 60;
            }
            int hours = diff / 60;
            int mins = diff % 60;
            if (mins == 0) {
                return hours + (hours == 1 ? " Hour" : " Hours");
            }
            return hours + "h " + mins + "m";
        } catch (Exception e) {
            return "4 Hours";
        }
    }

    private Double parsePositiveFare(String priceStr) {
        if (priceStr == null || priceStr.trim().isEmpty()) {
            return null;
        }
        String clean = priceStr.replaceAll("[^0-9.]", "");
        if (clean.isEmpty()) {
            return null;
        }
        try {
            double val = Double.parseDouble(clean);
            return val > 0 ? val : null;
        } catch (NumberFormatException e) {
            return null;
        }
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
