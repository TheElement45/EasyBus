<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Bus, com.easybus.model.Driver, com.easybus.model.Route, com.easybus.model.Trip, com.easybus.util.HtmlUtil" %>
<%
    if (session.getAttribute("loggedAdmin") == null) {
        response.sendRedirect("admin-login.jsp?error=adminAuth");
        return;
    }

    Trip trip = (Trip) request.getAttribute("trip");
    @SuppressWarnings("unchecked")
    List<Bus> busList = (List<Bus>) request.getAttribute("busList");
    @SuppressWarnings("unchecked")
    List<Driver> driverList = (List<Driver>) request.getAttribute("driverList");
    @SuppressWarnings("unchecked")
    List<Route> routeList = (List<Route>) request.getAttribute("routeList");

    if (trip == null || busList == null || driverList == null || routeList == null) {
        int safeTripId = 1;
        try {
            int parsed = Integer.parseInt(request.getParameter("tripId"));
            if (parsed > 0) safeTripId = parsed;
        } catch (Exception ignored) {
        }
        response.sendRedirect("ScheduleServlet?view=edit&tripId=" + safeTripId);
        return;
    }

    Set<String> depCities = new LinkedHashSet<>();
    Set<String> arrCities = new LinkedHashSet<>();
    for (Route r : routeList) {
        if (r.getDepartureCity() != null) depCities.add(r.getDepartureCity());
        if (r.getArrivalCity() != null) arrCities.add(r.getArrivalCity());
    }

    String timeVal = trip.getDepartureTime() != null ? trip.getDepartureTime() : "08:00";
    if (timeVal.length() >= 5) timeVal = timeVal.substring(0, 5);
    String arrTimeVal = trip.getArrivalTime() != null && !trip.getArrivalTime().trim().isEmpty()
            ? trip.getArrivalTime().trim() : "12:00";
    if (arrTimeVal.length() >= 5) arrTimeVal = arrTimeVal.substring(0, 5);

    String status = trip.getTripStatus() != null ? trip.getTripStatus() : "Available";
    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");
    boolean missingFleet = busList.isEmpty() || driverList.isEmpty();

    @SuppressWarnings("unchecked")
    Map<String, String> formDraft = (Map<String, String>) request.getAttribute("formDraft");
    String selBusId = (formDraft != null && formDraft.get("busId") != null && !formDraft.get("busId").isEmpty()) ? formDraft.get("busId") : String.valueOf(trip.getBusId());
    String selDriverId = (formDraft != null && formDraft.get("driverId") != null && !formDraft.get("driverId").isEmpty()) ? formDraft.get("driverId") : String.valueOf(trip.getDriverId());
    String depLocVal = (formDraft != null && formDraft.get("departureLocation") != null) ? formDraft.get("departureLocation") : trip.getDepartureCity();
    String arrLocVal = (formDraft != null && formDraft.get("arrivalLocation") != null) ? formDraft.get("arrivalLocation") : trip.getArrivalCity();
    String depDateVal = (formDraft != null && formDraft.get("departureDate") != null) ? formDraft.get("departureDate") : trip.getDate();
    if (formDraft != null && formDraft.get("departureTime") != null && !formDraft.get("departureTime").isEmpty()) {
        timeVal = formDraft.get("departureTime");
        if (timeVal.length() >= 5) timeVal = timeVal.substring(0, 5);
    }
    if (formDraft != null && formDraft.get("arrivalTime") != null && !formDraft.get("arrivalTime").isEmpty()) {
        arrTimeVal = formDraft.get("arrivalTime");
        if (arrTimeVal.length() >= 5) arrTimeVal = arrTimeVal.substring(0, 5);
    }
    String fareVal = (formDraft != null && formDraft.get("ticketPrice") != null)
            ? formDraft.get("ticketPrice")
            : String.format(java.util.Locale.US, "%.2f", trip.getFare());
    if (formDraft != null && formDraft.get("busStatus") != null && !formDraft.get("busStatus").isEmpty()) {
        status = formDraft.get("busStatus");
    }

    request.setAttribute("activeAdminNav", "schedules");
    request.setAttribute("adminSubtitle", "Edit Schedule #" + trip.getTripId());
%>
<!DOCTYPE html>
<html lang="en" class="page-edit-schedule">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Edit Bus Schedule</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body class="flex flex-col items-center justify-center min-h-screen p-4 sm:p-6 md:p-10 text-white selection:bg-amber-500 selection:text-slate-900">

    <main class="w-full max-w-5xl space-y-6 my-auto">
        <jsp:include page="/includes/admin-nav.jsp" />

        <div class="glass-card rounded-3xl p-6 sm:p-8 md:p-10 relative overflow-hidden">
            <div class="mb-6 pb-4 border-b border-white/10 flex flex-wrap items-center justify-between gap-3">
                <div>
                    <h1 class="text-xl sm:text-2xl font-extrabold text-white">Edit Schedule #<%= trip.getTripId() %></h1>
                    <p class="text-xs text-slate-300 mt-1">
                        Current active bookings on this trip: <strong><%= trip.getBookedSeatCount() %> / <%= trip.getTotalSeat() %></strong> VIP seats &middot;
                        <a href="BookingServlet?view=manage&tripId=<%= trip.getTripId() %>" class="text-amber-400 hover:text-amber-300 underline font-semibold">View Manifest</a>
                    </p>
                </div>
                <div class="flex flex-wrap items-center gap-3 text-xs font-semibold">
                    <a href="ScheduleServlet?view=tracking&tripId=<%= trip.getTripId() %>" class="text-slate-200 hover:text-amber-300 underline">
                        Track Trip
                    </a>
                    <span class="text-slate-500">&bull;</span>
                    <a href="FleetServlet" class="text-amber-400 hover:text-amber-300 underline">
                        Manage Fleet &amp; Drivers
                    </a>
                </div>
            </div>

            <form id="busScheduleForm" action="ScheduleServlet" method="post" class="space-y-6">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="tripId" value="<%= trip.getTripId() %>">

                <% if ("invalid".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Please enter valid cities, date/times, bus, driver, and a positive fare amount.</p>
                <% } else if ("sameCity".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Departure city and arrival city must be different.</p>
                <% } else if ("busConflict".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">The selected bus is already scheduled on an overlapping trip on this date.</p>
                <% } else if ("driverConflict".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">The selected driver is already assigned to an overlapping trip on this date.</p>
                <% } else if ("tripFull".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Cannot mark this trip Available because all 22 seats are already booked.</p>
                <% } else if ("db".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Unable to update schedule. Check database connection.</p>
                <% } %>
                <% if (dbWarning != null) { %>
                    <p class="rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200"><%= HtmlUtil.esc(dbWarning) %></p>
                <% } %>
                <% if (missingFleet) { %>
                    <div class="rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200 flex flex-wrap items-center justify-between gap-2" role="alert">
                        <span>At least one registered bus and one licensed driver are required before saving a schedule.</span>
                        <a href="FleetServlet" class="font-bold underline text-amber-300 hover:text-white">Register on Fleet &rarr;</a>
                    </div>
                <% } %>

                <!-- Row 1: Bus & Driver Dropdowns -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-5 sm:gap-6">
                    <div>
                        <label for="busId" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Assigned Bus</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center justify-between relative">
                            <select id="busId" name="busId" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base cursor-pointer appearance-none pr-6">
                                <% for (Bus b : busList) { %>
                                    <option value="<%= b.getBusId() %>" <%= String.valueOf(b.getBusId()).equals(selBusId) ? "selected" : "" %>><%= HtmlUtil.esc(b.getBusNumber()) %> (<%= b.getTotalSeat() %>-Seat VIP Coach)</option>
                                <% } %>
                            </select>
                            <i class="fa-solid fa-chevron-down text-slate-300 text-xs pointer-events-none absolute right-3"></i>
                        </div>
                    </div>

                    <div>
                        <label for="driverId" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Assigned Driver</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center justify-between relative">
                            <select id="driverId" name="driverId" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base cursor-pointer appearance-none pr-6">
                                <% for (Driver d : driverList) { %>
                                    <option value="<%= d.getDriverId() %>" <%= String.valueOf(d.getDriverId()).equals(selDriverId) ? "selected" : "" %>><%= HtmlUtil.esc(d.getDriverName()) %> (<%= HtmlUtil.esc(d.getDriverLicenseNum()) %>)</option>
                                <% } %>
                            </select>
                            <i class="fa-solid fa-chevron-down text-slate-300 text-xs pointer-events-none absolute right-3"></i>
                        </div>
                    </div>
                </div>

                <!-- Row 2: Cities -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-5 sm:gap-6">
                    <div>
                        <label for="departureLocation" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Departure City</label>
                        <div class="glass-input rounded-xl px-4 py-3 flex items-center gap-3">
                            <i class="fa-solid fa-location-dot text-rose-400"></i>
                            <input type="text" id="departureLocation" name="departureLocation" list="depCitySuggestions" value="<%= HtmlUtil.esc(depLocVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
                        </div>
                        <datalist id="depCitySuggestions">
                            <% for (String c : depCities) { %><option value="<%= HtmlUtil.esc(c) %>"><% } %>
                        </datalist>
                    </div>

                    <div>
                        <label for="arrivalLocation" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Arrival City</label>
                        <div class="glass-input rounded-xl px-4 py-3 flex items-center gap-3">
                            <i class="fa-solid fa-location-dot text-amber-400"></i>
                            <input type="text" id="arrivalLocation" name="arrivalLocation" list="arrCitySuggestions" value="<%= HtmlUtil.esc(arrLocVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
                        </div>
                        <datalist id="arrCitySuggestions">
                            <% for (String c : arrCities) { %><option value="<%= HtmlUtil.esc(c) %>"><% } %>
                        </datalist>
                    </div>
                </div>

                <!-- Row 3: Date & Times Grouped Together -->
                <div class="grid grid-cols-1 md:grid-cols-3 gap-5 sm:gap-6">
                    <div>
                        <label for="departureDate" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Departure Date</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center justify-between gap-2">
                            <input type="date" id="departureDate" name="departureDate" value="<%= HtmlUtil.esc(depDateVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
                        </div>
                    </div>

                    <div>
                        <label for="departureTime" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Departure Time</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center gap-2">
                            <i class="fa-regular fa-clock text-amber-400 text-sm"></i>
                            <input type="time" id="departureTime" name="departureTime" value="<%= HtmlUtil.esc(timeVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
                        </div>
                    </div>

                    <div>
                        <label for="arrivalTime" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Arrival Time</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center gap-2">
                            <i class="fa-regular fa-clock text-emerald-400 text-sm"></i>
                            <input type="time" id="arrivalTime" name="arrivalTime" value="<%= HtmlUtil.esc(arrTimeVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
                        </div>
                    </div>
                </div>

                <!-- Row 4: Ticket Fare & Status -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-5 sm:gap-6">
                    <div>
                        <label for="ticketPrice" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Ticket Price (RM)</label>
                        <div class="glass-input rounded-xl px-4 py-3 flex items-center gap-2">
                            <span class="text-amber-400 font-bold text-sm select-none">RM</span>
                            <input type="number" step="0.01" min="1" id="ticketPrice" name="ticketPrice" value="<%= HtmlUtil.esc(fareVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
                        </div>
                    </div>

                    <div>
                        <label for="busStatus" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Trip Status</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center justify-between relative">
                            <select id="busStatus" name="busStatus" class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base cursor-pointer appearance-none pr-6">
                                <option value="Available" <%= "Available".equalsIgnoreCase(status) ? "selected" : "" %>>Available</option>
                                <option value="Full" <%= "Full".equalsIgnoreCase(status) ? "selected" : "" %>>Full</option>
                                <option value="Delayed" <%= "Delayed".equalsIgnoreCase(status) ? "selected" : "" %>>Delayed</option>
                                <option value="Cancelled" <%= "Cancelled".equalsIgnoreCase(status) ? "selected" : "" %>>Cancelled</option>
                            </select>
                            <i class="fa-solid fa-chevron-down text-slate-300 text-xs pointer-events-none absolute right-3"></i>
                        </div>
                    </div>
                </div>

                <div class="pt-6 border-t border-white/10 flex flex-col sm:flex-row justify-between items-center gap-4">
                    <a href="ScheduleServlet" class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-6 py-3 rounded-xl border border-white/20 bg-white/5 hover:bg-white/15 text-white font-semibold text-sm transition-all duration-200">
                        <i class="fa-solid fa-arrow-left text-xs"></i>
                        <span>Back to Schedules</span>
                    </a>

                    <div class="w-full sm:w-auto flex flex-col sm:flex-row items-center gap-3">
                        <button type="reset" class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-6 py-3 rounded-xl border border-white/20 bg-slate-700/60 hover:bg-slate-700 text-slate-200 font-bold text-sm transition-all duration-200 cursor-pointer">
                            <i class="fa-solid fa-rotate-left"></i>
                            <span>Reset Changes</span>
                        </button>

                        <button type="submit" <%= missingFleet ? "disabled" : "" %> class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-7 py-3 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-extrabold text-sm shadow-lg shadow-amber-500/30 transition-all duration-200 cursor-pointer">
                            <i class="fa-solid fa-floppy-disk"></i>
                            <span>Update Schedule</span>
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <footer class="text-center text-slate-400/80 text-xs sm:text-sm font-medium tracking-wide">
            &copy; 2026 EasyBus System. All rights reserved.
        </footer>
    </main>
</body>
</html>
