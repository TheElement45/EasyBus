<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Trip, com.easybus.util.HtmlUtil" %>
<%
    if (session.getAttribute("loggedAdmin") == null) {
        response.sendRedirect("admin-login.jsp?error=adminAuth");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Trip> scheduleList = (List<Trip>) request.getAttribute("scheduleList");
    if (scheduleList == null) {
        response.sendRedirect("ScheduleServlet");
        return;
    }

    Integer totalBusesObj = (Integer) request.getAttribute("totalBuses");
    Integer availObj = (Integer) request.getAttribute("availableSchedules");
    Integer otherObj = (Integer) request.getAttribute("otherSchedules");
    Integer pendingBookingsObj = (Integer) request.getAttribute("pendingBookingsCount");
    String busPlatesList = (String) request.getAttribute("busPlatesList");
    String q = (String) request.getAttribute("q");

    int totalBuses = (totalBusesObj != null) ? totalBusesObj : 0;
    int availableSchedules = (availObj != null) ? availObj : 0;
    int otherSchedules = (otherObj != null) ? otherObj : 0;
    int pendingBookingsCount = (pendingBookingsObj != null) ? pendingBookingsObj : 0;
    if (busPlatesList == null || busPlatesList.isEmpty()) busPlatesList = "-";
    if (q == null) q = "";

    String added = request.getParameter("added");
    String updated = request.getParameter("updated");
    String deleted = request.getParameter("deleted");
    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");

    int cancelledTripId = 0;
    int affectedBookings = 0;
    try {
        if (request.getParameter("cancelledTripId") != null) {
            cancelledTripId = Integer.parseInt(request.getParameter("cancelledTripId").trim());
        }
        if (request.getParameter("affectedBookings") != null) {
            affectedBookings = Integer.parseInt(request.getParameter("affectedBookings").trim());
        }
    } catch (NumberFormatException ignored) {
    }

    request.setAttribute("activeAdminNav", "schedules");
    request.setAttribute("adminSubtitle", "Admin Schedule Management");
%>
<!DOCTYPE html>
<html lang="en" class="page-schedule-list">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Admin Schedule Management</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="assets/js/record-action.js" defer></script>
</head>
<body class="flex flex-col justify-between items-center min-h-screen p-4 sm:p-6 md:p-10 text-slate-100 selection:bg-amber-500 selection:text-slate-900">

    <main class="w-full max-w-6xl space-y-6 my-auto">
        <jsp:include page="/includes/admin-nav.jsp" />

        <% if (pendingBookingsCount > 0) { %>
            <div class="rounded-2xl border border-amber-500/40 bg-amber-500/15 px-5 py-3.5 flex flex-wrap items-center justify-between gap-3 text-xs sm:text-sm">
                <span class="text-amber-200 font-semibold">
                    <i class="fa-solid fa-hourglass-half mr-2 text-amber-400"></i>
                    <strong><%= pendingBookingsCount %></strong> Cash on Board booking(s) awaiting admin verification.
                </span>
                <a href="BookingServlet?view=manage&statusFilter=Pending" class="inline-flex items-center gap-1.5 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs px-3.5 py-2 rounded-xl transition">
                    <span>Verify Pending Bookings</span>
                    <i class="fa-solid fa-arrow-right text-[10px]"></i>
                </a>
            </div>
        <% } %>

        <div class="glass-card rounded-2xl overflow-hidden p-6 sm:p-8">
            <!-- Action Bar & Search -->
            <div class="mb-5 flex flex-col lg:flex-row lg:items-center justify-between gap-4 pb-5 border-b border-slate-700/60">
                <div>
                    <h1 class="text-xl font-extrabold text-white">Manage Bus Schedules</h1>
                    <p class="text-xs sm:text-sm text-slate-300 mt-0.5">Add departures, assign fleet buses and drivers, or update fares and trip status.</p>
                </div>

                <div class="flex flex-wrap items-center gap-3">
                    <form action="ScheduleServlet" method="get" class="flex items-center gap-2">
                        <input type="text" name="q" value="<%= HtmlUtil.esc(q) %>" placeholder="Search bus, city, driver, date..." class="rounded-xl bg-slate-800/80 border border-slate-600 px-3 py-2 text-xs sm:text-sm text-white placeholder-slate-400 outline-none focus:border-amber-400">
                        <button type="submit" class="bg-slate-700/60 hover:bg-slate-700 text-white border border-slate-600 font-bold text-xs sm:text-sm px-3.5 py-2 rounded-xl cursor-pointer">Search</button>
                        <% if (!q.isEmpty()) { %>
                            <a href="ScheduleServlet" class="text-xs text-slate-300 hover:text-white underline">Reset</a>
                        <% } %>
                    </form>
                    <a href="ScheduleServlet?view=add" class="inline-flex items-center gap-2 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs sm:text-sm px-4 py-2.5 rounded-xl shadow-lg shadow-amber-500/25 transition">
                        <i class="fa-solid fa-circle-plus"></i>
                        <span>Add New Schedule</span>
                    </a>
                </div>
            </div>

            <% if ("1".equals(added)) { %>
                <p class="record-feedback" role="status">New bus schedule has been added successfully.</p>
            <% } else if ("1".equals(updated)) { %>
                <p class="record-feedback" role="status">Bus schedule has been updated successfully.</p>
                <% if (cancelledTripId > 0 && affectedBookings > 0) { %>
                    <div class="my-3 rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200 flex flex-wrap items-center justify-between gap-3" role="alert">
                        <span><strong>Action Needed:</strong> Trip #<%= cancelledTripId %> was marked Cancelled, but <strong><%= affectedBookings %></strong> passenger booking(s) are still active.</span>
                        <a href="BookingServlet?view=manage&tripId=<%= cancelledTripId %>" class="inline-flex items-center gap-1.5 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs px-3.5 py-1.5 rounded-lg transition">
                            Open Trip Manifest to Cancel/Refund &rarr;
                        </a>
                    </div>
                <% } %>
            <% } else if ("1".equals(deleted)) { %>
                <p class="record-feedback" role="status">Bus schedule has been deleted successfully.</p>
            <% } else if ("notFound".equals(error)) { %>
                <p class="my-3 rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300" role="alert">The requested schedule could not be found.</p>
            <% } else if ("hasBookings".equals(error)) { %>
                <p class="my-3 rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300" role="alert">Cannot delete a schedule with active passenger bookings. Cancel the bookings or set the trip status to Cancelled instead.</p>
            <% } else if ("db".equals(error)) { %>
                <p class="my-3 rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">Unable to complete schedule change. Please check your MySQL connection.</p>
            <% } %>

            <% if (dbWarning != null) { %>
                <p class="my-3 rounded-xl border border-amber-500/40 bg-amber-500/10 px-4 py-3 text-sm text-amber-300"><%= HtmlUtil.esc(dbWarning) %></p>
            <% } %>

            <!-- BUS SCHEDULE LIST TABLE -->
            <div class="overflow-x-auto rounded-xl border border-slate-700/60">
                <table class="w-full text-left border-collapse">
                    <thead>
                        <tr class="table-header-glass text-slate-200 text-xs uppercase tracking-wider font-bold border-b border-slate-700/60">
                            <th class="py-4 px-5">Bus &amp; Driver</th>
                            <th class="py-4 px-5">Route</th>
                            <th class="py-4 px-5">Date &amp; Time</th>
                            <th class="py-4 px-5">Seats</th>
                            <th class="py-4 px-5">Price</th>
                            <th class="py-4 px-5">Status</th>
                            <th class="py-4 px-5 text-center">Action</th>
                        </tr>
                    </thead>
                    <tbody id="scheduleTableBody" class="divide-y divide-slate-700/40 text-xs sm:text-sm font-medium">
                        <% if (scheduleList.isEmpty()) { %>
                            <tr>
                                <td colspan="7" class="py-6 px-6 text-center text-slate-400">No schedules found.</td>
                            </tr>
                        <% } else {
                            for (Trip t : scheduleList) {
                                String status = t.getTripStatus() != null ? t.getTripStatus() : "Available";
                                String statusBadge = "bg-emerald-500/20 text-emerald-400 border-emerald-500/40";
                                if ("Full".equalsIgnoreCase(status)) {
                                    statusBadge = "bg-amber-500/20 text-amber-400 border-amber-500/40";
                                } else if ("Cancelled".equalsIgnoreCase(status)) {
                                    statusBadge = "bg-red-500/15 text-red-200 border-red-500/40";
                                } else if ("Delayed".equalsIgnoreCase(status)) {
                                    statusBadge = "bg-amber-500/15 text-amber-200 border-amber-500/40";
                                }
                                int bookedCnt = t.getBookedSeatCount();
                                String cascadeWarn = bookedCnt > 0
                                    ? "Warning: " + bookedCnt + " active passenger booking(s) on this trip will also be permanently deleted! Consider editing status to Cancelled instead."
                                    : "";
                        %>
                        <tr class="row-animate hover:bg-slate-700/30 transition-colors">
                            <td class="py-4 px-5">
                                <span class="font-bold text-white block"><%= HtmlUtil.esc(t.getBusNumber()) %></span>
                                <span class="text-xs text-slate-400">Driver: <%= HtmlUtil.esc(t.getDriverName()) %></span>
                            </td>
                            <td class="py-4 px-5 text-slate-200"><%= HtmlUtil.esc(t.getDepartureCity()) %> &rarr; <%= HtmlUtil.esc(t.getArrivalCity()) %></td>
                            <td class="py-4 px-5 text-slate-300">
                                <span class="block"><%= HtmlUtil.esc(t.getDate()) %></span>
                                <span class="text-xs text-slate-400"><%= HtmlUtil.esc(HtmlUtil.formatTime(t.getDepartureTime())) %> – <%= HtmlUtil.esc(HtmlUtil.formatTime(t.getArrivalTime())) %></span>
                            </td>
                            <td class="py-4 px-5 text-slate-300 font-mono">
                                <span><%= bookedCnt %> / <%= t.getTotalSeat() %> booked</span>
                                <a href="BookingServlet?view=manage&tripId=<%= t.getTripId() %>" class="block text-[11px] text-amber-400 hover:text-amber-300 underline mt-0.5">View Manifest</a>
                            </td>
                            <td class="py-4 px-5 font-bold text-emerald-400">RM <%= String.format("%.2f", t.getFare()) %></td>
                            <td class="py-4 px-5">
                                <span class="inline-block px-3 py-1 rounded-full text-xs font-bold border <%= statusBadge %>"><%= HtmlUtil.esc(status) %></span>
                            </td>
                            <td class="py-4 px-5 text-center">
                                <div class="inline-flex items-center gap-2">
                                    <a href="ScheduleServlet?view=tracking&tripId=<%= t.getTripId() %>"
                                       class="inline-flex items-center gap-1.5 bg-slate-800 hover:bg-slate-700 border border-slate-600 text-slate-200 font-semibold text-xs px-3 py-1.5 rounded-lg transition">
                                        <i class="fa-solid fa-location-crosshairs text-amber-400"></i> Track
                                    </a>
                                    <a href="ScheduleServlet?view=edit&tripId=<%= t.getTripId() %>"
                                       class="inline-flex items-center gap-1.5 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs px-3 py-1.5 rounded-lg shadow transition active:scale-95 cursor-pointer">
                                        <i class="fa-regular fa-pen-to-square"></i> Edit
                                    </a>
                                    <% if (bookedCnt > 0) { %>
                                        <button type="button" disabled title="Active bookings exist — edit status to Cancelled instead"
                                                class="inline-flex items-center gap-1.5 bg-red-600/85 text-white font-bold text-xs px-3 py-1.5 rounded-lg shadow">
                                            <i class="fa-regular fa-trash-can"></i> Delete
                                        </button>
                                    <% } else { %>
                                        <button type="button"
                                                data-confirm-trigger
                                                data-kicker="Schedule Management"
                                                data-title="Delete this bus schedule?"
                                                data-summary="<%= HtmlUtil.esc(t.getDepartureCity() + " → " + t.getArrivalCity()) %>"
                                                data-subtitle="Trip #<%= t.getTripId() %> · Bus <%= HtmlUtil.esc(t.getBusNumber()) %> · <%= HtmlUtil.esc(t.getDate()) %>"
                                                data-description="Deleting this schedule removes the trip permanently from the system."
                                                data-warning="<%= HtmlUtil.esc(cascadeWarn) %>"
                                                data-confirm-label="Delete Schedule"
                                                data-form-action="ScheduleServlet"
                                                data-action="delete"
                                                data-id-name="tripId"
                                                data-id-value="<%= t.getTripId() %>"
                                                class="inline-flex items-center gap-1.5 bg-red-600 hover:bg-red-500 text-white font-bold text-xs px-3 py-1.5 rounded-lg shadow transition active:scale-95 cursor-pointer">
                                            <i class="fa-regular fa-trash-can"></i> Delete
                                        </button>
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                        <%  }
                        } %>
                    </tbody>
                </table>
            </div>
        </div>

        <section id="reports" aria-labelledby="operations-heading">
            <div class="glass-card rounded-2xl w-full overflow-hidden border border-slate-700 shadow-2xl p-6">
                <div class="flex justify-between items-center pb-4 border-b border-slate-700 text-white mb-5">
                    <div>
                        <h2 id="operations-heading" class="font-bold text-xl flex items-center gap-2">
                            <i class="fa-solid fa-chart-pie text-amber-400"></i> Operations Overview
                        </h2>
                        <p class="text-xs text-slate-400 mt-0.5">Fleet and schedule summary</p>
                    </div>
                    <a href="BookingServlet?view=financial" class="text-xs font-semibold text-amber-400 hover:text-amber-300 transition">
                        Open Financial Summary &rarr;
                    </a>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-3 gap-3">
                    <div class="p-4 bg-slate-800/80 rounded-xl border border-slate-700 text-center">
                        <span class="text-xs text-slate-400 font-semibold block uppercase">Total Buses</span>
                        <span class="text-3xl font-black text-amber-400 my-1 block"><%= totalBuses %></span>
                        <span class="text-[11px] text-slate-300 font-medium block">Active fleet vehicles:</span>
                        <span class="text-[10px] text-amber-300 font-mono font-bold block mt-0.5"><%= HtmlUtil.esc(busPlatesList) %></span>
                    </div>

                    <div class="p-4 bg-slate-800/80 rounded-xl border border-slate-700 text-center">
                        <span class="text-xs text-slate-400 font-semibold block uppercase">Available Schedules</span>
                        <span class="text-3xl font-black text-emerald-400 my-1 block"><%= availableSchedules %></span>
                        <span class="text-[11px] text-slate-300 font-medium block">Open for passenger booking</span>
                    </div>

                    <div class="p-4 bg-slate-800/80 rounded-xl border border-slate-700 text-center">
                        <span class="text-xs text-slate-400 font-semibold block uppercase">Full, Delayed or Cancelled</span>
                        <span class="text-3xl font-black text-slate-300 my-1 block"><%= otherSchedules %></span>
                        <span class="text-[11px] text-slate-300 font-medium block">Inactive / closed departures</span>
                    </div>
                </div>
            </div>
        </section>

        <footer class="text-center text-slate-400 text-xs sm:text-sm font-medium">
            &copy; 2026 EasyBus System. All rights reserved.
        </footer>
    </main>

    <!-- DELETE SCHEDULE CONFIRMATION MODAL -->
    <dialog id="confirm-action-dialog" class="record-dialog" aria-labelledby="confirm-dialog-title" aria-describedby="confirm-dialog-description">
        <p id="confirm-dialog-kicker" class="record-dialog-label">Schedule Management</p>
        <h2 id="confirm-dialog-title">Delete this schedule?</h2>
        <div class="record-dialog-summary">
            <strong id="confirm-dialog-summary">-</strong>
            <p id="confirm-dialog-subtitle">-</p>
        </div>
        <p id="confirm-dialog-description">-</p>
        <p id="confirm-dialog-warning" class="modal-warning-box" hidden></p>

        <form id="confirm-action-form" action="ScheduleServlet" method="post" class="record-dialog-actions">
            <input type="hidden" id="confirm-action-input" name="action" value="delete">
            <input type="hidden" id="confirm-id-input" name="tripId" value="">
            <input type="hidden" id="confirm-extra-input" name="" value="" disabled>
            <button type="button" data-close-dialog class="record-button text-slate-300">Cancel</button>
            <button type="submit" id="confirm-dialog-submit" class="record-button record-button-danger cursor-pointer">Delete Schedule</button>
        </form>
    </dialog>
</body>
</html>
