<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.easybus.model.Bus, com.easybus.model.Driver, com.easybus.util.HtmlUtil" %>
<%
    if (session.getAttribute("loggedAdmin") == null) {
        response.sendRedirect("admin-login.jsp?error=adminAuth");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Bus> busList = (List<Bus>) request.getAttribute("busList");
    @SuppressWarnings("unchecked")
    List<Driver> driverList = (List<Driver>) request.getAttribute("driverList");
    @SuppressWarnings("unchecked")
    Map<Integer, Driver> busDriverMap = (Map<Integer, Driver>) request.getAttribute("busDriverMap");
    @SuppressWarnings("unchecked")
    Map<Integer, Integer> busTripCountMap = (Map<Integer, Integer>) request.getAttribute("busTripCountMap");
    @SuppressWarnings("unchecked")
    Map<Integer, Integer> driverTripCountMap = (Map<Integer, Integer>) request.getAttribute("driverTripCountMap");
    @SuppressWarnings("unchecked")
    Map<Integer, Integer> busActiveBookingCountMap = (Map<Integer, Integer>) request.getAttribute("busActiveBookingCountMap");
    @SuppressWarnings("unchecked")
    Map<Integer, Integer> driverActiveBookingCountMap = (Map<Integer, Integer>) request.getAttribute("driverActiveBookingCountMap");

    if (busList == null || driverList == null) {
        response.sendRedirect("FleetServlet");
        return;
    }
    if (busDriverMap == null) busDriverMap = Collections.emptyMap();
    if (busTripCountMap == null) busTripCountMap = Collections.emptyMap();
    if (driverTripCountMap == null) driverTripCountMap = Collections.emptyMap();
    if (busActiveBookingCountMap == null) busActiveBookingCountMap = Collections.emptyMap();
    if (driverActiveBookingCountMap == null) driverActiveBookingCountMap = Collections.emptyMap();

    String error = request.getParameter("error");
    String dbWarning = (String) request.getAttribute("dbWarning");

    request.setAttribute("activeAdminNav", "fleet");
    request.setAttribute("adminSubtitle", "Fleet & Driver Management");
%>
<!DOCTYPE html>
<html lang="en" class="page-fleet-registration">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EasyBus - Fleet &amp; Driver Registration Panel</title>
    <link rel="stylesheet" href="assets/css/easybus.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="assets/js/record-action.js" defer></script>
</head>
<body class="flex flex-col items-center justify-center min-h-screen p-4 sm:p-6 md:p-10 text-white selection:bg-amber-500 selection:text-slate-900">

    <main class="w-full max-w-6xl space-y-6 my-auto">
        <jsp:include page="/includes/admin-nav.jsp" />

        <div class="glass-card rounded-3xl p-6 sm:p-8 relative overflow-hidden space-y-8">
            <div class="flex flex-wrap items-center justify-between gap-3">
                <div>
                    <h1 class="text-xl sm:text-2xl font-extrabold text-white">Fleet &amp; Driver Registration</h1>
                    <p class="text-xs sm:text-sm text-slate-300 mt-1">Register coaches and licensed drivers independently, or edit and decommission existing records.</p>
                </div>
                <a href="ScheduleServlet?view=add" class="inline-flex items-center gap-2 bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs sm:text-sm px-4 py-2 rounded-xl shadow-lg shadow-amber-500/20 transition">
                    <i class="fa-solid fa-calendar-plus"></i>
                    <span>Schedule a Trip &rarr;</span>
                </a>
            </div>

            <% if ("1".equals(request.getParameter("busAdded"))) { %>
                <p class="record-feedback" role="status">New bus vehicle added and 22 VIP cabin seats initialized. <a href="ScheduleServlet?view=add" class="font-bold underline ml-3">Schedule a Trip &rarr;</a></p>
            <% } else if ("1".equals(request.getParameter("busUpdated"))) { %>
                <p class="record-feedback" role="status">Bus vehicle record updated.</p>
            <% } else if ("1".equals(request.getParameter("busRemoved"))) { %>
                <p class="record-feedback" role="status">Bus vehicle removed from the fleet roster.</p>
            <% } else if ("1".equals(request.getParameter("driverAdded"))) { %>
                <p class="record-feedback" role="status">New licensed driver registered. <a href="ScheduleServlet?view=add" class="font-bold underline ml-3">Schedule a Trip &rarr;</a></p>
            <% } else if ("1".equals(request.getParameter("driverUpdated"))) { %>
                <p class="record-feedback" role="status">Driver profile updated.</p>
            <% } else if ("1".equals(request.getParameter("driverRemoved"))) { %>
                <p class="record-feedback" role="status">Driver removed from the directory.</p>
            <% } else if ("duplicateBus".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">A bus with that plate number already exists in the fleet.</p>
            <% } else if ("busHasBookings".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Cannot remove bus: active passenger bookings exist on trips assigned to this coach. Cancel or reassign those bookings first.</p>
            <% } else if ("driverHasBookings".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">Cannot remove driver: active passenger bookings exist on trips assigned to this driver. Cancel or reassign those bookings first.</p>
            <% } else if ("duplicateLicense".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200" role="alert">A driver with that license number is already registered.</p>
            <% } else if ("invalidBus".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200">Please enter a valid bus plate number.</p>
            <% } else if ("invalidDriver".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200">Driver name, license number, and contact phone are required.</p>
            <% } else if ("db".equals(error)) { %>
                <p class="rounded-xl border border-red-500/40 bg-red-500/15 px-4 py-3 text-sm text-red-200">Database error occurred. Please check MySQL connection.</p>
            <% } %>
            <% if (dbWarning != null) { %>
                <p class="rounded-xl border border-amber-500/40 bg-amber-500/15 px-4 py-3 text-sm text-amber-200"><%= HtmlUtil.esc(dbWarning) %></p>
            <% } %>

            <!-- DECOUPLED REGISTRATION FORMS -->
            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <!-- Form 1: Register Bus -->
                <form action="FleetServlet" method="post" class="rounded-2xl border border-white/10 bg-slate-900/60 p-5 space-y-4">
                    <input type="hidden" name="action" value="addBus">
                    <h2 class="text-xs font-bold text-amber-400 uppercase tracking-wider flex items-center gap-2">
                        <i class="fa-solid fa-bus"></i> 1. Register New Bus
                    </h2>

                    <div>
                        <label for="busPlateNum" class="block text-xs font-bold text-slate-200 mb-1.5">Bus Plate Number</label>
                        <div class="glass-input rounded-xl px-4 py-2.5 flex items-center gap-3">
                            <span class="text-slate-300 font-bold select-none">#</span>
                            <input type="text" id="busPlateNum" name="busPlateNum" required class="w-full bg-transparent border-none outline-none text-white font-medium placeholder-white/40 text-sm" placeholder="e.g. WXY 8842">
                        </div>
                    </div>

                    <div>
                        <label for="seatCapacity" class="block text-xs font-bold text-slate-200 mb-1.5">VIP Cabin Seat Capacity</label>
                        <div class="glass-input rounded-xl px-4 py-2.5 flex items-center gap-3">
                            <i class="fa-solid fa-chair text-slate-300"></i>
                            <input type="number" id="seatCapacity" name="seatCapacity" value="22" readonly class="w-full bg-transparent border-none outline-none text-white font-medium text-sm cursor-not-allowed">
                        </div>
                        <p class="text-[11px] text-slate-400 mt-1">Fixed 22-seat 2+1 VIP cabin layout.</p>
                    </div>

                    <button type="submit" class="w-full inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-extrabold text-sm shadow-lg shadow-amber-500/20 transition cursor-pointer">
                        <i class="fa-solid fa-plus"></i>
                        <span>Register Bus</span>
                    </button>
                </form>

                <!-- Form 2: Register Driver -->
                <form action="FleetServlet" method="post" class="rounded-2xl border border-white/10 bg-slate-900/60 p-5 space-y-4">
                    <input type="hidden" name="action" value="addDriver">
                    <h2 class="text-xs font-bold text-amber-400 uppercase tracking-wider flex items-center gap-2">
                        <i class="fa-solid fa-id-card"></i> 2. Register New Driver
                    </h2>

                    <div>
                        <label for="driverName" class="block text-xs font-bold text-slate-200 mb-1.5">Driver Name</label>
                        <div class="glass-input rounded-xl px-4 py-2.5 flex items-center gap-3">
                            <i class="fa-regular fa-user text-slate-300"></i>
                            <input type="text" id="driverName" name="driverName" required class="w-full bg-transparent border-none outline-none text-white font-medium placeholder-white/40 text-sm" placeholder="e.g. Kamal">
                        </div>
                    </div>

                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                        <div>
                            <label for="licenseNum" class="block text-xs font-bold text-slate-200 mb-1.5">License No.</label>
                            <div class="glass-input rounded-xl px-3 py-2.5 flex items-center gap-2">
                                <i class="fa-regular fa-id-badge text-slate-300"></i>
                                <input type="text" id="licenseNum" name="licenseNum" required class="w-full bg-transparent border-none outline-none text-white font-medium placeholder-white/40 text-sm" placeholder="e.g. LIC-1004">
                            </div>
                        </div>
                        <div>
                            <label for="contactPhone" class="block text-xs font-bold text-slate-200 mb-1.5">Contact Phone</label>
                            <div class="glass-input rounded-xl px-3 py-2.5 flex items-center gap-2">
                                <i class="fa-solid fa-phone text-slate-300"></i>
                                <input type="tel" id="contactPhone" name="contactPhone" required class="w-full bg-transparent border-none outline-none text-white font-medium placeholder-white/40 text-sm" placeholder="016-2233445">
                            </div>
                        </div>
                    </div>

                    <button type="submit" class="w-full inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-extrabold text-sm shadow-lg shadow-amber-500/20 transition cursor-pointer">
                        <i class="fa-solid fa-user-plus"></i>
                        <span>Register Driver</span>
                    </button>
                </form>
            </div>

            <!-- ACTIVE FLEET ROSTER -->
            <div id="fleet-roster" class="pt-6 border-t border-white/10">
                <div class="flex justify-between items-center mb-3">
                    <h2 class="text-xs font-bold text-slate-300 uppercase tracking-wider flex items-center gap-2">
                        <i class="fa-solid fa-list-check text-amber-400"></i> Registered Fleet Coaches
                    </h2>
                    <span class="text-xs text-slate-400 font-medium"><%= busList.size() %> vehicles &middot; <%= driverList.size() %> drivers</span>
                </div>

                <div class="overflow-x-auto rounded-xl border border-white/10">
                    <table class="w-full text-left text-xs sm:text-sm border-collapse">
                        <thead>
                            <tr class="bg-slate-800/80 text-slate-300 border-b border-white/10 font-bold uppercase tracking-wider text-xs">
                                <th class="py-3 px-4">Bus Plate</th>
                                <th class="py-3 px-4">Seats</th>
                                <th class="py-3 px-4">Scheduled Trips</th>
                                <th class="py-3 px-4">Latest Assigned Driver</th>
                                <th class="py-3 px-4 text-center">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="pageRosterBody" class="divide-y divide-white/10 text-slate-200">
                            <% for (Bus bus : busList) {
                                Driver d = busDriverMap.get(bus.getBusId());
                                int linkedTrips = busTripCountMap.containsKey(bus.getBusId()) ? busTripCountMap.get(bus.getBusId()) : 0;
                                int activeBusBookings = busActiveBookingCountMap.containsKey(bus.getBusId()) ? busActiveBookingCountMap.get(bus.getBusId()) : 0;
                                String busWarn = linkedTrips > 0
                                    ? "Warning: " + linkedTrips + " scheduled trip(s) linked to this bus will be permanently deleted."
                                    : "";
                            %>
                            <tr class="hover:bg-slate-700/30">
                                <td class="py-3 px-4 font-bold text-white"><%= HtmlUtil.esc(bus.getBusNumber()) %></td>
                                <td class="py-3 px-4"><%= bus.getTotalSeat() %></td>
                                <td class="py-3 px-4 font-mono text-slate-300">
                                    <%= linkedTrips %>
                                    <% if (activeBusBookings > 0) { %>
                                        <span class="block text-[11px] text-amber-300"><%= activeBusBookings %> active booking(s)</span>
                                    <% } %>
                                </td>
                                <td class="py-3 px-4"><%= d != null ? HtmlUtil.esc(d.getDriverName()) + " (" + HtmlUtil.esc(d.getDriverLicenseNum()) + ")" : "Not assigned to a trip yet" %></td>
                                <td class="py-3 px-4 text-center">
                                    <div class="inline-flex items-center gap-2">
                                        <button type="button"
                                                data-edit-trigger
                                                data-edit-target="edit-bus-dialog"
                                                data-bus-id="<%= bus.getBusId() %>"
                                                data-bus-plate="<%= HtmlUtil.esc(bus.getBusNumber()) %>"
                                                data-seat-capacity="<%= bus.getTotalSeat() %>"
                                                class="px-3 py-1.5 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs cursor-pointer">
                                            Edit
                                        </button>
                                        <% if (activeBusBookings > 0) { %>
                                            <button type="button" disabled title="Cancel or reassign active bookings before removing"
                                                    class="px-3 py-1.5 rounded-lg border border-red-500/30 text-red-300 font-semibold text-xs">
                                                Remove
                                            </button>
                                        <% } else { %>
                                            <button type="button"
                                                    data-confirm-trigger
                                                    data-kicker="Fleet Management"
                                                    data-title="Remove bus from fleet?"
                                                    data-summary="Bus <%= HtmlUtil.esc(bus.getBusNumber()) %>"
                                                    data-subtitle="Capacity: <%= bus.getTotalSeat() %> seats · <%= linkedTrips %> linked trip(s)"
                                                    data-description="Removing this coach permanently deletes the vehicle record from the fleet."
                                                    data-warning="<%= HtmlUtil.esc(busWarn) %>"
                                                    data-confirm-label="Remove Bus"
                                                    data-form-action="FleetServlet"
                                                    data-action="removeBus"
                                                    data-id-name="busId"
                                                    data-id-value="<%= bus.getBusId() %>"
                                                    class="px-3 py-1.5 rounded-lg border border-red-500/40 text-red-400 hover:text-red-300 font-semibold text-xs cursor-pointer">
                                                Remove
                                            </button>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>

                <!-- Registered Drivers Directory -->
                <div class="mt-6">
                    <h2 class="text-xs font-bold text-slate-300 uppercase tracking-wider mb-3">Registered Drivers Directory</h2>
                    <div class="grid grid-cols-1 sm:grid-cols-3 gap-3">
                        <% for (Driver drv : driverList) {
                            int drvTrips = driverTripCountMap.containsKey(drv.getDriverId()) ? driverTripCountMap.get(drv.getDriverId()) : 0;
                            int activeDrvBookings = driverActiveBookingCountMap.containsKey(drv.getDriverId()) ? driverActiveBookingCountMap.get(drv.getDriverId()) : 0;
                            String drvWarn = drvTrips > 0
                                ? "Warning: " + drvTrips + " scheduled trip(s) assigned to this driver will be deleted!"
                                : "";
                        %>
                            <div class="rounded-xl border border-white/10 bg-slate-800/60 p-4 text-xs flex flex-col justify-between gap-3">
                                <div>
                                    <p class="font-bold text-white text-sm"><%= HtmlUtil.esc(drv.getDriverName()) %></p>
                                    <p class="text-slate-300 mt-0.5"><%= HtmlUtil.esc(drv.getDriverLicenseNum()) %> &middot; <%= HtmlUtil.esc(drv.getDriverPhoneNum()) %></p>
                                    <p class="text-slate-400 mt-1">Assigned trips: <strong class="text-amber-300"><%= drvTrips %></strong><% if (activeDrvBookings > 0) { %> &middot; <span class="text-amber-300"><%= activeDrvBookings %> active booking(s)</span><% } %></p>
                                </div>
                                <div class="flex items-center gap-2 pt-2 border-t border-white/10">
                                    <button type="button"
                                            data-edit-trigger
                                            data-edit-target="edit-driver-dialog"
                                            data-driver-id="<%= drv.getDriverId() %>"
                                            data-driver-name="<%= HtmlUtil.esc(drv.getDriverName()) %>"
                                            data-license-num="<%= HtmlUtil.esc(drv.getDriverLicenseNum()) %>"
                                            data-contact-phone="<%= HtmlUtil.esc(drv.getDriverPhoneNum()) %>"
                                            class="px-2.5 py-1 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold cursor-pointer">
                                        Edit
                                    </button>
                                    <% if (activeDrvBookings > 0) { %>
                                        <button type="button" disabled title="Cancel or reassign active bookings before removing"
                                                class="px-2.5 py-1 rounded-lg border border-red-500/30 text-red-300 font-semibold">
                                            Remove
                                        </button>
                                    <% } else { %>
                                        <button type="button"
                                                data-confirm-trigger
                                                data-kicker="Driver Directory"
                                                data-title="Remove driver?"
                                                data-summary="<%= HtmlUtil.esc(drv.getDriverName()) %>"
                                                data-subtitle="License <%= HtmlUtil.esc(drv.getDriverLicenseNum()) %> · <%= drvTrips %> linked trip(s)"
                                                data-description="Removing this driver permanently deletes their record from the directory."
                                                data-warning="<%= HtmlUtil.esc(drvWarn) %>"
                                                data-confirm-label="Remove Driver"
                                                data-form-action="FleetServlet"
                                                data-action="removeDriver"
                                                data-id-name="driverId"
                                                data-id-value="<%= drv.getDriverId() %>"
                                                class="px-2.5 py-1 rounded-lg border border-red-500/40 text-red-400 hover:text-red-300 font-semibold cursor-pointer">
                                            Remove
                                        </button>
                                    <% } %>
                                </div>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>

        <footer class="text-center text-slate-400/80 text-xs sm:text-sm font-medium tracking-wide">
            &copy; 2026 EasyBus System. All rights reserved.
        </footer>
    </main>

    <!-- EDIT BUS MODAL -->
    <dialog id="edit-bus-dialog" class="record-dialog" aria-labelledby="edit-bus-title">
        <div class="flex items-start justify-between gap-4">
            <div>
                <p class="record-dialog-label">Fleet Management</p>
                <h2 id="edit-bus-title">Edit Bus Vehicle</h2>
            </div>
            <button type="button" data-close-dialog class="modal-close-btn" aria-label="Close modal">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <form action="FleetServlet" method="post" class="mt-4 space-y-4">
            <input type="hidden" name="action" value="updateBus">
            <input type="hidden" name="busId" data-edit-field="busId" value="">
            <div>
                <label for="editBusPlate" class="block text-xs font-bold text-slate-300 uppercase mb-1">Bus Plate Number</label>
                <input type="text" id="editBusPlate" name="busPlateNum" data-edit-field="busPlate" required class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white outline-none focus:border-amber-400">
            </div>
            <div>
                <label for="editSeatCap" class="block text-xs font-bold text-slate-300 uppercase mb-1">Seat Capacity</label>
                <input type="number" id="editSeatCap" name="seatCapacity" value="22" readonly class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-slate-300 outline-none cursor-not-allowed">
                <p class="text-[11px] text-slate-400 mt-1">Fixed 22-seat 2+1 VIP cabin layout.</p>
            </div>
            <div class="record-dialog-actions">
                <button type="button" data-close-dialog class="record-button text-slate-300">Cancel</button>
                <button type="submit" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm px-5 py-2.5 rounded-xl cursor-pointer">Save Bus</button>
            </div>
        </form>
    </dialog>

    <!-- EDIT DRIVER MODAL -->
    <dialog id="edit-driver-dialog" class="record-dialog" aria-labelledby="edit-driver-title">
        <div class="flex items-start justify-between gap-4">
            <div>
                <p class="record-dialog-label">Driver Directory</p>
                <h2 id="edit-driver-title">Edit Driver Profile</h2>
            </div>
            <button type="button" data-close-dialog class="modal-close-btn" aria-label="Close modal">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <form action="FleetServlet" method="post" class="mt-4 space-y-4">
            <input type="hidden" name="action" value="updateDriver">
            <input type="hidden" name="driverId" data-edit-field="driverId" value="">
            <div>
                <label for="editDriverName" class="block text-xs font-bold text-slate-300 uppercase mb-1">Driver Name</label>
                <input type="text" id="editDriverName" name="driverName" data-edit-field="driverName" required class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white outline-none focus:border-amber-400">
            </div>
            <div>
                <label for="editLicenseNum" class="block text-xs font-bold text-slate-300 uppercase mb-1">License Number</label>
                <input type="text" id="editLicenseNum" name="licenseNum" data-edit-field="licenseNum" required class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white outline-none focus:border-amber-400">
            </div>
            <div>
                <label for="editContactPhone" class="block text-xs font-bold text-slate-300 uppercase mb-1">Contact Phone</label>
                <input type="tel" id="editContactPhone" name="contactPhone" data-edit-field="contactPhone" required class="w-full px-3.5 py-2.5 text-sm rounded-xl bg-slate-800 border border-slate-600 text-white outline-none focus:border-amber-400">
            </div>
            <div class="record-dialog-actions">
                <button type="button" data-close-dialog class="record-button text-slate-300">Cancel</button>
                <button type="submit" class="bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm px-5 py-2.5 rounded-xl cursor-pointer">Save Driver</button>
            </div>
        </form>
    </dialog>

    <!-- REMOVE BUS / DRIVER CONFIRMATION MODAL -->
    <dialog id="confirm-action-dialog" class="record-dialog" aria-labelledby="confirm-dialog-title" aria-describedby="confirm-dialog-description">
        <p id="confirm-dialog-kicker" class="record-dialog-label">Fleet Management</p>
        <h2 id="confirm-dialog-title">Confirm Removal</h2>
        <div class="record-dialog-summary">
            <strong id="confirm-dialog-summary">-</strong>
            <p id="confirm-dialog-subtitle">-</p>
        </div>
        <p id="confirm-dialog-description">-</p>
        <p id="confirm-dialog-warning" class="modal-warning-box" hidden></p>

        <form id="confirm-action-form" action="FleetServlet" method="post" class="record-dialog-actions">
            <input type="hidden" id="confirm-action-input" name="action" value="">
            <input type="hidden" id="confirm-id-input" name="busId" value="">
            <input type="hidden" id="confirm-extra-input" name="" value="" disabled>
            <button type="button" data-close-dialog class="record-button text-slate-300">Cancel</button>
            <button type="submit" id="confirm-dialog-submit" class="record-button record-button-danger cursor-pointer">Remove</button>
        </form>
    </dialog>
</body>
</html>
