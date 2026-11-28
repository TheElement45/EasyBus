package com.easybus.model;

public class Trip {
    private int tripId;
    private String departureTime;
    private String arrivalTime;
    private double fare;
    private String date;
    private int busId;
    private int routeId;
    private int driverId;
    private String tripStatus = "Available";
    private String busNumber;
    private String departureCity;
    private String arrivalCity;
    private String driverName;
    private int totalSeat = 22;
    private int bookedSeatCount;
    private int availableSeatCount = 22;
    private String estimateTime;
    private String driverPhone;

    public Trip() {
    }

    public Trip(int tripId, String departureTime, String arrivalTime, double fare,
                String date, int busId, int routeId, int driverId) {
        this.tripId = tripId;
        this.departureTime = departureTime;
        this.arrivalTime = arrivalTime;
        this.fare = fare;
        this.date = date;
        this.busId = busId;
        this.routeId = routeId;
        this.driverId = driverId;
    }

    public Trip(int tripId, String departureTime, String arrivalTime, double fare,
                String date, int busId, int routeId, int driverId,
                String tripStatus, String busNumber, String departureCity,
                String arrivalCity, String driverName) {
        this(tripId, departureTime, arrivalTime, fare, date, busId, routeId, driverId);
        this.tripStatus = tripStatus;
        this.busNumber = busNumber;
        this.departureCity = departureCity;
        this.arrivalCity = arrivalCity;
        this.driverName = driverName;
    }

    public int getTripId() {
        return tripId;
    }

    public void setTripId(int tripId) {
        this.tripId = tripId;
    }

    public String getDepartureTime() {
        return departureTime;
    }

    public void setDepartureTime(String departureTime) {
        this.departureTime = departureTime;
    }

    public String getArrivalTime() {
        return arrivalTime;
    }

    public void setArrivalTime(String arrivalTime) {
        this.arrivalTime = arrivalTime;
    }

    public double getFare() {
        return fare;
    }

    public void setFare(double fare) {
        this.fare = fare;
    }

    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }

    public int getBusId() {
        return busId;
    }

    public void setBusId(int busId) {
        this.busId = busId;
    }

    public int getRouteId() {
        return routeId;
    }

    public void setRouteId(int routeId) {
        this.routeId = routeId;
    }

    public int getDriverId() {
        return driverId;
    }

    public void setDriverId(int driverId) {
        this.driverId = driverId;
    }

    public String getTripStatus() {
        return tripStatus;
    }

    public void setTripStatus(String tripStatus) {
        this.tripStatus = tripStatus;
    }

    public String getBusNumber() {
        return busNumber;
    }

    public void setBusNumber(String busNumber) {
        this.busNumber = busNumber;
    }

    public String getDepartureCity() {
        return departureCity;
    }

    public void setDepartureCity(String departureCity) {
        this.departureCity = departureCity;
    }

    public String getArrivalCity() {
        return arrivalCity;
    }

    public void setArrivalCity(String arrivalCity) {
        this.arrivalCity = arrivalCity;
    }

    public String getDriverName() {
        return driverName;
    }

    public void setDriverName(String driverName) {
        this.driverName = driverName;
    }

    public int getTotalSeat() {
        return totalSeat;
    }

    public void setTotalSeat(int totalSeat) {
        this.totalSeat = totalSeat;
    }

    public int getBookedSeatCount() {
        return bookedSeatCount;
    }

    public void setBookedSeatCount(int bookedSeatCount) {
        this.bookedSeatCount = bookedSeatCount;
    }

    public int getAvailableSeatCount() {
        return availableSeatCount;
    }

    public void setAvailableSeatCount(int availableSeatCount) {
        this.availableSeatCount = availableSeatCount;
    }

    public String getEstimateTime() {
        return estimateTime;
    }

    public void setEstimateTime(String estimateTime) {
        this.estimateTime = estimateTime;
    }

    public String getDriverPhone() {
        return driverPhone;
    }

    public void setDriverPhone(String driverPhone) {
        this.driverPhone = driverPhone;
    }

    @Override
    public String toString() {
        return "Trip [tripId=" + tripId
                + ", departureTime=" + departureTime
                + ", arrivalTime=" + arrivalTime
                + ", fare=RM" + String.format("%.2f", fare)
                + ", date=" + date
                + ", busId=" + busId
                + ", routeId=" + routeId
                + ", driverId=" + driverId + "]";
    }
}
