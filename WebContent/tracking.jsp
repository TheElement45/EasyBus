<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Admin, com.easybus.util.HtmlUtil" %>
<%
    @SuppressWarnings("unchecked")
    List<Map<String, String>> tripOptions = (List<Map<String, String>>) request.getAttribute("tripOptions");
    @SuppressWarnings("unchecked")
    Map<String, String> selectedTrip = (Map<String, String>) request.getAttribute("selectedTrip");

    if (tripOptions == null || selectedTrip == null) {
        String tripParam = "";
        try {
            int parsed = Integer.parseInt(request.getParameter("tripId"));
            if (parsed > 0) tripParam = "&tripId=" + parsed;
        } catch (Exception ignored) {
        }
        response.sendRedirect("ScheduleServlet?view=tracking" + tripParam);
        return;
    }

    Admin loggedAdmin = (Admin) session.getAttribute("loggedAdmin");
    String dbWarning = (String) request.getAttribute("dbWarning");

    String depCity = selectedTrip.get("depCity");
    String arrCity = selectedTrip.get("arrCity");
    String busNum = selectedTrip.get("busNumber");
    String driverName = selectedTrip.get("driverName");
    String driverPhone = selectedTrip.get("driverPhone");
    String depTimeDisplay = HtmlUtil.formatTime(selectedTrip.get("depTime"));
    String arrTimeDisplay = HtmlUtil.formatTime(selectedTrip.get("arrTime"));
    String estTimeDisplay = selectedTrip.get("estTime");
    String tripDate = selectedTrip.get("tripDate");
    String rawStatus = selectedTrip.get("status");
    String liveStatusLabel = selectedTrip.get("liveStatusLabel");
    String badgeClass = selectedTrip.get("badgeClass");
    String statusTextClass = selectedTrip.get("statusTextClass");
    String speedDisplay = selectedTrip.get("speedDisplay");
    String highwaySub = selectedTrip.get("highwaySub");
    String checkpointCity = selectedTrip.get("checkpointCity");
    String transitHeadline = selectedTrip.get("transitHeadline");
    boolean showLivePulse = "true".equals(selectedTrip.get("showLivePulse"));
    String markerPos = selectedTrip.get("markerPos");
    if (markerPos == null || markerPos.isEmpty()) markerPos = "mid";
    boolean canSeeDriverPhone = (loggedAdmin != null) || "true".equals(selectedTrip.get("isBookedByUser"));
    int busCx = "start".equals(markerPos) ? 98 : ("end".equals(markerPos) ? 422 : 270);
    int busCy = "start".equals(markerPos) ? 70 : ("end".equals(markerPos) ? 270 : 178);
    String markerFill = showLivePulse ? "#f59e0b" : ("Cancelled".equalsIgnoreCase(liveStatusLabel) ? "#ef4444" : ("Completed".equalsIgnoreCase(liveStatusLabel) ? "#10b981" : "#60a5fa"));
%>
<!DOCTYPE html>
<html lang="en" class="page-tracking">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Fleet Tracking</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body class="flex flex-col min-h-screen md:h-screen bg-slate-900 text-slate-100">

    <% if (loggedAdmin != null) {
        request.setAttribute("activeAdminNav", "tracking");
        request.setAttribute("adminSubtitle", "Live Fleet Tracking");
        request.setAttribute("adminNavStyle", "flat");
    %>
        <jsp:include page="/includes/admin-nav.jsp" />
    <% } else {
        request.setAttribute("activeNav", "tracking");
    %>
        <jsp:include page="/includes/passenger-nav.jsp" />
    <% } %>

    <!-- MAIN TRACKING AREA -->
    <main class="flex flex-col md:flex-row flex-1 md:overflow-hidden relative">

        <!-- LEFT SIDEBAR -->
        <aside class="w-full md:w-[360px] bg-slate-900 border-r border-slate-800 flex flex-col shrink-0 overflow-y-auto no-scrollbar z-10">

            <div class="p-4 border-b border-slate-800 bg-slate-950/60">
                <form action="ScheduleServlet" method="get" class="space-y-1.5">
                    <input type="hidden" name="view" value="tracking">
                    <label for="tripIdSelect" class="block text-xs font-bold text-amber-400 uppercase tracking-wider">Select Trip to Track</label>
                    <div class="flex gap-2">
                        <select id="tripIdSelect" name="tripId" onchange="this.form.submit()" class="dark-input select-dark w-full px-3 py-2 rounded-lg text-xs text-white bg-slate-800 border border-slate-700">
                            <% for (Map<String, String> opt : tripOptions) {
                                boolean isSel = selectedTrip.get("tripId").equals(opt.get("tripId"));
                                boolean isMine = "true".equals(opt.get("isBookedByUser"));
                            %>
                                <option value="<%= HtmlUtil.esc(opt.get("tripId")) %>" <%= isSel ? "selected" : "" %>>
                                    <%= isMine ? "[My Booking] " : "" %>#<%= HtmlUtil.esc(opt.get("tripId")) %> &middot; <%= HtmlUtil.esc(opt.get("depCity")) %> → <%= HtmlUtil.esc(opt.get("arrCity")) %> (<%= HtmlUtil.esc(opt.get("busNumber")) %>)
                                </option>
                            <% } %>
                        </select>
                        <button type="submit" class="px-3 py-2 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs cursor-pointer">View</button>
                    </div>
                </form>
                <% if (dbWarning != null) { %>
                    <p class="mt-2 rounded-lg border border-amber-500/40 bg-amber-500/15 px-3 py-1.5 text-[11px] text-amber-200"><%= HtmlUtil.esc(dbWarning) %></p>
                <% } %>
            </div>

            <div class="p-5 border-b border-slate-800 bg-slate-950/50">
                <div class="flex items-center justify-between mb-1">
                    <span class="text-xs text-slate-400 font-semibold uppercase">Trip #<%= HtmlUtil.esc(selectedTrip.get("tripId")) %> &middot; <%= HtmlUtil.esc(tripDate) %></span>
                    <span id="trackingTripStatusBadge" class="px-2.5 py-0.5 <%= badgeClass %> border text-xs font-bold rounded-full flex items-center gap-1.5">
                        <% if (showLivePulse) { %>
                            <span class="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-ping"></span>
                        <% } %>
                        <span id="trackingStatusText"><%= HtmlUtil.esc(liveStatusLabel) %></span>
                    </span>
                </div>
                <h1 id="trackingRouteHeader" class="text-sm font-bold text-white"><%= HtmlUtil.esc(depCity) %> &rarr; <%= HtmlUtil.esc(arrCity) %></h1>
                <p id="trackingRouteSub" class="text-xs text-slate-400 mt-0.5"><%= HtmlUtil.esc(highwaySub) %></p>
            </div>

            <!-- ASSIGNED DRIVER DETAILS -->
            <div class="p-5 border-b border-slate-800">
                <span class="text-xs font-bold text-amber-400 uppercase tracking-wider block mb-2.5">
                    <i class="fa-solid fa-id-card mr-1"></i> Assigned Driver Details
                </span>

                <div class="bg-slate-800/80 rounded-xl p-3.5 border border-slate-700 space-y-2">
                    <div class="flex justify-between items-center text-xs">
                        <span class="text-slate-400">Driver Name:</span>
                        <strong id="trackingDriverName" class="text-white text-sm"><%= HtmlUtil.esc(driverName) %></strong>
                    </div>
                    <div class="flex justify-between items-center text-xs">
                        <span class="text-slate-400">Vehicle Plate:</span>
                        <span id="trackingVehiclePlate" class="bg-amber-400/10 text-amber-300 border border-amber-400/30 px-2 py-0.5 rounded font-mono font-bold"><%= HtmlUtil.esc(busNum) %></span>
                    </div>
                    <div class="flex justify-between items-center text-xs">
                        <span class="text-slate-400">Schedule Status:</span>
                        <span id="trackingTripStatus" class="<%= statusTextClass %> font-bold"><%= HtmlUtil.esc(rawStatus) %> (<%= HtmlUtil.esc(liveStatusLabel) %>)</span>
                    </div>
                    <div class="flex justify-between items-center text-xs pt-1 border-t border-slate-700/60">
                        <span class="text-slate-400">Contact:</span>
                        <% if (canSeeDriverPhone) { %>
                            <a id="trackingDriverPhone" href="tel:<%= HtmlUtil.esc(driverPhone.replaceAll("[^0-9+]", "")) %>" class="text-amber-400 font-mono hover:underline"><%= HtmlUtil.esc(driverPhone) %></a>
                        <% } else { %>
                            <span id="trackingDriverPhone" class="text-slate-400">Available to booked passengers</span>
                        <% } %>
                    </div>
                </div>

                <% if (loggedAdmin != null) { %>
                    <div class="flex items-center gap-2 mt-3">
                        <a href="ScheduleServlet?view=edit&tripId=<%= HtmlUtil.esc(selectedTrip.get("tripId")) %>" class="flex-1 text-center px-3 py-1.5 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs transition">
                            <i class="fa-regular fa-pen-to-square mr-1"></i>Edit Schedule
                        </a>
                        <a href="BookingServlet?view=manage&tripId=<%= HtmlUtil.esc(selectedTrip.get("tripId")) %>" class="flex-1 text-center px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 border border-slate-600 text-slate-200 font-semibold text-xs transition">
                            <i class="fa-solid fa-clipboard-list mr-1 text-amber-400"></i>Trip Manifest
                        </a>
                    </div>
                <% } %>
            </div>

            <!-- TRIP TELEMATICS -->
            <div class="p-5 border-b border-slate-800 bg-slate-950/30">
                <span class="text-xs font-bold text-slate-400 uppercase tracking-wider block mb-2.5">
                    <i class="fa-solid fa-gauge-high mr-1 text-blue-400"></i> Trip Telematics
                </span>

                <div class="grid grid-cols-3 gap-2 text-center">
                    <div class="p-3 bg-slate-800/80 rounded-xl border border-slate-700">
                        <span class="text-[10px] text-slate-400 font-bold uppercase block">Speed</span>
                        <span id="trackingLiveSpeed" class="text-xl font-extrabold text-amber-400 font-mono mt-1 block"><%= HtmlUtil.esc(speedDisplay) %> <span class="text-[10px] font-normal text-slate-400">km/h</span></span>
                    </div>

                    <div class="p-3 bg-slate-800/80 rounded-xl border border-slate-700">
                        <span class="text-[10px] text-slate-400 font-bold uppercase block">Est. Arrival</span>
                        <span id="trackingEta" class="text-base font-extrabold text-emerald-400 font-mono mt-1 block"><%= HtmlUtil.esc(arrTimeDisplay) %></span>
                    </div>

                    <div class="p-3 bg-slate-800/80 rounded-xl border border-slate-700">
                        <span class="text-[10px] text-slate-400 font-bold uppercase block">Duration</span>
                        <span id="trackingDistance" class="text-sm font-extrabold text-blue-400 font-mono mt-1.5 block"><%= HtmlUtil.esc(estTimeDisplay) %></span>
                    </div>
                </div>
            </div>

            <!-- TRIP MILESTONES -->
            <div class="p-5 flex-1">
                <span class="text-xs font-bold text-slate-400 uppercase tracking-wider block mb-3">
                    <i class="fa-solid fa-timeline mr-1 text-amber-400"></i> Trip Milestones
                </span>

                <div class="relative pl-6 space-y-5 text-xs">
                    <div class="absolute left-2.5 top-2 bottom-2 w-0.5 bg-slate-800"></div>

                    <div class="relative">
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full bg-amber-500 text-slate-950 flex items-center justify-center text-[10px] font-bold">
                            <i class="fa-solid fa-check"></i>
                        </div>
                        <span class="font-bold text-white block">Schedule Confirmed</span>
                        <span class="text-[11px] text-slate-400"><%= HtmlUtil.esc(tripDate) %> &middot; Bus <%= HtmlUtil.esc(busNum) %></span>
                    </div>

                    <div class="relative">
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full <%= "start".equals(markerPos) ? "bg-slate-800 border border-slate-700 text-slate-400" : "bg-amber-500 text-slate-950 font-bold" %> flex items-center justify-center text-[10px]">
                            <i class="fa-solid <%= "start".equals(markerPos) ? "fa-clock" : "fa-check" %>"></i>
                        </div>
                        <span class="font-bold text-white block">Departure: <%= HtmlUtil.esc(depCity) %></span>
                        <span class="text-[11px] text-slate-400">Scheduled <%= HtmlUtil.esc(depTimeDisplay) %></span>
                    </div>

                    <div class="relative">
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full <%= showLivePulse ? "bg-amber-400 text-slate-950 animate-pulse" : ("end".equals(markerPos) ? "bg-amber-500 text-slate-950 font-bold" : "bg-slate-800 text-amber-400 border border-slate-700") %> flex items-center justify-center text-[10px] font-bold">
                            <i class="fa-solid <%= "end".equals(markerPos) ? "fa-check" : "fa-bus" %>"></i>
                        </div>
                        <span class="font-bold <%= statusTextClass %> block"><%= HtmlUtil.esc(transitHeadline) %></span>
                        <span class="text-[11px] text-slate-300"><%= HtmlUtil.esc(highwaySub) %> at <%= HtmlUtil.esc(speedDisplay) %> km/h</span>
                    </div>

                    <div class="relative">
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full <%= "end".equals(markerPos) ? "bg-emerald-500 text-slate-950 font-bold" : "bg-slate-800 border border-slate-700 text-slate-400" %> flex items-center justify-center text-[10px]">
                            <i class="fa-solid <%= "end".equals(markerPos) ? "fa-check" : "fa-flag-checkered" %>"></i>
                        </div>
                        <span class="font-semibold <%= "end".equals(markerPos) ? "text-emerald-400 font-bold" : "text-slate-400" %> block"><%= "end".equals(markerPos) ? "Arrived at " : "Arriving at " %><%= HtmlUtil.esc(arrCity) %></span>
                        <span class="text-[11px] text-slate-500">Est. Arrival <%= HtmlUtil.esc(arrTimeDisplay) %> (<%= HtmlUtil.esc(estTimeDisplay) %>)</span>
                    </div>
                </div>
            </div>
        </aside>

        <!-- RIGHT SIDE: ROUTE DIAGRAM -->
        <div class="flex-1 relative min-h-[22rem] md:h-full bg-slate-950">
            <h2 class="absolute inset-x-0 top-0 z-10 pt-4 text-center text-xs font-bold text-slate-400 uppercase tracking-wider">Route schematic &middot; <%= HtmlUtil.esc(depCity) %> to <%= HtmlUtil.esc(arrCity) %></h2>
            <div class="absolute inset-0 z-0 flex justify-center items-center pb-28">
                <svg viewBox="0 0 520 340" role="img" aria-labelledby="route-map-title" class="w-full h-full max-w-2xl">
                    <title id="route-map-title">Bus <%= HtmlUtil.esc(busNum) %> at <%= HtmlUtil.esc(checkpointCity) %> on the route from <%= HtmlUtil.esc(depCity) %> to <%= HtmlUtil.esc(arrCity) %></title>
                    <path d="M98 70 L155 104 L207 164 L270 178 L328 228 L422 270" fill="none" stroke="#334155" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
                    <% if ("mid".equals(markerPos)) { %>
                        <path d="M98 70 L155 104 L207 164 L270 178" fill="none" stroke="#f59e0b" stroke-width="6" stroke-linecap="round"/>
                        <path d="M270 178 L328 228 L422 270" fill="none" stroke="#60a5fa" stroke-width="6" stroke-linecap="round" stroke-dasharray="8 12"/>
                    <% } else if ("end".equals(markerPos)) { %>
                        <path d="M98 70 L155 104 L207 164 L270 178 L328 228 L422 270" fill="none" stroke="#10b981" stroke-width="6" stroke-linecap="round"/>
                    <% } else { %>
                        <path d="M98 70 L155 104 L207 164 L270 178 L328 228 L422 270" fill="none" stroke="#60a5fa" stroke-width="6" stroke-linecap="round" stroke-dasharray="8 12"/>
                    <% } %>
                    <circle cx="98" cy="70" r="8" fill="#e2e8f0"/>
                    <circle cx="422" cy="270" r="8" fill="#e2e8f0"/>
                    <% if (showLivePulse) { %>
                        <circle cx="<%= busCx %>" cy="<%= busCy %>" r="14" fill="#f59e0b" class="tracking-position-ring animate-ping"/>
                    <% } %>
                    <circle cx="<%= busCx %>" cy="<%= busCy %>" r="12" fill="<%= markerFill %>" stroke="#fff" stroke-width="3"/>
                    <g fill="#e2e8f0" font-family="sans-serif" font-size="15">
                        <text x="60" y="48"><%= HtmlUtil.esc(depCity) %></text>
                        <% if ("mid".equals(markerPos)) { %>
                            <text x="283" y="162"><%= HtmlUtil.esc(checkpointCity) %></text>
                        <% } else if ("start".equals(markerPos)) { %>
                            <text x="116" y="75" font-size="13" fill="#cbd5e1"><%= HtmlUtil.esc(checkpointCity) %></text>
                        <% } else { %>
                            <text x="404" y="255" text-anchor="end" font-size="13" fill="#6ee7b7"><%= HtmlUtil.esc(checkpointCity) %></text>
                        <% } %>
                        <text x="455" y="305" text-anchor="end"><%= HtmlUtil.esc(arrCity) %></text>
                    </g>
                </svg>
            </div>

            <div class="absolute bottom-5 left-1/2 transform -translate-x-1/2 w-[90%] max-w-lg bg-slate-900/90 backdrop-blur-md rounded-2xl shadow-2xl z-10 p-4 border border-slate-700">
                <div class="flex flex-wrap items-center justify-between gap-3 text-xs">
                    <div>
                        <div class="flex items-center gap-2">
                            <span id="cardVehiclePlate" class="font-mono font-bold text-white text-sm">Bus <%= HtmlUtil.esc(busNum) %></span>
                            <span id="cardTripStatus" class="<%= badgeClass %> border text-[10px] font-bold px-2 py-0.5 rounded-full"><%= HtmlUtil.esc(liveStatusLabel) %></span>
                        </div>
                        <p class="text-slate-400 text-[11px] mt-0.5">Driver: <strong id="cardDriverName" class="text-white"><%= HtmlUtil.esc(driverName) %></strong></p>
                    </div>

                    <div class="flex items-center gap-4 text-center font-mono">
                        <div>
                            <span class="text-[10px] text-slate-400 block uppercase">Speed</span>
                            <span id="cardSpeed" class="text-amber-400 font-extrabold text-sm"><%= HtmlUtil.esc(speedDisplay) %> km/h</span>
                        </div>
                        <div>
                            <span class="text-[10px] text-slate-400 block uppercase">ETA</span>
                            <span id="cardEta" class="text-emerald-400 font-extrabold text-sm"><%= HtmlUtil.esc(arrTimeDisplay) %></span>
                        </div>
                        <div>
                            <span class="text-[10px] text-slate-400 block uppercase">Duration</span>
                            <span id="cardDistance" class="text-blue-400 font-extrabold text-sm"><%= HtmlUtil.esc(estTimeDisplay) %></span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</body>
</html>
