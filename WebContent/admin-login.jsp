<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("loggedAdmin") != null) {
        response.sendRedirect("ScheduleServlet");
        return;
    }
    String error = request.getParameter("error");
    String loggedOut = request.getParameter("loggedOut");
%>
<!DOCTYPE html>
<html lang="en" class="page-schedule-list">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Admin Portal Sign In</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body class="flex flex-col justify-center items-center min-h-screen p-4 sm:p-6 text-slate-100">

    <main class="w-full max-w-md">
        <div class="glass-card rounded-3xl overflow-hidden border border-slate-700 shadow-2xl p-6 sm:p-8 space-y-6">
            <div class="flex items-center justify-between border-b border-slate-700/60 pb-4">
                <div class="flex items-center gap-3">
                    <div class="w-11 h-11 rounded-2xl bg-amber-500 text-slate-950 flex items-center justify-center font-black text-xl shadow-lg shadow-amber-500/20">
                        <i class="fa-solid fa-user-shield"></i>
                    </div>
                    <div>
                        <span class="text-xl font-extrabold text-white tracking-tight">Easy<span class="text-amber-400">Bus</span></span>
                        <h1 class="text-xs font-bold text-amber-400 uppercase tracking-wider">Admin Portal Sign In</h1>
                    </div>
                </div>
                <a href="index.jsp" class="text-xs font-semibold text-slate-300 hover:text-amber-400 transition">
                    <i class="fa-solid fa-arrow-left mr-1"></i>Home
                </a>
            </div>

            <% if ("1".equals(loggedOut)) { %>
                <p class="record-feedback" role="status">Signed out of Admin Portal.</p>
            <% } else if ("adminAuth".equals(error)) { %>
                <p class="modal-warning-box" role="alert">Admin authentication is required to access management pages.</p>
            <% } else if ("invalidAdmin".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200 font-semibold" role="alert">Invalid admin username or password.</p>
            <% } else if ("db".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200 font-semibold" role="alert">Database connection failed. Please verify XAMPP MySQL is running.</p>
            <% } %>

            <form action="PassengerServlet" method="post" class="space-y-4">
                <input type="hidden" name="action" value="adminLogin">

                <div>
                    <label for="adminUsername" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1.5">Username or Email</label>
                    <input type="text" id="adminUsername" name="username" autocomplete="username" placeholder="admin" required
                           class="dark-input w-full px-3.5 py-2.5 rounded-xl text-sm">
                </div>

                <div>
                    <label for="adminPassword" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1.5">Password</label>
                    <input type="password" id="adminPassword" name="password" autocomplete="current-password" placeholder="Enter admin password" required
                           class="dark-input w-full px-3.5 py-2.5 rounded-xl text-sm">
                </div>

                <div class="rounded-xl bg-slate-800/80 border border-slate-700 p-3 text-xs text-slate-300">
                    <span class="font-bold text-amber-400 block mb-0.5">Demo Admin Credentials:</span>
                    <code>admin</code> / <code>admin123</code> &bull; <code>staff</code> / <code>staff123</code>
                </div>

                <button type="submit" class="w-full bg-amber-500 hover:bg-amber-400 text-slate-950 font-extrabold text-sm py-3 rounded-xl shadow-lg shadow-amber-500/25 transition cursor-pointer">
                    Sign In to Admin Portal
                </button>
            </form>
        </div>

        <p class="text-center text-xs text-slate-400 mt-5">&copy; 2026 EasyBus Express Sdn Bhd (CSC584).</p>
    </main>
</body>
</html>
