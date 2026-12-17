
package com.hexaware;
class Day2_Set3_Task4 {
    public static void main(String[] args) {
        int parcels[] = {
            20, 30, 40, 50, 100, 120,
            140, 160, 60, 70, 80, 90
        };
        if (parcels.length < 4) {
            System.out.println("Not Enough Data");
            return;
        }
        int sum = 0;
        for (int i = 0; i < 4; i++) {
            sum += parcels[i];
        }
        int maxSum = sum;
        int start = 0;
        for (int i = 4; i < parcels.length; i++) {
            sum = sum - parcels[i - 4] + parcels[i];
            if (sum > maxSum) {
                maxSum = sum;
                start = i - 3;
            }
        }
        double average = maxSum / 4.0;
        System.out.println("Highest 4-Hour Window:");
        System.out.println("Starting Hour: " + (start + 1));
        System.out.println("Ending Hour: " + (start + 4));
        System.out.println("Total Parcels: " + maxSum);
        System.out.println("Highest Average: " + average);
    }
}
---OUTPUT---
Highest 4-Hour Window:
Starting Hour: 5
Ending Hour: 8
Total Parcels: 520
Highest Average: 130.0
