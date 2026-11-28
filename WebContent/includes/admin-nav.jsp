<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.easybus.model.Admin, com.easybus.util.HtmlUtil" %>
<%
    Admin navAdmin = (Admin) session.getAttribute("loggedAdmin");
    String activeAdminNav = (String) request.getAttribute("activeAdminNav");
    if (activeAdminNav == null) activeAdminNav = "";
    String adminSubtitle = (String) request.getAttribute("adminSubtitle");
    if (adminSubtitle == null || adminSubtitle.isEmpty()) adminSubtitle = "Admin Portal";
    String adminNavStyle = (String) request.getAttribute("adminNavStyle");
    boolean isFlatHeader = "flat".equals(adminNavStyle);
%>
<header class="<%= isFlatHeader ? "shrink-0 flex flex-wrap items-center justify-between gap-4 px-5 py-4 border-b border-slate-700 bg-slate-900/90" : "glass-card rounded-2xl p-5 flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4" %> no-print">
    <a href="ScheduleServlet" class="flex items-center gap-3 hover:opacity-90 transition">
        <div class="w-10 h-10 rounded-xl bg-amber-500 flex items-center justify-center text-slate-950 font-black text-xl shadow-lg shadow-amber-500/20">
            <i class="fa-solid fa-bus"></i>
        </div>
        <div>
            <div class="flex items-center gap-2">
                <span class="text-xl font-extrabold text-white tracking-tight">Easy<span class="text-amber-400">Bus</span></span>
                <span class="bg-amber-500/20 text-amber-400 border border-amber-500/30 px-2 py-0.5 rounded-full text-xs font-bold">Admin Portal</span>
            </div>
            <p class="text-xs font-semibold text-slate-300"><%= HtmlUtil.esc(adminSubtitle) %><% if (navAdmin != null) { %> &bull; <%= HtmlUtil.esc(navAdmin.getAdminName()) %><% } %></p>
        </div>
    </a>

    <nav aria-label="Admin navigation" class="flex flex-wrap items-center gap-2 text-xs sm:text-sm">
        <a href="ScheduleServlet"
           <%= "schedules".equals(activeAdminNav) ? "aria-current=\"page\" class=\"inline-flex items-center gap-1.5 bg-amber-500 text-slate-950 font-bold px-3.5 py-2 rounded-xl transition\"" : "class=\"inline-flex items-center gap-1.5 bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition\"" %>>
            <i class="fa-solid fa-table-list <%= "schedules".equals(activeAdminNav) ? "" : "text-amber-400" %>"></i>
            <span>Schedules</span>
        </a>
        <a href="BookingServlet?view=manage"
           <%= "bookings".equals(activeAdminNav) ? "aria-current=\"page\" class=\"inline-flex items-center gap-1.5 bg-amber-500 text-slate-950 font-bold px-3.5 py-2 rounded-xl transition\"" : "class=\"inline-flex items-center gap-1.5 bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition\"" %>>
            <i class="fa-solid fa-receipt <%= "bookings".equals(activeAdminNav) ? "" : "text-amber-400" %>"></i>
            <span>Manage Bookings</span>
        </a>
        <a href="FleetServlet"
           <%= "fleet".equals(activeAdminNav) ? "aria-current=\"page\" class=\"inline-flex items-center gap-1.5 bg-amber-500 text-slate-950 font-bold px-3.5 py-2 rounded-xl transition\"" : "class=\"inline-flex items-center gap-1.5 bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition\"" %>>
            <i class="fa-solid fa-van-shuttle <%= "fleet".equals(activeAdminNav) ? "" : "text-amber-400" %>"></i>
            <span>Onboard Fleet</span>
        </a>
        <a href="BookingServlet?view=financial"
           <%= "financial".equals(activeAdminNav) ? "aria-current=\"page\" class=\"inline-flex items-center gap-1.5 bg-amber-500 text-slate-950 font-bold px-3.5 py-2 rounded-xl transition\"" : "class=\"inline-flex items-center gap-1.5 bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition\"" %>>
            <i class="fa-solid fa-chart-pie <%= "financial".equals(activeAdminNav) ? "" : "text-amber-400" %>"></i>
            <span>Financials</span>
        </a>
        <a href="ScheduleServlet?view=tracking"
           <%= "tracking".equals(activeAdminNav) ? "aria-current=\"page\" class=\"inline-flex items-center gap-1.5 bg-amber-500 text-slate-950 font-bold px-3.5 py-2 rounded-xl transition\"" : "class=\"inline-flex items-center gap-1.5 bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition\"" %>>
            <i class="fa-solid fa-location-crosshairs <%= "tracking".equals(activeAdminNav) ? "" : "text-amber-400" %>"></i>
            <span>Tracking</span>
        </a>
        <a href="index.jsp" class="inline-flex items-center gap-1.5 bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition">
            <i class="fa-solid fa-house"></i>
            <span>Passenger Home</span>
        </a>
        <a href="PassengerServlet?action=logout&from=admin" class="inline-flex items-center gap-1.5 bg-slate-800/80 hover:bg-slate-700 text-red-300 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition">
            <i class="fa-solid fa-right-from-bracket"></i>
            <span>Log Out</span>
        </a>
    </nav>
</header>
