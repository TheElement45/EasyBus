<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.easybus.model.Admin, com.easybus.model.Passenger, com.easybus.util.HtmlUtil" %>
<%
    Passenger loggedPassenger = (Passenger) session.getAttribute("loggedPassenger");
    Admin loggedAdmin = (Admin) session.getAttribute("loggedAdmin");
    String error = request.getParameter("error");
    String authParam = request.getParameter("auth");
    String loggedOut = request.getParameter("loggedOut");

    String autoAuthMode = "";
    if (loggedPassenger == null) {
        if ("register".equals(authParam) || "mismatch".equals(error) || "weakPassword".equals(error)
                || "duplicateEmail".equals(error) || "invalidInput".equals(error)) {
            autoAuthMode = "register";
        } else if ("login".equals(authParam) || "authRequired".equals(error) || "invalid".equals(error) || "db".equals(error)) {
            autoAuthMode = "login";
        }
    }
%>
<!DOCTYPE html>
<html lang="en" class="scroll-smooth page-home">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus | Travel Freely Across Malaysia</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <script src="assets/js/record-action.js" defer></script>
</head>
<body class="bg-gray-50 text-gray-800 antialiased font-sans selection:bg-accent selection:text-white">

    <!-- Navigation Bar -->
    <nav class="absolute w-full z-40 transition-all duration-300 bg-transparent border-b border-white/20">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex justify-between items-center h-20">
                <a href="index.jsp" class="flex-shrink-0 flex items-center cursor-pointer hover:opacity-90 transition">
                    <i class="fa-solid fa-bus-simple text-3xl text-accent mr-2"></i>
                    <span class="font-heading font-bold text-2xl text-white tracking-tight">Easy<span class="text-accent">Bus</span></span>
                </a>

                <div class="hidden lg:flex space-x-5 items-center">
                    <a href="index.jsp" class="text-accent font-bold transition-colors">Home</a>
                    <a href="#destinations" class="text-white hover:text-accent transition-colors font-medium">Destinations</a>
                    <a href="ScheduleServlet?view=passenger" class="text-white hover:text-accent transition-colors font-medium">Schedules</a>
                    <% if (loggedPassenger != null || loggedAdmin == null) { %>
                        <a href="BookingServlet?view=myBookings" class="text-white hover:text-accent transition-colors font-medium">My Bookings</a>
                    <% } %>
                    <a href="ScheduleServlet?view=tracking" class="text-white hover:text-accent transition-colors font-medium">Tracking</a>
                    <% if (loggedPassenger != null || loggedAdmin == null) { %>
                        <a href="PassengerServlet" class="text-white hover:text-accent transition-colors font-medium flex items-center gap-1.5"><i class="fa-solid fa-user-gear text-xs text-accent"></i> <span>Account Settings</span></a>
                    <% } %>
                </div>

                <div id="navAuthArea" class="hidden lg:flex items-center space-x-4">
                    <% if (loggedPassenger != null) { %>
                        <span class="text-white text-sm font-medium">Hi, <%= HtmlUtil.esc(loggedPassenger.getPassengerName()) %></span>
                        <a href="PassengerServlet?action=logout" class="bg-white/15 hover:bg-white/25 text-white px-4 py-2 rounded-full text-sm font-medium transition-colors">
                            Log Out
                        </a>
                    <% } else if (loggedAdmin != null) { %>
                        <a href="ScheduleServlet" class="text-amber-300 font-semibold hover:text-white transition-colors text-sm">
                            Admin Portal (<%= HtmlUtil.esc(loggedAdmin.getAdminUsername()) %>)
                        </a>
                        <a href="PassengerServlet?action=logout&from=admin" class="bg-white/15 hover:bg-white/25 text-white px-4 py-2 rounded-full text-sm font-medium transition-colors">
                            Log Out
                        </a>
                    <% } else { %>
                        <button type="button" data-open-auth="login" class="text-white font-medium hover:text-accent transition-colors cursor-pointer">
                            Log In
                        </button>
                        <button type="button" data-open-auth="register" class="bg-accent hover:bg-accentHover text-slate-950 font-bold px-5 py-2.5 rounded-full transition-colors shadow-lg shadow-accent/30 cursor-pointer flex items-center gap-2">
                            <i class="fa-solid fa-user-plus text-sm"></i>
                            <span>Sign Up</span>
                        </button>
                    <% } %>
                </div>
            </div>

            <details class="lg:hidden pb-4 text-white">
                <summary class="cursor-pointer font-semibold">Menu</summary>
                <div class="flex flex-wrap gap-4 pt-3 text-sm">
                    <a href="index.jsp">Home</a>
                    <a href="#destinations">Destinations</a>
                    <a href="ScheduleServlet?view=passenger">Schedules</a>
                    <% if (loggedPassenger != null || loggedAdmin == null) { %>
                        <a href="BookingServlet?view=myBookings">My Bookings</a>
                    <% } %>
                    <a href="ScheduleServlet?view=tracking">Tracking</a>
                    <% if (loggedPassenger != null || loggedAdmin == null) { %>
                        <a href="PassengerServlet">Account Settings</a>
                    <% } %>
                    <% if (loggedPassenger != null) { %>
                        <span class="text-amber-300 font-semibold">Hi, <%= HtmlUtil.esc(loggedPassenger.getPassengerName()) %></span>
                        <a href="PassengerServlet?action=logout">Log Out</a>
                    <% } else if (loggedAdmin != null) { %>
                        <a href="ScheduleServlet">Admin Portal</a>
                        <a href="PassengerServlet?action=logout&from=admin">Log Out</a>
                    <% } else { %>
                        <button type="button" data-open-auth="login" class="underline cursor-pointer">Log In</button>
                        <button type="button" data-open-auth="register" class="text-amber-300 font-bold cursor-pointer">Sign Up</button>
                    <% } %>
                </div>
            </details>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="relative pt-32 pb-48 lg:pt-48 lg:pb-64 hero-pattern flex items-center justify-center text-center px-4">
        <div class="max-w-4xl mx-auto relative z-10">
            <% if ("1".equals(loggedOut)) { %>
                <p class="inline-block mb-4 px-4 py-2 rounded-full bg-emerald-50 border border-emerald-200 text-emerald-700 text-xs font-bold" role="status">
                    You have signed out safely.
                </p>
            <% } %>
            <span class="block text-accent font-bold tracking-wider uppercase mb-3 text-sm md:text-base">Explore Malaysia, Ride Your Freedom</span>
            <h1 class="text-4xl md:text-6xl lg:text-7xl font-heading font-bold text-white leading-tight mb-6 drop-shadow-lg">
                Travel Freely Across Malaysia with EasyBus
            </h1>
            <p class="text-lg md:text-xl text-gray-200 mb-10 drop-shadow max-w-2xl mx-auto">
                Flexible routes, 22-seat VIP coaches, and seamless online seat reservations. Start your journey today with just a few clicks.
            </p>
            <div class="flex items-center justify-center gap-4 flex-wrap">
                <% if (loggedPassenger != null) { %>
                    <a href="BookingServlet?view=myBookings" class="bg-accent hover:bg-accentHover text-slate-950 px-6 py-3 rounded-xl font-bold shadow-xl shadow-accent/30 transition transform hover:-translate-y-0.5 flex items-center gap-2">
                        <i class="fa-solid fa-ticket"></i>
                        <span>My Bookings</span>
                    </a>
                <% } else if (loggedAdmin != null) { %>
                    <a href="ScheduleServlet" class="bg-accent hover:bg-accentHover text-slate-950 px-6 py-3 rounded-xl font-bold shadow-xl shadow-accent/30 transition transform hover:-translate-y-0.5 flex items-center gap-2">
                        <i class="fa-solid fa-user-shield"></i>
                        <span>Open Admin Portal</span>
                    </a>
                <% } else { %>
                    <button type="button" data-open-auth="register" class="bg-accent hover:bg-accentHover text-slate-950 px-6 py-3 rounded-xl font-bold shadow-xl shadow-accent/30 transition transform hover:-translate-y-0.5 flex items-center gap-2 cursor-pointer">
                        <i class="fa-solid fa-user-plus"></i>
                        <span>Register New Passenger</span>
                    </button>
                <% } %>
                <a href="ScheduleServlet?view=passenger" class="bg-white/15 hover:bg-white/25 text-white border border-white/30 backdrop-blur-sm px-6 py-3 rounded-xl font-semibold transition">
                    View Schedules
                </a>
            </div>
        </div>
    </section>

    <!-- Search Widget -->
    <section class="relative z-20 max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 -mt-32 lg:-mt-24 mb-20">
        <div class="bg-white rounded-2xl shadow-2xl p-6 lg:p-8 border border-gray-100">
            <h2 class="text-xl font-bold text-primary mb-2">Find a Trip</h2>
            <p class="text-sm text-gray-600 mb-5">Search available bus routes by origin, destination, travel date, and passenger count.</p>
            <form action="ScheduleServlet" method="get" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-4 items-end">
                <input type="hidden" name="view" value="passenger">

                <div class="relative">
                    <label for="searchOrigin" class="block text-xs font-semibold text-gray-500 uppercase tracking-wide mb-2">From</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fa-solid fa-location-dot text-gray-400"></i>
                        </div>
                        <input type="text" id="searchOrigin" name="from" placeholder="e.g. Kuala Lumpur" class="w-full pl-10 pr-3 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-primaryLight focus:border-primaryLight outline-none transition-all text-sm font-medium">
                    </div>
                </div>

                <div class="relative">
                    <label for="searchDestination" class="block text-xs font-semibold text-gray-500 uppercase tracking-wide mb-2">To</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fa-solid fa-location-dot text-accent"></i>
                        </div>
                        <input type="text" id="searchDestination" name="to" placeholder="e.g. Johor Bahru" class="w-full pl-10 pr-3 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-primaryLight focus:border-primaryLight outline-none transition-all text-sm font-medium">
                    </div>
                </div>

                <div class="relative">
                    <label for="searchDepartureDate" class="block text-xs font-semibold text-gray-500 uppercase tracking-wide mb-2">Departure Date</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fa-regular fa-calendar-days text-gray-400"></i>
                        </div>
                        <input type="date" id="searchDepartureDate" name="date" class="w-full pl-10 pr-3 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-primaryLight focus:border-primaryLight outline-none transition-all text-sm font-medium text-gray-700">
                    </div>
                </div>

                <div class="relative">
                    <label for="searchPassengers" class="block text-xs font-semibold text-gray-500 uppercase tracking-wide mb-2">Passengers</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                            <i class="fa-solid fa-user-group text-gray-400"></i>
                        </div>
                        <select id="searchPassengers" name="pax" class="w-full pl-10 pr-3 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-primaryLight focus:border-primaryLight outline-none transition-all text-sm font-medium text-gray-700 bg-white cursor-pointer">
                            <option value="1" selected>1 Pax</option>
                            <option value="2">2 Pax</option>
                            <option value="3">3 Pax</option>
                            <option value="4">4 Pax</option>
                            <option value="5">5 Pax</option>
                        </select>
                    </div>
                </div>

                <div>
                    <button type="submit" class="w-full bg-accent hover:bg-accentHover text-slate-950 font-bold py-3 px-4 rounded-lg transition-colors shadow-lg shadow-accent/30 flex items-center justify-center space-x-2 cursor-pointer">
                        <i class="fa-solid fa-magnifying-glass"></i>
                        <span>View Schedules</span>
                    </button>
                </div>
            </form>
        </div>
    </section>

    <!-- Popular Destinations Section -->
    <section id="destinations" class="py-12 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between items-end mb-8">
            <div>
                <span class="text-accent font-semibold tracking-wider uppercase text-sm">Top Routes</span>
                <h2 class="text-3xl font-heading font-bold text-primary mt-1">Popular Destinations</h2>
            </div>
            <a href="ScheduleServlet?view=passenger" class="text-primary hover:text-accent font-semibold flex items-center gap-1 transition-colors">
                View all routes <i class="fa-solid fa-arrow-right text-xs"></i>
            </a>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            <div class="bg-white rounded-2xl overflow-hidden shadow-md hover:shadow-xl transition-shadow duration-300 image-zoom border border-gray-100 group">
                <div class="h-56 overflow-hidden relative">
                    <img src="https://images.unsplash.com/photo-1596422846543-75c6fc197f07?q=80&w=2000&auto=format&fit=crop" alt="Penang" class="w-full h-full object-cover transition-transform duration-500">
                    <span class="absolute top-4 left-4 bg-white/90 backdrop-blur-sm text-primary text-xs font-bold px-3 py-1 rounded-full uppercase tracking-wider">Top Choice</span>
                </div>
                <div class="p-6">
                    <div class="flex justify-between items-center mb-2">
                        <h3 class="text-xl font-bold text-gray-800">Kuala Lumpur to Penang</h3>
                    </div>
                    <div class="flex items-center gap-4 text-sm text-gray-500 mb-4">
                        <span class="flex items-center gap-1"><i class="fa-regular fa-clock text-accent"></i> 5 Hours</span>
                        <span class="flex items-center gap-1"><i class="fa-solid fa-wifi text-accent"></i> Free WiFi</span>
                    </div>
                    <div class="flex justify-between items-center mt-4 pt-4 border-t border-gray-100">
                        <div class="text-gray-500 text-sm">From <span class="text-xl font-bold text-primary block">RM 45.00</span></div>
                        <a href="ScheduleServlet?view=passenger&from=Kuala+Lumpur&to=Penang" class="text-accent font-semibold group-hover:text-primary transition-colors flex items-center gap-2 cursor-pointer">View Schedules <i class="fa-solid fa-arrow-right"></i></a>
                    </div>
                </div>
            </div>

            <div class="bg-white rounded-2xl overflow-hidden shadow-md hover:shadow-xl transition-shadow duration-300 image-zoom border border-gray-100 group">
                <div class="h-56 overflow-hidden relative">
                    <img src="https://images.unsplash.com/photo-1609949279531-cf48d64bed89?q=80&w=2000&auto=format&fit=crop" alt="Melaka" class="w-full h-full object-cover transition-transform duration-500">
                </div>
                <div class="p-6">
                    <div class="flex justify-between items-center mb-2">
                        <h3 class="text-xl font-bold text-gray-800">Melaka to Johor Bahru</h3>
                    </div>
                    <div class="flex items-center gap-4 text-sm text-gray-500 mb-4">
                        <span class="flex items-center gap-1"><i class="fa-regular fa-clock text-accent"></i> 3 Hours</span>
                        <span class="flex items-center gap-1"><i class="fa-solid fa-wifi text-accent"></i> Free WiFi</span>
                    </div>
                    <div class="flex justify-between items-center mt-4 pt-4 border-t border-gray-100">
                        <div class="text-gray-500 text-sm">From <span class="text-xl font-bold text-primary block">RM 18.00</span></div>
                        <a href="ScheduleServlet?view=passenger&from=Melaka&to=Johor+Bahru" class="text-accent font-semibold group-hover:text-primary transition-colors flex items-center gap-2 cursor-pointer">View Schedules <i class="fa-solid fa-arrow-right"></i></a>
                    </div>
                </div>
            </div>

            <div class="bg-white rounded-2xl overflow-hidden shadow-md hover:shadow-xl transition-shadow duration-300 image-zoom border border-gray-100 group">
                <div class="h-56 overflow-hidden relative">
                    <img src="https://images.unsplash.com/photo-1528644498305-65c2763f03a6?q=80&w=2000&auto=format&fit=crop" alt="Johor Bahru" class="w-full h-full object-cover transition-transform duration-500">
                </div>
                <div class="p-6">
                    <div class="flex justify-between items-center mb-2">
                        <h3 class="text-xl font-bold text-gray-800">Kuala Lumpur to Johor Bahru</h3>
                    </div>
                    <div class="flex items-center gap-4 text-sm text-gray-500 mb-4">
                        <span class="flex items-center gap-1"><i class="fa-regular fa-clock text-accent"></i> 4 Hours</span>
                        <span class="flex items-center gap-1"><i class="fa-solid fa-bolt text-accent"></i> Express</span>
                    </div>
                    <div class="flex justify-between items-center mt-4 pt-4 border-t border-gray-100">
                        <div class="text-gray-500 text-sm">From <span class="text-xl font-bold text-primary block">RM 35.00</span></div>
                        <a href="ScheduleServlet?view=passenger&from=Kuala+Lumpur&to=Johor+Bahru" class="text-accent font-semibold group-hover:text-primary transition-colors flex items-center gap-2 cursor-pointer">View Schedules <i class="fa-solid fa-arrow-right"></i></a>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section id="features" class="py-16 bg-white border-t border-gray-100">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center mb-16">
                <h2 class="text-3xl md:text-4xl font-heading font-bold text-primary mb-4">Why Choose EasyBus?</h2>
                <p class="text-gray-500 max-w-2xl mx-auto">We provide a seamless and secure ticketing experience to ensure your journey is hassle-free from start to finish.</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-10 text-center">
                <div class="p-6 rounded-2xl hover:bg-gray-50 transition-colors">
                    <div class="w-20 h-20 mx-auto bg-blue-50 text-primary rounded-full flex items-center justify-center text-3xl mb-6 shadow-sm">
                        <i class="fa-solid fa-bolt"></i>
                    </div>
                    <h3 class="text-xl font-bold text-gray-800 mb-3">Instant E-Tickets</h3>
                    <p class="text-gray-500">Pick your VIP cabin seat, confirm your payment method, and view printable e-tickets under My Bookings.</p>
                </div>

                <div class="p-6 rounded-2xl hover:bg-gray-50 transition-colors">
                    <div class="w-20 h-20 mx-auto bg-blue-50 text-primary rounded-full flex items-center justify-center text-3xl mb-6 shadow-sm">
                        <i class="fa-solid fa-shield-halved"></i>
                    </div>
                    <h3 class="text-xl font-bold text-gray-800 mb-3">Flexible Payments</h3>
                    <p class="text-gray-500">Pay instantly via FPX Online Banking, Card, Touch 'n Go eWallet, or choose Cash on Board.</p>
                </div>

                <div class="p-6 rounded-2xl hover:bg-gray-50 transition-colors">
                    <div class="w-20 h-20 mx-auto bg-blue-50 text-primary rounded-full flex items-center justify-center text-3xl mb-6 shadow-sm">
                        <i class="fa-solid fa-map-location-dot"></i>
                    </div>
                    <h3 class="text-xl font-bold text-gray-800 mb-3">Trip Tracking</h3>
                    <p class="text-gray-500">Preview assigned drivers, highway corridor checkpoints, and estimated arrival times.</p>
                </div>
            </div>
        </div>
    </section>

    <% if (loggedPassenger != null) { %>
    <section class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div class="bg-white rounded-3xl shadow-xl border border-gray-100 overflow-hidden">
            <div class="h-2 bg-gradient-to-r from-amber-500 via-yellow-400 to-amber-600 w-full"></div>
            <div class="p-6 sm:p-8 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
                <div>
                    <span class="inline-block text-xs font-bold uppercase tracking-wider text-emerald-700 bg-emerald-50 border border-emerald-200 px-2.5 py-0.5 rounded-full mb-2">Signed In</span>
                    <h2 class="font-heading font-extrabold text-2xl text-gray-900">Welcome back, <%= HtmlUtil.esc(loggedPassenger.getPassengerName()) %></h2>
                    <p class="text-sm text-gray-500 mt-1"><%= HtmlUtil.esc(loggedPassenger.getPassengerEmail()) %></p>
                </div>
                <a href="PassengerServlet?action=logout" class="px-4 py-2 rounded-xl border border-gray-300 text-sm font-semibold text-gray-700 hover:bg-gray-50 transition">
                    Log Out
                </a>
            </div>
            <div class="px-6 sm:px-8 pb-6 flex flex-wrap gap-3">
                <a href="ScheduleServlet?view=passenger" class="bg-accent hover:bg-accentHover text-slate-950 font-bold text-sm px-5 py-2.5 rounded-xl transition flex items-center gap-2">
                    <i class="fa-solid fa-magnifying-glass"></i>
                    <span>Browse Schedules</span>
                </a>
                <a href="BookingServlet?view=myBookings" class="bg-primary text-white font-semibold text-sm px-5 py-2.5 rounded-xl hover:opacity-90 transition flex items-center gap-2">
                    <i class="fa-solid fa-ticket"></i>
                    <span>My Bookings</span>
                </a>
                <a href="PassengerServlet" class="border border-gray-300 text-gray-700 font-semibold text-sm px-5 py-2.5 rounded-xl hover:bg-gray-50 transition flex items-center gap-2">
                    <i class="fa-solid fa-user-gear"></i>
                    <span>Account Settings</span>
                </a>
            </div>
        </div>
    </section>
    <% } %>

    <!-- Footer -->
    <footer class="bg-primary text-white py-12 border-t-4 border-accent">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center md:text-left flex flex-col md:flex-row justify-between items-center gap-6">
            <div>
                <div class="flex items-center justify-center md:justify-start mb-4">
                    <i class="fa-solid fa-bus-simple text-2xl text-accent mr-2"></i>
                    <span class="font-heading font-bold text-xl text-white tracking-tight">Easy<span class="text-accent">Bus</span></span>
                </div>
                <p class="text-blue-200 text-sm max-w-sm">Delivering convenient, reliable, and comfortable bus travels across Malaysia. Your journey begins here.</p>
            </div>

            <div class="text-blue-200 text-sm space-y-2 text-center md:text-right">
                <div class="flex items-center justify-center md:justify-end gap-3 flex-wrap text-xs">
                    <a href="<%= loggedAdmin != null ? "ScheduleServlet" : "admin-login.jsp" %>" class="hover:text-amber-400 transition">Admin Portal</a>
                    <span>&bull;</span>
                    <a href="ScheduleServlet?view=tracking" class="hover:text-amber-400 transition">Tracking Preview</a>
                </div>
                <p>&copy; 2026 EasyBus Malaysia (CSC584). All rights reserved.</p>
            </div>
        </div>
    </footer>

    <% if (loggedPassenger == null) { %>
    <!-- PASSENGER AUTHENTICATION MODAL -->
    <dialog id="auth-dialog" class="record-dialog auth-dialog" aria-labelledby="auth-dialog-title" data-auto-open="<%= HtmlUtil.esc(autoAuthMode) %>">
        <div class="flex items-start justify-between gap-4">
            <div>
                <p class="record-dialog-label">Passenger Portal</p>
                <h2 id="auth-dialog-title">Sign In or Create Account</h2>
            </div>
            <button type="button" data-close-dialog class="modal-close-btn" aria-label="Close modal">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <div class="modal-tabs" role="tablist">
            <button type="button" role="tab" data-auth-tab="login" aria-selected="true" class="modal-tab is-active">Log In</button>
            <button type="button" role="tab" data-auth-tab="register" aria-selected="false" class="modal-tab">Sign Up</button>
        </div>

        <!-- Login Panel -->
        <div data-auth-panel="login">
            <form action="PassengerServlet" method="post" class="space-y-4">
                <input type="hidden" name="action" value="login">

                <% if ("authRequired".equals(error)) { %>
                    <p class="modal-warning-box" role="alert">Please log in as a passenger to continue with your booking or account action.</p>
                <% } else if ("invalid".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-3 py-2.5 text-xs text-red-200 font-semibold" role="alert">Invalid email or password. Please check your credentials.</p>
                <% } else if ("db".equals(error) && !"register".equals(authParam)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-3 py-2.5 text-xs text-red-200 font-semibold" role="alert">Database connection failed. Please ensure XAMPP MySQL is running.</p>
                <% } %>

                <div>
                    <label for="loginEmail" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1.5">Email Address</label>
                    <input type="email" id="loginEmail" name="email" autocomplete="username" placeholder="ali@example.com" required
                           class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white placeholder-slate-400 outline-none focus:border-amber-400">
                </div>

                <div>
                    <label for="loginPassword" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1.5">Password</label>
                    <input type="password" id="loginPassword" name="password" autocomplete="current-password" placeholder="Enter your password" required
                           class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white placeholder-slate-400 outline-none focus:border-amber-400">
                </div>

                <div class="rounded-xl bg-slate-800/80 border border-slate-700 p-3 text-xs text-slate-300">
                    <span class="font-bold text-amber-400 block mb-0.5">Demo Passenger Account:</span>
                    <code>ali@example.com</code> / <code>pass123</code>
                </div>

                <div class="record-dialog-actions">
                    <button type="button" data-close-dialog class="record-button text-slate-300">Cancel</button>
                    <button type="submit" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm px-5 py-2.5 rounded-xl cursor-pointer">
                        Log In
                    </button>
                </div>
            </form>
        </div>

        <!-- Register Panel -->
        <div data-auth-panel="register" hidden>
            <form action="PassengerServlet" method="post" class="space-y-3.5">
                <input type="hidden" name="action" value="register">

                <% if ("mismatch".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-3 py-2.5 text-xs text-red-200 font-semibold" role="alert">Passwords do not match. Please re-enter them.</p>
                <% } else if ("weakPassword".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-3 py-2.5 text-xs text-red-200 font-semibold" role="alert">Password must be at least 6 characters long.</p>
                <% } else if ("duplicateEmail".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-3 py-2.5 text-xs text-red-200 font-semibold" role="alert">An account with that email already exists. Please log in instead.</p>
                <% } else if ("invalidInput".equals(error)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-3 py-2.5 text-xs text-red-200 font-semibold" role="alert">Please complete all required registration fields.</p>
                <% } else if ("db".equals(error) && "register".equals(authParam)) { %>
                    <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-3 py-2.5 text-xs text-red-200 font-semibold" role="alert">Unable to save account. Please check MySQL connection.</p>
                <% } %>

                <div>
                    <label for="regFullName" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1">Full Name</label>
                    <input type="text" id="regFullName" name="fullName" required placeholder="e.g. Ali bin Abu"
                           class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white placeholder-slate-400 outline-none focus:border-amber-400">
                </div>

                <div>
                    <label for="regEmail" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1">Email Address</label>
                    <input type="email" id="regEmail" name="email" required placeholder="e.g. ali@example.com"
                           class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white placeholder-slate-400 outline-none focus:border-amber-400">
                </div>

                <div>
                    <label for="regPhone" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1">Contact Phone</label>
                    <input type="tel" id="regPhone" name="phone" required placeholder="e.g. 011-12345678"
                           class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white placeholder-slate-400 outline-none focus:border-amber-400">
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <div>
                        <label for="regPassword" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1">Password</label>
                        <input type="password" id="regPassword" name="password" minlength="6" autocomplete="new-password" required placeholder="Min. 6 chars"
                               class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white placeholder-slate-400 outline-none focus:border-amber-400">
                    </div>
                    <div>
                        <label for="regConfirmPassword" class="block text-xs font-bold text-slate-300 uppercase tracking-wider mb-1">Confirm Password</label>
                        <input type="password" id="regConfirmPassword" name="confirmPassword" minlength="6" autocomplete="new-password" required placeholder="Re-enter password"
                               class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white placeholder-slate-400 outline-none focus:border-amber-400">
                    </div>
                </div>

                <div class="flex items-start gap-2.5 pt-1">
                    <input type="checkbox" id="regTerms" name="terms" required class="mt-0.5 h-4 w-4 rounded border-slate-600 cursor-pointer">
                    <label for="regTerms" class="text-xs text-slate-300 leading-tight cursor-pointer">
                        I agree to the terms of service and privacy policy.
                    </label>
                </div>

                <div class="record-dialog-actions">
                    <button type="button" data-close-dialog class="record-button text-slate-300">Cancel</button>
                    <button type="submit" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm px-5 py-2.5 rounded-xl cursor-pointer">
                        Create Account
                    </button>
                </div>
            </form>
        </div>
    </dialog>
    <% } %>
</body>
</html>
