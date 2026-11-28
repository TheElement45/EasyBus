<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Trip, com.easybus.util.HtmlUtil" %>
<%
    @SuppressWarnings("unchecked")
    List<Trip> scheduleList = (List<Trip>) request.getAttribute("scheduleList");
    if (scheduleList == null) {
        response.sendRedirect("ScheduleServlet?view=passenger");
        return;
    }

    String from = (String) request.getAttribute("from");
    if (from == null) from = "";
    String to = (String) request.getAttribute("to");
    if (to == null) to = "";
    String date = (String) request.getAttribute("date");
    if (date == null) date = "";
    String pax = (String) request.getAttribute("pax");
    if (pax == null || pax.trim().isEmpty()) pax = "1";

    String registered = request.getParameter("registered");
    String dbWarning = (String) request.getAttribute("dbWarning");
    request.setAttribute("activeNav", "schedules");
%>
<!DOCTYPE html>
<html lang="en" class="page-schedules">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Passenger Schedules</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link rel="stylesheet" href="assets/css/easybus.css">
</head>
<body class="min-h-screen flex flex-col text-slate-100 antialiased">
    <jsp:include page="/includes/passenger-nav.jsp" />

    <main class="flex-1 max-w-5xl w-full mx-auto px-4 sm:px-6 lg:px-8 py-10 space-y-6">
        <div class="flex flex-wrap items-center justify-between gap-4">
            <div>
                <h1 class="text-3xl font-extrabold text-white tracking-tight">Bus Schedules</h1>
                <p class="mt-1.5 text-sm text-slate-300">Search or browse 22-seat VIP coach departures across Malaysia. Select <strong class="text-amber-400">View Seats</strong> on an available trip to book.</p>
            </div>
            <a href="ScheduleServlet?view=passenger" class="inline-flex items-center gap-2 bg-slate-800/80 hover:bg-slate-700 text-amber-400 font-semibold text-sm px-4 py-2.5 rounded-xl border border-slate-700 transition">
                <i class="fa-solid fa-rotate-right"></i>
                <span>Show All Routes</span>
            </a>
        </div>

        <!-- Inline Search / Filter Bar -->
        <section class="glass-card rounded-2xl p-5" aria-label="Filter bus schedules">
            <form action="ScheduleServlet" method="get" class="grid grid-cols-1 md:grid-cols-5 gap-3 items-end">
                <input type="hidden" name="view" value="passenger">
                <div>
                    <label for="filterFrom" class="block text-xs font-semibold text-slate-300 mb-1.5 uppercase tracking-wider">From City</label>
                    <input type="text" id="filterFrom" name="from" value="<%= HtmlUtil.esc(from) %>" placeholder="e.g. Kuala Lumpur" class="dark-input w-full px-3.5 py-2.5 rounded-xl text-sm">
                </div>
                <div>
                    <label for="filterTo" class="block text-xs font-semibold text-slate-300 mb-1.5 uppercase tracking-wider">To City</label>
                    <input type="text" id="filterTo" name="to" value="<%= HtmlUtil.esc(to) %>" placeholder="e.g. Johor Bahru" class="dark-input w-full px-3.5 py-2.5 rounded-xl text-sm">
                </div>
                <div>
                    <label for="filterDate" class="block text-xs font-semibold text-slate-300 mb-1.5 uppercase tracking-wider">Departure Date</label>
                    <input type="date" id="filterDate" name="date" value="<%= HtmlUtil.esc(date) %>" class="dark-input w-full px-3.5 py-2.5 rounded-xl text-sm">
                </div>
                <div>
                    <label for="filterPax" class="block text-xs font-semibold text-slate-300 mb-1.5 uppercase tracking-wider">Passengers</label>
                    <select id="filterPax" name="pax" class="dark-input select-dark w-full px-3.5 py-2.5 rounded-xl text-sm">
                        <% for (int p = 1; p <= 5; p++) { String pv = String.valueOf(p); %>
                            <option value="<%= pv %>" <%= pv.equals(pax) ? "selected" : "" %>><%= p %> <%= p == 1 ? "Passenger" : "Passengers" %></option>
                        <% } %>
                    </select>
                </div>
                <div>
                    <button type="submit" class="w-full inline-flex items-center justify-center gap-2 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm px-4 py-2.5 rounded-xl shadow-lg shadow-amber-500/20 transition cursor-pointer">
                        <i class="fa-solid fa-magnifying-glass"></i>
                        <span>Search</span>
                    </button>
                </div>
            </form>
        </section>

        <% if ("1".equals(registered)) { %>
            <p class="record-feedback" role="status"><i class="fa-solid fa-circle-check mr-2"></i>Account created and signed in! Choose a trip below to book your seat.</p>
        <% } %>
        <% if (dbWarning != null) { %>
            <p class="rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200"><i class="fa-solid fa-triangle-exclamation mr-2"></i><%= HtmlUtil.esc(dbWarning) %></p>
        <% } %>

        <% if (scheduleList.isEmpty()) { %>
            <div class="glass-card rounded-2xl p-8 text-center">
                <i class="fa-solid fa-bus text-3xl text-slate-500 mb-3"></i>
                <p class="text-slate-300 font-medium">No schedules matched your search filter.</p>
                <a href="ScheduleServlet?view=passenger" class="mt-4 inline-flex items-center gap-2 rounded-xl bg-amber-500 px-5 py-2.5 text-sm font-bold text-slate-950 hover:bg-amber-400 transition">
                    <i class="fa-solid fa-list"></i>
                    <span>View All Schedules</span>
                </a>
            </div>
        <% } else { %>
            <ul class="space-y-4" aria-label="Departures">
                <% for (Trip t : scheduleList) {
                    String status = t.getTripStatus() != null ? t.getTripStatus() : "Available";
                    boolean isPastDate = false;
                    if (t.getDate() != null && !t.getDate().trim().isEmpty()) {
                        try {
                            isPastDate = java.time.LocalDate.parse(t.getDate().trim()).isBefore(java.time.LocalDate.now());
                        } catch (Exception ignored) {
                            isPastDate = false;
                        }
                    }
                    String displayStatus = isPastDate && !"Cancelled".equalsIgnoreCase(status) ? "Departed" : status;
                    String badgeClass = "bg-emerald-500/20 text-emerald-400 border-emerald-500/40";
                    if (isPastDate && !"Cancelled".equalsIgnoreCase(status)) {
                        badgeClass = "bg-slate-600/40 text-slate-300 border-slate-500/40";
                    } else if ("Full".equalsIgnoreCase(status)) {
                        badgeClass = "bg-amber-500/20 text-amber-400 border-amber-500/40";
                    } else if ("Cancelled".equalsIgnoreCase(status)) {
                        badgeClass = "bg-red-500/15 text-red-200 border-red-500/40";
                    } else if ("Delayed".equalsIgnoreCase(status)) {
                        badgeClass = "bg-amber-500/15 text-amber-200 border-amber-500/40";
                    }
                    int seatsLeft = t.getAvailableSeatCount();
                    boolean isBookable = "Available".equalsIgnoreCase(status) && seatsLeft > 0 && !isPastDate;
                %>
                <li class="glass-card rounded-2xl p-5 sm:p-6 transition hover:border-amber-500/40">
                    <div class="flex flex-wrap items-start justify-between gap-4">
                        <div class="space-y-1">
                            <h2 class="text-lg sm:text-xl font-bold text-white flex items-center gap-2">
                                <span><%= HtmlUtil.esc(t.getDepartureCity()) %></span>
                                <i class="fa-solid fa-arrow-right text-amber-400 text-sm"></i>
                                <span><%= HtmlUtil.esc(t.getArrivalCity()) %></span>
                            </h2>
                            <p class="text-sm text-slate-300 flex flex-wrap items-center gap-x-3 gap-y-1">
                                <span><i class="fa-regular fa-calendar text-amber-400 mr-1.5"></i><%= HtmlUtil.esc(t.getDate()) %></span>
                                <span><i class="fa-regular fa-clock text-amber-400 mr-1.5"></i><%= HtmlUtil.esc(HtmlUtil.formatTime(t.getDepartureTime())) %> – <%= HtmlUtil.esc(HtmlUtil.formatTime(t.getArrivalTime())) %></span>
                                <span><i class="fa-solid fa-bus text-slate-400 mr-1.5"></i>Bus <%= HtmlUtil.esc(t.getBusNumber()) %></span>
                                <% if (t.getDriverName() != null && !t.getDriverName().isEmpty()) { %>
                                    <span><i class="fa-solid fa-id-badge text-slate-400 mr-1.5"></i>Driver <%= HtmlUtil.esc(t.getDriverName()) %></span>
                                <% } %>
                            </p>
                        </div>
                        <div class="flex flex-col items-end gap-1.5">
                            <span class="inline-block px-3 py-1 rounded-full text-xs font-bold border <%= badgeClass %>"><%= HtmlUtil.esc(displayStatus) %></span>
                            <% if (isBookable) { %>
                                <span class="text-xs font-semibold text-emerald-300"><i class="fa-solid fa-couch mr-1"></i><%= seatsLeft %> / <%= t.getTotalSeat() %> VIP seats left</span>
                            <% } %>
                        </div>
                    </div>

                    <div class="mt-4 pt-4 border-t border-white/10 flex flex-wrap items-center justify-between gap-3">
                        <p class="text-lg font-extrabold text-white">RM <%= String.format("%.2f", t.getFare()) %> <span class="text-xs font-medium text-slate-400">per seat</span></p>
                        <div class="flex flex-wrap items-center gap-2.5">
                            <a href="ScheduleServlet?view=tracking&tripId=<%= t.getTripId() %>" class="inline-flex items-center gap-1.5 rounded-xl bg-slate-800/80 hover:bg-slate-700 border border-slate-700 px-3.5 py-2 text-xs sm:text-sm font-semibold text-slate-200 transition">
                                <i class="fa-solid fa-location-dot text-amber-400"></i>
                                <span>Live Status</span>
                            </a>
                            <% if (isBookable) { %>
                                <a href="BookingServlet?view=seats&tripId=<%= t.getTripId() %>&pax=<%= HtmlUtil.esc(pax) %>" class="inline-flex items-center gap-2 rounded-xl bg-amber-500 px-4 py-2 text-sm font-bold text-slate-950 hover:bg-amber-400 shadow-lg shadow-amber-500/20 transition">
                                    <i class="fa-solid fa-couch"></i>
                                    <span>View Seats</span>
                                </a>
                            <% } else { %>
                                <span class="inline-flex items-center rounded-xl bg-slate-800/60 border border-slate-700 px-4 py-2 text-xs sm:text-sm font-semibold text-slate-400">Not Bookable</span>
                            <% } %>
                        </div>
                    </div>
                </li>
                <% } %>
            </ul>
        <% } %>
    </main>

    <footer class="border-t border-white/10 bg-slate-900/60 py-6 text-center text-xs text-slate-400">
        <div class="max-w-7xl mx-auto px-4 flex flex-wrap items-center justify-between gap-3">
            <span>&copy; 2026 EasyBus Express Sdn Bhd (CSC584 Group Project).</span>
            <div class="flex items-center gap-4">
                <a href="index.jsp" class="hover:text-amber-400 transition">Home</a>
                <a href="BookingServlet?view=myBookings" class="hover:text-amber-400 transition">My Bookings</a>
                <a href="ScheduleServlet?view=tracking" class="hover:text-amber-400 transition">Live Tracking</a>
                <a href="admin-login.jsp" class="hover:text-amber-400 transition">Admin Login</a>
            </div>
        </div>
    </footer>
</body>
</html>
