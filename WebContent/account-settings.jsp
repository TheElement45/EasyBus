<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.easybus.model.Passenger, com.easybus.util.HtmlUtil" %>
<%
    Passenger sessionPassenger = (Passenger) session.getAttribute("loggedPassenger");
    if (sessionPassenger == null) {
        session.setAttribute("returnUrl", "PassengerServlet");
        response.sendRedirect("index.jsp?auth=login&error=authRequired");
        return;
    }

    Passenger passenger = (Passenger) request.getAttribute("passenger");
    if (passenger == null) {
        response.sendRedirect("PassengerServlet");
        return;
    }

    String name = passenger.getPassengerName() != null ? passenger.getPassengerName() : "Passenger";
    String avatarLetter = name.isEmpty() ? "P" : name.substring(0, 1).toUpperCase();
    String updated = request.getParameter("updated");
    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");
    request.setAttribute("activeNav", "account");
%>
<!DOCTYPE html>
<html lang="en" class="page-account-settings">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Passenger Account Settings &amp; Password Reset</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body class="min-h-screen flex flex-col text-slate-100 antialiased">
    <jsp:include page="/includes/passenger-nav.jsp" />

    <main class="flex-1 max-w-4xl mx-auto w-full px-4 sm:px-6 py-8 space-y-6">
        <div class="glass-card rounded-2xl overflow-hidden border border-slate-700/80 shadow-2xl">
            <div class="bg-gradient-to-r from-slate-900 via-slate-800 to-slate-900 p-6 sm:p-8 border-b border-slate-700 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-5">
                <div class="flex items-center gap-4">
                    <div class="relative">
                        <div class="w-16 h-16 rounded-2xl bg-gradient-to-br from-amber-400 to-amber-600 text-slate-950 flex items-center justify-center font-extrabold text-2xl shadow-xl shadow-amber-500/20" id="avatarInitial">
                            <%= HtmlUtil.esc(avatarLetter) %>
                        </div>
                        <div class="absolute -bottom-1 -right-1 w-5 h-5 rounded-full bg-emerald-500 border-2 border-slate-900 flex items-center justify-center text-[10px] text-white" title="Active & Verified">
                            <i class="fa-solid fa-check"></i>
                        </div>
                    </div>
                    <div>
                        <div class="flex items-center gap-2">
                            <h1 class="text-xl font-bold text-white" id="headerProfileName"><%= HtmlUtil.esc(name) %></h1>
                            <span class="bg-emerald-500/20 text-emerald-400 border border-emerald-500/40 text-[10px] font-bold px-2 py-0.5 rounded-full">
                                Verified Passenger
                            </span>
                        </div>
                        <p class="text-xs text-slate-400 mt-0.5" id="headerProfileEmail"><%= HtmlUtil.esc(passenger.getPassengerEmail()) %></p>
                        <p class="text-[11px] text-amber-400 font-semibold mt-1 flex items-center gap-1">
                            <i class="fa-solid fa-phone text-[10px]"></i>
                            <span id="headerProfilePhone"><%= HtmlUtil.esc(passenger.getPassengerPhoneNum()) %></span>
                        </p>
                    </div>
                </div>
            </div>

            <form action="PassengerServlet" method="post" class="p-6 sm:p-8 space-y-8">
                <input type="hidden" name="action" value="updateProfile">
                <input type="hidden" name="passengerId" value="<%= passenger.getPassengerId() %>">

                <% if ("1".equals(updated)) { %>
                    <p class="record-feedback" role="status">Your passenger profile and settings have been updated.</p>
                <% } else if ("wrongPassword".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">Current password is incorrect. Profile and password changes were not saved.</p>
                <% } else if ("weakPassword".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">New password must be at least 6 characters long.</p>
                <% } else if ("mismatch".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">New password and confirmation password do not match.</p>
                <% } else if ("duplicateEmail".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">Another passenger account is already using that email address.</p>
                <% } else if ("invalidInput".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">Full name, email, and contact phone are required.</p>
                <% } else if ("db".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/10 px-4 py-3 text-sm text-red-300">Unable to save profile. Please verify XAMPP MySQL is running.</p>
                <% } %>

                <% if (dbWarning != null) { %>
                    <p class="rounded-xl border border-amber-500/40 bg-amber-500/10 px-4 py-3 text-sm text-amber-300"><%= HtmlUtil.esc(dbWarning) %></p>
                <% } %>

                <!-- SECTION 1: PASSENGER CONTACT & PROFILE -->
                <div>
                    <div class="flex items-center justify-between mb-4 pb-2 border-b border-slate-700/60">
                        <h2 class="text-sm font-bold text-amber-400 uppercase tracking-wider flex items-center gap-2">
                            <i class="fa-solid fa-user-pen"></i>
                            <span>1. Passenger Contact Information</span>
                        </h2>
                        <span class="text-[11px] text-slate-400">Editable Profile Fields</span>
                    </div>

                    <div class="grid grid-cols-1 md:grid-cols-2 gap-5">
                        <div>
                            <label class="block text-xs font-bold text-slate-300 mb-1.5" for="profileFullName">
                                Full Name <span class="text-amber-400">*</span>
                            </label>
                            <div class="relative">
                                <span class="absolute inset-y-0 left-0 pl-3.5 flex items-center text-slate-400 pointer-events-none text-xs">
                                    <i class="fa-solid fa-user"></i>
                                </span>
                                <input type="text" id="profileFullName" name="profileFullName" value="<%= HtmlUtil.esc(name) %>" required
                                       class="w-full pl-9 pr-3.5 py-2.5 text-xs sm:text-sm dark-input rounded-xl"
                                       placeholder="e.g. Ali bin Abu">
                            </div>
                        </div>

                        <div>
                            <label class="block text-xs font-bold text-slate-300 mb-1.5" for="profileEmail">
                                Email Address <span class="text-amber-400">*</span>
                            </label>
                            <div class="relative">
                                <span class="absolute inset-y-0 left-0 pl-3.5 flex items-center text-slate-400 pointer-events-none text-xs">
                                    <i class="fa-solid fa-envelope"></i>
                                </span>
                                <input type="email" id="profileEmail" name="profileEmail" value="<%= HtmlUtil.esc(passenger.getPassengerEmail()) %>" required
                                       class="w-full pl-9 pr-3.5 py-2.5 text-xs sm:text-sm dark-input rounded-xl"
                                       placeholder="e.g. ali@example.com">
                            </div>
                        </div>

                        <div>
                            <label class="block text-xs font-bold text-slate-300 mb-1.5" for="profilePhone">
                                Contact Telephone Number <span class="text-amber-400">*</span>
                            </label>
                            <div class="relative">
                                <span class="absolute inset-y-0 left-0 pl-3.5 flex items-center text-slate-400 pointer-events-none text-xs">
                                    <i class="fa-solid fa-phone"></i>
                                </span>
                                <input type="tel" id="profilePhone" name="profilePhone" value="<%= HtmlUtil.esc(passenger.getPassengerPhoneNum()) %>" required
                                       class="w-full pl-9 pr-3.5 py-2.5 text-xs sm:text-sm dark-input rounded-xl border-amber-500/40"
                                       placeholder="e.g. 011-99887766">
                            </div>
                        </div>

                        <div>
                            <label class="block text-xs font-bold text-slate-300 mb-1.5">Passenger ID</label>
                            <div class="relative">
                                <span class="absolute inset-y-0 left-0 pl-3.5 flex items-center text-slate-400 pointer-events-none text-xs">
                                    <i class="fa-solid fa-id-card"></i>
                                </span>
                                <input type="text" value="P-<%= passenger.getPassengerId() %>" readonly
                                       class="w-full pl-9 pr-3.5 py-2.5 text-xs sm:text-sm dark-input rounded-xl opacity-75 cursor-not-allowed">
                            </div>
                        </div>
                    </div>
                </div>

                <!-- SECTION 2: PASSWORD RESET -->
                <div>
                    <div class="flex flex-wrap items-center justify-between gap-2 mb-4 pb-2 border-b border-slate-700/60">
                        <h2 class="text-sm font-bold text-amber-400 uppercase tracking-wider flex items-center gap-2">
                            <i class="fa-solid fa-key"></i>
                            <span>2. Change Account Password (Optional)</span>
                        </h2>
                        <span class="text-[11px] text-slate-400">Leave all 3 fields blank to keep your current password</span>
                    </div>

                    <div class="grid grid-cols-1 md:grid-cols-3 gap-5">
                        <div>
                            <label class="block text-xs font-bold text-slate-300 mb-1.5" for="currentPassword">Current Password</label>
                            <input type="password" id="currentPassword" name="currentPassword" placeholder="Required if changing password"
                                   class="w-full px-3.5 py-2.5 text-xs sm:text-sm dark-input rounded-xl">
                        </div>

                        <div>
                            <label class="block text-xs font-bold text-slate-300 mb-1.5" for="newPassword">New Password</label>
                            <input type="password" id="newPassword" name="newPassword" minlength="6" placeholder="Min. 6 characters"
                                   class="w-full px-3.5 py-2.5 text-xs sm:text-sm dark-input rounded-xl">
                        </div>

                        <div>
                            <label class="block text-xs font-bold text-slate-300 mb-1.5" for="confirmPassword">Confirm New Password</label>
                            <input type="password" id="confirmPassword" name="confirmPassword" minlength="6" placeholder="Re-enter new password"
                                   class="w-full px-3.5 py-2.5 text-xs sm:text-sm dark-input rounded-xl">
                        </div>
                    </div>
                </div>

                <!-- SUBMIT ACTIONS -->
                <div class="pt-6 border-t border-slate-700/60 flex flex-col sm:flex-row items-center justify-between gap-4">
                    <div class="text-xs text-slate-400">
                        <i class="fa-solid fa-shield-heart text-amber-400 mr-1"></i>
                        Changes are saved securely to your EasyBus passenger account.
                    </div>

                    <div class="flex items-center gap-3 w-full sm:w-auto justify-end">
                        <a href="ScheduleServlet?view=passenger" class="px-5 py-2.5 text-xs sm:text-sm font-semibold text-slate-300 hover:bg-slate-800 rounded-xl transition border border-slate-700 text-center">
                            Browse Schedules
                        </a>
                        <button type="submit"
                                class="btn-shimmer inline-flex items-center justify-center gap-2 px-6 py-2.5 text-xs sm:text-sm font-bold text-slate-950 bg-gradient-to-r from-amber-500 to-amber-600 hover:from-amber-400 hover:to-amber-500 rounded-xl shadow-lg shadow-amber-500/25 transition active:scale-95 cursor-pointer">
                            <i class="fa-solid fa-floppy-disk"></i>
                            <span>Save Changes</span>
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <footer class="text-center text-slate-400 text-xs sm:text-sm py-4 font-medium">
            &copy; 2026 EasyBus Reservation System.
        </footer>
    </main>
</body>
</html>
