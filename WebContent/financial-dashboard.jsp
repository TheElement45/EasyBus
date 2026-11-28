<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.util.HtmlUtil" %>
<%
    if (session.getAttribute("loggedAdmin") == null) {
        response.sendRedirect("admin-login.jsp?error=adminAuth");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> routeBreakdown = (List<Map<String, Object>>) request.getAttribute("routeBreakdown");
    @SuppressWarnings("unchecked")
    List<Map<String, Object>> paymentBreakdown = (List<Map<String, Object>>) request.getAttribute("paymentBreakdown");
    if (routeBreakdown == null) {
        response.sendRedirect("BookingServlet?view=financial");
        return;
    }
    if (paymentBreakdown == null) {
        paymentBreakdown = Collections.emptyList();
    }

    String fromDate = (String) request.getAttribute("fromDate");
    String toDate = (String) request.getAttribute("toDate");
    if (fromDate == null) fromDate = "";
    if (toDate == null) toDate = "";
    String rangeSummary = (!fromDate.isEmpty() || !toDate.isEmpty())
            ? ("Booking dates: " + (!fromDate.isEmpty() ? fromDate : "Start") + " to " + (!toDate.isEmpty() ? toDate : "Latest"))
            : "All recorded booking dates";

    Integer confirmedObj = (Integer) request.getAttribute("confirmedTickets");
    Double collectedObj = (Double) request.getAttribute("collectedRevenue");
    Integer pendingObj = (Integer) request.getAttribute("pendingTickets");
    Double pendingRevObj = (Double) request.getAttribute("pendingRevenue");
    Integer cancelledObj = (Integer) request.getAttribute("cancelledCount");
    Double avgTicketObj = (Double) request.getAttribute("avgTicketValue");

    int confirmedTickets = confirmedObj != null ? confirmedObj : 0;
    double collectedRevenue = collectedObj != null ? collectedObj : 0.0;
    int pendingTickets = pendingObj != null ? pendingObj : 0;
    double pendingRevenue = pendingRevObj != null ? pendingRevObj : 0.0;
    int cancelledCount = cancelledObj != null ? cancelledObj : 0;
    double avgTicketValue = avgTicketObj != null ? avgTicketObj : 0.0;

    String dbWarning = (String) request.getAttribute("dbWarning");

    request.setAttribute("activeAdminNav", "financial");
    request.setAttribute("adminSubtitle", "Financial Summary Dashboard");
%>
<!DOCTYPE html>
<html lang="en" class="page-financial-dashboard">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Financial Summary Dashboard</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="assets/js/record-action.js" defer></script>
</head>
<body class="py-8 px-4 sm:px-8 max-w-6xl mx-auto space-y-6">

    <jsp:include page="/includes/admin-nav.jsp" />

    <div class="flex flex-wrap items-center justify-between gap-3">
        <div>
            <h1 class="text-2xl font-extrabold text-white">Financial Summary</h1>
            <p class="text-xs sm:text-sm text-slate-400">Collected revenue (Confirmed &amp; Completed) separated from pending Cash on Board collections.</p>
            <p class="text-xs text-amber-300 font-semibold mt-1"><%= HtmlUtil.esc(rangeSummary) %></p>
        </div>
        <div class="flex flex-wrap items-center gap-2 no-print">
            <form action="BookingServlet" method="get" class="flex flex-wrap items-center gap-2">
                <input type="hidden" name="view" value="financial">
                <input type="date" name="fromDate" value="<%= HtmlUtil.esc(fromDate) %>" aria-label="From booking date" class="rounded-xl bg-slate-800 border border-slate-600 px-3 py-2 text-xs text-white outline-none focus:border-amber-400">
                <span class="text-xs text-slate-400">to</span>
                <input type="date" name="toDate" value="<%= HtmlUtil.esc(toDate) %>" aria-label="To booking date" class="rounded-xl bg-slate-800 border border-slate-600 px-3 py-2 text-xs text-white outline-none focus:border-amber-400">
                <button type="submit" class="bg-slate-700/60 hover:bg-slate-700 text-white border border-slate-600 font-bold text-xs px-3.5 py-2 rounded-xl cursor-pointer">Apply</button>
                <% if (!fromDate.isEmpty() || !toDate.isEmpty()) { %>
                    <a href="BookingServlet?view=financial" class="text-xs text-slate-300 hover:text-white underline">Reset</a>
                <% } %>
            </form>
            <button type="button" data-print-trigger class="inline-flex items-center gap-2 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs sm:text-sm px-4 py-2 rounded-xl cursor-pointer transition">
                <i class="fa-solid fa-print"></i>
                <span>Print Report</span>
            </button>
        </div>
    </div>

    <% if (dbWarning != null) { %>
        <p class="rounded-xl border border-amber-500/40 bg-amber-500/10 px-4 py-3 text-sm text-amber-300 no-print"><%= HtmlUtil.esc(dbWarning) %></p>
    <% } %>

    <!-- 4 CORE FINANCIAL METRIC CARDS -->
    <section class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-5">
        <a href="BookingServlet?view=manage&statusFilter=ConfirmedDone" class="glass-card rounded-2xl p-6 border-l-4 border-l-emerald-500 hover:border-amber-500/40 transition block">
            <div class="flex items-center justify-between">
                <span class="text-xs font-bold uppercase tracking-wider text-slate-400">Collected Revenue</span>
                <div class="w-10 h-10 rounded-xl bg-emerald-500/20 text-emerald-400 flex items-center justify-center text-lg">
                    <i class="fa-solid fa-coins"></i>
                </div>
            </div>
            <div class="mt-4 flex items-baseline gap-2">
                <span id="finTotalRevenue" class="text-3xl font-extrabold text-emerald-400 tracking-tight">RM <%= String.format("%.2f", collectedRevenue) %></span>
            </div>
            <p class="text-xs text-slate-400 mt-2">From <%= confirmedTickets %> Confirmed / Completed ticket(s) &rarr;</p>
        </a>

        <a href="BookingServlet?view=manage&statusFilter=Pending" class="glass-card rounded-2xl p-6 border-l-4 border-l-amber-500 hover:border-amber-500/40 transition block">
            <div class="flex items-center justify-between">
                <span class="text-xs font-bold uppercase tracking-wider text-slate-400">Pending Collections</span>
                <div class="w-10 h-10 rounded-xl bg-amber-500/20 text-amber-400 flex items-center justify-center text-lg">
                    <i class="fa-solid fa-hourglass-half"></i>
                </div>
            </div>
            <div class="mt-4 flex items-baseline gap-2">
                <span class="text-3xl font-extrabold text-amber-400 tracking-tight">RM <%= String.format("%.2f", pendingRevenue) %></span>
            </div>
            <p class="text-xs text-slate-400 mt-2"><%= pendingTickets %> Cash on Board ticket(s) to verify &rarr;</p>
        </a>

        <div class="glass-card rounded-2xl p-6 border-l-4 border-l-blue-500">
            <div class="flex items-center justify-between">
                <span class="text-xs font-bold uppercase tracking-wider text-slate-400">Avg Confirmed Ticket</span>
                <div class="w-10 h-10 rounded-xl bg-blue-500/20 text-blue-400 flex items-center justify-center text-lg">
                    <i class="fa-solid fa-calculator"></i>
                </div>
            </div>
            <div class="mt-4 flex items-baseline gap-2">
                <span id="finAvgTicketValue" class="text-3xl font-extrabold text-white tracking-tight">RM <%= String.format("%.2f", avgTicketValue) %></span>
            </div>
            <p id="finAvgFormula" class="text-xs text-slate-400 mt-2">RM <%= String.format("%.2f", collectedRevenue) %> &divide; <%= confirmedTickets %> confirmed.</p>
        </div>

        <a href="BookingServlet?view=manage&statusFilter=Cancelled" class="glass-card rounded-2xl p-6 border-l-4 border-l-red-500 hover:border-amber-500/40 transition block">
            <div class="flex items-center justify-between">
                <span class="text-xs font-bold uppercase tracking-wider text-slate-400">Cancelled Bookings</span>
                <div class="w-10 h-10 rounded-xl bg-red-500/20 text-red-400 flex items-center justify-center text-lg">
                    <i class="fa-solid fa-ban"></i>
                </div>
            </div>
            <div class="mt-4 flex items-baseline gap-2">
                <span class="text-3xl font-extrabold text-red-400 tracking-tight"><%= cancelledCount %></span>
                <span class="text-xs text-slate-400">Released</span>
            </div>
            <p class="text-xs text-slate-400 mt-2">View cancelled bookings &rarr;</p>
        </a>
    </section>

    <!-- ROUTE REVENUE BREAKDOWN -->
    <section class="glass-card rounded-2xl p-6 space-y-4">
        <h2 class="text-base font-bold text-white flex items-center gap-2">
            <i class="fa-solid fa-route text-amber-400"></i> Collected Revenue by Route
        </h2>

        <div id="finRouteBreakdown" class="space-y-3">
            <% if (routeBreakdown.isEmpty()) { %>
                <p class="text-sm text-slate-400">No active ticket sales recorded yet.</p>
            <% } else {
                for (Map<String, Object> row : routeBreakdown) {
                    String routeLabel = String.valueOf(row.get("routeLabel"));
                    int tickets = ((Number) row.get("tickets")).intValue();
                    double fare = ((Number) row.get("fare")).doubleValue();
                    double revenue = ((Number) row.get("revenue")).doubleValue();
                    double routePending = row.get("pendingRevenue") != null ? ((Number) row.get("pendingRevenue")).doubleValue() : 0.0;
                    int sharePercent = ((Number) row.get("sharePercent")).intValue();
            %>
            <div class="p-3.5 bg-slate-800/60 rounded-xl border border-slate-700/60 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-2">
                <div>
                    <span class="font-bold text-white text-sm"><%= HtmlUtil.esc(routeLabel) %></span>
                    <span class="block text-xs text-slate-400">
                        <%= tickets %> confirmed ticket(s) &bull; RM <%= String.format("%.2f", fare) %> avg fare
                        <% if (routePending > 0) { %>
                            &bull; <span class="text-amber-300">RM <%= String.format("%.2f", routePending) %> pending</span>
                        <% } %>
                    </span>
                    <meter class="revenue-share" min="0" max="100" value="<%= sharePercent %>" aria-label="<%= HtmlUtil.esc(routeLabel) %> share of collected revenue"><%= sharePercent %>%</meter>
                </div>
                <div class="text-left sm:text-right">
                    <span class="text-base font-extrabold text-emerald-400">RM <%= String.format("%.2f", revenue) %></span>
                    <span class="block text-[11px] text-slate-400"><%= sharePercent %>% of collected revenue</span>
                </div>
            </div>
            <%  }
            } %>
        </div>

        <div class="pt-3 border-t border-slate-700/60 flex flex-wrap justify-between items-center gap-2 text-xs text-slate-400 font-mono">
            <span id="finSummaryTickets">Confirmed: <%= confirmedTickets %> Tickets &bull; Pending: <%= pendingTickets %> Tickets</span>
            <span id="finSummaryRevenue" class="text-emerald-400 font-bold text-sm">Collected Revenue: RM <%= String.format("%.2f", collectedRevenue) %></span>
        </div>
    </section>

    <!-- PAYMENT METHOD BREAKDOWN -->
    <section class="glass-card rounded-2xl p-6 space-y-4">
        <h2 class="text-base font-bold text-white flex items-center gap-2">
            <i class="fa-solid fa-wallet text-amber-400"></i> Collections by Payment Method
        </h2>

        <div class="space-y-3">
            <% if (paymentBreakdown.isEmpty()) { %>
                <p class="text-sm text-slate-400">No active payment records in this period.</p>
            <% } else {
                for (Map<String, Object> prow : paymentBreakdown) {
                    String payMethod = String.valueOf(prow.get("paymentMethod"));
                    int pConfTickets = ((Number) prow.get("confirmedTickets")).intValue();
                    double pCollected = ((Number) prow.get("collectedRevenue")).doubleValue();
                    int pPendTickets = ((Number) prow.get("pendingTickets")).intValue();
                    double pPendingRev = ((Number) prow.get("pendingRevenue")).doubleValue();
                    int pSharePct = ((Number) prow.get("sharePercent")).intValue();
            %>
            <div class="p-3.5 bg-slate-800/60 rounded-xl border border-slate-700/60 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-2">
                <div>
                    <span class="font-bold text-white text-sm"><%= HtmlUtil.esc(payMethod) %></span>
                    <span class="block text-xs text-slate-400">
                        <%= pConfTickets %> confirmed ticket(s)
                        <% if (pPendTickets > 0) { %>
                            &bull; <span class="text-amber-300"><%= pPendTickets %> pending (RM <%= String.format("%.2f", pPendingRev) %>)</span>
                        <% } %>
                    </span>
                </div>
                <div class="text-left sm:text-right">
                    <span class="text-base font-extrabold text-emerald-400">RM <%= String.format("%.2f", pCollected) %></span>
                    <span class="block text-[11px] text-slate-400"><%= pSharePct %>% of collected revenue</span>
                </div>
            </div>
            <%  }
            } %>
        </div>
    </section>

    <footer class="text-center py-4 text-xs text-slate-500 no-print">
        &copy; 2026 EasyBus Malaysia &bull; Financial Summary Dashboard
    </footer>
</body>
</html>
