<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Trip, com.easybus.model.Seat, com.easybus.util.HtmlUtil" %>
<%
    Trip trip = (Trip) request.getAttribute("trip");
    if (trip == null) {
        String tripParam = "";
        String paxParam = "";
        try {
            int parsedTrip = Integer.parseInt(request.getParameter("tripId").trim());
            if (parsedTrip > 0) tripParam = "&tripId=" + parsedTrip;
        } catch (Exception ignored) {
        }
        try {
            int parsedPax = Integer.parseInt(request.getParameter("pax").trim());
            if (parsedPax >= 1 && parsedPax <= 5) paxParam = "&pax=" + parsedPax;
        } catch (Exception ignored) {
        }
        response.sendRedirect("BookingServlet?view=seats" + tripParam + paxParam);
        return;
    }

    @SuppressWarnings("unchecked")
    List<Seat> seatList = (List<Seat>) request.getAttribute("seatList");
    Map<String, Boolean> bookedMap = new HashMap<>();
    if (seatList != null && !seatList.isEmpty()) {
        for (Seat s : seatList) {
            boolean isBooked = !"Available".equalsIgnoreCase(s.getSeatStatus());
            bookedMap.put(s.getSeatNumber(), isBooked);
        }
    }

    String[] allSeats = {
        "1A", "1B", "1C",
        "2A", "2B", "2C",
        "3A", "3B", "3C",
        "4A", "4B", "4C",
        "5A", "5B", "5C",
        "6A", "6B", "6C",
        "7A", "7B", "7C", "7D"
    };
    // Back-to-front render order so front-row pins stay visually above rear-row pins
    String[] cabinRenderOrder = {
        "7A", "7B", "7C", "7D",
        "6A", "6B", "6C",
        "5A", "5B", "5C",
        "4A", "4B", "4C",
        "3A", "3B", "3C",
        "2A", "2B", "2C",
        "1A", "1B", "1C"
    };

    List<String> availableSeats = new ArrayList<>();
    for (String s : allSeats) {
        if (!Boolean.TRUE.equals(bookedMap.get(s))) {
            availableSeats.add(s);
        }
    }

    String pax = (String) request.getAttribute("pax");
    if (pax == null || pax.trim().isEmpty()) {
        pax = request.getParameter("pax");
    }
    int paxCount = 1;
    try {
        if (pax != null) {
            paxCount = Integer.parseInt(pax.trim());
        }
    } catch (NumberFormatException ignored) {
        paxCount = 1;
    }
    if (paxCount < 1) paxCount = 1;
    if (paxCount > 5) paxCount = 5;

    Set<String> preSelectedSeats = new LinkedHashSet<>();
    if (!availableSeats.isEmpty()) {
        if (!Boolean.TRUE.equals(bookedMap.get("1C"))) {
            preSelectedSeats.add("1C");
        } else {
            preSelectedSeats.add(availableSeats.get(0));
        }
        if (paxCount > 1) {
            for (String s : availableSeats) {
                if (preSelectedSeats.size() >= Math.min(paxCount, availableSeats.size())) {
                    break;
                }
                preSelectedSeats.add(s);
            }
        }
    }

    boolean tripExpired = Boolean.TRUE.equals(request.getAttribute("tripExpired"));
    boolean tripAvailable = "Available".equalsIgnoreCase(trip.getTripStatus()) && !availableSeats.isEmpty() && !tripExpired;
    boolean requiresLogin = Boolean.TRUE.equals(request.getAttribute("requiresLogin"));
    boolean isAdminSession = session.getAttribute("loggedAdmin") != null;
    int initialSelectedCount = preSelectedSeats.size();
    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");
%>
<!DOCTYPE html>
<html lang="en" class="page-seat-selection">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - 22-Seat VIP Coach Selection</title>
    <link rel="stylesheet" href="assets/css/easybus.css?v=2">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <script src="assets/js/record-action.js" defer></script>
</head>
<body class="min-h-screen w-full text-white">

    <main class="max-w-7xl mx-auto px-4 py-6 space-y-5">

        <!-- TOP BAR -->
        <div class="flex items-center justify-between gap-3">
            <a href="ScheduleServlet?view=passenger" class="inline-flex items-center gap-2 px-3.5 py-2 rounded-full glass-dark hover:bg-white/20 text-xs font-semibold transition-all" title="Back to Schedules">
                <i class="fa-solid fa-arrow-left text-amber-400"></i>
                <span>Schedules</span>
            </a>
            <div class="text-center">
                <h1 class="text-base sm:text-lg font-bold tracking-wide uppercase text-white flex items-center justify-center gap-2">
                    <i class="fa-solid fa-couch text-amber-400"></i> 22-Seat VIP Coach
                </h1>
                <p class="text-[11px] text-gray-300">All 22 seats shown &middot; Tap cabin pins or the 2+1 seat map</p>
            </div>
            <div class="flex items-center gap-2">
                <% if (isAdminSession) { %>
                    <a href="ScheduleServlet" class="inline-flex items-center gap-2 px-3.5 py-2 rounded-full glass-dark hover:bg-white/20 text-xs font-semibold text-amber-300 hover:text-white transition-all" title="Return to Admin Portal">
                        <i class="fa-solid fa-user-shield text-amber-400"></i>
                        <span>Admin Portal</span>
                    </a>
                <% } %>
                <a href="index.jsp" class="inline-flex items-center gap-2 px-3.5 py-2 rounded-full glass-dark hover:bg-white/20 text-xs font-semibold text-gray-200 hover:text-white transition-all" title="Back to Home">
                    <i class="fa-solid fa-house text-amber-400"></i>
                    <span>Home</span>
                </a>
            </div>
        </div>

        <!-- ALERTS -->
        <% if (requiresLogin) { %>
            <div class="rounded-2xl bg-amber-500/20 border border-amber-500/40 px-4 py-3 flex flex-wrap items-center justify-between gap-3 text-xs">
                <span class="text-amber-200 font-semibold"><i class="fa-solid fa-circle-info mr-1.5"></i>Sign in as a passenger to confirm and pay for your seat reservation.</span>
                <a href="index.jsp?auth=login&error=authRequired" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold px-3.5 py-1.5 rounded-lg transition">Sign In to Book</a>
            </div>
        <% } %>
        <% if (dbWarning != null) { %>
            <p class="rounded-xl bg-amber-500/20 border border-amber-500/40 px-4 py-2 text-xs text-amber-200 text-center"><%= HtmlUtil.esc(dbWarning) %></p>
        <% } %>
        <% if ("taken".equals(error)) { %>
            <p class="rounded-xl bg-red-500/20 border border-red-500/40 px-4 py-2 text-xs text-red-200 text-center">One or more selected seats were just booked by another passenger. Please choose another seat.</p>
        <% } else if ("noSeat".equals(error)) { %>
            <p class="rounded-xl bg-red-500/20 border border-red-500/40 px-4 py-2 text-xs text-red-200 text-center">Please select at least 1 seat before confirming.</p>
        <% } else if ("tooMany".equals(error)) { %>
            <p class="rounded-xl bg-red-500/20 border border-red-500/40 px-4 py-2 text-xs text-red-200 text-center">Selected seats exceed your passenger count. Adjust passenger count or uncheck extra seats.</p>
        <% } else if ("expired".equals(error) || tripExpired) { %>
            <p class="rounded-xl bg-red-500/20 border border-red-500/40 px-4 py-2 text-xs text-red-200 text-center">This trip has already departed and is no longer available for booking.</p>
        <% } else if ("unavailable".equals(error)) { %>
            <p class="rounded-xl bg-red-500/20 border border-red-500/40 px-4 py-2 text-xs text-red-200 text-center">This trip is currently <%= HtmlUtil.esc(trip.getTripStatus()) %> and cannot accept bookings.</p>
        <% } else if ("db".equals(error)) { %>
            <p class="rounded-xl bg-red-500/20 border border-red-500/40 px-4 py-2 text-xs text-red-200 text-center">Could not save booking. Check your MySQL connection.</p>
        <% } %>
        <% if (paxCount > availableSeats.size() && !availableSeats.isEmpty()) { %>
            <p class="rounded-xl bg-amber-500/20 border border-amber-500/40 px-4 py-2 text-xs text-amber-200 text-center">Only <%= availableSeats.size() %> seat(s) remain available on this trip (requested <%= paxCount %>).</p>
        <% } %>

        <!-- MAIN 2-COLUMN WORKSPACE: CABIN PHOTO + 2+1 SEAT GRID -->
        <div class="grid grid-cols-1 lg:grid-cols-2 seat-workspace-grid gap-6 items-start">

            <!-- LEFT: LOCKED 1:1 CABIN PHOTO STAGE WITH ALL 22 SEAT PINS -->
            <div class="space-y-3">
                <div class="cabin-stage">
                    <img src="assets/images/bus-interior.png" alt="22-Seat VIP Bus Interior" class="w-full h-full object-cover object-center">
                    <div class="ambient-light"></div>

                    <div class="absolute inset-0 z-10 pointer-events-none" id="seat-container">
                        <% for (String code : cabinRenderOrder) {
                            boolean reserved = Boolean.TRUE.equals(bookedMap.get(code));
                            String rowNum = code.substring(0, 1);
                            String pinSizeClass = "pin-r" + rowNum;
                            if (reserved) {
                        %>
                            <div id="btn-seat-<%= code %>" class="seat-marker is-reserved pointer-events-auto group">
                                <div class="relative <%= pinSizeClass %> rounded-full bg-red-500/20 border border-red-500/50 flex items-center justify-center backdrop-blur-sm shadow-md" id="pin-<%= code %>">
                                    <span class="font-bold text-red-200"><%= code %></span>
                                    <i class="fa-solid fa-lock absolute -top-1 -right-1 text-red-400 text-[9px] bg-black/80 rounded-full p-[2px] border border-red-500/40"></i>
                                </div>
                                <div class="absolute -top-10 left-1/2 -translate-x-1/2 bg-black/90 backdrop-blur-md px-2.5 py-1 rounded-lg border border-red-500/30 whitespace-nowrap opacity-0 group-hover:opacity-100 transition-opacity z-30 shadow-xl" id="tooltip-<%= code %>">
                                    <span class="text-red-400 font-bold text-[10px] flex items-center gap-1"><i class="fa-solid fa-lock"></i> <%= code %> Reserved</span>
                                </div>
                            </div>
                        <%  } else { %>
                            <div id="btn-seat-<%= code %>" class="seat-marker pointer-events-auto group">
                                <label for="seat-<%= code %>" class="seat-preview-pin <%= pinSizeClass %> rounded-full flex items-center justify-center font-bold shadow-lg" id="pin-<%= code %>"><%= code %></label>
                            </div>
                        <%  }
                        } %>
                    </div>
                </div>

                <!-- Legend -->
                <div class="flex justify-center">
                    <div class="glass-dark rounded-full px-5 py-2 text-xs font-medium text-gray-300 flex items-center gap-3">
                        <span class="flex items-center gap-1.5 text-slate-200"><span class="w-2.5 h-2.5 rounded-full bg-slate-900 border border-white/60 inline-block"></span> Available</span>
                        <span class="text-gray-500">&bull;</span>
                        <span class="flex items-center gap-1.5 text-amber-400"><span class="w-2.5 h-2.5 rounded-full bg-amber-500 inline-block"></span> Selected</span>
                        <span class="text-gray-500">&bull;</span>
                        <span class="flex items-center gap-1.5 text-red-400"><span class="w-2.5 h-2.5 rounded-full bg-red-500/40 border border-red-500 inline-block"></span> Reserved</span>
                    </div>
                </div>
            </div>

            <!-- RIGHT: TRIP SUMMARY + 22-SEAT 2+1 GRID + PAYMENT FORM -->
            <div class="space-y-4">
                <div class="glass-dark rounded-3xl p-5 relative overflow-hidden group">
                    <div class="flex items-center justify-between gap-3">
                        <div>
                            <p id="tripBusBadge" class="text-xs text-amber-400 font-semibold uppercase tracking-widest mb-1">Trip #<%= trip.getTripId() %> &middot; Bus <%= HtmlUtil.esc(trip.getBusNumber()) %></p>
                            <h2 id="tripRouteHeading" class="text-xl font-bold flex items-center gap-2.5">
                                <%= HtmlUtil.esc(trip.getDepartureCity()) %>
                                <i class="fa-solid fa-arrow-right text-amber-500 text-lg animate-arrow"></i>
                                <%= HtmlUtil.esc(trip.getArrivalCity()) %>
                            </h2>
                        </div>
                        <div class="bg-white/10 border border-white/10 rounded-xl px-3.5 py-2 text-xs font-bold text-amber-300 shrink-0">
                            <%= availableSeats.size() %> / <%= allSeats.length %> Left
                        </div>
                    </div>

                    <div class="flex flex-wrap items-center gap-4 mt-4 pt-3 border-t border-white/10 text-xs text-gray-300">
                        <span><i class="fa-solid fa-calendar text-amber-500 mr-1.5"></i><%= HtmlUtil.esc(trip.getDate()) %></span>
                        <span><i class="fa-solid fa-clock text-amber-500 mr-1.5"></i><%= HtmlUtil.esc(HtmlUtil.formatTime(trip.getDepartureTime())) %> – <%= HtmlUtil.esc(HtmlUtil.formatTime(trip.getArrivalTime())) %></span>
                        <span><i class="fa-solid fa-user text-amber-500 mr-1.5"></i><span id="tripPaxDisplay"><%= paxCount %> Pax</span></span>
                    </div>
                </div>

                <form id="seat-preview" action="BookingServlet" method="post" aria-labelledby="seat-preview-title"
                      class="glass-dark rounded-3xl p-5 space-y-4"
                      data-fare="<%= String.format(java.util.Locale.US, "%.2f", trip.getFare()) %>"
                      data-max-pax="<%= paxCount %>"
                      data-route="<%= HtmlUtil.esc(trip.getDepartureCity() + " → " + trip.getArrivalCity()) %>"
                      data-schedule="<%= HtmlUtil.esc(trip.getDate() + " · " + HtmlUtil.formatTime(trip.getDepartureTime())) %>"
                      data-bus="Bus <%= HtmlUtil.esc(trip.getBusNumber()) %>">
                    <input type="hidden" name="action" value="bookSeat">
                    <input type="hidden" name="tripId" value="<%= trip.getTripId() %>">

                    <div class="flex flex-wrap items-center justify-between gap-2">
                        <h2 id="seat-preview-title" class="text-base sm:text-lg font-bold">Select Seat(s) (1A–7D)</h2>
                        <p class="text-sm text-gray-300">
                            RM <%= String.format("%.2f", trip.getFare()) %> / seat
                            &middot; Total <strong id="totalFareAmount" class="text-amber-400">RM <%= String.format("%.2f", trip.getFare() * initialSelectedCount) %></strong>
                        </p>
                    </div>

                    <p id="seatValidationError" class="rounded-xl bg-red-500/20 border border-red-500/40 px-3 py-2 text-xs text-red-200" hidden></p>

                    <fieldset>
                        <legend class="text-xs font-bold mb-2.5 text-slate-300">
                            Choose up to <span id="maxPaxLabel"><%= paxCount %></span> seat(s) (<span id="selectedSeatCount"><%= initialSelectedCount %></span> selected) &middot; 2+1 Coach Map (Front &rarr; Back)
                        </legend>

                        <div class="seat-map-grid">
                            <% for (int row = 1; row <= 6; row++) {
                                String[] cols = { row + "A", row + "B", row + "C" };
                            %>
                            <div class="seat-row-21">
                                <span class="seat-row-label">Row <%= row %></span>
                                <% for (int c = 0; c < 3; c++) {
                                    if (c == 2) { %>
                                        <span class="text-center text-[10px] text-slate-500 select-none">|</span>
                                    <% }
                                    String code = cols[c];
                                    boolean isBooked = Boolean.TRUE.equals(bookedMap.get(code));
                                    if (isBooked) { %>
                                        <span class="seat-choice is-reserved" title="<%= code %> Reserved">
                                            <i class="fa-solid fa-lock text-[10px]"></i>
                                            <span><%= code %></span>
                                        </span>
                                    <% } else {
                                        boolean isChecked = preSelectedSeats.contains(code); %>
                                        <label class="seat-choice">
                                            <input type="checkbox" name="seatNumber" value="<%= code %>" id="seat-<%= code %>" class="seat-input" <%= isChecked ? "checked" : "" %>>
                                            <span><%= code %></span>
                                        </label>
                                    <% }
                                } %>
                            </div>
                            <% } %>

                            <!-- Row 7: 4-across rear row -->
                            <div class="seat-row-4 pt-1 border-t border-white/10">
                                <span class="seat-row-label">Row 7</span>
                                <% String[] rearCols = { "7A", "7B", "7C", "7D" };
                                for (String code : rearCols) {
                                    boolean isBooked = Boolean.TRUE.equals(bookedMap.get(code));
                                    if (isBooked) { %>
                                        <span class="seat-choice is-reserved" title="<%= code %> Reserved">
                                            <i class="fa-solid fa-lock text-[10px]"></i>
                                            <span><%= code %></span>
                                        </span>
                                    <% } else {
                                        boolean isChecked = preSelectedSeats.contains(code); %>
                                        <label class="seat-choice">
                                            <input type="checkbox" name="seatNumber" value="<%= code %>" id="seat-<%= code %>" class="seat-input" <%= isChecked ? "checked" : "" %>>
                                            <span><%= code %></span>
                                        </label>
                                    <% }
                                } %>
                            </div>
                        </div>
                    </fieldset>

                    <div class="grid grid-cols-1 sm:grid-cols-3 gap-3 items-end pt-2 border-t border-white/10">
                        <div>
                            <label for="paxSelect" class="block text-xs font-semibold text-gray-300 mb-1">Passengers</label>
                            <select id="paxSelect" name="pax" class="dark-input select-dark w-full px-3 py-2 rounded-xl text-sm bg-slate-800 border border-slate-600 text-white">
                                <% for (int p = 1; p <= 5; p++) { %>
                                    <option value="<%= p %>" <%= p == paxCount ? "selected" : "" %>><%= p %> <%= p == 1 ? "Passenger" : "Passengers" %></option>
                                <% } %>
                            </select>
                        </div>

                        <div>
                            <label for="paymentMethod" class="block text-xs font-semibold text-gray-300 mb-1">Payment Method</label>
                            <select id="paymentMethod" name="paymentMethod" class="dark-input select-dark w-full px-3 py-2 rounded-xl text-sm bg-slate-800 border border-slate-600 text-white">
                                <option value="FPX Online Banking">FPX Online Banking (Instant)</option>
                                <option value="Credit / Debit Card">Credit / Debit Card (Instant)</option>
                                <option value="Touch 'n Go eWallet">Touch 'n Go eWallet (Instant)</option>
                                <option value="Cash on Board">Cash on Board (Pending)</option>
                            </select>
                        </div>

                        <div class="flex flex-wrap items-center justify-between sm:justify-end gap-2">
                            <% if (!tripAvailable) { %>
                                <p class="text-xs font-bold text-red-400"><%= tripExpired ? "Trip has already departed." : ("Trip is " + HtmlUtil.esc(trip.getTripStatus()) + " / Sold Out.") %></p>
                            <% } else if (requiresLogin) { %>
                                <a href="index.jsp?auth=login&error=authRequired" class="w-full text-center bg-amber-500 hover:bg-amber-400 text-slate-950 px-4 py-2.5 rounded-xl font-bold shadow-lg shadow-amber-500/25">
                                    Sign In to Confirm
                                </a>
                            <% } else { %>
                                <button type="button" id="openConfirmSeatBtn" class="w-full bg-amber-500 hover:bg-amber-400 text-slate-950 px-4 py-2.5 rounded-xl font-bold cursor-pointer shadow-lg shadow-amber-500/25">
                                    Review &amp; Pay
                                </button>
                            <% } %>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </main>

    <!-- BOOKING SUMMARY & PAYMENT CONFIRMATION MODAL -->
    <dialog id="booking-confirm-dialog" class="record-dialog" aria-labelledby="booking-confirm-title">
        <div class="flex items-start justify-between gap-4">
            <div>
                <p class="record-dialog-label">Booking Review</p>
                <h2 id="booking-confirm-title">Confirm Seat &amp; Payment</h2>
            </div>
            <button type="button" data-close-dialog class="modal-close-btn" aria-label="Close modal">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <div class="ticket-grid text-xs">
            <div>
                <span class="text-slate-400 block">Route</span>
                <strong id="modalRouteText" class="text-white">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Trip &amp; Bus</span>
                <strong id="modalBusScheduleText" class="text-white">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Selected Seat(s)</span>
                <strong id="modalSeatsText" class="text-amber-400">-</strong>
            </div>
            <div>
                <span class="text-slate-400 block">Payment Method</span>
                <strong id="modalPaymentText" class="text-white">-</strong>
            </div>
        </div>

        <div class="record-dialog-summary flex items-center justify-between">
            <span class="text-xs text-slate-300">Total Amount</span>
            <strong id="modalTotalFareText" class="text-lg text-emerald-400">RM 0.00</strong>
        </div>

        <p class="text-xs text-slate-300">Online payments confirm your seat immediately. Cash on Board bookings remain Pending until verified.</p>

        <div class="record-dialog-actions">
            <button type="button" data-close-dialog class="record-button text-slate-300">Edit Seats</button>
            <button type="button" id="confirmBookingSubmitBtn" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm px-5 py-2.5 rounded-xl cursor-pointer">
                Confirm &amp; Pay
            </button>
        </div>
    </dialog>

    <script>
        (function () {
            var form = document.getElementById('seat-preview');
            if (!form) return;
            var fare = parseFloat(form.getAttribute('data-fare')) || 0;
            var maxPax = parseInt(form.getAttribute('data-max-pax'), 10) || 1;
            var inputs = Array.prototype.slice.call(form.querySelectorAll('.seat-input'));
            var paxSelect = document.getElementById('paxSelect');
            var countEl = document.getElementById('selectedSeatCount');
            var maxPaxEl = document.getElementById('maxPaxLabel');
            var tripPaxEl = document.getElementById('tripPaxDisplay');
            var totalEl = document.getElementById('totalFareAmount');
            var errorBox = document.getElementById('seatValidationError');
            var openBtn = document.getElementById('openConfirmSeatBtn');
            var modal = document.getElementById('booking-confirm-dialog');
            var confirmSubmitBtn = document.getElementById('confirmBookingSubmitBtn');

            function showInlineError(msg) {
                if (!errorBox) return;
                if (msg) {
                    errorBox.textContent = msg;
                    errorBox.hidden = false;
                } else {
                    errorBox.textContent = '';
                    errorBox.hidden = true;
                }
            }

            function getCheckedSeats() {
                return inputs.filter(function (inp) { return inp.checked; });
            }

            function refreshTotals() {
                var checked = getCheckedSeats();
                if (countEl) countEl.textContent = checked.length;
                if (maxPaxEl) maxPaxEl.textContent = maxPax;
                if (tripPaxEl) tripPaxEl.textContent = maxPax + ' Pax';
                if (totalEl) totalEl.textContent = 'RM ' + (fare * checked.length).toFixed(2);
            }

            inputs.forEach(function (inp) {
                inp.addEventListener('change', function (e) {
                    showInlineError('');
                    var checked = getCheckedSeats();
                    if (maxPax === 1 && e.target.checked && checked.length > 1) {
                        inputs.forEach(function (other) {
                            if (other !== e.target) other.checked = false;
                        });
                    } else if (e.target.checked && checked.length > maxPax) {
                        e.target.checked = false;
                        showInlineError('You selected ' + maxPax + ' passenger(s). Uncheck a seat or increase Passengers first.');
                    }
                    refreshTotals();
                });
            });

            if (paxSelect) {
                paxSelect.addEventListener('change', function () {
                    showInlineError('');
                    maxPax = parseInt(paxSelect.value, 10) || 1;
                    var checked = getCheckedSeats();
                    while (checked.length > maxPax) {
                        var last = checked.pop();
                        last.checked = false;
                    }
                    refreshTotals();
                });
            }

            if (openBtn && modal) {
                openBtn.addEventListener('click', function () {
                    var checked = getCheckedSeats();
                    if (checked.length === 0) {
                        showInlineError('Please select at least 1 available seat before continuing.');
                        return;
                    }
                    showInlineError('');
                    var seatsStr = checked.map(function (c) { return c.value; }).join(', ');
                    var paymentSel = document.getElementById('paymentMethod');
                    var paymentVal = paymentSel ? paymentSel.value : 'FPX Online Banking';
                    var totalStr = 'RM ' + (fare * checked.length).toFixed(2);

                    document.getElementById('modalRouteText').textContent = form.dataset.route || '-';
                    document.getElementById('modalBusScheduleText').textContent = (form.dataset.bus || '') + ' · ' + (form.dataset.schedule || '');
                    document.getElementById('modalSeatsText').textContent = seatsStr + ' (' + checked.length + ' seat' + (checked.length > 1 ? 's' : '') + ')';
                    document.getElementById('modalPaymentText').textContent = paymentVal;
                    document.getElementById('modalTotalFareText').textContent = totalStr;
                    modal.showModal();
                });
            }

            if (confirmSubmitBtn) {
                confirmSubmitBtn.addEventListener('click', function () {
                    form.submit();
                });
            }

            refreshTotals();
        })();
    </script>
</body>
</html>
