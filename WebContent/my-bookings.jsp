<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.time.LocalDate, java.util.*, com.easybus.model.Booking, com.easybus.model.Passenger, com.easybus.util.HtmlUtil" %>
<%
    Passenger loggedPassenger = (Passenger) session.getAttribute("loggedPassenger");
    if (loggedPassenger == null) {
        session.setAttribute("returnUrl", "BookingServlet?view=myBookings");
        response.sendRedirect("index.jsp?auth=login&error=authRequired");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Booking> bookingList = (List<Booking>) request.getAttribute("bookingList");
    if (bookingList == null) {
        response.sendRedirect("BookingServlet?view=myBookings");
        return;
    }

    String booked = request.getParameter("booked");
    String cancelled = request.getParameter("cancelled");
    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");
    request.setAttribute("activeNav", "bookings");
%>
<!DOCTYPE html>
<html lang="en" class="page-my-bookings">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - My Bookings</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link rel="stylesheet" href="assets/css/easybus.css">
    <script src="assets/js/record-action.js" defer></script>
</head>
<body class="min-h-screen flex flex-col text-slate-100 antialiased">
    <jsp:include page="/includes/passenger-nav.jsp" />

    <main class="flex-1 max-w-5xl w-full mx-auto px-4 sm:px-6 lg:px-8 py-10 space-y-6">
        <div class="flex flex-wrap items-center justify-between gap-4 no-print">
            <div>
                <h1 class="text-3xl font-extrabold text-white tracking-tight">My Bookings</h1>
                <p class="mt-1.5 text-sm text-slate-300">View your boarding times, open printable e-tickets, track your coach, or cancel an unused seat.</p>
            </div>
            <a href="ScheduleServlet?view=passenger" class="inline-flex items-center gap-2 rounded-xl bg-amber-500 px-5 py-2.5 text-sm font-bold text-slate-950 hover:bg-amber-400 shadow-lg shadow-amber-500/20 transition">
                <i class="fa-solid fa-plus"></i>
                <span>Book Another Trip</span>
            </a>
        </div>

        <% if ("1".equals(booked)) { %>
            <p class="record-feedback no-print" role="status"><i class="fa-solid fa-circle-check mr-2"></i>Your seat reservation has been saved. Click <strong>View E-Ticket</strong> on your booking card to view or print it.</p>
        <% } else if ("1".equals(cancelled)) { %>
            <p class="record-feedback no-print" role="status"><i class="fa-solid fa-circle-check mr-2"></i>Booking cancelled and your seat has been released back to Available.</p>
        <% } else if ("cannotCancel".equals(error)) { %>
            <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300 no-print" role="alert"><i class="fa-solid fa-circle-exclamation mr-2"></i>Completed, already-cancelled, or past-date bookings cannot be cancelled.</p>
        <% } else if ("db".equals(error)) { %>
            <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300 no-print"><i class="fa-solid fa-circle-exclamation mr-2"></i>Database update failed. Please check XAMPP MySQL.</p>
        <% } %>

        <% if (dbWarning != null) { %>
            <p class="rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200 no-print"><i class="fa-solid fa-triangle-exclamation mr-2"></i><%= HtmlUtil.esc(dbWarning) %></p>
        <% } %>

        <% if (bookingList.isEmpty()) { %>
            <div class="glass-card rounded-2xl p-8 text-center">
                <i class="fa-solid fa-ticket text-3xl text-slate-500 mb-3"></i>
                <p class="text-slate-300 font-medium">You do not have any bookings yet.</p>
                <a href="ScheduleServlet?view=passenger" class="mt-4 inline-flex items-center gap-2 rounded-xl bg-amber-500 px-5 py-2.5 text-sm font-bold text-slate-950 hover:bg-amber-400 transition">Browse Schedules</a>
            </div>
        <% } else { %>
            <div class="space-y-5">
                <% for (Booking b : bookingList) {
                    String bStatus = b.getBookingStatus() != null ? b.getBookingStatus() : "Pending";
                    boolean isCancelled = "Cancelled".equalsIgnoreCase(bStatus);
                    boolean isCompleted = "Completed".equalsIgnoreCase(bStatus);
                    String statusModifier = "";
                    if ("Pending".equalsIgnoreCase(bStatus)) {
                        statusModifier = "is-pending";
                    } else if (isCompleted) {
                        statusModifier = "is-completed";
                    } else if (isCancelled) {
                        statusModifier = "is-cancelled";
                    }
                    String tripDateStr = b.getTripDate() != null ? b.getTripDate() : b.getBookingDate();
                    boolean isPastTrip = false;
                    if (tripDateStr != null && !tripDateStr.trim().isEmpty()) {
                        try {
                            isPastTrip = LocalDate.parse(tripDateStr.trim()).isBefore(LocalDate.now());
                        } catch (Exception ignored) {
                        }
                    }
                    String timeRangeStr = HtmlUtil.formatTime(b.getDepartureTime()) + " – " + HtmlUtil.formatTime(b.getArrivalTime());
                    String payMethodStr = b.getPaymentMethod() != null ? b.getPaymentMethod() : "FPX Online Banking";
                %>
                <article class="glass-card rounded-2xl p-6 sm:p-7 transition hover:border-amber-500/40">
                    <div class="flex flex-wrap items-start justify-between gap-4">
                        <div>
                            <p class="text-xs font-semibold text-amber-400 uppercase tracking-wider">BK-<%= b.getBookingId() %> &middot; Booked <%= HtmlUtil.esc(b.getBookingDate()) %></p>
                            <h2 class="mt-2 text-xl font-bold text-white"><%= HtmlUtil.esc(b.getRouteSummary()) %></h2>
                            <p class="mt-1 text-sm text-slate-300 flex flex-wrap items-center gap-x-3 gap-y-1">
                                <span><i class="fa-regular fa-calendar text-amber-400 mr-1"></i>Depart: <strong><%= HtmlUtil.esc(tripDateStr) %></strong></span>
                                <span><i class="fa-regular fa-clock text-amber-400 mr-1"></i><%= HtmlUtil.esc(timeRangeStr) %></span>
                                <span><i class="fa-solid fa-bus text-slate-400 mr-1"></i>Bus <%= HtmlUtil.esc(b.getBusNumber()) %></span>
                            </p>
                        </div>
                        <span class="booking-status <%= statusModifier %>"><%= HtmlUtil.esc(bStatus) %></span>
                    </div>

                    <dl class="mt-5 grid grid-cols-2 sm:grid-cols-4 gap-4 py-4 border-t border-b border-white/10">
                        <div><dt class="text-xs text-slate-400">Passenger</dt><dd class="mt-1 font-semibold text-white text-sm"><%= HtmlUtil.esc(b.getPassengerName()) %></dd></div>
                        <div><dt class="text-xs text-slate-400">Seat</dt><dd class="mt-1 font-semibold text-amber-400 text-sm"><%= HtmlUtil.esc(b.getSeatNumber()) %></dd></div>
                        <div><dt class="text-xs text-slate-400">Payment</dt><dd class="mt-1 font-semibold text-slate-200 text-sm"><%= HtmlUtil.esc(payMethodStr) %></dd></div>
                        <div><dt class="text-xs text-slate-400">Fare</dt><dd class="mt-1 font-semibold text-emerald-400 text-sm">RM <%= String.format("%.2f", b.getBookingTotalAmount()) %></dd></div>
                    </dl>

                    <div class="mt-5 flex flex-wrap items-center gap-3 no-print">
                        <button type="button"
                                data-detail-trigger
                                data-booking-id="BK-<%= b.getBookingId() %>"
                                data-route="<%= HtmlUtil.esc(b.getRouteSummary()) %>"
                                data-trip-date="<%= HtmlUtil.esc(tripDateStr) %>"
                                data-trip-time="<%= HtmlUtil.esc(timeRangeStr) %>"
                                data-bus="Bus <%= HtmlUtil.esc(b.getBusNumber()) %>"
                                data-seat="<%= HtmlUtil.esc(b.getSeatNumber()) %>"
                                data-passenger="<%= HtmlUtil.esc(b.getPassengerName()) %>"
                                data-payment="<%= HtmlUtil.esc(payMethodStr) %>"
                                data-fare="RM <%= String.format("%.2f", b.getBookingTotalAmount()) %>"
                                data-status="<%= HtmlUtil.esc(bStatus) %>"
                                data-status-class="<%= HtmlUtil.esc(statusModifier) %>"
                                class="inline-flex items-center gap-2 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs sm:text-sm px-4 py-2 cursor-pointer transition">
                            <i class="fa-solid fa-ticket"></i>
                            <span>View E-Ticket</span>
                        </button>
                        <a href="ScheduleServlet?view=tracking&tripId=<%= b.getTripId() %>" class="record-button inline-flex items-center gap-2 text-slate-200">
                            <i class="fa-solid fa-location-dot text-amber-400"></i>
                            <span>Track Bus</span>
                        </a>
                        <% if (!isCancelled && !isCompleted && !isPastTrip) { %>
                            <button type="button"
                                    data-confirm-trigger
                                    data-kicker="My Bookings"
                                    data-title="Cancel this booking?"
                                    data-summary="<%= HtmlUtil.esc(b.getRouteSummary()) %>"
                                    data-subtitle="BK-<%= b.getBookingId() %> · Seat <%= HtmlUtil.esc(b.getSeatNumber()) %> · <%= HtmlUtil.esc(tripDateStr) %>"
                                    data-description="Cancelling this reservation releases seat <%= HtmlUtil.esc(b.getSeatNumber()) %> back to Available. Your booking remains in your history as Cancelled."
                                    data-warning=""
                                    data-confirm-label="Confirm Cancellation"
                                    data-form-action="BookingServlet"
                                    data-action="cancel"
                                    data-id-name="bookingId"
                                    data-id-value="<%= b.getBookingId() %>"
                                    class="record-button border-red-500/40 text-red-400 cursor-pointer inline-flex items-center gap-2">
                                <i class="fa-solid fa-ban"></i>
                                <span>Cancel Booking</span>
                            </button>
                        <% } %>
                    </div>
                </article>
                <% } %>
            </div>
        <% } %>
    </main>

    <!-- E-TICKET MODAL -->
    <dialog id="detail-dialog" class="record-dialog" aria-labelledby="eticket-title">
        <div class="flex items-start justify-between gap-4">
            <div>
                <p class="record-dialog-label">EasyBus Boarding Pass</p>
                <h2 id="eticket-title" data-detail-field="route">Route</h2>
            </div>
            <button type="button" data-close-dialog class="modal-close-btn no-print" aria-label="Close modal">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <div class="mt-3 flex items-center justify-between text-xs">
            <span class="font-mono font-bold text-amber-400" data-detail-field="bookingId">BK-1</span>
            <span class="booking-status" data-detail-status-badge data-detail-field="status">Confirmed</span>
        </div>

        <div class="ticket-grid text-xs">
            <div>
                <span class="text-slate-400 block">Passenger</span>
                <strong class="text-white" data-detail-field="passenger">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Seat Number</span>
                <strong class="text-amber-400 text-sm" data-detail-field="seat">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Departure Date</span>
                <strong class="text-white" data-detail-field="tripDate">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Travel Time</span>
                <strong class="text-white" data-detail-field="tripTime">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Coach / Plate</span>
                <strong class="text-white" data-detail-field="bus">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Payment &amp; Fare</span>
                <strong class="text-emerald-400"><span data-detail-field="fare">-</span> (<span data-detail-field="payment">-</span>)</strong>
            </div>
        </div>

        <p class="mt-3 text-xs text-slate-400">Present this e-ticket reference at the boarding gate 15 minutes before departure.</p>

        <div class="record-dialog-actions no-print">
            <button type="button" data-close-dialog class="record-button text-slate-300">Close</button>
            <button type="button" data-print-trigger class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm px-4 py-2 rounded-xl cursor-pointer inline-flex items-center gap-2">
                <i class="fa-solid fa-print"></i>
                <span>Print E-Ticket</span>
            </button>
        </div>
    </dialog>

    <!-- CANCEL BOOKING CONFIRMATION MODAL -->
    <dialog id="confirm-action-dialog" class="record-dialog" aria-labelledby="confirm-dialog-title" aria-describedby="confirm-dialog-description">
        <p id="confirm-dialog-kicker" class="record-dialog-label">My Bookings</p>
        <h2 id="confirm-dialog-title">Cancel this booking?</h2>
        <div class="record-dialog-summary">
            <strong id="confirm-dialog-summary">-</strong>
            <p id="confirm-dialog-subtitle">-</p>
        </div>
        <p id="confirm-dialog-description">-</p>
        <p id="confirm-dialog-warning" class="modal-warning-box" hidden></p>

        <form id="confirm-action-form" action="BookingServlet" method="post" class="record-dialog-actions">
            <input type="hidden" id="confirm-action-input" name="action" value="cancel">
            <input type="hidden" id="confirm-id-input" name="bookingId" value="">
            <input type="hidden" id="confirm-extra-input" name="" value="" disabled>
            <button type="button" data-close-dialog class="record-button text-slate-300">Keep Booking</button>
            <button type="submit" id="confirm-dialog-submit" class="record-button record-button-danger cursor-pointer">Confirm Cancellation</button>
        </form>
    </dialog>

    <footer class="border-t border-white/10 bg-slate-900/60 py-6 text-center text-xs text-slate-400 no-print">
        <div class="max-w-7xl mx-auto px-4 flex flex-wrap items-center justify-between gap-3">
            <span>&copy; 2026 EasyBus Express Sdn Bhd (CSC584 Group Project).</span>
            <div class="flex items-center gap-4">
                <a href="index.jsp" class="hover:text-amber-400 transition">Home</a>
                <a href="ScheduleServlet?view=passenger" class="hover:text-amber-400 transition">Schedules</a>
                <a href="ScheduleServlet?view=tracking" class="hover:text-amber-400 transition">Live Tracking</a>
                <a href="PassengerServlet" class="hover:text-amber-400 transition">Account Settings</a>
            </div>
        </div>
    </footer>
</body>
</html>
