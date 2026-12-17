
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
