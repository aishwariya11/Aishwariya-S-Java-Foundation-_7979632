
package com.hexaware;
class Day2_Set2_Task4 {
    public static void main(String[] args) {
        int claims[] = {
            120, 130, 150, 90, 110, 125,
            140, 80, 160, 170, 180, 190
        };
        if (claims.length == 0) {
            System.out.println("No Claim Data Available");
            return;
        }
        int left = 0;
        int maxLength = 0;
        int startDay = 0;
        for (int right = 0; right < claims.length; right++) {
            if (claims[right] <= 100) {
                left = right + 1;
            }
            int length = right - left + 1;
            if (length > maxLength) {
                maxLength = length;
                startDay = left;
            }
        }
        System.out.println("Longest Consecutive Claim Period:");
        System.out.println("Number of Days: " + maxLength);
        System.out.println("Starting Day: " + (startDay + 1));
        System.out.println("Ending Day: " + (startDay + maxLength));
        System.out.println("All Days Exceeded 100 Claims");
    }
}
---OUTPUT---
Longest Consecutive Claim Period:
Number of Days: 4
Starting Day: 9
Ending Day: 12
All Days Exceeded 100 Claims
    
EXPLANATION
1. The claims[] array stores the number of insurance claims received each day.
2. The program checks whether the array is empty; if empty, it displays a message and stops.
3. left represents the starting position, and right moves through the array.
4. If the current day's claims are 100 or less, left moves to the next day to start a new consecutive period.
5. The program calculates the consecutive period length and updates maxLength and startDay whenever a longer period is found.
