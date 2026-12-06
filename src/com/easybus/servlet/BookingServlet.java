package com.easybus.servlet;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.easybus.model.Booking;
import com.easybus.model.Passenger;
import com.easybus.model.Seat;
import com.easybus.model.Trip;
import com.easybus.util.DBConnection;

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String[] CABIN_SEATS = {
            "1A", "1B", "1C",
            "2A", "2B", "2C",
            "3A", "3B", "3C",
            "4A", "4B", "4C",
            "5A", "5B", "5C",
            "6A", "6B", "6C",
            "7A", "7B", "7C", "7D"
    };
    private static final Set<String> CABIN_SEAT_SET = new HashSet<>(Arrays.asList(CABIN_SEATS));
    private static final Set<String> VALID_STATUSES = new HashSet<>(
            Arrays.asList("Pending", "Confirmed", "Completed", "Cancelled"));

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String view = request.getParameter("view");

        if ("seats".equals(view)) {
            showSeatSelection(request, response);
        } else if ("myBookings".equals(view)) {
            showMyBookings(request, response);
        } else if ("financial".equals(view)) {
            showFinancialDashboard(request, response);
        } else {
            showBookingManagement(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("bookSeat".equals(action)) {
            handleBookSeat(request, response);
        } else if ("updateStatus".equals(action)) {
            handleUpdateStatus(request, response);
        } else if ("bulkTripStatus".equals(action)) {
            handleBulkTripStatus(request, response);
        } else if ("cancel".equals(action)) {
            handleCancelBooking(request, response);
        } else {
            response.sendRedirect("BookingServlet?view=manage");
        }
    }

    private void showSeatSelection(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int tripId = parseIntOrDefault(request.getParameter("tripId"), 1);
        int pax = parseIntOrDefault(request.getParameter("pax"), 1);
        if (pax < 1) {
            pax = 1;
        } else if (pax > 5) {
            pax = 5;
        }

        HttpSession session = request.getSession();
        if (session.getAttribute("loggedPassenger") == null) {
            session.setAttribute("returnUrl", "BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax);
            request.setAttribute("requiresLogin", Boolean.TRUE);
        }

        Trip trip = null;
        List<Seat> seatList = new ArrayList<>();

        String tripSql = "SELECT t.Trip_ID, t.Departure_Time, t.Arrival_Time, t.Fare, t.Date, "
                       + "t.Bus_ID, t.Route_ID, t.Driver_ID, t.Trip_Status, "
                       + "b.Bus_Number, b.Total_Seat, r.Departure_City, r.Arrival_City, d.Driver_Name "
                       + "FROM trip t "
                       + "JOIN bus b ON t.Bus_ID = b.Bus_ID "
                       + "JOIN route r ON t.Route_ID = r.Route_ID "
                       + "JOIN driver d ON t.Driver_ID = d.Driver_ID "
                       + "WHERE t.Trip_ID = ?";

        String tripBookedSql = "SELECT Seat_Number FROM booking WHERE Trip_ID = ? AND Booking_Status <> 'Cancelled'";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(tripSql)) {
                ps.setInt(1, tripId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        trip = new Trip(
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
                        trip.setTotalSeat(CABIN_SEATS.length);
                    }
                }
            }

            if (trip != null) {
                Set<String> tripBookedSeats = new HashSet<>();
                try (PreparedStatement ps = conn.prepareStatement(tripBookedSql)) {
                    ps.setInt(1, tripId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            String seatNum = rs.getString("Seat_Number");
                            if (seatNum != null) {
                                tripBookedSeats.add(seatNum.trim().toUpperCase());
                            }
                        }
                    }
                }

                for (int i = 0; i < CABIN_SEATS.length; i++) {
                    String code = CABIN_SEATS[i];
                    String status = tripBookedSeats.contains(code) ? "Booked" : "Available";
                    seatList.add(new Seat(i + 1, code, status, trip.getBusId()));
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample seats.");
        }

        if (trip == null) {
            trip = new Trip(1, "08:00:00", "12:00:00", 35.00, "2026-12-10", 1, 1, 1,
                    "Available", "ABC1234", "Kuala Lumpur", "Johor Bahru", "Ahmad");
            trip.setTotalSeat(CABIN_SEATS.length);
        }
        if (seatList.isEmpty()) {
            seatList = buildSampleSeats(trip.getBusId());
        }

        request.setAttribute("trip", trip);
        request.setAttribute("seatList", seatList);
        request.setAttribute("pax", String.valueOf(pax));
        request.setAttribute("tripExpired", Boolean.valueOf(isPastTripDate(trip.getDate())));
        request.getRequestDispatcher("/seat-selection.jsp").forward(request, response);
    }

    private void showMyBookings(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Passenger logged = (Passenger) session.getAttribute("loggedPassenger");
        if (logged == null) {
            session.setAttribute("returnUrl", "BookingServlet?view=myBookings");
            response.sendRedirect("index.jsp?auth=login&error=authRequired");
            return;
        }
        int passengerId = logged.getPassengerId();

        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.Booking_ID, b.Booking_Date, b.Booking_Status, b.Booking_TotalAmount, "
                   + "b.Passenger_ID, b.Trip_ID, b.Seat_Number, b.Payment_Method, "
                   + "p.Passenger_Name, p.Passenger_Email, p.Passenger_PhoneNum, "
                   + "bus.Bus_Number, t.Date AS Trip_Date, t.Departure_Time, t.Arrival_Time, "
                   + "CONCAT(r.Departure_City, ' → ', r.Arrival_City) AS Route_Summary "
                   + "FROM booking b "
                   + "JOIN passenger p ON b.Passenger_ID = p.Passenger_ID "
                   + "JOIN trip t ON b.Trip_ID = t.Trip_ID "
                   + "JOIN bus ON t.Bus_ID = bus.Bus_ID "
                   + "JOIN route r ON t.Route_ID = r.Route_ID "
                   + "WHERE b.Passenger_ID = ? "
                   + "ORDER BY b.Booking_ID DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, passengerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBooking(rs));
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample bookings.");
            list = buildSampleBookings(true);
        }

        request.setAttribute("bookingList", list);
        request.getRequestDispatcher("/my-bookings.jsp").forward(request, response);
    }

    private void showBookingManagement(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getSession().getAttribute("loggedAdmin") == null) {
            redirectToAdminLogin(request, response);
            return;
        }

        String q = trimOrEmpty(request.getParameter("q"));
        String statusFilter = trimOrEmpty(request.getParameter("statusFilter"));
        if (statusFilter.isEmpty()) {
            statusFilter = "All";
        }
        int tripIdFilter = parseIntOrDefault(request.getParameter("tripId"), 0);

        List<Booking> allBookings = new ArrayList<>();
        String sql = "SELECT b.Booking_ID, b.Booking_Date, b.Booking_Status, b.Booking_TotalAmount, "
                   + "b.Passenger_ID, b.Trip_ID, b.Seat_Number, b.Payment_Method, "
                   + "p.Passenger_Name, p.Passenger_Email, p.Passenger_PhoneNum, "
                   + "bus.Bus_Number, t.Date AS Trip_Date, t.Departure_Time, t.Arrival_Time, "
                   + "CONCAT(r.Departure_City, ' → ', r.Arrival_City) AS Route_Summary "
                   + "FROM booking b "
                   + "JOIN passenger p ON b.Passenger_ID = p.Passenger_ID "
                   + "JOIN trip t ON b.Trip_ID = t.Trip_ID "
                   + "JOIN bus ON t.Bus_ID = bus.Bus_ID "
                   + "JOIN route r ON t.Route_ID = r.Route_ID "
                   + "ORDER BY b.Booking_ID DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                allBookings.add(mapBooking(rs));
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample bookings.");
            allBookings = buildSampleBookings(false);
        }

        int totalCount = 0;
        int pendingCount = 0;
        int confirmedCount = 0;
        int cancelledCount = 0;
        double collectedRevenue = 0.0;
        double pendingRevenue = 0.0;
        int activeTickets = 0;

        List<Booking> filteredList = new ArrayList<>();
        String qLower = q.toLowerCase();

        for (Booking b : allBookings) {
            if (tripIdFilter > 0 && b.getTripId() != tripIdFilter) {
                continue;
            }
            totalCount++;
            String status = b.getBookingStatus() != null ? b.getBookingStatus() : "Pending";
            if ("Pending".equalsIgnoreCase(status)) {
                pendingCount++;
                pendingRevenue += b.getBookingTotalAmount();
            } else if ("Confirmed".equalsIgnoreCase(status) || "Completed".equalsIgnoreCase(status)) {
                confirmedCount++;
                collectedRevenue += b.getBookingTotalAmount();
            } else if ("Cancelled".equalsIgnoreCase(status)) {
                cancelledCount++;
            }

            if (!"Cancelled".equalsIgnoreCase(status)) {
                activeTickets++;
            }

            boolean matchesStatus = "All".equalsIgnoreCase(statusFilter)
                    || ("ConfirmedDone".equalsIgnoreCase(statusFilter)
                        && ("Confirmed".equalsIgnoreCase(status) || "Completed".equalsIgnoreCase(status)))
                    || status.equalsIgnoreCase(statusFilter);
            boolean matchesQuery = qLower.isEmpty()
                    || ("bk-" + b.getBookingId()).contains(qLower)
                    || String.valueOf(b.getBookingId()).contains(qLower)
                    || safeLower(b.getPassengerName()).contains(qLower)
                    || safeLower(b.getPassengerEmail()).contains(qLower)
                    || safeLower(b.getBusNumber()).contains(qLower)
                    || safeLower(b.getRouteSummary()).contains(qLower);

            if (matchesStatus && matchesQuery) {
                filteredList.add(b);
            }
        }

        double activeRevenue = collectedRevenue + pendingRevenue;
        double avgConfirmedTicket = confirmedCount > 0 ? collectedRevenue / confirmedCount : 0.0;

        request.setAttribute("bookingList", filteredList);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("confirmedCount", confirmedCount);
        request.setAttribute("cancelledCount", cancelledCount);
        request.setAttribute("activeTickets", activeTickets);
        request.setAttribute("collectedRevenue", collectedRevenue);
        request.setAttribute("pendingRevenue", pendingRevenue);
        request.setAttribute("activeRevenue", activeRevenue);
        request.setAttribute("avgTicketValue", avgConfirmedTicket);
        request.setAttribute("q", q);
        request.setAttribute("statusFilter", statusFilter);
        request.setAttribute("tripIdFilter", tripIdFilter);
        request.getRequestDispatcher("/booking-management.jsp").forward(request, response);
    }

    private void showFinancialDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (request.getSession().getAttribute("loggedAdmin") == null) {
            redirectToAdminLogin(request, response);
            return;
        }

        String fromDate = parseIsoDateOrEmpty(request.getParameter("fromDate"));
        String toDate = parseIsoDateOrEmpty(request.getParameter("toDate"));
        if (!fromDate.isEmpty() && !toDate.isEmpty() && fromDate.compareTo(toDate) > 0) {
            String tmp = fromDate;
            fromDate = toDate;
            toDate = tmp;
        }

        List<String> dateParams = new ArrayList<>();
        StringBuilder summaryDateClause = new StringBuilder();
        StringBuilder joinedDateClause = new StringBuilder();
        if (!fromDate.isEmpty()) {
            summaryDateClause.append(" AND Booking_Date >= ?");
            joinedDateClause.append(" AND b.Booking_Date >= ?");
            dateParams.add(fromDate);
        }
        if (!toDate.isEmpty()) {
            summaryDateClause.append(" AND Booking_Date <= ?");
            joinedDateClause.append(" AND b.Booking_Date <= ?");
            dateParams.add(toDate);
        }

        int confirmedTickets = 0;
        double collectedRevenue = 0.0;
        int pendingTickets = 0;
        double pendingRevenue = 0.0;
        int cancelledCount = 0;
        List<Map<String, Object>> routeBreakdown = new ArrayList<>();
        List<Map<String, Object>> paymentBreakdown = new ArrayList<>();

        String summarySql = "SELECT "
                          + "SUM(CASE WHEN Booking_Status IN ('Confirmed','Completed') THEN 1 ELSE 0 END) AS confirmed_cnt, "
                          + "COALESCE(SUM(CASE WHEN Booking_Status IN ('Confirmed','Completed') THEN Booking_TotalAmount ELSE 0 END), 0) AS collected_rev, "
                          + "SUM(CASE WHEN Booking_Status = 'Pending' THEN 1 ELSE 0 END) AS pending_cnt, "
                          + "COALESCE(SUM(CASE WHEN Booking_Status = 'Pending' THEN Booking_TotalAmount ELSE 0 END), 0) AS pending_rev, "
                          + "SUM(CASE WHEN Booking_Status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_cnt "
                          + "FROM booking WHERE 1=1" + summaryDateClause;

        String routeSql = "SELECT r.Departure_City, r.Arrival_City, "
                        + "SUM(CASE WHEN b.Booking_Status IN ('Confirmed','Completed') THEN 1 ELSE 0 END) AS tickets, "
                        + "COALESCE(SUM(CASE WHEN b.Booking_Status IN ('Confirmed','Completed') THEN b.Booking_TotalAmount ELSE 0 END), 0) AS route_rev, "
                        + "COALESCE(SUM(CASE WHEN b.Booking_Status = 'Pending' THEN b.Booking_TotalAmount ELSE 0 END), 0) AS pending_rev, "
                        + "COALESCE(AVG(CASE WHEN b.Booking_Status IN ('Confirmed','Completed') THEN b.Booking_TotalAmount END), AVG(b.Booking_TotalAmount), 0) AS avg_fare "
                        + "FROM booking b "
                        + "JOIN trip t ON b.Trip_ID = t.Trip_ID "
                        + "JOIN route r ON t.Route_ID = r.Route_ID "
                        + "WHERE b.Booking_Status <> 'Cancelled'" + joinedDateClause + " "
                        + "GROUP BY r.Route_ID, r.Departure_City, r.Arrival_City "
                        + "ORDER BY route_rev DESC, pending_rev DESC";

        String paymentSql = "SELECT COALESCE(NULLIF(TRIM(b.Payment_Method), ''), 'FPX Online Banking') AS pay_method, "
                          + "SUM(CASE WHEN b.Booking_Status IN ('Confirmed','Completed') THEN 1 ELSE 0 END) AS confirmed_cnt, "
                          + "COALESCE(SUM(CASE WHEN b.Booking_Status IN ('Confirmed','Completed') THEN b.Booking_TotalAmount ELSE 0 END), 0) AS collected_rev, "
                          + "SUM(CASE WHEN b.Booking_Status = 'Pending' THEN 1 ELSE 0 END) AS pending_cnt, "
                          + "COALESCE(SUM(CASE WHEN b.Booking_Status = 'Pending' THEN b.Booking_TotalAmount ELSE 0 END), 0) AS pending_rev "
                          + "FROM booking b "
                          + "WHERE b.Booking_Status <> 'Cancelled'" + joinedDateClause + " "
                          + "GROUP BY pay_method "
                          + "ORDER BY collected_rev DESC, pending_rev DESC";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(summarySql)) {
                for (int i = 0; i < dateParams.size(); i++) {
                    ps.setString(i + 1, dateParams.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        confirmedTickets = rs.getInt("confirmed_cnt");
                        collectedRevenue = rs.getDouble("collected_rev");
                        pendingTickets = rs.getInt("pending_cnt");
                        pendingRevenue = rs.getDouble("pending_rev");
                        cancelledCount = rs.getInt("cancelled_cnt");
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(routeSql)) {
                for (int i = 0; i < dateParams.size(); i++) {
                    ps.setString(i + 1, dateParams.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        double rev = rs.getDouble("route_rev");
                        double pend = rs.getDouble("pending_rev");
                        int pct = collectedRevenue > 0 ? (int) Math.round((rev * 100.0) / collectedRevenue) : 0;
                        Map<String, Object> row = new HashMap<>();
                        row.put("routeLabel", rs.getString("Departure_City") + " → " + rs.getString("Arrival_City"));
                        row.put("tickets", rs.getInt("tickets"));
                        row.put("fare", rs.getDouble("avg_fare"));
                        row.put("revenue", rev);
                        row.put("pendingRevenue", pend);
                        row.put("sharePercent", pct);
                        routeBreakdown.add(row);
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(paymentSql)) {
                for (int i = 0; i < dateParams.size(); i++) {
                    ps.setString(i + 1, dateParams.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        double rev = rs.getDouble("collected_rev");
                        int pct = collectedRevenue > 0 ? (int) Math.round((rev * 100.0) / collectedRevenue) : 0;
                        Map<String, Object> row = new HashMap<>();
                        row.put("paymentMethod", rs.getString("pay_method"));
                        row.put("confirmedTickets", rs.getInt("confirmed_cnt"));
                        row.put("collectedRevenue", rev);
                        row.put("pendingTickets", rs.getInt("pending_cnt"));
                        row.put("pendingRevenue", rs.getDouble("pending_rev"));
                        row.put("sharePercent", pct);
                        paymentBreakdown.add(row);
                    }
                }
            }
        } catch (SQLException e) {
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample report.");
            confirmedTickets = 2;
            collectedRevenue = 80.00;
            pendingTickets = 2;
            pendingRevenue = 53.00;
            cancelledCount = 1;

            Map<String, Object> r1 = new HashMap<>();
            r1.put("routeLabel", "Kuala Lumpur → Penang");
            r1.put("tickets", 1);
            r1.put("fare", 45.00);
            r1.put("revenue", 45.00);
            r1.put("pendingRevenue", 0.00);
            r1.put("sharePercent", 56);
            routeBreakdown.add(r1);
            Map<String, Object> r2 = new HashMap<>();
            r2.put("routeLabel", "Kuala Lumpur → Johor Bahru");
            r2.put("tickets", 1);
            r2.put("fare", 35.00);
            r2.put("revenue", 35.00);
            r2.put("pendingRevenue", 35.00);
            r2.put("sharePercent", 44);
            routeBreakdown.add(r2);
            Map<String, Object> r3 = new HashMap<>();
            r3.put("routeLabel", "Melaka → Johor Bahru");
            r3.put("tickets", 0);
            r3.put("fare", 18.00);
            r3.put("revenue", 0.00);
            r3.put("pendingRevenue", 18.00);
            r3.put("sharePercent", 0);
            routeBreakdown.add(r3);

            Map<String, Object> p1 = new HashMap<>();
            p1.put("paymentMethod", "Credit / Debit Card");
            p1.put("confirmedTickets", 1);
            p1.put("collectedRevenue", 45.00);
            p1.put("pendingTickets", 0);
            p1.put("pendingRevenue", 0.00);
            p1.put("sharePercent", 56);
            paymentBreakdown.add(p1);
            Map<String, Object> p2 = new HashMap<>();
            p2.put("paymentMethod", "FPX Online Banking");
            p2.put("confirmedTickets", 1);
            p2.put("collectedRevenue", 35.00);
            p2.put("pendingTickets", 0);
            p2.put("pendingRevenue", 0.00);
            p2.put("sharePercent", 44);
            paymentBreakdown.add(p2);
            Map<String, Object> p3 = new HashMap<>();
            p3.put("paymentMethod", "Cash on Board");
            p3.put("confirmedTickets", 0);
            p3.put("collectedRevenue", 0.00);
            p3.put("pendingTickets", 2);
            p3.put("pendingRevenue", 53.00);
            p3.put("sharePercent", 0);
            paymentBreakdown.add(p3);
        }

        double avgTicket = confirmedTickets > 0 ? collectedRevenue / confirmedTickets : 0.0;

        request.setAttribute("confirmedTickets", confirmedTickets);
        request.setAttribute("collectedRevenue", collectedRevenue);
        request.setAttribute("pendingTickets", pendingTickets);
        request.setAttribute("pendingRevenue", pendingRevenue);
        request.setAttribute("cancelledCount", cancelledCount);
        request.setAttribute("totalTickets", confirmedTickets);
        request.setAttribute("totalRevenue", collectedRevenue);
        request.setAttribute("avgTicketValue", avgTicket);
        request.setAttribute("routeBreakdown", routeBreakdown);
        request.setAttribute("paymentBreakdown", paymentBreakdown);
        request.setAttribute("fromDate", fromDate);
        request.setAttribute("toDate", toDate);
        request.getRequestDispatcher("/financial-dashboard.jsp").forward(request, response);
    }

    private void handleBookSeat(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        int tripId = parseIntOrDefault(request.getParameter("tripId"), 1);
        int pax = parseIntOrDefault(request.getParameter("pax"), 1);
        if (pax < 1) {
            pax = 1;
        } else if (pax > 5) {
            pax = 5;
        }

        Passenger logged = (Passenger) session.getAttribute("loggedPassenger");
        if (logged == null) {
            session.setAttribute("returnUrl", "BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax);
            response.sendRedirect("index.jsp?auth=login&error=authRequired");
            return;
        }
        int passengerId = logged.getPassengerId();

        String[] rawSeats = request.getParameterValues("seatNumber");
        Set<String> seatSet = new LinkedHashSet<>();
        if (rawSeats != null) {
            for (String s : rawSeats) {
                if (s != null && !s.trim().isEmpty()) {
                    String normalized = s.trim().toUpperCase();
                    if (CABIN_SEAT_SET.contains(normalized)) {
                        seatSet.add(normalized);
                    }
                }
            }
        }
        if (seatSet.isEmpty()) {
            response.sendRedirect("BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax + "&error=noSeat");
            return;
        }
        if (seatSet.size() > pax) {
            response.sendRedirect("BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax + "&error=tooMany");
            return;
        }

        String paymentMethod = trimOrEmpty(request.getParameter("paymentMethod"));
        if (paymentMethod.isEmpty()) {
            paymentMethod = "FPX Online Banking";
        }
        String initialStatus = "Cash on Board".equalsIgnoreCase(paymentMethod) ? "Pending" : "Confirmed";

        String tripLookupSql = "SELECT Fare, Bus_ID, Trip_Status, Date FROM trip WHERE Trip_ID = ?";
        String checkBookedSql = "SELECT COUNT(*) FROM booking WHERE Trip_ID = ? AND Seat_Number = ? AND Booking_Status <> 'Cancelled'";
        String insertBookingSql = "INSERT INTO booking (Booking_Date, Booking_Status, Booking_TotalAmount, Passenger_ID, Trip_ID, Seat_Number, Payment_Method) "
                                + "VALUES (CURDATE(), ?, ?, ?, ?, ?, ?)";
        String updateSeatSql = "UPDATE seat SET Seat_Status = 'Booked' WHERE Bus_ID = ? AND Seat_Number = ?";
        String insertSeatSql = "INSERT INTO seat (Seat_Number, Seat_Status, Bus_ID) VALUES (?, 'Booked', ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                double fare = 35.00;
                int busId = 1;
                String tripStatus = null;
                String tripDate = null;

                try (PreparedStatement ps = conn.prepareStatement(tripLookupSql)) {
                    ps.setInt(1, tripId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            fare = rs.getDouble("Fare");
                            busId = rs.getInt("Bus_ID");
                            tripStatus = rs.getString("Trip_Status");
                            tripDate = rs.getString("Date");
                        }
                    }
                }

                if (isPastTripDate(tripDate)) {
                    rollbackQuietly(conn);
                    response.sendRedirect("BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax + "&error=expired");
                    return;
                }
                if (tripStatus == null || !"Available".equalsIgnoreCase(tripStatus)) {
                    rollbackQuietly(conn);
                    response.sendRedirect("BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax + "&error=unavailable");
                    return;
                }

                for (String seatNumber : seatSet) {
                    try (PreparedStatement checkPs = conn.prepareStatement(checkBookedSql)) {
                        checkPs.setInt(1, tripId);
                        checkPs.setString(2, seatNumber);
                        try (ResultSet rs = checkPs.executeQuery()) {
                            if (rs.next() && rs.getInt(1) > 0) {
                                rollbackQuietly(conn);
                                response.sendRedirect("BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax + "&error=taken");
                                return;
                            }
                        }
                    }
                }

                for (String seatNumber : seatSet) {
                    try (PreparedStatement ps = conn.prepareStatement(insertBookingSql)) {
                        ps.setString(1, initialStatus);
                        ps.setDouble(2, fare);
                        ps.setInt(3, passengerId);
                        ps.setInt(4, tripId);
                        ps.setString(5, seatNumber);
                        ps.setString(6, paymentMethod);
                        ps.executeUpdate();
                    }

                    int updated;
                    try (PreparedStatement ps = conn.prepareStatement(updateSeatSql)) {
                        ps.setInt(1, busId);
                        ps.setString(2, seatNumber);
                        updated = ps.executeUpdate();
                    }

                    if (updated == 0) {
                        try (PreparedStatement ps = conn.prepareStatement(insertSeatSql)) {
                            ps.setString(1, seatNumber);
                            ps.setInt(2, busId);
                            ps.executeUpdate();
                        }
                    }
                }

                syncTripCapacityStatus(conn, tripId);
                conn.commit();
                response.sendRedirect("BookingServlet?view=myBookings&booked=1");
            } catch (SQLException e) {
                rollbackQuietly(conn);
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("[EasyBus] BookingServlet.handleBookSeat failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("BookingServlet?view=seats&tripId=" + tripId + "&pax=" + pax + "&error=db");
        }
    }

    private void handleUpdateStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (request.getSession().getAttribute("loggedAdmin") == null) {
            response.sendRedirect("admin-login.jsp?error=adminAuth");
            return;
        }

        int bookingId = parseIntOrDefault(request.getParameter("bookingId"), 0);
        String status = trimOrEmpty(request.getParameter("status"));
        String q = trimOrEmpty(request.getParameter("q"));
        String statusFilter = trimOrEmpty(request.getParameter("statusFilter"));
        int tripIdFilter = parseIntOrDefault(request.getParameter("tripIdFilter"), 0);

        if (!VALID_STATUSES.contains(status)) {
            response.sendRedirect(buildManageRedirect("error=invalidStatus", q, statusFilter, tripIdFilter));
            return;
        }

        String infoSql = "SELECT b.Trip_ID, b.Seat_Number, t.Trip_Status FROM booking b "
                       + "JOIN trip t ON b.Trip_ID = t.Trip_ID WHERE b.Booking_ID = ?";
        String conflictSql = "SELECT COUNT(*) FROM booking WHERE Trip_ID = ? AND Seat_Number = ? AND Booking_Status <> 'Cancelled' AND Booking_ID <> ?";
        String updateSql = "UPDATE booking SET Booking_Status = ? WHERE Booking_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            int tripId = 0;
            String seatNumber = null;
            String tripStatus = null;
            try (PreparedStatement ps = conn.prepareStatement(infoSql)) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        tripId = rs.getInt("Trip_ID");
                        seatNumber = rs.getString("Seat_Number");
                        tripStatus = rs.getString("Trip_Status");
                    }
                }
            }

            if (!"Cancelled".equalsIgnoreCase(status) && "Cancelled".equalsIgnoreCase(tripStatus)) {
                response.sendRedirect(buildManageRedirect("error=tripCancelled", q, statusFilter, tripIdFilter));
                return;
            }

            if (!"Cancelled".equalsIgnoreCase(status) && tripId > 0 && seatNumber != null) {
                try (PreparedStatement cps = conn.prepareStatement(conflictSql)) {
                    cps.setInt(1, tripId);
                    cps.setString(2, seatNumber);
                    cps.setInt(3, bookingId);
                    try (ResultSet crs = cps.executeQuery()) {
                        if (crs.next() && crs.getInt(1) > 0) {
                            response.sendRedirect(buildManageRedirect("error=seatTaken", q, statusFilter, tripIdFilter));
                            return;
                        }
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, status);
                ps.setInt(2, bookingId);
                ps.executeUpdate();
            }

            if ("Cancelled".equalsIgnoreCase(status)) {
                syncSeatStatusForBooking(conn, bookingId, "Available");
            } else {
                syncSeatStatusForBooking(conn, bookingId, "Booked");
            }
            if (tripId > 0) {
                syncTripCapacityStatus(conn, tripId);
            }

            response.sendRedirect(buildManageRedirect("updated=1", q, statusFilter, tripIdFilter));
        } catch (SQLException e) {
            System.err.println("[EasyBus] BookingServlet.handleUpdateStatus failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(buildManageRedirect("error=db", q, statusFilter, tripIdFilter));
        }
    }

    private void handleBulkTripStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (request.getSession().getAttribute("loggedAdmin") == null) {
            response.sendRedirect("admin-login.jsp?error=adminAuth");
            return;
        }

        int tripId = parseIntOrDefault(request.getParameter("tripId"), 0);
        String bulkMode = trimOrEmpty(request.getParameter("bulkMode"));
        String q = trimOrEmpty(request.getParameter("q"));
        String statusFilter = trimOrEmpty(request.getParameter("statusFilter"));
        int tripIdFilter = parseIntOrDefault(request.getParameter("tripIdFilter"), tripId);

        if (tripId <= 0 || (!"cancelAll".equals(bulkMode) && !"completeConfirmed".equals(bulkMode))) {
            response.sendRedirect(buildManageRedirect("error=invalidStatus", q, statusFilter, tripIdFilter));
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            if ("cancelAll".equals(bulkMode)) {
                int busId = 0;
                List<String> affectedSeats = new ArrayList<>();
                String lookupSql = "SELECT DISTINCT t.Bus_ID, b.Seat_Number FROM booking b "
                                 + "JOIN trip t ON b.Trip_ID = t.Trip_ID "
                                 + "WHERE b.Trip_ID = ? AND b.Booking_Status <> 'Cancelled'";
                try (PreparedStatement ps = conn.prepareStatement(lookupSql)) {
                    ps.setInt(1, tripId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            busId = rs.getInt("Bus_ID");
                            String seat = rs.getString("Seat_Number");
                            if (seat != null && !seat.isEmpty()) {
                                affectedSeats.add(seat);
                            }
                        }
                    }
                }

                int updatedCount;
                String cancelSql = "UPDATE booking SET Booking_Status = 'Cancelled' "
                                 + "WHERE Trip_ID = ? AND Booking_Status <> 'Cancelled'";
                try (PreparedStatement ps = conn.prepareStatement(cancelSql)) {
                    ps.setInt(1, tripId);
                    updatedCount = ps.executeUpdate();
                }

                if (busId > 0 && !affectedSeats.isEmpty()) {
                    String otherActiveSql = "SELECT COUNT(*) FROM booking b JOIN trip t ON b.Trip_ID = t.Trip_ID "
                                          + "WHERE t.Bus_ID = ? AND b.Seat_Number = ? AND b.Booking_Status <> 'Cancelled'";
                    String seatSql = "UPDATE seat SET Seat_Status = 'Available' WHERE Bus_ID = ? AND Seat_Number = ?";
                    for (String seatNumber : affectedSeats) {
                        boolean stillHeld = false;
                        try (PreparedStatement checkPs = conn.prepareStatement(otherActiveSql)) {
                            checkPs.setInt(1, busId);
                            checkPs.setString(2, seatNumber);
                            try (ResultSet crs = checkPs.executeQuery()) {
                                if (crs.next() && crs.getInt(1) > 0) {
                                    stillHeld = true;
                                }
                            }
                        }
                        if (!stillHeld) {
                            try (PreparedStatement seatPs = conn.prepareStatement(seatSql)) {
                                seatPs.setInt(1, busId);
                                seatPs.setString(2, seatNumber);
                                seatPs.executeUpdate();
                            }
                        }
                    }
                }

                syncTripCapacityStatus(conn, tripId);
                response.sendRedirect(buildManageRedirect("bulkCancelled=" + updatedCount, q, statusFilter, tripIdFilter));
                return;
            }

            int updatedCount;
            String completeSql = "UPDATE booking SET Booking_Status = 'Completed' "
                               + "WHERE Trip_ID = ? AND Booking_Status = 'Confirmed'";
            try (PreparedStatement ps = conn.prepareStatement(completeSql)) {
                ps.setInt(1, tripId);
                updatedCount = ps.executeUpdate();
            }
            response.sendRedirect(buildManageRedirect("bulkCompleted=" + updatedCount, q, statusFilter, tripIdFilter));
        } catch (SQLException e) {
            System.err.println("[EasyBus] BookingServlet.handleBulkTripStatus failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(buildManageRedirect("error=db", q, statusFilter, tripIdFilter));
        }
    }

    private void handleCancelBooking(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        Passenger logged = (Passenger) session.getAttribute("loggedPassenger");
        if (logged == null) {
            session.setAttribute("returnUrl", "BookingServlet?view=myBookings");
            response.sendRedirect("index.jsp?auth=login&error=authRequired");
            return;
        }

        int bookingId = parseIntOrDefault(request.getParameter("bookingId"), 0);
        String lookupTripSql = "SELECT b.Trip_ID, b.Booking_Status, t.Date "
                             + "FROM booking b JOIN trip t ON b.Trip_ID = t.Trip_ID "
                             + "WHERE b.Booking_ID = ? AND b.Passenger_ID = ?";
        String updateSql = "UPDATE booking SET Booking_Status = 'Cancelled' "
                         + "WHERE Booking_ID = ? AND Passenger_ID = ? AND Booking_Status NOT IN ('Cancelled', 'Completed')";

        try (Connection conn = DBConnection.getConnection()) {
            int tripId = 0;
            String currentStatus = null;
            String tripDate = null;
            boolean found = false;
            try (PreparedStatement ps = conn.prepareStatement(lookupTripSql)) {
                ps.setInt(1, bookingId);
                ps.setInt(2, logged.getPassengerId());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        found = true;
                        tripId = rs.getInt("Trip_ID");
                        currentStatus = rs.getString("Booking_Status");
                        tripDate = rs.getString("Date");
                    }
                }
            }

            if (!found || "Completed".equalsIgnoreCase(currentStatus)
                    || "Cancelled".equalsIgnoreCase(currentStatus) || isPastTripDate(tripDate)) {
                response.sendRedirect("BookingServlet?view=myBookings&error=cannotCancel");
                return;
            }

            int updatedRows;
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setInt(1, bookingId);
                ps.setInt(2, logged.getPassengerId());
                updatedRows = ps.executeUpdate();
            }
            if (updatedRows <= 0) {
                response.sendRedirect("BookingServlet?view=myBookings&error=cannotCancel");
                return;
            }

            syncSeatStatusForBooking(conn, bookingId, "Available");
            if (tripId > 0) {
                syncTripCapacityStatus(conn, tripId);
            }
            response.sendRedirect("BookingServlet?view=myBookings&cancelled=1");
        } catch (SQLException e) {
            System.err.println("[EasyBus] BookingServlet.handleCancelBooking failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("BookingServlet?view=myBookings&error=db");
        }
    }

    private void syncSeatStatusForBooking(Connection conn, int bookingId, String newSeatStatus) throws SQLException {
        String lookupSql = "SELECT t.Bus_ID, b.Seat_Number FROM booking b "
                         + "JOIN trip t ON b.Trip_ID = t.Trip_ID WHERE b.Booking_ID = ?";
        String otherActiveSql = "SELECT COUNT(*) FROM booking b JOIN trip t ON b.Trip_ID = t.Trip_ID "
                              + "WHERE t.Bus_ID = ? AND b.Seat_Number = ? AND b.Booking_Status <> 'Cancelled'";
        String seatSql = "UPDATE seat SET Seat_Status = ? WHERE Bus_ID = ? AND Seat_Number = ?";

        try (PreparedStatement ps = conn.prepareStatement(lookupSql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int busId = rs.getInt("Bus_ID");
                    String seatNumber = rs.getString("Seat_Number");
                    if (seatNumber != null && !seatNumber.isEmpty()) {
                        String effectiveStatus = newSeatStatus;
                        if ("Available".equalsIgnoreCase(newSeatStatus)) {
                            try (PreparedStatement checkPs = conn.prepareStatement(otherActiveSql)) {
                                checkPs.setInt(1, busId);
                                checkPs.setString(2, seatNumber);
                                try (ResultSet crs = checkPs.executeQuery()) {
                                    if (crs.next() && crs.getInt(1) > 0) {
                                        effectiveStatus = "Booked";
                                    }
                                }
                            }
                        }
                        try (PreparedStatement seatPs = conn.prepareStatement(seatSql)) {
                            seatPs.setString(1, effectiveStatus);
                            seatPs.setInt(2, busId);
                            seatPs.setString(3, seatNumber);
                            seatPs.executeUpdate();
                        }
                    }
                }
            }
        }
    }

    private void redirectToAdminLogin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String target = "BookingServlet";
        String query = request.getQueryString();
        if (query != null && !query.isEmpty()) {
            target = target + "?" + query;
        }
        request.getSession().setAttribute("adminReturnUrl", target);
        response.sendRedirect("admin-login.jsp?error=adminAuth");
    }

    private String buildManageRedirect(String flagParam, String q, String statusFilter, int tripIdFilter) {
        StringBuilder sb = new StringBuilder("BookingServlet?view=manage&").append(flagParam);
        if (q != null && !q.isEmpty()) {
            sb.append("&q=").append(URLEncoder.encode(q, StandardCharsets.UTF_8));
        }
        if (statusFilter != null && !statusFilter.isEmpty() && !"All".equalsIgnoreCase(statusFilter)) {
            sb.append("&statusFilter=").append(URLEncoder.encode(statusFilter, StandardCharsets.UTF_8));
        }
        if (tripIdFilter > 0) {
            sb.append("&tripId=").append(tripIdFilter);
        }
        return sb.toString();
    }

    private void syncTripCapacityStatus(Connection conn, int tripId) throws SQLException {
        String statusSql = "SELECT Trip_Status FROM trip WHERE Trip_ID = ?";
        String countSql = "SELECT COUNT(*) FROM booking WHERE Trip_ID = ? AND Booking_Status <> 'Cancelled'";
        String updateSql = "UPDATE trip SET Trip_Status = ? WHERE Trip_ID = ?";

        String currentStatus = null;
        try (PreparedStatement ps = conn.prepareStatement(statusSql)) {
            ps.setInt(1, tripId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    currentStatus = rs.getString("Trip_Status");
                }
            }
        }
        if (currentStatus == null || "Cancelled".equalsIgnoreCase(currentStatus) || "Delayed".equalsIgnoreCase(currentStatus)) {
            return;
        }

        int booked = 0;
        try (PreparedStatement ps = conn.prepareStatement(countSql)) {
            ps.setInt(1, tripId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    booked = rs.getInt(1);
                }
            }
        }

        String nextStatus = booked >= CABIN_SEATS.length ? "Full" : "Available";
        if (!nextStatus.equalsIgnoreCase(currentStatus)) {
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, nextStatus);
                ps.setInt(2, tripId);
                ps.executeUpdate();
            }
        }
    }

    private Booking mapBooking(ResultSet rs) throws SQLException {
        Booking b = new Booking(
                rs.getInt("Booking_ID"),
                rs.getString("Booking_Date"),
                rs.getString("Booking_Status"),
                rs.getDouble("Booking_TotalAmount"),
                rs.getInt("Passenger_ID"),
                rs.getInt("Trip_ID"),
                rs.getString("Seat_Number"),
                rs.getString("Passenger_Name"),
                rs.getString("Bus_Number"),
                rs.getString("Route_Summary"));
        b.setPaymentMethod(rs.getString("Payment_Method"));
        b.setTripDate(rs.getString("Trip_Date"));
        b.setDepartureTime(rs.getString("Departure_Time"));
        b.setArrivalTime(rs.getString("Arrival_Time"));
        b.setPassengerEmail(rs.getString("Passenger_Email"));
        b.setPassengerPhone(rs.getString("Passenger_PhoneNum"));
        return b;
    }

    private List<Seat> buildSampleSeats(int busId) {
        List<Seat> list = new ArrayList<>();
        for (int i = 0; i < CABIN_SEATS.length; i++) {
            String status = ("2B".equals(CABIN_SEATS[i]) || "3A".equals(CABIN_SEATS[i])) ? "Booked" : "Available";
            list.add(new Seat(i + 1, CABIN_SEATS[i], status, busId));
        }
        return list;
    }

    private List<Booking> buildSampleBookings(boolean passengerOnly) {
        List<Booking> list = new ArrayList<>();
        Booking b1 = new Booking(1, "2026-11-20", "Confirmed", 35.00, 1, 1, "1C",
                "Ali bin Abu", "ABC1234", "Kuala Lumpur → Johor Bahru");
        b1.setTripDate("2026-12-10");
        b1.setDepartureTime("08:00:00");
        b1.setArrivalTime("12:00:00");
        b1.setPaymentMethod("FPX Online Banking");
        b1.setPassengerEmail("ali@example.com");
        b1.setPassengerPhone("011-12345678");
        list.add(b1);

        Booking b2 = new Booking(2, "2026-11-21", "Pending", 35.00, 1, 1, "2B",
                "Ali bin Abu", "ABC1234", "Kuala Lumpur → Johor Bahru");
        b2.setTripDate("2026-12-10");
        b2.setDepartureTime("08:00:00");
        b2.setArrivalTime("12:00:00");
        b2.setPaymentMethod("Cash on Board");
        b2.setPassengerEmail("ali@example.com");
        b2.setPassengerPhone("011-12345678");
        list.add(b2);

        if (!passengerOnly) {
            Booking b3 = new Booking(3, "2026-11-22", "Confirmed", 45.00, 2, 3, "2A",
                    "Siti Nurhaliza", "DEF9012", "Kuala Lumpur → Penang");
            b3.setTripDate("2026-12-12");
            b3.setDepartureTime("09:15:00");
            b3.setArrivalTime("14:15:00");
            b3.setPaymentMethod("Credit / Debit Card");
            b3.setPassengerEmail("siti@example.com");
            b3.setPassengerPhone("012-8877665");
            list.add(b3);

            Booking b4 = new Booking(4, "2026-11-23", "Pending", 18.00, 2, 2, "1A",
                    "Siti Nurhaliza", "XYZ5678", "Melaka → Johor Bahru");
            b4.setTripDate("2026-12-11");
            b4.setDepartureTime("10:30:00");
            b4.setArrivalTime("13:30:00");
            b4.setPaymentMethod("Cash on Board");
            b4.setPassengerEmail("siti@example.com");
            b4.setPassengerPhone("012-8877665");
            list.add(b4);

            Booking b5 = new Booking(5, "2026-11-24", "Cancelled", 45.00, 1, 5, "3B",
                    "Ali bin Abu", "DEF9012", "Kuala Lumpur → Penang");
            b5.setTripDate("2026-12-14");
            b5.setDepartureTime("20:00:00");
            b5.setArrivalTime("01:00:00");
            b5.setPaymentMethod("Touch 'n Go eWallet");
            b5.setPassengerEmail("ali@example.com");
            b5.setPassengerPhone("011-12345678");
            list.add(b5);
        }
        return list;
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

    private void rollbackQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignored) {
            }
        }
    }

    private String trimOrEmpty(String value) {
        return value == null ? "" : value.trim();
    }

    private String safeLower(String value) {
        return value == null ? "" : value.toLowerCase();
    }

    private String parseIsoDateOrEmpty(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return "";
        }
        try {
            return LocalDate.parse(raw.trim()).toString();
        } catch (Exception e) {
            return "";
        }
    }

    private boolean isPastTripDate(String tripDate) {
        if (tripDate == null || tripDate.trim().isEmpty()) {
            return false;
        }
        try {
            return LocalDate.parse(tripDate.trim()).isBefore(LocalDate.now());
        } catch (Exception e) {
            return false;
        }
    }
}
