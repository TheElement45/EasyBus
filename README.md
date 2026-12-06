# EasyBus - Online Bus Reservation System

Group project for the **EasyBus** bus schedule and reservation system, compatible with **Eclipse IDE 2022-12 (4.26.0)** (`JavaSE-17`), **Apache Tomcat 9** (`javax.servlet.*`), and **XAMPP / MySQL**.

Note that this project is for CSC584 Coursework. So it uses straightforward **JSP + Servlets + JDBC** directly without extra layers (no DAO/frameworks).

## Project Structure

```text
Group Project/
├── WebContent/                # Tomcat 9 Web Root (JSP pages, assets, WEB-INF/web.xml)
│   ├── assets/                # Stylesheets, JS, and images
│   ├── WEB-INF/
│   │   ├── lib/               # Place mysql-connector-j-*.jar here for Tomcat runtime
│   │   └── web.xml            # Servlet 4.0 deployment descriptor
│   └── *.jsp                  # Passenger & Admin JSP views connected to Servlets
├── frontend/                  # Static HTML/CSS previews (also wired to servlet endpoints)
├── lib/
│   └── servlet-api.jar        # Compile-time Tomcat 9 Servlet API jar for Eclipse / javac
├── sql/
│   └── easybus_db.sql         # MySQL / phpMyAdmin schema & sample data (8 ERD tables)
└── src/
    └── com/easybus/
        ├── Main.java          # Entry point to test ERD entity models & DB connection
        ├── model/             # 8 ERD entity classes (Admin, Booking, Bus, Driver, Passenger, Route, Seat, Trip)
        ├── servlet/           # 4 Servlets (PassengerServlet, ScheduleServlet, BookingServlet, FleetServlet)
        └── util/
            ├── DBConnection.java  # JDBC helper for XAMPP MySQL
            ├── HtmlUtil.java      # HTML escaping and time formatting helpers
            └── PasswordUtil.java  # SHA-256 password hashing and verification helper
```

## Database Setup (XAMPP / MySQL)

1. Start **Apache** and **MySQL** in XAMPP.
2. Open `http://localhost/phpmyadmin` and import `sql/easybus_db.sql`.
3. Add `mysql-connector-j-*.jar` to:
   - `WebContent/WEB-INF/lib/` (so Apache Tomcat loads the MySQL driver at runtime)
   - **Project Properties** -> **Java Build Path** -> **Libraries** -> **Classpath** -> **Add External JARs...** (if running `Main.java` directly).

## Setup & Run in Eclipse IDE 2022-12 (Apache Tomcat 9)

1. Clone this repository:
   ```bash
   git clone <REPO_URL>
   ```
2. Open **Eclipse IDE** -> **File** -> **Import...** -> **General** -> **Existing Projects into Workspace** -> select the cloned folder -> **Finish**.
3. Configure **Apache Tomcat v9.0** in Eclipse (**Servers** view -> **New Server** -> **Apache** -> **Tomcat v9.0 Server**).
4. Convert/configure as a Web Project if needed (or set Deployment Assembly to map `WebContent` -> `/` and `src` -> `WEB-INF/classes`), then **Right-click Project** -> **Run As** -> **Run on Server** -> **Tomcat v9.0**.
5. Open `http://localhost:8080/EasyBus/` (or your project context path) in your browser:
   - Passenger Home: `index.jsp`
   - Passenger Schedules: `ScheduleServlet?view=passenger`
   - My Bookings: `BookingServlet?view=myBookings`
   - Account Settings: `PassengerServlet`
   - Admin Schedule Management: `ScheduleServlet`
   - Admin Booking Management: `BookingServlet?view=manage`
   - Fleet Registration: `FleetServlet`
   - Financial Summary: `BookingServlet?view=financial`

## Static Preview & Console Check

- To test models and JDBC connection from the console: run `src/com/easybus/Main.java` via **Right-click** -> **Run As** -> **Java Application**.
- To view static HTML screens without Tomcat: open `frontend/index.html` in a browser (see [the frontend guide](frontend/README.md)).
