<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Bus, com.easybus.model.Driver, com.easybus.model.Route, com.easybus.util.HtmlUtil" %>
<%
    if (session.getAttribute("loggedAdmin") == null) {
        response.sendRedirect("admin-login.jsp?error=adminAuth");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Bus> busList = (List<Bus>) request.getAttribute("busList");
    @SuppressWarnings("unchecked")
    List<Driver> driverList = (List<Driver>) request.getAttribute("driverList");
    @SuppressWarnings("unchecked")
    List<Route> routeList = (List<Route>) request.getAttribute("routeList");

    if (busList == null || driverList == null || routeList == null) {
        response.sendRedirect("ScheduleServlet?view=add");
        return;
    }

    Set<String> depCities = new LinkedHashSet<>();
    Set<String> arrCities = new LinkedHashSet<>();
    for (Route r : routeList) {
        if (r.getDepartureCity() != null) depCities.add(r.getDepartureCity());
        if (r.getArrivalCity() != null) arrCities.add(r.getArrivalCity());
    }

    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");
    boolean missingFleet = busList.isEmpty() || driverList.isEmpty();

    @SuppressWarnings("unchecked")
    Map<String, String> formDraft = (Map<String, String>) request.getAttribute("formDraft");
    String selBusId = (formDraft != null && formDraft.get("busId") != null) ? formDraft.get("busId") : "";
    String selDriverId = (formDraft != null && formDraft.get("driverId") != null) ? formDraft.get("driverId") : "";
    String depLocVal = (formDraft != null && formDraft.get("departureLocation") != null) ? formDraft.get("departureLocation") : "";
    String arrLocVal = (formDraft != null && formDraft.get("arrivalLocation") != null) ? formDraft.get("arrivalLocation") : "";
    String depDateVal = (formDraft != null && formDraft.get("departureDate") != null) ? formDraft.get("departureDate") : "";
    String depTimeVal = (formDraft != null && formDraft.get("departureTime") != null && !formDraft.get("departureTime").isEmpty()) ? formDraft.get("departureTime") : "08:00";
    String arrTimeVal = (formDraft != null && formDraft.get("arrivalTime") != null && !formDraft.get("arrivalTime").isEmpty()) ? formDraft.get("arrivalTime") : "12:00";
    String fareVal = (formDraft != null && formDraft.get("ticketPrice") != null) ? formDraft.get("ticketPrice") : "";
    String selStatus = (formDraft != null && formDraft.get("busStatus") != null && !formDraft.get("busStatus").isEmpty()) ? formDraft.get("busStatus") : "Available";

    request.setAttribute("activeAdminNav", "schedules");
    request.setAttribute("adminSubtitle", "Add New Bus Schedule");
%>
<!DOCTYPE html>
<html lang="en" class="page-add-schedule">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Add New Bus Schedule</title>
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
                    <h1 class="text-xl sm:text-2xl font-extrabold text-white">Add New Schedule</h1>
                    <p class="text-xs text-slate-300 mt-1">Select a registered bus and licensed driver from your fleet roster.</p>
                </div>
                <a href="FleetServlet" class="text-xs font-semibold text-amber-400 hover:text-amber-300 underline">
                    Need to register a new bus or driver?
                </a>
            </div>

            <form id="addScheduleForm" action="ScheduleServlet" method="post" class="space-y-6">
                <input type="hidden" name="action" value="add">

                <% if ("invalid".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Please provide a valid bus, driver, cities, date/times, and a positive RM ticket fare.</p>
                <% } else if ("sameCity".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Departure city and arrival city must be different.</p>
                <% } else if ("busConflict".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">The selected bus is already scheduled on an overlapping trip on this date.</p>
                <% } else if ("driverConflict".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">The selected driver is already assigned to an overlapping trip on this date.</p>
                <% } else if ("db".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Unable to save schedule. Please verify MySQL is running and inputs are valid.</p>
                <% } %>
                <% if (dbWarning != null) { %>
                    <p class="rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200"><%= HtmlUtil.esc(dbWarning) %></p>
                <% } %>
                <% if (missingFleet) { %>
                    <div class="rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200 flex flex-wrap items-center justify-between gap-2" role="alert">
                        <span>At least one registered bus and one licensed driver are required before adding a schedule.</span>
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

                <!-- Row 2: Route Cities -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-5 sm:gap-6">
                    <div>
                        <label for="departureLocation" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Departure City</label>
                        <div class="glass-input rounded-xl px-4 py-3 flex items-center gap-3">
                            <i class="fa-solid fa-location-dot text-rose-400"></i>
                            <input type="text" id="departureLocation" name="departureLocation" list="depCitySuggestions" value="<%= HtmlUtil.esc(depLocVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium placeholder-white/40 text-sm sm:text-base" placeholder="e.g. Kuala Lumpur">
                        </div>
                        <datalist id="depCitySuggestions">
                            <% for (String c : depCities) { %><option value="<%= HtmlUtil.esc(c) %>"><% } %>
                        </datalist>
                    </div>

                    <div>
                        <label for="arrivalLocation" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Arrival City</label>
                        <div class="glass-input rounded-xl px-4 py-3 flex items-center gap-3">
                            <i class="fa-solid fa-location-dot text-amber-400"></i>
                            <input type="text" id="arrivalLocation" name="arrivalLocation" list="arrCitySuggestions" value="<%= HtmlUtil.esc(arrLocVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium placeholder-white/40 text-sm sm:text-base" placeholder="e.g. Penang">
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
                            <input type="date" id="departureDate" name="departureDate" value="<%= HtmlUtil.esc(depDateVal) %>" min="<%= java.time.LocalDate.now() %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
                        </div>
                    </div>

                    <div>
                        <label for="departureTime" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Departure Time</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center gap-2">
                            <i class="fa-regular fa-clock text-amber-400 text-sm"></i>
                            <input type="time" id="departureTime" name="departureTime" value="<%= HtmlUtil.esc(depTimeVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base">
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

                <!-- Row 4: Ticket Fare & Trip Status -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-5 sm:gap-6">
                    <div>
                        <label for="ticketPrice" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Ticket Price (RM)</label>
                        <div class="glass-input rounded-xl px-4 py-3 flex items-center gap-2">
                            <span class="text-amber-400 font-bold text-sm select-none">RM</span>
                            <input type="number" step="0.01" min="1" id="ticketPrice" name="ticketPrice" value="<%= HtmlUtil.esc(fareVal) %>" required class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base placeholder-white/40" placeholder="45.00">
                        </div>
                    </div>

                    <div>
                        <label for="busStatus" class="block text-xs sm:text-sm font-bold text-slate-200 mb-2 tracking-wide">Trip Status</label>
                        <div class="glass-input rounded-xl px-3 py-3 flex items-center justify-between relative">
                            <select id="busStatus" name="busStatus" class="w-full bg-transparent border-none outline-none text-white font-medium text-sm sm:text-base cursor-pointer appearance-none pr-6">
                                <option value="Available" <%= "Available".equalsIgnoreCase(selStatus) ? "selected" : "" %>>Available</option>
                                <option value="Full" <%= "Full".equalsIgnoreCase(selStatus) ? "selected" : "" %>>Full</option>
                                <option value="Delayed" <%= "Delayed".equalsIgnoreCase(selStatus) ? "selected" : "" %>>Delayed</option>
                                <option value="Cancelled" <%= "Cancelled".equalsIgnoreCase(selStatus) ? "selected" : "" %>>Cancelled</option>
                            </select>
                            <i class="fa-solid fa-chevron-down text-slate-300 text-xs pointer-events-none absolute right-3"></i>
                        </div>
                    </div>
                </div>

                <div class="mt-8 pt-6 border-t border-white/10 flex flex-col sm:flex-row justify-between items-center gap-4">
                    <a href="ScheduleServlet" class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-6 py-3 rounded-xl border border-white/20 bg-white/5 hover:bg-white/15 text-white font-semibold text-sm transition-all duration-200">
                        <i class="fa-solid fa-arrow-left text-xs"></i>
                        <span>Back to Schedules</span>
                    </a>

                    <div class="w-full sm:w-auto flex flex-col sm:flex-row items-center gap-3">
                        <button type="reset" class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-6 py-3 rounded-xl border border-white/20 bg-slate-700/60 hover:bg-slate-700 text-slate-200 font-bold text-sm transition-all duration-200 cursor-pointer">
                            <i class="fa-solid fa-rotate-right"></i>
                            <span>Reset</span>
                        </button>

                        <button type="submit" <%= missingFleet ? "disabled" : "" %> class="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-7 py-3 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-extrabold text-sm shadow-lg shadow-amber-500/30 transition-all duration-200 cursor-pointer">
                            <i class="fa-solid fa-plus"></i>
                            <span>Add Schedule</span>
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
