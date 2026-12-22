
package com.hexaware;
class Day2_Set1_Task5 {
    public static void main(String[] args) {
        int values[] = {10, 20, 30, 40, 50, 60, 70, 80, 90};
        int giftCardValue = 100;
        int left = 0;
        int right = values.length - 1;
        boolean found = false;
        System.out.println("Gift Card Value: " + giftCardValue);
        System.out.println("Matching Pairs:");
        while (left < right) {
            int sum = values[left] + values[right];
            if (sum == giftCardValue) {
                System.out.println(values[left] + " + " +
                    values[right] + " = " + sum);
                found = true;
                left++;
                right--;
            } else if (sum < giftCardValue) {
                left++;
            } else {
                right--;
            }
        }
        if (!found) {
            System.out.println("No Matching Pairs Found");
        }
    }
}

---OUTPUT---
Gift Card Value: 100
Matching Pairs:
10 + 90 = 100
20 + 80 = 100
30 + 70 = 100
40 + 60 = 100
EXPLANATION
1. The values[] array stores gift card values in sorted ascending order.
2. left starts from the first element, and right starts from the last element.
3. The while loop calculates the sum of the two selected values.
4. If the sum equals 100, the pair is printed; if it is smaller, left moves forward, otherwise right moves backward.
5. The loop continues until both pointers meet, finding all matching pairs.
