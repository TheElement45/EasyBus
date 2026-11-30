<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Admin, com.easybus.util.HtmlUtil" %>
<%
    @SuppressWarnings("unchecked")
    List<Map<String, String>> tripOptions = (List<Map<String, String>>) request.getAttribute("tripOptions");
    @SuppressWarnings("unchecked")
    Map<String, String> selectedTrip = (Map<String, String>) request.getAttribute("selectedTrip");

    if (tripOptions == null) {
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
    String trackingNotice = (String) request.getAttribute("trackingNotice");
    String lastUpdated = (String) request.getAttribute("lastUpdated");
    if (lastUpdated == null || lastUpdated.isEmpty()) lastUpdated = "-";
%>
<!DOCTYPE html>
<html lang="en" class="page-tracking">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Fleet Tracking</title>
    <link rel="stylesheet" href="assets/css/easybus.css?v=2">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js" defer></script>
    <script src="assets/js/tracking-map.js?v=3" defer></script>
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

    <% if (tripOptions.isEmpty() || selectedTrip == null) { %>
        <main class="flex-1 flex items-center justify-center p-6 bg-slate-950">
            <div class="w-full max-w-md bg-slate-900/90 border border-slate-700 rounded-2xl p-8 text-center shadow-2xl space-y-4">
                <div class="w-12 h-12 rounded-2xl bg-amber-500/15 border border-amber-500/30 text-amber-400 flex items-center justify-center mx-auto text-xl">
                    <i class="fa-solid fa-route"></i>
                </div>
                <h1 class="text-lg font-extrabold text-white">No Trips Available to Track</h1>
                <p class="text-sm text-slate-300">No bus trips are currently scheduled in the system for live tracking.</p>
                <% if (dbWarning != null) { %>
                    <p class="rounded-lg border border-amber-500/40 bg-amber-500/15 px-3 py-2 text-xs text-amber-200"><%= HtmlUtil.esc(dbWarning) %></p>
                <% } %>
                <div class="flex flex-wrap items-center justify-center gap-3 pt-2">
                    <% if (loggedAdmin != null) { %>
                        <a href="ScheduleServlet?view=add" class="px-4 py-2 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs transition">Add New Schedule</a>
                        <a href="ScheduleServlet" class="px-4 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 border border-slate-600 text-slate-200 font-semibold text-xs transition">Manage Schedules</a>
                    <% } else { %>
                        <a href="ScheduleServlet?view=passenger" class="px-4 py-2 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs transition">Browse Schedules</a>
                        <a href="index.jsp" class="px-4 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 border border-slate-600 text-slate-200 font-semibold text-xs transition">Back to Home</a>
                    <% } %>
                </div>
            </div>
        </main>
    <% } else {
        String tripId = selectedTrip.get("tripId");
        String depCity = selectedTrip.get("depCity");
        String arrCity = selectedTrip.get("arrCity");
        String busNum = selectedTrip.get("busNumber");
        String driverName = selectedTrip.get("driverName");
        String driverPhone = selectedTrip.get("driverPhone");
        if (driverPhone == null) driverPhone = "";
        String depTimeDisplay = HtmlUtil.formatTime(selectedTrip.get("depTime"));
        String arrTimeDisplay = HtmlUtil.formatTime(selectedTrip.get("arrTime"));
        String estTimeDisplay = selectedTrip.get("estTime");
        String tripDate = selectedTrip.get("tripDate");
        String liveStatusLabel = selectedTrip.get("liveStatusLabel");
        String scheduleStatusDisplay = selectedTrip.get("scheduleStatusDisplay");
        String badgeClass = selectedTrip.get("badgeClass");
        String statusTextClass = selectedTrip.get("statusTextClass");
        String pulseColorClass = selectedTrip.get("pulseColorClass");
        if (pulseColorClass == null || pulseColorClass.isEmpty()) pulseColorClass = "bg-emerald-400";
        String markerFill = selectedTrip.get("markerFill");
        String progressBarColor = selectedTrip.get("progressBarColor");
        String speedDisplay = selectedTrip.get("speedDisplay");
        String highwaySub = selectedTrip.get("highwaySub");
        String midCheckpoint = selectedTrip.get("midCheckpoint");
        String checkpointCity = selectedTrip.get("checkpointCity");
        String transitHeadline = selectedTrip.get("transitHeadline");
        String milestoneSubtext = selectedTrip.get("milestoneSubtext");
        String arrivalHeadline = selectedTrip.get("arrivalHeadline");
        String arrivalSubtext = selectedTrip.get("arrivalSubtext");
        String locationSummary = selectedTrip.get("locationSummary");
        boolean showLivePulse = "true".equals(selectedTrip.get("showLivePulse"));
        String markerPos = selectedTrip.get("markerPos");
        if (markerPos == null || markerPos.isEmpty()) markerPos = "mid";
        int progressPct = 0;
        try {
            progressPct = Integer.parseInt(selectedTrip.get("progressPct"));
        } catch (Exception ignored) {
        }
        boolean canSeeDriverPhone = (loggedAdmin != null) || "true".equals(selectedTrip.get("isBookedByUser"));
        boolean isCancelled = "Cancelled".equalsIgnoreCase(liveStatusLabel);
        boolean isCompleted = "Completed".equalsIgnoreCase(liveStatusLabel);
        boolean isDelayed = "Delayed".equalsIgnoreCase(liveStatusLabel);

        String fullPath = selectedTrip.get("fullPath");
        String travelledPath = selectedTrip.get("travelledPath");
        String remainingPath = selectedTrip.get("remainingPath");
        String busCx = selectedTrip.get("busCx");
        String busCy = selectedTrip.get("busCy");
        String originX = selectedTrip.get("originX");
        String originY = selectedTrip.get("originY");
        String midX = selectedTrip.get("midX");
        String midY = selectedTrip.get("midY");
        String destX = selectedTrip.get("destX");
        String destY = selectedTrip.get("destY");
        String originLabelY = selectedTrip.get("originLabelY");
        String originTimeY = selectedTrip.get("originTimeY");
        String destLabelY = selectedTrip.get("destLabelY");
        String destTimeY = selectedTrip.get("destTimeY");
        String midLabelX = selectedTrip.get("midLabelX");
        String midLabelY = selectedTrip.get("midLabelY");
        String midLabelAnchor = selectedTrip.get("midLabelAnchor");
        String hasGeoRoute = selectedTrip.get("hasGeoRoute");
        String geoWaypoints = selectedTrip.get("geoWaypoints");
        String geoMidIndex = selectedTrip.get("geoMidIndex");
        if (hasGeoRoute == null) hasGeoRoute = "false";
        if (geoWaypoints == null) geoWaypoints = "";
        if (geoMidIndex == null) geoMidIndex = "-1";
        String travelledStroke = isDelayed ? "#f59e0b" : "#10b981";
        String remainingStroke = isCancelled ? "#475569" : "#60a5fa";
        String progressLabel = isCancelled ? "Cancelled" : (isCompleted ? "100% Arrived" : (progressPct == 0 ? "Scheduled" : progressPct + "%"));

        List<Map<String, String>> enRouteTrips = new ArrayList<>();
        StringBuilder otherEnRouteSb = new StringBuilder();
        for (Map<String, String> opt : tripOptions) {
            if ("true".equals(opt.get("showLivePulse"))) {
                enRouteTrips.add(opt);
                String optId = opt.get("tripId");
                String bLat = opt.get("busLat");
                String bLng = opt.get("busLng");
                if (optId != null && !optId.equals(tripId)
                        && "true".equals(opt.get("hasGeoRoute"))
                        && bLat != null && !bLat.isEmpty()
                        && bLng != null && !bLng.isEmpty()) {
                    if (otherEnRouteSb.length() > 0) {
                        otherEnRouteSb.append(';');
                    }
                    String safeBus = opt.get("busNumber") != null ? opt.get("busNumber").replace("|", "").replace(";", "") : "";
                    String safeDep = opt.get("depCity") != null ? opt.get("depCity").replace("|", "").replace(";", "") : "";
                    String safeArr = opt.get("arrCity") != null ? opt.get("arrCity").replace("|", "").replace(";", "") : "";
                    String safeSt = opt.get("liveStatusLabel") != null ? opt.get("liveStatusLabel").replace("|", "").replace(";", "") : "";
                    String safePct = opt.get("progressPct") != null ? opt.get("progressPct").replace("|", "").replace(";", "") : "0";
                    String safeFill = opt.get("markerFill") != null ? opt.get("markerFill").replace("|", "").replace(";", "") : "#10b981";
                    otherEnRouteSb.append(optId).append('|')
                                  .append(safeBus).append('|')
                                  .append(safeDep).append('|')
                                  .append(safeArr).append('|')
                                  .append(safeSt).append('|')
                                  .append(safePct).append('|')
                                  .append(safeFill).append('|')
                                  .append(bLat).append('|')
                                  .append(bLng);
                }
            }
        }
        String otherEnRouteData = otherEnRouteSb.toString();
    %>
    <!-- MAIN TRACKING AREA -->
    <main class="flex flex-col md:flex-row flex-1 md:overflow-hidden relative">

        <!-- LEFT SIDEBAR -->
        <aside class="w-full md:w-[360px] bg-slate-900 border-r border-slate-800 flex flex-col shrink-0 overflow-y-auto tracking-sidebar-scroll z-10">

            <div class="p-4 border-b border-slate-800 bg-slate-950/60">
                <form action="ScheduleServlet" method="get" class="space-y-1.5">
                    <input type="hidden" name="view" value="tracking">
                    <label for="tripIdSelect" class="block text-xs font-bold text-amber-400 uppercase tracking-wider">Select Trip to Track</label>
                    <div class="flex gap-2">
                        <select id="tripIdSelect" name="tripId" onchange="this.form.submit()" class="dark-input select-dark w-full px-3 py-2 rounded-lg text-xs text-white bg-slate-800 border border-slate-700">
                            <% for (Map<String, String> opt : tripOptions) {
                                boolean isSel = tripId.equals(opt.get("tripId"));
                                boolean isMine = "true".equals(opt.get("isBookedByUser"));
                                boolean isOptLive = "true".equals(opt.get("showLivePulse"));
                                String optStatus = opt.get("liveStatusLabel") != null ? opt.get("liveStatusLabel") : "Scheduled";
                                String optPct = opt.get("progressPct") != null ? opt.get("progressPct") : "0";
                                String optStatusTag = isOptLive
                                        ? (("Delayed".equalsIgnoreCase(optStatus) ? "Delayed " : "En Route ") + optPct + "%")
                                        : optStatus;
                            %>
                                <option value="<%= HtmlUtil.esc(opt.get("tripId")) %>" <%= isSel ? "selected" : "" %>>
                                    <%= isMine ? "[My] " : "" %>[<%= HtmlUtil.esc(optStatusTag) %>] #<%= HtmlUtil.esc(opt.get("tripId")) %> &middot; <%= HtmlUtil.esc(opt.get("depCity")) %> &rarr; <%= HtmlUtil.esc(opt.get("arrCity")) %> &middot; <%= HtmlUtil.esc(opt.get("tripDate")) %> (<%= HtmlUtil.esc(opt.get("busNumber")) %>)
                                </option>
                            <% } %>
                        </select>
                        <noscript>
                            <button type="submit" class="px-3 py-2 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs cursor-pointer">View</button>
                        </noscript>
                    </div>
                </form>
                <% if (!enRouteTrips.isEmpty()) { %>
                    <div class="tracking-enroute-strip">
                        <div class="tracking-enroute-header">
                            <span class="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-ping"></span>
                            <span>En Route Now (<%= enRouteTrips.size() %>)</span>
                        </div>
                        <div class="tracking-enroute-list">
                            <% for (Map<String, String> er : enRouteTrips) {
                                String erId = er.get("tripId");
                                boolean erSel = tripId.equals(erId);
                                boolean erDelayed = "Delayed".equalsIgnoreCase(er.get("liveStatusLabel"));
                                String pillClass = "tracking-enroute-pill" + (erSel ? " is-active" : "") + (erDelayed ? " is-delayed" : "");
                            %>
                                <a href="ScheduleServlet?view=tracking&tripId=<%= HtmlUtil.esc(erId) %>" class="<%= pillClass %>">
                                    <strong><%= HtmlUtil.esc(er.get("busNumber")) %></strong>
                                    <span>&middot; <%= HtmlUtil.esc(er.get("depCity")) %> &rarr; <%= HtmlUtil.esc(er.get("arrCity")) %></span>
                                    <span>&middot; <%= HtmlUtil.esc(er.get("progressPct")) %>%</span>
                                </a>
                            <% } %>
                        </div>
                    </div>
                <% } %>
                <% if (trackingNotice != null) { %>
                    <p class="mt-2 rounded-lg border border-amber-500/40 bg-amber-500/15 px-3 py-1.5 text-[11px] text-amber-200"><%= HtmlUtil.esc(trackingNotice) %></p>
                <% } %>
                <% if (dbWarning != null) { %>
                    <p class="mt-2 rounded-lg border border-amber-500/40 bg-amber-500/15 px-3 py-1.5 text-[11px] text-amber-200"><%= HtmlUtil.esc(dbWarning) %></p>
                <% } %>
            </div>

            <div class="p-5 border-b border-slate-800 bg-slate-950/50">
                <div class="flex items-center justify-between gap-2 mb-1.5">
                    <span class="text-xs text-slate-400 font-semibold uppercase">Trip #<%= HtmlUtil.esc(tripId) %> &middot; <%= HtmlUtil.esc(tripDate) %></span>
                    <span id="trackingTripStatusBadge" class="px-2.5 py-0.5 <%= badgeClass %> border text-xs font-bold rounded-full flex items-center gap-1.5">
                        <% if (showLivePulse) { %>
                            <span class="w-1.5 h-1.5 rounded-full <%= pulseColorClass %> animate-ping"></span>
                        <% } %>
                        <span id="trackingStatusText"><%= HtmlUtil.esc(liveStatusLabel) %></span>
                    </span>
                </div>
                <h1 id="trackingRouteHeader" class="text-sm font-bold text-white"><%= HtmlUtil.esc(depCity) %> &rarr; <%= HtmlUtil.esc(arrCity) %></h1>
                <div class="flex items-center justify-between gap-2 mt-1">
                    <p id="trackingRouteSub" class="text-xs text-slate-400"><%= HtmlUtil.esc(highwaySub) %></p>
                    <a href="ScheduleServlet?view=tracking&tripId=<%= HtmlUtil.esc(tripId) %>" class="inline-flex items-center gap-1 text-[11px] font-semibold text-amber-400 hover:text-amber-300 shrink-0 transition" title="Refresh tracking status">
                        <i class="fa-solid fa-rotate-right text-[10px]"></i>
                        <span><%= HtmlUtil.esc(lastUpdated) %></span>
                    </a>
                </div>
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
                        <span id="trackingTripStatus" class="<%= statusTextClass %> font-bold"><%= HtmlUtil.esc(scheduleStatusDisplay) %></span>
                    </div>
                    <div class="flex justify-between items-center text-xs pt-1 border-t border-slate-700/60">
                        <span class="text-slate-400">Contact:</span>
                        <% if (canSeeDriverPhone) { %>
                            <% if (!driverPhone.isEmpty()) { %>
                                <a id="trackingDriverPhone" href="tel:<%= HtmlUtil.esc(driverPhone.replaceAll("[^0-9+]", "")) %>" class="text-amber-400 font-mono hover:underline"><%= HtmlUtil.esc(driverPhone) %></a>
                            <% } else { %>
                                <span id="trackingDriverPhone" class="text-slate-400">Not provided</span>
                            <% } %>
                        <% } else { %>
                            <span id="trackingDriverPhone" class="text-slate-400">Available to booked passengers</span>
                        <% } %>
                    </div>
                </div>

                <% if (loggedAdmin != null) { %>
                    <div class="flex items-center gap-2 mt-3">
                        <a href="ScheduleServlet?view=edit&tripId=<%= HtmlUtil.esc(tripId) %>" class="flex-1 text-center px-3 py-1.5 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs transition">
                            <i class="fa-regular fa-pen-to-square mr-1"></i>Edit Schedule
                        </a>
                        <a href="BookingServlet?view=manage&tripId=<%= HtmlUtil.esc(tripId) %>" class="flex-1 text-center px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 border border-slate-600 text-slate-200 font-semibold text-xs transition">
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
                        <span id="trackingLiveSpeed" class="text-base font-extrabold text-amber-400 font-mono mt-1 block"><%= HtmlUtil.esc(speedDisplay) %> <span class="text-[10px] font-normal text-slate-400">km/h</span></span>
                    </div>

                    <div class="p-3 bg-slate-800/80 rounded-xl border border-slate-700">
                        <span class="text-[10px] text-slate-400 font-bold uppercase block">Est. Arrival</span>
                        <span id="trackingEta" class="text-base font-extrabold text-emerald-400 font-mono mt-1 block"><%= HtmlUtil.esc(arrTimeDisplay) %></span>
                    </div>

                    <div class="p-3 bg-slate-800/80 rounded-xl border border-slate-700">
                        <span class="text-[10px] text-slate-400 font-bold uppercase block">Duration</span>
                        <span id="trackingDuration" class="text-base font-extrabold text-blue-400 font-mono mt-1 block"><%= HtmlUtil.esc(estTimeDisplay) %></span>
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
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full <%= isCancelled ? "bg-red-500 text-white" : "bg-amber-500 text-slate-950" %> flex items-center justify-center text-[10px] font-bold">
                            <i class="fa-solid <%= isCancelled ? "fa-ban" : "fa-check" %>"></i>
                        </div>
                        <span class="font-bold <%= isCancelled ? "text-red-400" : "text-white" %> block"><%= isCancelled ? "Trip Cancelled" : "Schedule Confirmed" %></span>
                        <span class="text-[11px] text-slate-400"><%= HtmlUtil.esc(tripDate) %> &middot; Bus <%= HtmlUtil.esc(busNum) %></span>
                    </div>

                    <div class="relative">
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full <%= (isCancelled || "start".equals(markerPos)) ? "bg-slate-800 border border-slate-700 text-slate-400" : "bg-amber-500 text-slate-950 font-bold" %> flex items-center justify-center text-[10px]">
                            <i class="fa-solid <%= isCancelled ? "fa-ban" : ("start".equals(markerPos) ? "fa-clock" : "fa-check") %>"></i>
                        </div>
                        <span class="font-bold <%= isCancelled ? "text-slate-400" : "text-white" %> block">Departure: <%= HtmlUtil.esc(depCity) %></span>
                        <span class="text-[11px] text-slate-400"><%= isCancelled ? "Departure cancelled (was " + HtmlUtil.esc(depTimeDisplay) + ")" : ("start".equals(markerPos) ? "Scheduled " + HtmlUtil.esc(depTimeDisplay) : "Departed " + HtmlUtil.esc(depTimeDisplay)) %></span>
                    </div>

                    <div class="relative">
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full <%= isCancelled ? "bg-red-500/15 border border-red-500/40 text-red-400" : (showLivePulse ? (isDelayed ? "bg-amber-400 text-slate-950 animate-pulse" : "bg-emerald-500 text-slate-950 animate-pulse") : ("end".equals(markerPos) ? "bg-emerald-500 text-slate-950 font-bold" : "bg-slate-800 text-blue-300 border border-slate-700")) %> flex items-center justify-center text-[10px] font-bold">
                            <i class="fa-solid <%= isCancelled ? "fa-ban" : ("end".equals(markerPos) ? "fa-check" : "fa-bus") %>"></i>
                        </div>
                        <span class="font-bold <%= statusTextClass %> block"><%= HtmlUtil.esc(transitHeadline) %></span>
                        <span class="text-[11px] text-slate-300"><%= HtmlUtil.esc(milestoneSubtext) %></span>
                    </div>

                    <div class="relative">
                        <div class="absolute -left-6 top-0 w-5 h-5 rounded-full <%= isCancelled ? "bg-slate-800 border border-red-500/40 text-red-400" : ("end".equals(markerPos) ? "bg-emerald-500 text-slate-950 font-bold" : "bg-slate-800 border border-slate-700 text-slate-400") %> flex items-center justify-center text-[10px]">
                            <i class="fa-solid <%= isCancelled ? "fa-ban" : ("end".equals(markerPos) ? "fa-check" : "fa-flag-checkered") %>"></i>
                        </div>
                        <span class="font-semibold <%= isCancelled ? "text-slate-400" : ("end".equals(markerPos) ? "text-emerald-400 font-bold" : "text-slate-400") %> block"><%= HtmlUtil.esc(arrivalHeadline) %></span>
                        <span class="text-[11px] text-slate-500"><%= HtmlUtil.esc(arrivalSubtext) %></span>
                    </div>
                </div>
            </div>
        </aside>

        <!-- RIGHT SIDE: INTERACTIVE ROUTE MAP & SCHEMATIC FALLBACK -->
        <div id="tracking-map-container"
             class="flex-1 relative min-h-[22rem] md:h-full bg-slate-950 tracking-map-canvas"
             data-has-geo="<%= HtmlUtil.esc(hasGeoRoute) %>"
             data-waypoints="<%= HtmlUtil.esc(geoWaypoints) %>"
             data-mid-index="<%= HtmlUtil.esc(geoMidIndex) %>"
             data-progress-pct="<%= progressPct %>"
             data-completed="<%= isCompleted ? "true" : "false" %>"
             data-show-pulse="<%= showLivePulse ? "true" : "false" %>"
             data-marker-fill="<%= HtmlUtil.esc(markerFill) %>"
             data-travelled-stroke="<%= HtmlUtil.esc(travelledStroke) %>"
             data-remaining-stroke="<%= HtmlUtil.esc(remainingStroke) %>"
             data-dep-city="<%= HtmlUtil.esc(depCity) %>"
             data-arr-city="<%= HtmlUtil.esc(arrCity) %>"
             data-dep-time="<%= HtmlUtil.esc(depTimeDisplay) %>"
             data-arr-time="<%= HtmlUtil.esc(arrTimeDisplay) %>"
             data-mid-checkpoint="<%= HtmlUtil.esc(midCheckpoint) %>"
             data-bus-number="<%= HtmlUtil.esc(busNum) %>"
             data-driver-name="<%= HtmlUtil.esc(driverName) %>"
             data-live-status="<%= HtmlUtil.esc(liveStatusLabel) %>"
             data-speed="<%= HtmlUtil.esc(speedDisplay) %>"
             data-progress-label="<%= HtmlUtil.esc(progressLabel) %>"
             data-other-enroute="<%= HtmlUtil.esc(otherEnRouteData) %>">

            <div class="absolute inset-x-0 top-0 px-4 pt-4 flex flex-wrap items-center justify-between gap-2 tracking-map-overlay pointer-events-none">
                <h2 class="pointer-events-auto bg-slate-900/90 backdrop-blur-md border border-slate-700 px-3 py-1.5 rounded-full text-xs font-bold text-slate-200 uppercase tracking-wider shadow">
                    Route Map &middot; <%= HtmlUtil.esc(depCity) %> &rarr; <%= HtmlUtil.esc(arrCity) %>
                </h2>
                <div class="pointer-events-auto flex flex-wrap items-center gap-2">
                    <div id="tracking-view-controls" class="hidden items-center gap-2" hidden>
                        <div class="tracking-view-toggle" role="group" aria-label="Map display mode">
                            <button type="button" data-map-view="map" aria-pressed="true" class="tracking-view-btn is-active">Map</button>
                            <button type="button" data-map-view="schematic" aria-pressed="false" class="tracking-view-btn">Schematic</button>
                        </div>
                        <button type="button" data-map-recenter title="Re-center route" aria-label="Re-center map" class="tracking-view-recenter">
                            <i class="fa-solid fa-crosshairs"></i>
                        </button>
                    </div>
                    <span class="px-2.5 py-1 rounded-full bg-slate-900/90 backdrop-blur-md border border-slate-700 text-[10px] font-semibold text-slate-300">
                        <i class="fa-regular fa-clock mr-1 text-amber-400"></i>Schedule-estimated position
                    </span>
                </div>
            </div>

            <div id="tracking-leaflet-map" class="tracking-leaflet-map hidden" hidden aria-label="Interactive route map"></div>

            <div id="tracking-schematic-panel" class="absolute inset-0 z-0 flex justify-center items-center px-4 pb-28 pt-10">
                <svg viewBox="0 0 560 360" role="img" aria-labelledby="route-map-title" class="w-full h-full max-w-2xl">
                    <title id="route-map-title">Bus <%= HtmlUtil.esc(busNum) %> at <%= HtmlUtil.esc(checkpointCity) %> on the route from <%= HtmlUtil.esc(depCity) %> to <%= HtmlUtil.esc(arrCity) %></title>

                    <path d="<%= HtmlUtil.esc(fullPath) %>" fill="none" stroke="#1e293b" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>
                    <path d="<%= HtmlUtil.esc(fullPath) %>" fill="none" stroke="#334155" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

                    <% if (travelledPath != null && !travelledPath.isEmpty()) { %>
                        <path d="<%= HtmlUtil.esc(travelledPath) %>" fill="none" stroke="<%= travelledStroke %>" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
                    <% } %>
                    <% if (remainingPath != null && !remainingPath.isEmpty()) { %>
                        <path d="<%= HtmlUtil.esc(remainingPath) %>" fill="none" stroke="<%= remainingStroke %>" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="8 12"/>
                    <% } %>

                    <circle cx="<%= HtmlUtil.esc(originX) %>" cy="<%= HtmlUtil.esc(originY) %>" r="8" fill="#e2e8f0" stroke="#0f172a" stroke-width="2"/>
                    <circle cx="<%= HtmlUtil.esc(midX) %>" cy="<%= HtmlUtil.esc(midY) %>" r="5" fill="#94a3b8" stroke="#0f172a" stroke-width="2"/>
                    <circle cx="<%= HtmlUtil.esc(destX) %>" cy="<%= HtmlUtil.esc(destY) %>" r="8" fill="#e2e8f0" stroke="#0f172a" stroke-width="2"/>

                    <% if (showLivePulse) { %>
                        <circle cx="<%= HtmlUtil.esc(busCx) %>" cy="<%= HtmlUtil.esc(busCy) %>" r="16" fill="<%= markerFill %>" class="tracking-position-ring animate-ping"/>
                    <% } %>
                    <circle cx="<%= HtmlUtil.esc(busCx) %>" cy="<%= HtmlUtil.esc(busCy) %>" r="11" fill="<%= markerFill %>" stroke="#ffffff" stroke-width="3"/>

                    <g font-family="'Plus Jakarta Sans', sans-serif">
                        <text x="<%= HtmlUtil.esc(originX) %>" y="<%= HtmlUtil.esc(originLabelY) %>" text-anchor="middle" fill="#f8fafc" font-size="14" font-weight="700"><%= HtmlUtil.esc(depCity) %></text>
                        <text x="<%= HtmlUtil.esc(originX) %>" y="<%= HtmlUtil.esc(originTimeY) %>" text-anchor="middle" fill="#94a3b8" font-size="11" font-weight="600"><%= HtmlUtil.esc(depTimeDisplay) %></text>

                        <text x="<%= HtmlUtil.esc(midLabelX) %>" y="<%= HtmlUtil.esc(midLabelY) %>" text-anchor="<%= HtmlUtil.esc(midLabelAnchor) %>" fill="#94a3b8" font-size="12" font-weight="600"><%= HtmlUtil.esc(midCheckpoint) %></text>

                        <text x="<%= HtmlUtil.esc(destX) %>" y="<%= HtmlUtil.esc(destLabelY) %>" text-anchor="middle" fill="<%= isCompleted ? "#6ee7b7" : "#f8fafc" %>" font-size="14" font-weight="700"><%= HtmlUtil.esc(arrCity) %></text>
                        <text x="<%= HtmlUtil.esc(destX) %>" y="<%= HtmlUtil.esc(destTimeY) %>" text-anchor="middle" fill="#94a3b8" font-size="11" font-weight="600"><%= HtmlUtil.esc(arrTimeDisplay) %></text>
                    </g>
                </svg>
            </div>

            <!-- FLOATING JOURNEY PROGRESS CARD -->
            <div class="absolute bottom-5 left-1/2 transform -translate-x-1/2 w-[90%] max-w-lg bg-slate-900/90 backdrop-blur-md rounded-2xl shadow-2xl tracking-map-overlay p-4 border border-slate-700 space-y-2.5">
                <div class="flex flex-wrap items-center justify-between gap-2 text-xs">
                    <span id="cardLocationSummary" class="font-bold text-white"><%= HtmlUtil.esc(locationSummary) %></span>
                    <div class="flex items-center gap-2 font-mono">
                        <span id="cardProgressLabel" class="font-extrabold <%= statusTextClass %>"><%= HtmlUtil.esc(progressLabel) %></span>
                        <span class="text-[10px] text-slate-400 uppercase font-sans">Schedule-estimated</span>
                    </div>
                </div>

                <div class="tracking-progress-track" role="progressbar" aria-valuenow="<%= progressPct %>" aria-valuemin="0" aria-valuemax="100" aria-label="Journey progress">
                    <div class="tracking-progress-fill" style="width: <%= progressPct %>%; background-color: <%= HtmlUtil.esc(progressBarColor) %>;"></div>
                </div>

                <div class="flex items-center justify-between gap-3 text-[11px] text-slate-400">
                    <span><strong class="text-slate-200"><%= HtmlUtil.esc(depCity) %></strong> &middot; <%= HtmlUtil.esc(depTimeDisplay) %></span>
                    <span class="hidden sm:inline text-slate-500"><%= HtmlUtil.esc(highwaySub) %></span>
                    <span><strong class="text-slate-200"><%= HtmlUtil.esc(arrCity) %></strong> &middot; <%= HtmlUtil.esc(arrTimeDisplay) %></span>
                </div>
            </div>
        </div>
    </main>
    <% } %>
</body>
</html>
