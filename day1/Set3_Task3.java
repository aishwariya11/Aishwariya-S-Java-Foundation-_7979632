package com.hexaware;

import java.util.HashSet;

class Booking {
    int appointmentId;
    int patientId;
    String slot;

    Booking(int appointmentId, int patientId, String slot) {
        this.appointmentId = appointmentId;
        this.patientId = patientId;
        this.slot = slot;
    }
}

public class Day1_Set3_Task3 {

    public static void main(String[] args) {
        Booking[] bookings = {
            new Booking(101, 201, "09:00"),
            new Booking(102, 202, "09:30"),
            new Booking(103, 201, "09:00"),
            new Booking(104, 203, "10:00"),
            new Booking(105, 204, "10:30"),
            new Booking(106, 202, "09:30"),
            new Booking(107, 205, "11:00"),
            new Booking(108, 206, "11:30"),
            new Booking(109, 207, "12:00"),
            new Booking(110, 208, "12:30")
        };

        HashSet<String> bookedSlots = new HashSet<>();

        System.out.println("Double Booking Detection:");

        for (Booking b : bookings) {
            String key = b.patientId + "_" + b.slot;
            if (bookedSlots.contains(key)) {
                System.out.println("Double Booking Found:\nAppointment ID: " + b.appointmentId + "\nPatient ID: " + b.patientId + "\nSlot: " + b.slot);
            } else {
                bookedSlots.add(key);
            }
        }

        System.out.println("\nComplexity:\nAverage Search and Insert: O(1)\nTotal Time: O(n) average\nSpace Complexity: O(n)\n\nData Structure: HashSet\nReason: Fast duplicate detection.");
    }
}

---OUTPUT---
Double Booking Detection:
Double Booking Found:
Appointment ID: 103
Patient ID: 201
Slot: 09:00
Double Booking Found:
Appointment ID: 106
Patient ID: 202
Slot: 09:30

Complexity:
Average Search and Insert: O(1)
Total Time: O(n) average
Space Complexity: O(n)

Data Structure: HashSet
Reason: Fast duplicate detection.

EXPLANATION
1. Booking Class: Stores appointment ID, patient ID and booking time slot.
2. HashSet: Stores unique combinations of patient ID and time slot.
3. Duplicate Detection: Checks whether the same patient has already booked the same time slot using contains().
4. Add Booking: If the combination is new, add() stores it in the HashSet.
5. Complexity: Average Search and Insert – O(1), Total Time – O(n), Space – O(n).
