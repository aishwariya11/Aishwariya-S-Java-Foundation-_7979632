package com.hexaware;
class HospitalAppointment {
    int appointmentId;
    int urgency;
    int arrivalTime;
    HospitalAppointment(int id, int urgency, int arrivalTime) {
        this.appointmentId = id;
        this.urgency = urgency;
        this.arrivalTime = arrivalTime;
    }
}
public class Day1_Set3_Task2 {
    static int selectionSwaps = 0;
    static int quickSwaps = 0;
    static boolean comesFirst(HospitalAppointment a, HospitalAppointment b) {
        if (a.urgency != b.urgency) {
            return a.urgency < b.urgency;
        }
        return a.arrivalTime < b.arrivalTime;
    }
    static void display(HospitalAppointment[] arr) {
        for (HospitalAppointment a : arr) {
            System.out.println("Appointment ID: " + a.appointmentId + " Urgency: " + a.urgency + " Arrival Time: " + a.arrivalTime);
        }
    }
    static void selectionSort(HospitalAppointment[] arr) {
        for (int i = 0; i < arr.length - 1; i++) {
            int min = i;
            for (int j = i + 1; j < arr.length; j++) {
                if (comesFirst(arr[j], arr[min])) {
                    min = j;
                }
            }
            if (min != i) {
                HospitalAppointment temp = arr[i];
                arr[i] = arr[min];
                arr[min] = temp;
                selectionSwaps++;
            }
        }
    }
    static void quickSort(HospitalAppointment[] arr, int low, int high) {
        if (low < high) {
            int pivot = partition(arr, low, high);
            quickSort(arr, low, pivot - 1);
            quickSort(arr, pivot + 1, high);
        }
    }
    static int partition(HospitalAppointment[] arr, int low, int high) {
        HospitalAppointment pivot = arr[high];
        int i = low - 1;
        for (int j = low; j < high; j++) {
            if (comesFirst(arr[j], pivot)) {
                i++;
                if (i != j) {
                    HospitalAppointment temp = arr[i];
                    arr[i] = arr[j];
                    arr[j] = temp;
                    quickSwaps++;
                }
            }
        }
        if (i + 1 != high) {
            HospitalAppointment temp = arr[i + 1];
            arr[i + 1] = arr[high];
            arr[high] = temp;
            quickSwaps++;
        }
        return i + 1;
    }
    public static void main(String[] args) {
        HospitalAppointment[] appointments = {
            new HospitalAppointment(101, 3, 900),
            new HospitalAppointment(102, 1, 830),
            new HospitalAppointment(103, 2, 850),
            new HospitalAppointment(104, 1, 800),
            new HospitalAppointment(105, 3, 930),
            new HospitalAppointment(106, 2, 820),
            new HospitalAppointment(107, 1, 900),
            new HospitalAppointment(108, 2, 910),
            new HospitalAppointment(109, 3, 815),
            new HospitalAppointment(110, 1, 845)
        };
        HospitalAppointment[] selectionData = appointments.clone();
        HospitalAppointment[] quickData = appointments.clone();
        System.out.println("Selection Sort:");
        long start = System.nanoTime();
        selectionSort(selectionData);
        long selectionTime = System.nanoTime() - start;
        display(selectionData);
        System.out.println("\nQuick Sort:");
        start = System.nanoTime();
        quickSort(quickData, 0, quickData.length - 1);
        long quickTime = System.nanoTime() - start;
        display(quickData);
        System.out.println("\nPerformance Comparison:");
        System.out.println("Selection Sort Swaps: " + selectionSwaps);
        System.out.println("Quick Sort Swaps: " + quickSwaps);
        System.out.println("Selection Sort Time: " + selectionTime + " ns");
        System.out.println("Quick Sort Time: " + quickTime + " ns");
        System.out.println("\nComplexity:");
        System.out.println("Selection Sort Best: O(n^2)");
        System.out.println("Selection Sort Average: O(n^2)");
        System.out.println("Selection Sort Worst: O(n^2)");
        System.out.println("Quick Sort Best: O(n log n)");
        System.out.println("Quick Sort Average: O(n log n)");
        System.out.println("Quick Sort Worst: O(n^2)");
        System.out.println("Selection Sort Space: O(1)");
        System.out.println("Quick Sort Average Space: O(log n)");
    }
}


---OUTPUT---
Selection Sort:
Appointment ID: 104 Urgency: 1 Arrival Time: 800
Appointment ID: 102 Urgency: 1 Arrival Time: 830
Appointment ID: 110 Urgency: 1 Arrival Time: 845
Appointment ID: 107 Urgency: 1 Arrival Time: 900
Appointment ID: 106 Urgency: 2 Arrival Time: 820
Appointment ID: 103 Urgency: 2 Arrival Time: 850
Appointment ID: 108 Urgency: 2 Arrival Time: 910
Appointment ID: 109 Urgency: 3 Arrival Time: 815
Appointment ID: 101 Urgency: 3 Arrival Time: 900
Appointment ID: 105 Urgency: 3 Arrival Time: 930

Quick Sort:
Appointment ID: 104 Urgency: 1 Arrival Time: 800
Appointment ID: 102 Urgency: 1 Arrival Time: 830
Appointment ID: 110 Urgency: 1 Arrival Time: 845
Appointment ID: 107 Urgency: 1 Arrival Time: 900
Appointment ID: 106 Urgency: 2 Arrival Time: 820
Appointment ID: 103 Urgency: 2 Arrival Time: 850
Appointment ID: 108 Urgency: 2 Arrival Time: 910
Appointment ID: 109 Urgency: 3 Arrival Time: 815
Appointment ID: 101 Urgency: 3 Arrival Time: 900
Appointment ID: 105 Urgency: 3 Arrival Time: 930

Performance Comparison:
Selection Sort Swaps: 7
Quick Sort Swaps: 11
Selection Sort Time: 15500 ns
Quick Sort Time: 35400 ns

Complexity:
Selection Sort Best: O(n^2)
Selection Sort Average: O(n^2)
Selection Sort Worst: O(n^2)
Quick Sort Best: O(n log n)
Quick Sort Average: O(n log n)
Quick Sort Worst: O(n^2)
Selection Sort Space: O(1)
Quick Sort Average Space: O(log n)

---EXPLANATION---
1. HospitalAppointment Class: Stores appointment ID, urgency level and arrival time.
2. comesFirst(): Compares appointments based on urgency first and arrival time next.
3. Selection Sort: Finds the highest-priority appointment and swaps it into the correct position.
4. Quick Sort: Uses a pivot to divide appointments and sorts them recursively.
5. Performance Comparison: Compares swaps and execution time of both sorting algorithms, along with their time and space complexity.
