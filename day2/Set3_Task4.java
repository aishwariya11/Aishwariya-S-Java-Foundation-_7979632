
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

EXPLANATION
1. The parcels[] array stores the number of parcels processed every hour.
2. The program first checks whether at least 4 hours of data are available.
3. The first for loop calculates the total parcels for the initial 4-hour window.
4. The Sliding Window technique removes the previous value and adds the next value to calculate each new 4-hour total.
5. If a higher total is found, maxSum and start are updated, and the program calculates the highest average using maxSum / 4.0.
