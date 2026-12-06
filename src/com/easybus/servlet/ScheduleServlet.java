package com.easybus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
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
import com.easybus.util.HtmlUtil;

@WebServlet("/ScheduleServlet")
public class ScheduleServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int VIP_COACH_SEATS = 22;
    private static final Set<String> VALID_TRIP_STATUSES = new HashSet<>(
            Arrays.asList("Available", "Full", "Delayed", "Cancelled"));
    private static final Map<String, double[]> CITY_COORDS = new HashMap<>();

    static {
        CITY_COORDS.put("kuala lumpur", new double[] { 3.0762, 101.7113 });
        CITY_COORDS.put("johor bahru", new double[] { 1.4956, 103.7421 });
        CITY_COORDS.put("melaka", new double[] { 2.2215, 102.2500 });
        CITY_COORDS.put("penang", new double[] { 5.3358, 100.2999 });
        CITY_COORDS.put("ipoh", new double[] { 4.6694, 101.0736 });
        CITY_COORDS.put("seremban", new double[] { 2.7258, 101.9378 });
        CITY_COORDS.put("kuantan", new double[] { 3.8295, 103.2980 });
        CITY_COORDS.put("kota bharu", new double[] { 6.1254, 102.2381 });
        CITY_COORDS.put("alor setar", new double[] { 6.1248, 100.3678 });
        CITY_COORDS.put("kuala terengganu", new double[] { 5.3296, 103.1370 });
        CITY_COORDS.put("shah alam", new double[] { 3.0733, 101.5185 });
        CITY_COORDS.put("putrajaya", new double[] { 2.9317, 101.6713 });
        CITY_COORDS.put("singapore", new double[] { 1.3008, 103.8585 });
        CITY_COORDS.put("genting highlands", new double[] { 3.4236, 101.7932 });
        CITY_COORDS.put("cameron highlands", new double[] { 4.4718, 101.3767 });
        CITY_COORDS.put("batu pahat", new double[] { 1.8548, 102.9325 });
        CITY_COORDS.put("muar", new double[] { 2.0442, 102.5689 });
        CITY_COORDS.put("taiping", new double[] { 4.8500, 100.7333 });
        CITY_COORDS.put("sungai petani", new double[] { 5.6470, 100.4877 });
        CITY_COORDS.put("kluang", new double[] { 2.0301, 103.3185 });
        CITY_COORDS.put("segamat", new double[] { 2.5148, 102.8158 });
        CITY_COORDS.put("temerloh", new double[] { 3.4506, 102.4176 });
    }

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
        boolean dbError = false;

        String sql = "SELECT t.Trip_ID, t.Departure_Time, t.Arrival_Time, t.Date, t.Trip_Status, "
                   + "b.Bus_Number, r.Departure_City, r.Arrival_City, r.Estimate_Time, "
                   + "d.Driver_Name, d.Driver_PhoneNum "
                   + "FROM trip t "
                   + "JOIN bus b ON t.Bus_ID = b.Bus_ID "
                   + "JOIN route r ON t.Route_ID = r.Route_ID "
                   + "JOIN driver d ON t.Driver_ID = d.Driver_ID "
                   + "ORDER BY CASE WHEN t.Date >= CURDATE() THEN 0 ELSE 1 END, t.Date ASC, t.Departure_Time ASC, t.Trip_ID ASC";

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
            dbError = true;
            request.setAttribute("dbWarning", "Database not connected (" + e.getMessage() + "). Showing sample trip tracking.");
        }

        if (dbError && tripOptions.isEmpty()) {
            LocalDateTime now = LocalDateTime.now();
            DateTimeFormatter timeFmt = DateTimeFormatter.ofPattern("HH:mm:ss");
            LocalDateTime dep6 = now.minusMinutes(108);
            LocalDateTime dep7 = now.minusMinutes(186);
            LocalDateTime dep8 = now.minusMinutes(63);
            LocalDateTime dep9 = now.minusMinutes(173);
            LocalDateTime dep10 = now.minusMinutes(109);

            tripOptions.add(buildTrackingTripMap(6, "Kuala Lumpur", "Johor Bahru", "WQA 7712",
                    "Farid", "019-4455667", dep6.format(timeFmt), now.plusMinutes(132).format(timeFmt),
                    "4 Hours", dep6.toLocalDate().toString(), "Available", true, now));
            tripOptions.add(buildTrackingTripMap(7, "Kuala Lumpur", "Penang", "JRT 4408",
                    "Suresh", "017-6677889", dep7.format(timeFmt), now.plusMinutes(114).format(timeFmt),
                    "5 Hours", dep7.toLocalDate().toString(), "Available", false, now));
            tripOptions.add(buildTrackingTripMap(8, "Melaka", "Johor Bahru", "PKN 8821",
                    "Hafiz", "014-3344556", dep8.format(timeFmt), now.plusMinutes(117).format(timeFmt),
                    "3 Hours", dep8.toLocalDate().toString(), "Delayed", false, now));
            tripOptions.add(buildTrackingTripMap(9, "Johor Bahru", "Kuala Lumpur", "MCG 3105",
                    "Daniel Tan", "018-7788990", dep9.format(timeFmt), now.plusMinutes(67).format(timeFmt),
                    "4 Hours", dep9.toLocalDate().toString(), "Available", false, now));
            tripOptions.add(buildTrackingTripMap(10, "Kuala Lumpur", "Kuantan", "BKL 6590",
                    "Nadia", "011-5566778", dep10.format(timeFmt), now.plusMinutes(101).format(timeFmt),
                    "3h 30m", dep10.toLocalDate().toString(), "Available", false, now));

            LocalDate today = now.toLocalDate();
            tripOptions.add(buildTrackingTripMap(1, "Kuala Lumpur", "Johor Bahru", "ABC1234",
                    "Ahmad", "012-3456789", "08:00:00", "12:00:00", "4 Hours", today.plusDays(11).toString(), "Available", false, now));
            tripOptions.add(buildTrackingTripMap(2, "Melaka", "Johor Bahru", "XYZ5678",
                    "Razak", "013-9876543", "10:30:00", "13:30:00", "3 Hours", today.plusDays(12).toString(), "Available", false, now));
            tripOptions.add(buildTrackingTripMap(3, "Kuala Lumpur", "Penang", "DEF9012",
                    "Lim", "016-2233445", "09:15:00", "14:15:00", "5 Hours", today.plusDays(13).toString(), "Available", false, now));
        }

        // Prioritize live En Route trips first (booked before unbooked), then remaining trips
        List<Map<String, String>> myEnRoute = new ArrayList<>();
        List<Map<String, String>> otherEnRoute = new ArrayList<>();
        List<Map<String, String>> myOther = new ArrayList<>();
        List<Map<String, String>> remaining = new ArrayList<>();
        for (Map<String, String> opt : tripOptions) {
            boolean isMine = "true".equals(opt.get("isBookedByUser"));
            boolean isLive = "true".equals(opt.get("showLivePulse"));
            if (isLive && isMine) {
                myEnRoute.add(opt);
            } else if (isLive) {
                otherEnRoute.add(opt);
            } else if (isMine) {
                myOther.add(opt);
            } else {
                remaining.add(opt);
            }
        }
        List<Map<String, String>> orderedOptions = new ArrayList<>(tripOptions.size());
        orderedOptions.addAll(myEnRoute);
        orderedOptions.addAll(otherEnRoute);
        orderedOptions.addAll(myOther);
        orderedOptions.addAll(remaining);

        Map<String, String> selectedTrip = null;
        if (!orderedOptions.isEmpty()) {
            selectedTrip = orderedOptions.get(0);
            if (selectedTripId > 0) {
                boolean foundRequested = false;
                for (Map<String, String> t : orderedOptions) {
                    if (String.valueOf(selectedTripId).equals(t.get("tripId"))) {
                        selectedTrip = t;
                        foundRequested = true;
                        break;
                    }
                }
                if (!foundRequested) {
                    request.setAttribute("trackingNotice",
                            "Trip #" + selectedTripId + " was not found. Showing Trip #" + selectedTrip.get("tripId") + " instead.");
                }
            }
        }

        request.setAttribute("tripOptions", orderedOptions);
        request.setAttribute("selectedTrip", selectedTrip);
        request.setAttribute("lastUpdated", LocalTime.now().format(DateTimeFormatter.ofPattern("hh:mm a")));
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
            System.err.println("[EasyBus] ScheduleServlet.handleAddSchedule failed: " + e.getMessage());
            e.printStackTrace();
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
            System.err.println("[EasyBus] ScheduleServlet.handleUpdateSchedule failed: " + e.getMessage());
            e.printStackTrace();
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
            System.err.println("[EasyBus] ScheduleServlet.handleDeleteSchedule failed: " + e.getMessage());
            e.printStackTrace();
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
                busList.add(new Bus(5, "WQA 7712", VIP_COACH_SEATS));
                busList.add(new Bus(6, "JRT 4408", VIP_COACH_SEATS));
                busList.add(new Bus(7, "PKN 8821", VIP_COACH_SEATS));
                busList.add(new Bus(8, "MCG 3105", VIP_COACH_SEATS));
                busList.add(new Bus(9, "BKL 6590", VIP_COACH_SEATS));
                busList.add(new Bus(10, "CEH 2049", VIP_COACH_SEATS));
            }
            if (driverList.isEmpty()) {
                driverList.add(new Driver(1, "Ahmad", "LIC-1001", "012-3456789"));
                driverList.add(new Driver(2, "Razak", "LIC-1002", "013-9876543"));
                driverList.add(new Driver(3, "Lim", "LIC-1003", "016-2233445"));
                driverList.add(new Driver(4, "Farid", "LIC-1004", "019-4455667"));
                driverList.add(new Driver(5, "Suresh", "LIC-1005", "017-6677889"));
                driverList.add(new Driver(6, "Hafiz", "LIC-1006", "014-3344556"));
                driverList.add(new Driver(7, "Daniel Tan", "LIC-1007", "018-7788990"));
                driverList.add(new Driver(8, "Nadia", "LIC-1008", "011-5566778"));
            }
            if (routeList.isEmpty()) {
                routeList.add(new Route(1, "Kuala Lumpur", "Johor Bahru", "4 Hours"));
                routeList.add(new Route(2, "Melaka", "Johor Bahru", "3 Hours"));
                routeList.add(new Route(3, "Kuala Lumpur", "Penang", "5 Hours"));
                routeList.add(new Route(4, "Johor Bahru", "Kuala Lumpur", "4 Hours"));
                routeList.add(new Route(5, "Penang", "Kuala Lumpur", "5 Hours"));
                routeList.add(new Route(6, "Kuala Lumpur", "Melaka", "2 Hours"));
                routeList.add(new Route(7, "Kuala Lumpur", "Ipoh", "2h 30m"));
                routeList.add(new Route(8, "Kuala Lumpur", "Kuantan", "3h 30m"));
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
        return buildTrackingTripMap(id, depCity, arrCity, busNum, driverName, driverPhone,
                depTime, arrTime, estTime, tripDate, rawStatus, isBookedByUser, LocalDateTime.now());
    }

    public static Map<String, String> buildTrackingTripMap(int id, String depCity, String arrCity, String busNum,
            String driverName, String driverPhone, String depTime, String arrTime, String estTime,
            String tripDate, String rawStatus, boolean isBookedByUser, LocalDateTime now) {

        String resolvedDepTime = (depTime != null && !depTime.trim().isEmpty()) ? depTime.trim() : "08:00:00";
        String resolvedArrTime = (arrTime != null && !arrTime.trim().isEmpty()) ? arrTime.trim() : "12:00:00";
        String resolvedEstTime = (estTime != null && !estTime.trim().isEmpty())
                ? estTime.trim()
                : calculateEstimateTime(resolvedDepTime, resolvedArrTime);
        String resolvedStatus = (rawStatus != null && !rawStatus.trim().isEmpty()) ? rawStatus.trim() : "Available";

        Map<String, String> m = new HashMap<>();
        m.put("tripId", String.valueOf(id));
        m.put("depCity", depCity != null ? depCity : "");
        m.put("arrCity", arrCity != null ? arrCity : "");
        m.put("busNumber", busNum != null ? busNum : "");
        m.put("driverName", driverName != null ? driverName : "");
        m.put("driverPhone", driverPhone != null ? driverPhone.trim() : "");
        m.put("depTime", resolvedDepTime);
        m.put("arrTime", resolvedArrTime);
        m.put("estTime", resolvedEstTime);
        m.put("tripDate", tripDate != null ? tripDate : "");
        m.put("status", resolvedStatus);
        m.put("isBookedByUser", String.valueOf(isBookedByUser));

        String depKey = depCity != null ? depCity.trim() : "";
        String arrKey = arrCity != null ? arrCity.trim() : "";
        String highwaySub = "Express Highway Corridor";
        String midCheckpoint = "Midway Checkpoint";
        String routeDirection = "default";

        if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Johor Bahru".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E2 Southbound)";
            midCheckpoint = "Ayer Keroh";
            routeDirection = "south";
        } else if ("Johor Bahru".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E2 Northbound)";
            midCheckpoint = "Ayer Keroh";
            routeDirection = "north";
        } else if ("Melaka".equalsIgnoreCase(depKey) && "Johor Bahru".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E2 Southbound \u00b7 Melaka\u2013JB)";
            midCheckpoint = "Pagoh R&R";
            routeDirection = "south";
        } else if ("Johor Bahru".equalsIgnoreCase(depKey) && "Melaka".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E2 Northbound \u00b7 JB\u2013Melaka)";
            midCheckpoint = "Pagoh R&R";
            routeDirection = "north";
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Penang".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E1 Northbound)";
            midCheckpoint = "Ipoh Corridor";
            routeDirection = "north";
        } else if ("Penang".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E1 Southbound)";
            midCheckpoint = "Ipoh Corridor";
            routeDirection = "south";
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Melaka".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E2 Southbound)";
            midCheckpoint = "Seremban R&R";
            routeDirection = "south";
        } else if ("Melaka".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E2 Northbound)";
            midCheckpoint = "Seremban R&R";
            routeDirection = "north";
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Ipoh".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E1 Northbound)";
            midCheckpoint = "Tapah R&R";
            routeDirection = "north";
        } else if ("Ipoh".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            highwaySub = "PLUS Highway (E1 Southbound)";
            midCheckpoint = "Tapah R&R";
            routeDirection = "south";
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Kuantan".equalsIgnoreCase(arrKey)) {
            highwaySub = "Karak & LPT Highway (E8 Eastbound)";
            midCheckpoint = "Temerloh R&R";
            routeDirection = "default";
        } else if ("Kuantan".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            highwaySub = "Karak & LPT Highway (E8 Westbound)";
            midCheckpoint = "Temerloh R&R";
            routeDirection = "default";
        }

        LocalDate parsedDate = null;
        if (tripDate != null && !tripDate.trim().isEmpty()) {
            try {
                parsedDate = LocalDate.parse(tripDate.trim());
            } catch (Exception ignored) {
                parsedDate = null;
            }
        }
        LocalTime depLocalTime = parseLocalTimeOrNull(resolvedDepTime);
        LocalTime arrLocalTime = parseLocalTimeOrNull(resolvedArrTime);
        LocalDateTime depDt = null;
        LocalDateTime arrDt = null;
        boolean isCompletedTrip = false;
        boolean isFutureTrip = false;

        if (parsedDate != null && depLocalTime != null) {
            depDt = LocalDateTime.of(parsedDate, depLocalTime);
            boolean isOvernight = arrLocalTime != null && !arrLocalTime.isAfter(depLocalTime);
            arrDt = arrLocalTime != null
                    ? LocalDateTime.of(isOvernight ? parsedDate.plusDays(1) : parsedDate, arrLocalTime)
                    : depDt.plusHours(4);
            isCompletedTrip = !now.isBefore(arrDt);
            isFutureTrip = now.isBefore(depDt);
        } else if (parsedDate != null) {
            LocalDate today = now.toLocalDate();
            isCompletedTrip = parsedDate.isBefore(today);
            isFutureTrip = parsedDate.isAfter(today);
        }

        String originLabel = !depKey.isEmpty() ? depKey : "Origin";
        String destLabel = !arrKey.isEmpty() ? arrKey : "Destination";
        String formattedArr = HtmlUtil.formatTime(resolvedArrTime);

        String liveStatusLabel;
        String scheduleStatusDisplay;
        String badgeClass;
        String statusTextClass;
        String pulseColorClass;
        String markerFill;
        String progressBarColor;
        String speedDisplay;
        String showLivePulse;
        String transitHeadline;
        String milestoneSubtext;
        String arrivalHeadline;
        String arrivalSubtext;
        String locationSummary;
        String checkpointCity;
        String markerPos;
        int progressPct;

        if ("Cancelled".equalsIgnoreCase(resolvedStatus)) {
            liveStatusLabel = "Cancelled";
            scheduleStatusDisplay = "Cancelled";
            badgeClass = "bg-red-500/15 text-red-200 border-red-500/40";
            statusTextClass = "text-red-400";
            pulseColorClass = "";
            markerFill = "#ef4444";
            progressBarColor = "#ef4444";
            speedDisplay = "0";
            showLivePulse = "false";
            markerPos = "start";
            progressPct = 0;
            checkpointCity = originLabel + " Terminal (Held)";
            locationSummary = originLabel + " Terminal (Cancelled)";
            transitHeadline = "Trip Cancelled";
            milestoneSubtext = "Trip cancelled before departure";
            arrivalHeadline = "Arrival Cancelled";
            arrivalSubtext = "Scheduled arrival " + formattedArr + " was cancelled";
        } else if (isCompletedTrip) {
            liveStatusLabel = "Completed";
            scheduleStatusDisplay = "Completed";
            badgeClass = "bg-emerald-500/20 text-emerald-300 border-emerald-500/40";
            statusTextClass = "text-emerald-400";
            pulseColorClass = "";
            markerFill = "#10b981";
            progressBarColor = "#10b981";
            speedDisplay = "0";
            showLivePulse = "false";
            markerPos = "end";
            progressPct = 100;
            checkpointCity = destLabel + " Terminal";
            locationSummary = "Arrived at " + destLabel + " Terminal";
            transitHeadline = "Completed \u00b7 Arrived at " + destLabel;
            milestoneSubtext = "Journey completed via " + highwaySub;
            arrivalHeadline = "Arrived at " + destLabel;
            arrivalSubtext = "Scheduled arrival " + formattedArr + " (" + resolvedEstTime + ")";
        } else if (isFutureTrip) {
            if ("Delayed".equalsIgnoreCase(resolvedStatus)) {
                liveStatusLabel = "Delayed";
                scheduleStatusDisplay = "Delayed (Before Departure)";
                badgeClass = "bg-amber-500/15 text-amber-200 border-amber-500/40";
                statusTextClass = "text-amber-400";
                markerFill = "#f59e0b";
                progressBarColor = "#f59e0b";
                transitHeadline = "Delayed Before Departure";
            } else {
                liveStatusLabel = "Scheduled";
                scheduleStatusDisplay = "Full".equalsIgnoreCase(resolvedStatus) ? "Scheduled (Fully Booked)" : "Scheduled";
                badgeClass = "bg-blue-500/20 text-blue-300 border-blue-500/40";
                statusTextClass = "text-blue-300";
                markerFill = "#60a5fa";
                progressBarColor = "#60a5fa";
                transitHeadline = "Scheduled \u00b7 Awaiting Departure";
            }
            pulseColorClass = "";
            speedDisplay = "0";
            showLivePulse = "false";
            markerPos = "start";
            progressPct = 0;
            checkpointCity = originLabel + " Terminal";
            locationSummary = "At " + originLabel + " Terminal \u00b7 Awaiting departure";
            milestoneSubtext = "Awaiting boarding at " + originLabel + " Terminal";
            arrivalHeadline = "Arriving at " + destLabel;
            arrivalSubtext = "Est. Arrival " + formattedArr + " (" + resolvedEstTime + ")";
        } else {
            if (depDt != null && arrDt != null) {
                long totalMin = Math.max(1, Duration.between(depDt, arrDt).toMinutes());
                long elapsedMin = Math.max(0, Duration.between(depDt, now).toMinutes());
                progressPct = (int) Math.max(5, Math.min(95, Math.round(elapsedMin * 100.0 / totalMin)));
            } else {
                progressPct = 50;
            }
            if ("Delayed".equalsIgnoreCase(resolvedStatus)) {
                liveStatusLabel = "Delayed";
                scheduleStatusDisplay = "En Route (Delayed)";
                badgeClass = "bg-amber-500/15 text-amber-200 border-amber-500/40";
                statusTextClass = "text-amber-400";
                pulseColorClass = "bg-amber-400";
                markerFill = "#f59e0b";
                progressBarColor = "#f59e0b";
                speedDisplay = "64";
                transitHeadline = "Delayed En Route \u00b7 Near " + midCheckpoint;
            } else {
                liveStatusLabel = "En Route";
                scheduleStatusDisplay = "En Route (On Time)";
                badgeClass = "bg-emerald-500/20 text-emerald-400 border-emerald-500/40";
                statusTextClass = "text-emerald-400";
                pulseColorClass = "bg-emerald-400";
                markerFill = "#10b981";
                progressBarColor = "#10b981";
                speedDisplay = "82";
                transitHeadline = "En Route \u00b7 Near " + midCheckpoint;
            }
            showLivePulse = "true";
            markerPos = "mid";
            checkpointCity = midCheckpoint;
            locationSummary = "Near " + midCheckpoint + " \u00b7 " + progressPct + "% complete";
            milestoneSubtext = highwaySub + " \u00b7 Est. " + speedDisplay + " km/h";
            arrivalHeadline = "Arriving at " + destLabel;
            arrivalSubtext = "Est. Arrival " + formattedArr + " (" + resolvedEstTime + ")";
        }

        m.put("highwaySub", highwaySub);
        m.put("midCheckpoint", midCheckpoint);
        m.put("routeDirection", routeDirection);
        m.put("checkpointCity", checkpointCity);
        m.put("liveStatusLabel", liveStatusLabel);
        m.put("scheduleStatusDisplay", scheduleStatusDisplay);
        m.put("badgeClass", badgeClass);
        m.put("statusTextClass", statusTextClass);
        m.put("pulseColorClass", pulseColorClass);
        m.put("markerFill", markerFill);
        m.put("progressBarColor", progressBarColor);
        m.put("speedDisplay", speedDisplay);
        m.put("showLivePulse", showLivePulse);
        m.put("transitHeadline", transitHeadline);
        m.put("milestoneSubtext", milestoneSubtext);
        m.put("arrivalHeadline", arrivalHeadline);
        m.put("arrivalSubtext", arrivalSubtext);
        m.put("locationSummary", locationSummary);
        m.put("markerPos", markerPos);
        m.put("progressPct", String.valueOf(progressPct));

        populateRouteGeometry(m, routeDirection, progressPct);
        populateGeoRoute(m, depKey, arrKey, progressPct);
        return m;
    }

    private static void populateGeoRoute(Map<String, String> m, String depKey, String arrKey, int progressPct) {
        double[][] waypoints = null;
        int midIndex = -1;

        double[][] klJb = new double[][] {
            {3.0762, 101.7113}, {2.9400, 101.7800}, {2.7258, 101.9378},
            {2.3920, 102.1850}, {2.2750, 102.2880}, {2.1550, 102.7750},
            {1.9250, 103.0950}, {1.6620, 103.5950}, {1.4956, 103.7421}
        };
        double[][] melakaJb = new double[][] {
            {2.2215, 102.2500}, {2.2750, 102.2880}, {2.1550, 102.7750},
            {1.9250, 103.0950}, {1.6620, 103.5950}, {1.4956, 103.7421}
        };
        double[][] klPenang = new double[][] {
            {3.0762, 101.7113}, {3.2200, 101.5800}, {3.6830, 101.5200},
            {4.1980, 101.2650}, {4.6694, 101.0736}, {4.7750, 100.9450},
            {4.8850, 100.7100}, {5.3550, 100.4150}, {5.3358, 100.2999}
        };
        double[][] klMelaka = new double[][] {
            {3.0762, 101.7113}, {2.9400, 101.7800}, {2.7258, 101.9378},
            {2.3920, 102.1850}, {2.2750, 102.2880}, {2.2215, 102.2500}
        };
        double[][] klIpoh = new double[][] {
            {3.0762, 101.7113}, {3.2200, 101.5800}, {3.6830, 101.5200},
            {4.1980, 101.2650}, {4.6694, 101.0736}
        };
        double[][] klKuantan = new double[][] {
            {3.0762, 101.7113}, {3.3500, 101.8800}, {3.4650, 102.0850},
            {3.4506, 102.4176}, {3.6100, 102.8700}, {3.8295, 103.2980}
        };

        if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Johor Bahru".equalsIgnoreCase(arrKey)) {
            waypoints = klJb;
            midIndex = 4;
        } else if ("Johor Bahru".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            waypoints = reverseWaypoints(klJb);
            midIndex = waypoints.length - 1 - 4;
        } else if ("Melaka".equalsIgnoreCase(depKey) && "Johor Bahru".equalsIgnoreCase(arrKey)) {
            waypoints = melakaJb;
            midIndex = 2;
        } else if ("Johor Bahru".equalsIgnoreCase(depKey) && "Melaka".equalsIgnoreCase(arrKey)) {
            waypoints = reverseWaypoints(melakaJb);
            midIndex = waypoints.length - 1 - 2;
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Penang".equalsIgnoreCase(arrKey)) {
            waypoints = klPenang;
            midIndex = 4;
        } else if ("Penang".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            waypoints = reverseWaypoints(klPenang);
            midIndex = waypoints.length - 1 - 4;
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Melaka".equalsIgnoreCase(arrKey)) {
            waypoints = klMelaka;
            midIndex = 2;
        } else if ("Melaka".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            waypoints = reverseWaypoints(klMelaka);
            midIndex = waypoints.length - 1 - 2;
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Ipoh".equalsIgnoreCase(arrKey)) {
            waypoints = klIpoh;
            midIndex = 2;
        } else if ("Ipoh".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            waypoints = reverseWaypoints(klIpoh);
            midIndex = waypoints.length - 1 - 2;
        } else if ("Kuala Lumpur".equalsIgnoreCase(depKey) && "Kuantan".equalsIgnoreCase(arrKey)) {
            waypoints = klKuantan;
            midIndex = 3;
        } else if ("Kuantan".equalsIgnoreCase(depKey) && "Kuala Lumpur".equalsIgnoreCase(arrKey)) {
            waypoints = reverseWaypoints(klKuantan);
            midIndex = waypoints.length - 1 - 3;
        } else {
            double[] origin = findCityCoords(depKey);
            double[] dest = findCityCoords(arrKey);
            if (origin != null && dest != null) {
                double midLat = (origin[0] + dest[0]) / 2.0;
                double midLng = (origin[1] + dest[1]) / 2.0;
                waypoints = new double[][] { origin, { midLat, midLng }, dest };
                midIndex = 1;
            }
        }

        if (waypoints == null || waypoints.length < 2) {
            m.put("hasGeoRoute", "false");
            m.put("geoWaypoints", "");
            m.put("geoMidIndex", "-1");
            m.put("busLat", "");
            m.put("busLng", "");
            return;
        }

        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < waypoints.length; i++) {
            if (i > 0) {
                sb.append(';');
            }
            sb.append(String.format(Locale.US, "%.4f,%.4f", waypoints[i][0], waypoints[i][1]));
        }

        double[] busCoords = interpolateGeoPoint(waypoints, progressPct);
        m.put("hasGeoRoute", "true");
        m.put("geoWaypoints", sb.toString());
        m.put("geoMidIndex", String.valueOf(midIndex));
        m.put("busLat", String.format(Locale.US, "%.4f", busCoords[0]));
        m.put("busLng", String.format(Locale.US, "%.4f", busCoords[1]));
    }

    private static double[] interpolateGeoPoint(double[][] pts, int progressPct) {
        int clampedPct = Math.max(0, Math.min(100, progressPct));
        if (clampedPct <= 0) {
            return new double[] { pts[0][0], pts[0][1] };
        }
        if (clampedPct >= 100) {
            return new double[] { pts[pts.length - 1][0], pts[pts.length - 1][1] };
        }

        double[] segLen = new double[pts.length - 1];
        double totalLen = 0.0;
        for (int i = 0; i < pts.length - 1; i++) {
            double d = Math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1]);
            segLen[i] = d;
            totalLen += d;
        }

        double target = totalLen * (clampedPct / 100.0);
        double acc = 0.0;
        int segIdx = pts.length - 2;
        double t = 1.0;
        for (int i = 0; i < segLen.length; i++) {
            if (acc + segLen[i] >= target) {
                segIdx = i;
                t = segLen[i] > 0.0 ? (target - acc) / segLen[i] : 0.0;
                break;
            }
            acc += segLen[i];
        }

        double lat = pts[segIdx][0] + t * (pts[segIdx + 1][0] - pts[segIdx][0]);
        double lng = pts[segIdx][1] + t * (pts[segIdx + 1][1] - pts[segIdx][1]);
        return new double[] { lat, lng };
    }

    private static double[][] reverseWaypoints(double[][] pts) {
        double[][] rev = new double[pts.length][2];
        for (int i = 0; i < pts.length; i++) {
            double[] p = pts[pts.length - 1 - i];
            rev[i] = new double[] { p[0], p[1] };
        }
        return rev;
    }

    private static double[] findCityCoords(String cityName) {
        if (cityName == null || cityName.trim().isEmpty()) {
            return null;
        }
        String norm = cityName.trim().toLowerCase(Locale.ROOT);
        double[] exact = CITY_COORDS.get(norm);
        if (exact != null) {
            return exact;
        }
        for (Map.Entry<String, double[]> entry : CITY_COORDS.entrySet()) {
            if (norm.contains(entry.getKey())) {
                return entry.getValue();
            }
        }
        return null;
    }

    private static void populateRouteGeometry(Map<String, String> m, String routeDirection, int progressPct) {
        int[][] pts;
        int originLabelY;
        int originTimeY;
        int destLabelY;
        int destTimeY;
        int midLabelX;
        int midLabelY;
        String midLabelAnchor;

        if ("south".equals(routeDirection)) {
            pts = new int[][] { {110, 82}, {175, 114}, {230, 168}, {292, 184}, {356, 232}, {450, 276} };
            originLabelY = 44;
            originTimeY = 60;
            destLabelY = 310;
            destTimeY = 326;
            midLabelX = 308;
            midLabelY = 166;
            midLabelAnchor = "start";
        } else if ("north".equals(routeDirection)) {
            pts = new int[][] { {110, 276}, {175, 244}, {230, 190}, {292, 174}, {356, 126}, {450, 82} };
            originLabelY = 310;
            originTimeY = 326;
            destLabelY = 44;
            destTimeY = 60;
            midLabelX = 308;
            midLabelY = 198;
            midLabelAnchor = "start";
        } else {
            pts = new int[][] { {95, 180}, {170, 148}, {245, 152}, {280, 180}, {360, 212}, {465, 180} };
            originLabelY = 216;
            originTimeY = 232;
            destLabelY = 216;
            destTimeY = 232;
            midLabelX = 280;
            midLabelY = 152;
            midLabelAnchor = "middle";
        }

        StringBuilder fullPath = new StringBuilder();
        for (int i = 0; i < pts.length; i++) {
            fullPath.append(i == 0 ? "M" : " L").append(pts[i][0]).append(' ').append(pts[i][1]);
        }

        double[] segLen = new double[pts.length - 1];
        double totalLen = 0;
        for (int i = 0; i < pts.length - 1; i++) {
            segLen[i] = Math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1]);
            totalLen += segLen[i];
        }

        int clampedPct = Math.max(0, Math.min(100, progressPct));
        int busCx;
        int busCy;
        String travelledPath;
        String remainingPath;

        if (clampedPct <= 0) {
            busCx = pts[0][0];
            busCy = pts[0][1];
            travelledPath = "";
            remainingPath = fullPath.toString();
        } else if (clampedPct >= 100) {
            busCx = pts[pts.length - 1][0];
            busCy = pts[pts.length - 1][1];
            travelledPath = fullPath.toString();
            remainingPath = "";
        } else {
            double target = totalLen * (clampedPct / 100.0);
            double acc = 0;
            int segIdx = pts.length - 2;
            double t = 1.0;
            for (int i = 0; i < segLen.length; i++) {
                if (acc + segLen[i] >= target) {
                    segIdx = i;
                    t = segLen[i] > 0 ? (target - acc) / segLen[i] : 0;
                    break;
                }
                acc += segLen[i];
            }
            busCx = (int) Math.round(pts[segIdx][0] + t * (pts[segIdx + 1][0] - pts[segIdx][0]));
            busCy = (int) Math.round(pts[segIdx][1] + t * (pts[segIdx + 1][1] - pts[segIdx][1]));

            StringBuilder trav = new StringBuilder();
            for (int i = 0; i <= segIdx; i++) {
                trav.append(i == 0 ? "M" : " L").append(pts[i][0]).append(' ').append(pts[i][1]);
            }
            trav.append(" L").append(busCx).append(' ').append(busCy);
            travelledPath = trav.toString();

            StringBuilder rem = new StringBuilder();
            rem.append("M").append(busCx).append(' ').append(busCy);
            for (int i = segIdx + 1; i < pts.length; i++) {
                rem.append(" L").append(pts[i][0]).append(' ').append(pts[i][1]);
            }
            remainingPath = rem.toString();
        }

        m.put("fullPath", fullPath.toString());
        m.put("travelledPath", travelledPath);
        m.put("remainingPath", remainingPath);
        m.put("busCx", String.valueOf(busCx));
        m.put("busCy", String.valueOf(busCy));
        m.put("originX", String.valueOf(pts[0][0]));
        m.put("originY", String.valueOf(pts[0][1]));
        m.put("midX", String.valueOf(pts[3][0]));
        m.put("midY", String.valueOf(pts[3][1]));
        m.put("destX", String.valueOf(pts[pts.length - 1][0]));
        m.put("destY", String.valueOf(pts[pts.length - 1][1]));
        m.put("originLabelY", String.valueOf(originLabelY));
        m.put("originTimeY", String.valueOf(originTimeY));
        m.put("destLabelY", String.valueOf(destLabelY));
        m.put("destTimeY", String.valueOf(destTimeY));
        m.put("midLabelX", String.valueOf(midLabelX));
        m.put("midLabelY", String.valueOf(midLabelY));
        m.put("midLabelAnchor", midLabelAnchor);
    }

    private static LocalTime parseLocalTimeOrNull(String raw) {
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
        LocalDate today = LocalDate.now();

        Trip t1 = new Trip(1, "08:00:00", "12:00:00", 35.00, today.plusDays(11).toString(), 1, 1, 1,
                "Available", "ABC1234", "Kuala Lumpur", "Johor Bahru", "Ahmad");
        t1.setTotalSeat(VIP_COACH_SEATS);
        t1.setBookedSeatCount(2);
        t1.setAvailableSeatCount(20);
        samples.add(t1);

        Trip t2 = new Trip(2, "10:30:00", "13:30:00", 18.00, today.plusDays(12).toString(), 2, 2, 2,
                "Available", "XYZ5678", "Melaka", "Johor Bahru", "Razak");
        t2.setTotalSeat(VIP_COACH_SEATS);
        t2.setBookedSeatCount(1);
        t2.setAvailableSeatCount(21);
        samples.add(t2);

        Trip t3 = new Trip(3, "09:15:00", "14:15:00", 45.00, today.plusDays(13).toString(), 3, 3, 3,
                "Available", "DEF9012", "Kuala Lumpur", "Penang", "Lim");
        t3.setTotalSeat(VIP_COACH_SEATS);
        t3.setBookedSeatCount(1);
        t3.setAvailableSeatCount(21);
        samples.add(t3);

        Trip t4 = new Trip(11, "09:00:00", "11:00:00", 16.00, today.plusDays(1).toString(), 10, 6, 4,
                "Available", "CEH 2049", "Kuala Lumpur", "Melaka", "Farid");
        t4.setTotalSeat(VIP_COACH_SEATS);
        t4.setBookedSeatCount(0);
        t4.setAvailableSeatCount(22);
        samples.add(t4);

        Trip t5 = new Trip(12, "08:30:00", "11:00:00", 25.00, today.plusDays(2).toString(), 5, 7, 5,
                "Available", "WQA 7712", "Kuala Lumpur", "Ipoh", "Suresh");
        t5.setTotalSeat(VIP_COACH_SEATS);
        t5.setBookedSeatCount(0);
        t5.setAvailableSeatCount(22);
        samples.add(t5);

        Trip t6 = new Trip(14, "13:30:00", "17:00:00", 28.00, today.plusDays(4).toString(), 9, 8, 8,
                "Available", "BKL 6590", "Kuala Lumpur", "Kuantan", "Nadia");
        t6.setTotalSeat(VIP_COACH_SEATS);
        t6.setBookedSeatCount(0);
        t6.setAvailableSeatCount(22);
        samples.add(t6);
        return samples;
    }

    private String normalizeTime(String time, String defaultTime) {
        if (time.isEmpty()) {
            return defaultTime;
        }
        return time.length() == 5 ? time + ":00" : time;
    }

    private static String calculateEstimateTime(String depTime, String arrTime) {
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
