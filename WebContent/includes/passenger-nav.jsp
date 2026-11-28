<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.easybus.model.Admin, com.easybus.model.Passenger, com.easybus.util.HtmlUtil" %>
<%
    Passenger navPassenger = (Passenger) session.getAttribute("loggedPassenger");
    Admin navAdmin = (Admin) session.getAttribute("loggedAdmin");
    String activeNav = (String) request.getAttribute("activeNav");
    if (activeNav == null) activeNav = "";
%>
<header class="shrink-0 border-b border-white/10 bg-slate-900/70 backdrop-blur-md no-print">
    <nav aria-label="Passenger navigation" class="max-w-7xl mx-auto flex flex-wrap items-center justify-between gap-4 px-4 sm:px-6 lg:px-8 py-4">
        <a href="index.jsp" class="inline-flex items-center gap-2 text-xl font-extrabold text-white tracking-tight">
            <i class="fa-solid fa-bus-simple text-2xl text-amber-400"></i>
            <span>Easy<span class="text-amber-400">Bus</span></span>
        </a>

        <div class="flex flex-wrap items-center gap-4 sm:gap-5 text-sm">
            <a href="index.jsp" <%= "home".equals(activeNav) ? "aria-current=\"page\" class=\"font-bold text-amber-400\"" : "class=\"text-slate-300 hover:text-amber-400 transition-colors font-medium\"" %>>Home</a>
            <a href="ScheduleServlet?view=passenger" <%= "schedules".equals(activeNav) ? "aria-current=\"page\" class=\"font-bold text-amber-400\"" : "class=\"text-slate-300 hover:text-amber-400 transition-colors font-medium\"" %>>Schedules</a>
            <% if (navPassenger != null || navAdmin == null) { %>
                <a href="BookingServlet?view=myBookings" <%= "bookings".equals(activeNav) ? "aria-current=\"page\" class=\"font-bold text-amber-400\"" : "class=\"text-slate-300 hover:text-amber-400 transition-colors font-medium\"" %>>My Bookings</a>
            <% } %>
            <a href="ScheduleServlet?view=tracking" <%= "tracking".equals(activeNav) ? "aria-current=\"page\" class=\"font-bold text-amber-400\"" : "class=\"text-slate-300 hover:text-amber-400 transition-colors font-medium\"" %>>Tracking</a>
            <% if (navPassenger != null || navAdmin == null) { %>
                <a href="PassengerServlet" <%= "account".equals(activeNav) ? "aria-current=\"page\" class=\"font-bold text-amber-400\"" : "class=\"text-slate-300 hover:text-amber-400 transition-colors font-medium\"" %>>Account Settings</a>
            <% } %>
        </div>

        <div class="flex items-center gap-3 text-xs sm:text-sm">
            <% if (navPassenger != null) { %>
                <span class="text-slate-300 font-medium hidden sm:inline">Hi, <strong class="text-white"><%= HtmlUtil.esc(navPassenger.getPassengerName()) %></strong></span>
                <a href="PassengerServlet?action=logout" class="bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition">
                    <i class="fa-solid fa-right-from-bracket mr-1"></i>Log Out
                </a>
            <% } else if (navAdmin != null) { %>
                <a href="ScheduleServlet" class="text-amber-400 hover:text-amber-300 font-semibold">Admin Portal</a>
                <a href="PassengerServlet?action=logout&from=admin" class="bg-slate-800/80 hover:bg-slate-700 text-slate-200 font-semibold px-3.5 py-2 rounded-xl border border-slate-700 transition">
                    Log Out
                </a>
            <% } else { %>
                <a href="index.jsp?auth=login" class="text-slate-300 hover:text-white font-semibold">Log In</a>
                <a href="index.jsp?auth=register" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold px-4 py-2 rounded-xl transition">Sign Up</a>
            <% } %>
        </div>
    </nav>
</header>
