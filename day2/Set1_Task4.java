
package com.hexaware;
class Day2_Set1_Task4 {
    public static void main(String[] args) {
        int requests[] = {
            120, 150, 130, 110, 100, 140,
            200, 250, 300, 280, 260, 240,
            220, 210, 230, 300, 500, 1200,
            1350, 1400, 900, 600, 300, 180
        };
        int windowSum = 0;
        for (int i = 0; i < 3; i++) {
            windowSum += requests[i];
        }
        int maxSum = windowSum;
        int startHour = 0;
        for (int i = 3; i < requests.length; i++) {
            windowSum = windowSum - requests[i - 3] + requests[i];
            if (windowSum > maxSum) {
                maxSum = windowSum;
                startHour = i - 2;
            }
        }
        System.out.println("Busiest 3-Hour Window:");
        System.out.println("Start Time: " + startHour + ":00");
        System.out.println("End Time: " + (startHour + 3) + ":00");
        System.out.println("Total Requests: " + maxSum);
    }
}

----OUTPUT---
Busiest 3-Hour Window:
Start Time: 17:00
End Time: 20:00
Total Requests: 3950

EXPLANATION
1. The requests[] array stores the number of requests received every hour.
2. The first for loop calculates the total requests for the first 3-hour window.
3. maxSum stores the highest request total, and startHour stores its starting hour.
4. The sliding window removes the previous hour's value and adds the next hour's value instead of recalculating the entire sum.
5. If the new window has a higher total, the program updates maxSum and startHour.
