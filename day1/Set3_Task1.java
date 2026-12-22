package com.hexaware;
public class Day1_Set3_Task1 {
    static class Patient {
        int patientId;
        String name;
        Patient(int patientId, String name) {
            this.patientId = patientId;
            this.name = name;
        }
    }
    static int linearSearch(Patient[] patients, int target) {
        int comparisons = 0;
        for (int i = 0; i < patients.length; i++) {
            comparisons++;
            if (patients[i].patientId == target) {
                return comparisons;
            }
        }
        return comparisons;
    }
    static int binarySearch(Patient[] patients, int target) {
        int low = 0;
        int high = patients.length - 1;
        int comparisons = 0;
        while (low <= high) {
            int mid = (low + high) / 2;
            comparisons++;
            if (patients[mid].patientId == target) {
                return comparisons;
            } else if (patients[mid].patientId < target) {
                low = mid + 1;
            } else {
                high = mid - 1;
            }
        }
        return comparisons;
    }
    public static void main(String[] args) {
        Patient[] patients = {
            new Patient(101, "Arun"),
            new Patient(102, "Bala"),
            new Patient(103, "Charan"),
            new Patient(104, "Deepa"),
            new Patient(105, "Ezhil"),
            new Patient(106, "Farhan"),
            new Patient(107, "Gokul"),
            new Patient(108, "Hari"),
            new Patient(109, "Indhu"),
            new Patient(110, "Jeeva")
        };
        int lookups = 1000;
        int linearTotal = 0;
        int binaryTotal = 0;
        long start = System.nanoTime();
        for (int i = 0; i < lookups; i++) {
            int target = 101 + (i % 10);
            linearTotal += linearSearch(patients, target);
        }
        long linearTime = System.nanoTime() - start;
        start = System.nanoTime();
        for (int i = 0; i < lookups; i++) {
            int target = 101 + (i % 10);
            binaryTotal += binarySearch(patients, target);
        }
        long binaryTime = System.nanoTime() - start;
        System.out.println("Total Patient Records: " + patients.length);
        System.out.println("Total Lookups: " + lookups);
        System.out.println("\nLinear Search:");
        System.out.println("Total Comparisons: " + linearTotal);
        System.out.println("Average Comparisons: "+ (double) linearTotal / lookups);
        System.out.println("Execution Time: "+ linearTime + " ns");
        System.out.println("\nBinary Search:");
        System.out.println("Total Comparisons: " + binaryTotal);
        System.out.println("Average Comparisons: "+ (double) binaryTotal / lookups);
        System.out.println("Execution Time: "+ binaryTime + " ns");
        System.out.println("\nComplexity:");
        System.out.println("Linear Search: O(n)");
        System.out.println("Binary Search: O(log n)");
        System.out.println("Space Complexity: O(1)");
        System.out.println("\nConclusion:");
        System.out.println("Binary Search requires fewer comparisons "+ "for sorted records.");
    }
}

----OUTPUT---
Total Patient Records: 10
Total Lookups: 1000

Linear Search:
Total Comparisons: 5500
Average Comparisons: 5.5
Execution Time: 450200 ns

Binary Search:
Total Comparisons: 2900
Average Comparisons: 2.9
Execution Time: 406600 ns

Complexity:
Linear Search: O(n)
Binary Search: O(log n)
Space Complexity: O(1)

Conclusion:
Binary Search requires fewer comparisons for sorted records.

----EXPLANATION---
1. Patient Class: Stores patient ID and name for each patient record.
2. Linear Search: Checks patient IDs one by one until the target is found.
3. Binary Search: Divides the sorted patient records into halves to find the target faster.
4. Performance Analysis: Performs 1000 lookups and calculates total comparisons, average comparisons and execution time.
5. Conclusion: Binary Search requires fewer comparisons (2.9) than Linear Search (5.5) for sorted records.
