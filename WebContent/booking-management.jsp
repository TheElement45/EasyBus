<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Booking, com.easybus.util.HtmlUtil" %>
<%
    if (session.getAttribute("loggedAdmin") == null) {
        response.sendRedirect("admin-login.jsp?error=adminAuth");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Booking> bookingList = (List<Booking>) request.getAttribute("bookingList");
    if (bookingList == null) {
        response.sendRedirect("BookingServlet?view=manage");
        return;
    }

    Integer totalObj = (Integer) request.getAttribute("totalCount");
    Integer pendingObj = (Integer) request.getAttribute("pendingCount");
    Integer confirmedObj = (Integer) request.getAttribute("confirmedCount");
    Integer cancelledObj = (Integer) request.getAttribute("cancelledCount");
    Integer activeTicketsObj = (Integer) request.getAttribute("activeTickets");
    Double collectedRevObj = (Double) request.getAttribute("collectedRevenue");
    Double pendingRevObj = (Double) request.getAttribute("pendingRevenue");
    Double avgTicketObj = (Double) request.getAttribute("avgTicketValue");

    int totalCount = totalObj != null ? totalObj : bookingList.size();
    int pendingCount = pendingObj != null ? pendingObj : 0;
    int confirmedCount = confirmedObj != null ? confirmedObj : 0;
    int cancelledCount = cancelledObj != null ? cancelledObj : 0;
    int activeTickets = activeTicketsObj != null ? activeTicketsObj : 0;
    double collectedRevenue = collectedRevObj != null ? collectedRevObj : 0.0;
    double pendingRevenue = pendingRevObj != null ? pendingRevObj : 0.0;
    double avgTicketValue = avgTicketObj != null ? avgTicketObj : 0.0;

    String q = (String) request.getAttribute("q");
    if (q == null) q = "";
    String statusFilter = (String) request.getAttribute("statusFilter");
    if (statusFilter == null || statusFilter.isEmpty()) statusFilter = "All";
    Integer tripIdFilterObj = (Integer) request.getAttribute("tripIdFilter");
    int tripIdFilter = tripIdFilterObj != null ? tripIdFilterObj : 0;
    String tripFilterQuery = tripIdFilter > 0 ? "&tripId=" + tripIdFilter : "";

    String updated = request.getParameter("updated");
    String bulkCancelled = request.getParameter("bulkCancelled");
    String bulkCompleted = request.getParameter("bulkCompleted");
    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");

    request.setAttribute("activeAdminNav", "bookings");
    request.setAttribute("adminSubtitle", "Admin Booking Management Panel");
%>
<!DOCTYPE html>
<html lang="en" class="page-booking-management">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Admin Booking Management Panel</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="assets/js/record-action.js" defer></script>
</head>
<body class="py-6 px-3 sm:px-6 md:px-10">

    <main class="max-w-7xl mx-auto space-y-6">
        <jsp:include page="/includes/admin-nav.jsp" />

        <!-- ACTIVE FINANCIAL SUMMARY QUICK BAR -->
        <div class="glass-card rounded-2xl p-4 flex flex-col md:flex-row justify-between items-start md:items-center gap-3 border border-emerald-500/20 bg-gradient-to-r from-slate-900/90 via-slate-850/80 to-slate-900/90">
            <div class="flex items-center gap-3">
                <div class="w-10 h-10 rounded-xl bg-emerald-500/20 text-emerald-400 flex items-center justify-center text-lg shrink-0">
                    <i class="fa-solid fa-coins"></i>
                </div>
                <div>
                    <span class="text-xs font-bold text-emerald-400 uppercase tracking-wider block">Collections &amp; Active Bookings</span>
                    <span class="text-xs text-slate-300">Confirmed collections separated from pending Cash on Board</span>
                </div>
            </div>
            <div class="flex items-center gap-4 sm:gap-6 flex-wrap font-mono text-xs">
                <div>
                    <span class="text-slate-400 text-[10px] block uppercase">Active Tickets</span>
                    <span class="text-white font-extrabold text-sm sm:text-base"><%= activeTickets %></span>
                </div>
                <div>
                    <span class="text-slate-400 text-[10px] block uppercase">Collected</span>
                    <span class="text-emerald-400 font-extrabold text-sm sm:text-base">RM <%= String.format("%.2f", collectedRevenue) %></span>
                </div>
                <div>
                    <span class="text-slate-400 text-[10px] block uppercase">Pending</span>
                    <span class="text-amber-400 font-extrabold text-sm sm:text-base">RM <%= String.format("%.2f", pendingRevenue) %></span>
                </div>
                <div>
                    <span class="text-slate-400 text-[10px] block uppercase">Avg Confirmed</span>
                    <span class="text-blue-300 font-extrabold text-sm sm:text-base">RM <%= String.format("%.2f", avgTicketValue) %></span>
                </div>
                <a href="BookingServlet?view=financial" class="px-3 py-1.5 bg-emerald-500/20 hover:bg-emerald-500/30 text-emerald-300 font-bold rounded-lg border border-emerald-500/30 transition text-xs flex items-center gap-1">
                    <span>Full Analytics</span>
                    <i class="fa-solid fa-arrow-right text-[10px]"></i>
                </a>
            </div>
        </div>

        <!-- KPI SUMMARY METRIC CARDS (Clickable Filters) -->
        <section class="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <a href="BookingServlet?view=manage&statusFilter=All<%= tripFilterQuery %>" class="glass-card rounded-2xl p-5 border-l-4 border-l-blue-500 relative overflow-hidden hover:border-amber-500/40 transition">
                <p class="text-xs font-bold text-slate-400 uppercase tracking-wider">Total Bookings</p>
                <div class="flex items-end justify-between mt-2">
                    <h3 class="text-3xl font-black text-white" id="statTotal"><%= totalCount %></h3>
                    <div class="w-10 h-10 rounded-xl bg-blue-500/20 text-blue-400 flex items-center justify-center text-lg">
                        <i class="fa-solid fa-receipt"></i>
                    </div>
                </div>
                <p class="text-[11px] text-slate-400 mt-2">Show all bookings</p>
            </a>

            <a href="BookingServlet?view=manage&statusFilter=Pending<%= tripFilterQuery %>" class="glass-card rounded-2xl p-5 border-l-4 border-l-amber-500 relative overflow-hidden hover:border-amber-500/40 transition">
                <p class="text-xs font-bold text-slate-400 uppercase tracking-wider">Pending Verification</p>
                <div class="flex items-end justify-between mt-2">
                    <h3 class="text-3xl font-black text-amber-400" id="statPending"><%= pendingCount %></h3>
                    <div class="w-10 h-10 rounded-xl bg-amber-500/20 text-amber-400 flex items-center justify-center text-lg">
                        <i class="fa-solid fa-hourglass-half animate-pulse"></i>
                    </div>
                </div>
                <p class="text-[11px] text-amber-300/80 mt-2">Filter pending tickets</p>
            </a>

            <a href="BookingServlet?view=manage&statusFilter=ConfirmedDone<%= tripFilterQuery %>" class="glass-card rounded-2xl p-5 border-l-4 border-l-emerald-500 relative overflow-hidden hover:border-amber-500/40 transition">
                <p class="text-xs font-bold text-slate-400 uppercase tracking-wider">Confirmed / Done</p>
                <div class="flex items-end justify-between mt-2">
                    <h3 class="text-3xl font-black text-emerald-400" id="statConfirmed"><%= confirmedCount %></h3>
                    <div class="w-10 h-10 rounded-xl bg-emerald-500/20 text-emerald-400 flex items-center justify-center text-lg">
                        <i class="fa-solid fa-check-double"></i>
                    </div>
                </div>
                <p class="text-[11px] text-slate-400 mt-2">Filter confirmed &amp; done</p>
            </a>

            <a href="BookingServlet?view=manage&statusFilter=Cancelled<%= tripFilterQuery %>" class="glass-card rounded-2xl p-5 border-l-4 border-l-red-500 relative overflow-hidden hover:border-amber-500/40 transition">
                <p class="text-xs font-bold text-slate-400 uppercase tracking-wider">Cancelled Bookings</p>
                <div class="flex items-end justify-between mt-2">
                    <h3 class="text-3xl font-black text-red-400" id="statCancelled"><%= cancelledCount %></h3>
                    <div class="w-10 h-10 rounded-xl bg-red-500/20 text-red-400 flex items-center justify-center text-lg">
                        <i class="fa-solid fa-ban"></i>
                    </div>
                </div>
                <p class="text-[11px] text-slate-400 mt-2">Filter cancelled tickets</p>
            </a>
        </section>

        <!-- BOOKING MANAGEMENT MAIN PANEL -->
        <section class="glass-card rounded-2xl p-6 sm:p-8 space-y-6">
            <div class="flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4 pb-6 border-b border-slate-700/60">
                <div>
                    <h1 class="text-lg font-bold text-white flex items-center gap-2">
                        <i class="fa-solid fa-sliders text-amber-400"></i>
                        Booking Payment &amp; Status Management
                    </h1>
                    <p class="text-xs text-slate-400 mt-0.5">Search passenger bookings, inspect contact/payment details, or update booking status.</p>
                </div>

                <form action="BookingServlet" method="get" class="flex flex-wrap items-center gap-2">
                    <input type="hidden" name="view" value="manage">
                    <% if (tripIdFilter > 0) { %>
                        <input type="hidden" name="tripId" value="<%= tripIdFilter %>">
                    <% } %>
                    <input type="text" name="q" value="<%= HtmlUtil.esc(q) %>" placeholder="Search BK-ID, name, bus, route..."
                           class="dark-input rounded-xl px-3 py-2 text-xs sm:text-sm text-white placeholder-slate-400">
                    <select name="statusFilter" class="dark-input select-dark rounded-xl px-3 py-2 text-xs sm:text-sm">
                        <option value="All" <%= "All".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>All Statuses</option>
                        <option value="Pending" <%= "Pending".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Pending</option>
                        <option value="ConfirmedDone" <%= "ConfirmedDone".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Confirmed &amp; Completed</option>
                        <option value="Confirmed" <%= "Confirmed".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Confirmed</option>
                        <option value="Completed" <%= "Completed".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Completed</option>
                        <option value="Cancelled" <%= "Cancelled".equalsIgnoreCase(statusFilter) ? "selected" : "" %>>Cancelled</option>
                    </select>
                    <button type="submit" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs sm:text-sm px-4 py-2 rounded-xl cursor-pointer">Filter</button>
                    <% if (!q.isEmpty() || !"All".equalsIgnoreCase(statusFilter) || tripIdFilter > 0) { %>
                        <a href="BookingServlet?view=manage" class="text-xs text-slate-300 hover:text-white underline">Reset</a>
                    <% } %>
                </form>
            </div>

            <% if (tripIdFilter > 0) { %>
                <div class="rounded-xl border border-amber-500/40 bg-amber-500/10 px-4 py-3 text-sm text-amber-200 flex flex-wrap items-center justify-between gap-3">
                    <div>
                        <span><i class="fa-solid fa-clipboard-list mr-2"></i>Viewing passenger manifest for <strong>Trip #<%= tripIdFilter %></strong>.</span>
                        <a href="BookingServlet?view=manage" class="ml-3 text-xs font-bold text-amber-300 hover:text-white underline">Show All Trips</a>
                    </div>
                    <div class="flex flex-wrap items-center gap-2">
                        <a href="ScheduleServlet?view=edit&tripId=<%= tripIdFilter %>" class="rounded-lg bg-slate-800 hover:bg-slate-700 border border-slate-600 px-3 py-1.5 text-slate-200 font-semibold text-xs transition">
                            Edit Schedule
                        </a>
                        <a href="ScheduleServlet?view=tracking&tripId=<%= tripIdFilter %>" class="rounded-lg bg-slate-800 hover:bg-slate-700 border border-slate-600 px-3 py-1.5 text-slate-200 font-semibold text-xs transition">
                            Track Trip
                        </a>
                        <% if (confirmedCount > 0) { %>
                            <form action="BookingServlet" method="post" class="inline-flex">
                                <input type="hidden" name="action" value="bulkTripStatus">
                                <input type="hidden" name="bulkMode" value="completeConfirmed">
                                <input type="hidden" name="tripId" value="<%= tripIdFilter %>">
                                <input type="hidden" name="q" value="<%= HtmlUtil.esc(q) %>">
                                <input type="hidden" name="statusFilter" value="<%= HtmlUtil.esc(statusFilter) %>">
                                <input type="hidden" name="tripIdFilter" value="<%= tripIdFilter %>">
                                <button type="submit" class="rounded-lg bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-xs px-3 py-1.5 cursor-pointer transition">
                                    Mark Confirmed Completed
                                </button>
                            </form>
                        <% } %>
                        <% if (activeTickets > 0) { %>
                            <button type="button"
                                    data-confirm-trigger
                                    data-kicker="Trip Manifest Action"
                                    data-title="Cancel all active bookings on Trip #<%= tripIdFilter %>?"
                                    data-summary="Trip #<%= tripIdFilter %> (<%= activeTickets %> active booking(s))"
                                    data-subtitle="Releases all seats booked on this trip"
                                    data-description="Every Pending and Confirmed booking on Trip #<%= tripIdFilter %> will be marked Cancelled."
                                    data-warning="Verify online payment refunds for any Confirmed passengers before proceeding."
                                    data-confirm-label="Cancel All Active"
                                    data-form-action="BookingServlet"
                                    data-action="bulkTripStatus"
                                    data-id-name="tripId"
                                    data-id-value="<%= tripIdFilter %>"
                                    data-extra-name="bulkMode"
                                    data-extra-value="cancelAll"
                                    class="rounded-lg bg-red-600 hover:bg-red-500 text-white font-bold text-xs px-3 py-1.5 cursor-pointer transition">
                                Cancel All Active
                            </button>
                        <% } %>
                    </div>
                </div>
            <% } %>

            <% if ("1".equals(updated)) { %>
                <p class="record-feedback" role="status">Booking status has been updated successfully.</p>
            <% } else if (bulkCancelled != null) { %>
                <p class="record-feedback" role="status">Cancelled <%= HtmlUtil.esc(bulkCancelled) %> active booking(s) on this trip and released their seats.</p>
            <% } else if (bulkCompleted != null) { %>
                <p class="record-feedback" role="status">Marked <%= HtmlUtil.esc(bulkCompleted) %> confirmed booking(s) as Completed.</p>
            <% } else if ("tripCancelled".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300" role="alert">Cannot confirm or reactivate booking: the parent trip is currently Cancelled.</p>
            <% } else if ("invalidStatus".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300" role="alert">Invalid booking status selected.</p>
            <% } else if ("seatTaken".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300" role="alert">Cannot reactivate booking: that seat has already been booked by another passenger on this trip.</p>
            <% } else if ("db".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">Unable to update booking status. Please verify your MySQL connection.</p>
            <% } %>
            <% if (dbWarning != null) { %>
                <p class="rounded-xl border border-amber-500/40 bg-amber-500/10 px-4 py-3 text-sm text-amber-300"><%= HtmlUtil.esc(dbWarning) %></p>
            <% } %>

            <div class="overflow-x-auto rounded-xl border border-slate-700/60">
                <table class="w-full text-left text-xs sm:text-sm">
                    <thead class="bg-slate-900/90 text-slate-400 text-[11px] uppercase tracking-wider border-b border-slate-700/60">
                        <tr>
                            <th class="py-3.5 px-4 font-bold">Booking ID</th>
                            <th class="py-3.5 px-4 font-bold">Passenger</th>
                            <th class="py-3.5 px-4 font-bold">Route &amp; Seat</th>
                            <th class="py-3.5 px-4 font-bold">Fare &amp; Payment</th>
                            <th class="py-3.5 px-4 font-bold">Current Status</th>
                            <th class="py-3.5 px-4 font-bold text-center">New Status</th>
                            <th class="py-3.5 px-4 font-bold text-center">Action</th>
                        </tr>
                    </thead>
                    <tbody id="bookingsTableBody" class="divide-y divide-slate-800">
                        <% if (bookingList.isEmpty()) { %>
                            <tr>
                                <td colspan="7" class="py-6 px-4 text-center text-slate-400">No bookings matched your filter.</td>
                            </tr>
                        <% } else {
                            for (Booking b : bookingList) {
                                String status = b.getBookingStatus() != null ? b.getBookingStatus() : "Pending";
                                String statusModifier = "";
                                if ("Pending".equalsIgnoreCase(status)) {
                                    statusModifier = "is-pending";
                                } else if ("Completed".equalsIgnoreCase(status)) {
                                    statusModifier = "is-completed";
                                } else if ("Cancelled".equalsIgnoreCase(status)) {
                                    statusModifier = "is-cancelled";
                                }
                                String formId = "booking-" + b.getBookingId();
                                String selectId = "status-select-" + b.getBookingId();
                                String tripDateStr = b.getTripDate() != null ? b.getTripDate() : b.getBookingDate();
                                String timeRangeStr = HtmlUtil.formatTime(b.getDepartureTime()) + " – " + HtmlUtil.formatTime(b.getArrivalTime());
                                String payStr = b.getPaymentMethod() != null ? b.getPaymentMethod() : "FPX Online Banking";
                        %>
                        <tr class="hover:bg-slate-800/50">
                            <td class="px-4 py-3 font-bold text-amber-400">BK-<%= b.getBookingId() %></td>
                            <td class="px-4 py-3">
                                <span class="font-semibold text-white block"><%= HtmlUtil.esc(b.getPassengerName()) %></span>
                                <span class="text-xs text-slate-400"><%= HtmlUtil.esc(b.getPassengerPhone()) %></span>
                            </td>
                            <td class="px-4 py-3">
                                <%= HtmlUtil.esc(b.getRouteSummary()) %><br>
                                <span class="text-xs text-slate-400">
                                    <a href="ScheduleServlet?view=edit&tripId=<%= b.getTripId() %>" class="text-amber-400 hover:text-amber-300 underline">Trip #<%= b.getTripId() %></a>
                                    &middot; <%= HtmlUtil.esc(b.getBusNumber()) %> &middot; Seat <%= HtmlUtil.esc(b.getSeatNumber()) %> &middot; <%= HtmlUtil.esc(tripDateStr) %>
                                </span>
                            </td>
                            <td class="px-4 py-3">
                                <span class="font-bold text-emerald-400 block">RM <%= String.format("%.2f", b.getBookingTotalAmount()) %></span>
                                <span class="text-xs text-slate-400"><%= HtmlUtil.esc(payStr) %></span>
                            </td>
                            <td class="px-4 py-3"><span class="booking-status <%= statusModifier %>"><%= HtmlUtil.esc(status) %></span></td>
                            <td class="px-4 py-3 text-center">
                                <form action="BookingServlet" method="post" id="<%= formId %>">
                                    <input type="hidden" name="action" value="updateStatus">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId() %>">
                                    <input type="hidden" name="q" value="<%= HtmlUtil.esc(q) %>">
                                    <input type="hidden" name="statusFilter" value="<%= HtmlUtil.esc(statusFilter) %>">
                                    <input type="hidden" name="tripIdFilter" value="<%= tripIdFilter %>">
                                    <select id="<%= selectId %>" name="status" aria-label="Status for BK-<%= b.getBookingId() %>" class="select-dark rounded-lg bg-slate-800 px-2 py-1.5 text-white border border-slate-600">
                                        <option value="Pending" <%= "Pending".equalsIgnoreCase(status) ? "selected" : "" %>>Pending</option>
                                        <option value="Confirmed" <%= "Confirmed".equalsIgnoreCase(status) ? "selected" : "" %>>Confirmed</option>
                                        <option value="Completed" <%= "Completed".equalsIgnoreCase(status) ? "selected" : "" %>>Completed</option>
                                        <option value="Cancelled" <%= "Cancelled".equalsIgnoreCase(status) ? "selected" : "" %>>Cancelled</option>
                                    </select>
                                </form>
                            </td>
                            <td class="px-4 py-3 text-center">
                                <div class="inline-flex items-center gap-2">
                                    <% if ("Pending".equalsIgnoreCase(status)) { %>
                                        <form action="BookingServlet" method="post" class="inline-flex">
                                            <input type="hidden" name="action" value="updateStatus">
                                            <input type="hidden" name="bookingId" value="<%= b.getBookingId() %>">
                                            <input type="hidden" name="status" value="Confirmed">
                                            <input type="hidden" name="q" value="<%= HtmlUtil.esc(q) %>">
                                            <input type="hidden" name="statusFilter" value="<%= HtmlUtil.esc(statusFilter) %>">
                                            <input type="hidden" name="tripIdFilter" value="<%= tripIdFilter %>">
                                            <button type="submit" class="rounded-lg bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-xs px-2.5 py-1.5 cursor-pointer">
                                                Confirm
                                            </button>
                                        </form>
                                    <% } %>
                                    <button type="button"
                                            data-detail-trigger
                                            data-booking-id="BK-<%= b.getBookingId() %>"
                                            data-trip-id="<%= b.getTripId() %>"
                                            data-route="<%= HtmlUtil.esc(b.getRouteSummary()) %>"
                                            data-passenger="<%= HtmlUtil.esc(b.getPassengerName()) %>"
                                            data-email="<%= HtmlUtil.esc(b.getPassengerEmail()) %>"
                                            data-phone="<%= HtmlUtil.esc(b.getPassengerPhone()) %>"
                                            data-trip-date="<%= HtmlUtil.esc(tripDateStr) %>"
                                            data-trip-time="<%= HtmlUtil.esc(timeRangeStr) %>"
                                            data-bus="Bus <%= HtmlUtil.esc(b.getBusNumber()) %>"
                                            data-seat="<%= HtmlUtil.esc(b.getSeatNumber()) %>"
                                            data-payment="<%= HtmlUtil.esc(payStr) %>"
                                            data-fare="RM <%= String.format("%.2f", b.getBookingTotalAmount()) %>"
                                            data-booked-on="<%= HtmlUtil.esc(b.getBookingDate()) %>"
                                            data-status="<%= HtmlUtil.esc(status) %>"
                                            data-status-class="<%= HtmlUtil.esc(statusModifier) %>"
                                            class="rounded-lg bg-slate-800 hover:bg-slate-700 border border-slate-600 px-2.5 py-1.5 text-slate-200 font-semibold text-xs cursor-pointer">
                                        Details
                                    </button>
                                    <button type="submit"
                                            form="<%= formId %>"
                                            data-status-submit
                                            data-form-id="<%= formId %>"
                                            data-select-id="<%= selectId %>"
                                            data-booking-id="<%= b.getBookingId() %>"
                                            data-current-status="<%= HtmlUtil.esc(status) %>"
                                            data-filter-q="<%= HtmlUtil.esc(q) %>"
                                            data-filter-status="<%= HtmlUtil.esc(statusFilter) %>"
                                            data-filter-trip-id="<%= tripIdFilter %>"
                                            data-summary="BK-<%= b.getBookingId() %> · <%= HtmlUtil.esc(b.getPassengerName()) %>"
                                            data-subtitle="<%= HtmlUtil.esc(b.getRouteSummary()) %> · Seat <%= HtmlUtil.esc(b.getSeatNumber()) %>"
                                            class="rounded-lg bg-amber-500 hover:bg-amber-400 px-3 py-1.5 text-slate-950 font-bold text-xs cursor-pointer">
                                        Update
                                    </button>
                                </div>
                            </td>
                        </tr>
                        <%  }
                        } %>
                    </tbody>
                </table>
            </div>
        </section>

        <footer class="text-center text-slate-400 text-xs sm:text-sm py-4 font-medium">
            &copy; 2026 EasyBus Reservation System. Booking Management.
        </footer>
    </main>

    <!-- BOOKING DETAILS MODAL -->
    <dialog id="detail-dialog" class="record-dialog" aria-labelledby="booking-detail-title">
        <div class="flex items-start justify-between gap-4">
            <div>
                <p class="record-dialog-label">Booking Record</p>
                <h2 id="booking-detail-title" data-detail-field="route">Route</h2>
            </div>
            <button type="button" data-close-dialog class="modal-close-btn" aria-label="Close modal">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <div class="mt-3 flex items-center justify-between text-xs">
            <span class="font-mono font-bold text-amber-400" data-detail-field="bookingId">BK-1</span>
            <span class="booking-status" data-detail-status-badge data-detail-field="status">Pending</span>
        </div>

        <div class="ticket-grid text-xs">
            <div>
                <span class="text-slate-400 block">Passenger</span>
                <strong class="text-white" data-detail-field="passenger">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Contact Phone</span>
                <strong class="text-white" data-detail-field="phone">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Email</span>
                <strong class="text-white" data-detail-field="email">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Seat &amp; Coach</span>
                <strong class="text-amber-400"><span data-detail-field="seat">-</span> &middot; <span data-detail-field="bus">-</span></strong>
            </div>
            <div>
                <span class="text-slate-400 block">Trip Date &amp; Time</span>
                <strong class="text-white"><span data-detail-field="tripDate">-</span> (<span data-detail-field="tripTime">-</span>)</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Payment &amp; Amount</span>
                <strong class="text-emerald-400"><span data-detail-field="fare">-</span> &middot; <span data-detail-field="payment">-</span></strong>
            </div>
        </div>

        <p class="mt-3 text-xs text-slate-400">Booked on <span data-detail-field="bookedOn">-</span></p>

        <div class="record-dialog-actions">
            <a id="detailEditTripLink" href="ScheduleServlet" class="record-button text-amber-300">Edit Trip</a>
            <a id="detailTrackTripLink" href="ScheduleServlet?view=tracking" class="record-button text-slate-200">Track Trip</a>
            <button type="button" data-close-dialog class="record-button text-slate-300">Close</button>
        </div>
    </dialog>

    <!-- CONFIRM STATUS CANCELLATION MODAL -->
    <dialog id="confirm-action-dialog" class="record-dialog" aria-labelledby="confirm-dialog-title" aria-describedby="confirm-dialog-description">
        <p id="confirm-dialog-kicker" class="record-dialog-label">Booking Management</p>
        <h2 id="confirm-dialog-title">Cancel this booking?</h2>
        <div class="record-dialog-summary">
            <strong id="confirm-dialog-summary">-</strong>
            <p id="confirm-dialog-subtitle">-</p>
        </div>
        <p id="confirm-dialog-description">-</p>
        <p id="confirm-dialog-warning" class="modal-warning-box" hidden></p>

        <form id="confirm-action-form" action="BookingServlet" method="post" class="record-dialog-actions">
            <input type="hidden" id="confirm-action-input" name="action" value="updateStatus">
            <input type="hidden" id="confirm-id-input" name="bookingId" value="">
            <input type="hidden" id="confirm-extra-input" name="status" value="Cancelled">
            <input type="hidden" id="confirm-q-input" name="q" value="<%= HtmlUtil.esc(q) %>">
            <input type="hidden" id="confirm-status-filter-input" name="statusFilter" value="<%= HtmlUtil.esc(statusFilter) %>">
            <input type="hidden" id="confirm-trip-filter-input" name="tripIdFilter" value="<%= tripIdFilter %>">
            <button type="button" data-close-dialog class="record-button text-slate-300">Keep Current Status</button>
            <button type="submit" id="confirm-dialog-submit" class="record-button record-button-danger cursor-pointer">Confirm Cancellation</button>
        </form>
    </dialog>
</body>
</html>
