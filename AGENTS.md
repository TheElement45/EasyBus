# AGENTS.md — EasyBus (CSC584 Group Project)

## 1. Project Overview & CSC584 Coursework Rules
**EasyBus** is an online bus schedule and seat reservation web application built as a group project for **CSC584 — Enterprise Programming**.

- **Stack:** **Java 17** (`JavaSE-17`), **Apache Tomcat v9.0** (`javax.servlet.*`, Servlet 4.0 — **never** use `jakarta.servlet.*`), **JSP + Servlets + JDBC**, **MySQL (XAMPP)** (`easybus_db`), **Eclipse IDE 2022-12 (4.26.0)**.
- **Direct Architecture (Coursework Constraint):** Uses **JSP + Servlets + JDBC** directly. Do **not** introduce frameworks or extra abstraction layers (no Spring, Hibernate/JPA, DAO layer, Maven/Gradle, JSTL taglibs, or Node/npm build tools).
- **Group Project & Git Hygiene:**
  - Keep `.project`, `.classpath`, and `.settings/` intact and portable for Eclipse teammates.
  - Never commit `bin/`, `*.class`, `*.war`, `.vscode/`, `.idea/`, or local-only JARs unless explicitly requested.
  - Keep edits focused and minimal to avoid merge conflicts across teammates' branches.

---

## 2. Repository Structure
- `src/com/easybus/model/` — 8 ERD entity POJOs: `Admin`, `Booking`, `Bus`, `Driver`, `Passenger`, `Route`, `Seat`, `Trip` (`Trip` and `Booking` also hold joined display fields for JSP views).
- `src/com/easybus/servlet/` — 4 `@WebServlet` controllers: `PassengerServlet`, `ScheduleServlet`, `BookingServlet`, `FleetServlet`.
- `src/com/easybus/util/` — Shared utilities:
  - `DBConnection`: JDBC connection to `jdbc:mysql://localhost:3306/easybus_db` (`user="root"`, `password=""`).
  - `HtmlUtil`: `esc(String)` for HTML/attribute XSS escaping; `formatTime(String)` for `HH:mm:ss` → 12-hour `hh:mm AM/PM`.
  - `PasswordUtil`: SHA-256 hex `hash(String)` and `matches(raw, stored)` (with legacy plaintext fallback).
- `src/com/easybus/Main.java` — Console smoke test instantiating all 8 models and checking MySQL connectivity.
- `WebContent/` — **Live Tomcat 9 web root** (`*.jsp`, `includes/passenger-nav.jsp`, `includes/admin-nav.jsp`, `assets/css/easybus.css`, `assets/js/record-action.js`, `assets/images/`, `WEB-INF/web.xml`, `WEB-INF/lib/` for runtime `mysql-connector-j-*.jar`).
- `frontend/` — Static HTML/CSS/JS preview screens requiring no Tomcat/MySQL. **Live changes go in `WebContent/` and `src/`**; only edit `frontend/` when explicitly asked.
- `sql/easybus_db.sql` — Authoritative MySQL schema (8 tables: `passenger`, `driver`, `bus`, `seat`, `route`, `trip`, `booking`, `admin`) and seed data (demo passenger: `ali@example.com` / `pass123`; demo admins: `admin` / `admin123`, `staff` / `staff123`).
- `lib/servlet-api.jar` — Minimal compile-time `javax.servlet` stub containing only `Servlet`, `GenericServlet`, `HttpServlet`, `HttpServletRequest`, `HttpServletResponse`, `HttpSession`, `RequestDispatcher`, `ServletConfig`, `ServletException`, `ServletRequest`, `ServletResponse`, and `@WebServlet`. Do not import other `javax.servlet.*` classes (e.g., `Filter`, `Cookie`, `Part`) unless a full Tomcat 9 jar is provided.

---

## 3. Servlet Endpoints & Routing Map
| Servlet | `doGet` (`view` / `action`) → JSP | `doPost` (`action`) |
| --- | --- | --- |
| `/PassengerServlet` | Default (auth required) → `account-settings.jsp`<br>`action=logout` (`&from=admin`) → redirect | `register`, `login`, `adminLogin`, `updateProfile` |
| `/ScheduleServlet` | `view=passenger` → `schedules.jsp`<br>`view=tracking` → `tracking.jsp`<br>`view=add` (admin) → `add-schedule.jsp`<br>`view=edit` (admin) → `edit-schedule.jsp`<br>Default (admin) → `schedule-list.jsp` | `add`, `update`, `delete` |
| `/BookingServlet` | `view=seats` → `seat-selection.jsp`<br>`view=myBookings` (passenger) → `my-bookings.jsp`<br>`view=financial` (admin) → `financial-dashboard.jsp`<br>Default / `view=manage` (admin) → `booking-management.jsp` | `bookSeat`, `updateStatus`, `bulkTripStatus`, `cancel` |
| `/FleetServlet` | Default (admin) → `fleet-registration.jsp` | `addBus`, `updateBus`, `removeBus` (`remove`), `addDriver`, `updateDriver`, `removeDriver` |

---

## 4. Coding Conventions, Security & Domain Rules
- **Authentication & Sessions:**
  - Passenger sessions store `loggedPassenger` (`Passenger`) and `returnUrl`; admin sessions store `loggedAdmin` (`Admin`) and `adminReturnUrl`.
  - Passenger and admin sessions are mutually exclusive (logging into one clears/invalidates the other).
  - Every admin GET/POST handler must check `session.getAttribute("loggedAdmin") == null`.
  - Validate redirect targets (`returnUrl` / `adminReturnUrl`) to allow relative URLs only (reject `http://`, `https://`, `//`, `\`, `\r`, `\n`).
- **JDBC, Encoding & Output Safety:**
  - Always use `PreparedStatement` with `?` placeholders and try-with-resources for `Connection`, `PreparedStatement`, and `ResultSet`.
  - Call `request.setCharacterEncoding("UTF-8")` in `doPost` and follow Post/Redirect/Get (PRG) after database writes.
  - Escape all dynamic values in JSPs with `HtmlUtil.esc(...)`.
  - Hash and verify passwords exclusively via `PasswordUtil`.
- **Offline DB Fallback:**
  - `doGet` handlers catch `SQLException`, set `request.setAttribute("dbWarning", ...)`, and populate sample fallback data so JSP views still render when MySQL is unavailable. Preserve this pattern when adding or modifying GET views.
- **Domain Invariants:**
  - **22-seat VIP coach layout:** rows 1–6 have `A, B, C` (2+1 layout) and row 7 has `7A, 7B, 7C, 7D`.
  - Trip seat occupancy is derived from `booking` rows where `Booking_Status <> 'Cancelled'`; keep `seat.Seat_Status` (`Available` / `Booked`) and `trip.Trip_Status` (`Available`, `Full`, `Delayed`, `Cancelled`) synchronized.
  - Valid booking statuses: `Pending`, `Confirmed`, `Completed`, `Cancelled`. `"Cash on Board"` creates `Pending` bookings; online payment methods create `Confirmed` bookings.
  - Referential/schedule integrity: block deleting trips, buses, or drivers that have active non-cancelled bookings; prevent overlapping bus or driver assignments on the same date (`checkScheduleConflict`); block booking past-date or non-`Available` trips.
  - Update `sql/easybus_db.sql` whenever schema columns, tables, or constraints change.

---

## 5. JSP, CSS & JS Conventions
- **JSP Structure:** Views use standard Java scriptlets (`<% %>`, `<%= %>`) and shared nav includes: `WebContent/includes/passenger-nav.jsp` (uses `activeNav`) and `WebContent/includes/admin-nav.jsp` (uses `activeAdminNav`, `adminSubtitle`, `adminNavStyle`). Data-backed JSPs redirect to their backing servlet if expected request attributes are missing.
- **Critical CSS Rule:** `WebContent/assets/css/easybus.css` contains a **precompiled, minified subset of Tailwind CSS v3.4.17 on line 1**, followed by custom CSS rules. There is **no** Tailwind build step or CDN. Before using any Tailwind utility class in a JSP, verify it exists in `easybus.css`; otherwise, add explicit custom CSS below line 1.
- **Modals & Actions:** Interactive confirmation, auth, detail/e-ticket, and edit dialogs use native `<dialog class="record-dialog">` elements wired in `WebContent/assets/js/record-action.js` via `data-open-auth`, `data-confirm-trigger`, `data-detail-trigger`, `data-edit-trigger`, `data-close-dialog`, and `data-print-trigger`.

---

## 6. Build & Verification Commands (Windows / PowerShell)
Compile all Java sources into `bin/` (use `-encoding UTF-8` because sources contain Unicode literals such as `→`):
```powershell
New-Item -ItemType Directory -Force bin | Out-Null
$sources = Get-ChildItem -Recurse -Filter *.java src | ForEach-Object { $_.FullName }
javac -encoding UTF-8 -cp "lib\servlet-api.jar" -d bin $sources
```

Run the console model & DB connectivity smoke test (requires `mysql-connector-j-*.jar` in `WebContent\WEB-INF\lib\` if testing live MySQL):
```powershell
java -cp "bin;WebContent\WEB-INF\lib\*" com.easybus.Main
```

> **Runtime Note:** Deploying on Apache Tomcat 9 requires placing `mysql-connector-j-*.jar` in `WebContent/WEB-INF/lib/` (and starting XAMPP MySQL with `sql/easybus_db.sql` imported).
