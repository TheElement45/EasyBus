package com.easybus.model;

public class Booking {
    private int bookingId;
    private String bookingDate;
    private String bookingStatus;
    private double bookingTotalAmount;
    private int passengerId;
    private int tripId;
    private String seatNumber = "1C";
    private String passengerName;
    private String busNumber;
    private String routeSummary;
    private String tripDate;
    private String departureTime;
    private String arrivalTime;
    private String paymentMethod = "FPX Online Banking";
    private String passengerEmail;
    private String passengerPhone;

    public Booking() {
    }

    public Booking(int bookingId, String bookingDate, String bookingStatus,
                   double bookingTotalAmount, int passengerId, int tripId) {
        this.bookingId = bookingId;
        this.bookingDate = bookingDate;
        this.bookingStatus = bookingStatus;
        this.bookingTotalAmount = bookingTotalAmount;
        this.passengerId = passengerId;
        this.tripId = tripId;
    }

    public Booking(int bookingId, String bookingDate, String bookingStatus,
                   double bookingTotalAmount, int passengerId, int tripId,
                   String seatNumber, String passengerName, String busNumber, String routeSummary) {
        this(bookingId, bookingDate, bookingStatus, bookingTotalAmount, passengerId, tripId);
        this.seatNumber = seatNumber;
        this.passengerName = passengerName;
        this.busNumber = busNumber;
        this.routeSummary = routeSummary;
    }

    public int getBookingId() {
        return bookingId;
    }

    public void setBookingId(int bookingId) {
        this.bookingId = bookingId;
    }

    public String getBookingDate() {
        return bookingDate;
    }

    public void setBookingDate(String bookingDate) {
        this.bookingDate = bookingDate;
    }

    public String getBookingStatus() {
        return bookingStatus;
    }

    public void setBookingStatus(String bookingStatus) {
        this.bookingStatus = bookingStatus;
    }

    public double getBookingTotalAmount() {
        return bookingTotalAmount;
    }

    public void setBookingTotalAmount(double bookingTotalAmount) {
        this.bookingTotalAmount = bookingTotalAmount;
    }

    public int getPassengerId() {
        return passengerId;
    }

    public void setPassengerId(int passengerId) {
        this.passengerId = passengerId;
    }

    public int getTripId() {
        return tripId;
    }

    public void setTripId(int tripId) {
        this.tripId = tripId;
    }

    public String getSeatNumber() {
        return seatNumber;
    }

    public void setSeatNumber(String seatNumber) {
        this.seatNumber = seatNumber;
    }

    public String getPassengerName() {
        return passengerName;
    }

    public void setPassengerName(String passengerName) {
        this.passengerName = passengerName;
    }

    public String getBusNumber() {
        return busNumber;
    }

    public void setBusNumber(String busNumber) {
        this.busNumber = busNumber;
    }

    public String getRouteSummary() {
        return routeSummary;
    }

    public void setRouteSummary(String routeSummary) {
        this.routeSummary = routeSummary;
    }

    public String getTripDate() {
        return tripDate;
    }

    public void setTripDate(String tripDate) {
        this.tripDate = tripDate;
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

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public String getPassengerEmail() {
        return passengerEmail;
    }

    public void setPassengerEmail(String passengerEmail) {
        this.passengerEmail = passengerEmail;
    }

    public String getPassengerPhone() {
        return passengerPhone;
    }

    public void setPassengerPhone(String passengerPhone) {
        this.passengerPhone = passengerPhone;
    }

    @Override
    public String toString() {
        return "Booking [bookingId=" + bookingId
                + ", bookingDate=" + bookingDate
                + ", bookingStatus=" + bookingStatus
                + ", bookingTotalAmount=RM" + String.format("%.2f", bookingTotalAmount)
                + ", passengerId=" + passengerId
                + ", tripId=" + tripId + "]";
    }
}
