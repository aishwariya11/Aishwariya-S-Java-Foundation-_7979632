package com.hexaware;
public class Day1_Set2_Task5 {
    static int[] findMinMax(int[] arr, int low, int high) {
        int[] result = new int[2];
        if (low == high) {
            result[0] = arr[low];
            result[1] = arr[low];
            return result;
        }
        if (high == low + 1) {
            if (arr[low] < arr[high]) {
                result[0] = arr[low];
                result[1] = arr[high];
            } else {
                result[0] = arr[high];
                result[1] = arr[low];
            }
            return result;
        }
        int mid = (low + high) / 2;
        int[] left = findMinMax(arr, low, mid);
        int[] right = findMinMax(arr, mid + 1, high);
        result[0] = Math.min(left[0], right[0]);
        result[1] = Math.max(left[1], right[1]);
        return result;
    }
    public static void main(String[] args) {
        int[] amounts = {
            2500, 1500, 3200, 800, 4500,
            1200, 2800, 900, 1500, 5000
        };
        int min = amounts[0];
        int max = amounts[0];
        System.out.println("Brute Force Approach:");
        for (int i = 1; i < amounts.length; i++) {
            if (amounts[i] < min) {
                min = amounts[i];
            }
            if (amounts[i] > max) {
                max = amounts[i];
            }
        }
        System.out.println("Lowest Amount: " + min);
        System.out.println("Highest Amount: " + max);
        System.out.println("\nDivide and Conquer:");
        int[] result = findMinMax(
                amounts, 0, amounts.length - 1);
        System.out.println("Lowest Amount: " + result[0]);
        System.out.println("Highest Amount: " + result[1]);
        System.out.println("\nComplexity:");
        System.out.println("Brute Force Time: O(n)");
        System.out.println("Divide and Conquer Time: O(n)");
        System.out.println("Divide and Conquer Space: O(log n)");
        System.out.println("Brute Force Space: O(1)");
    }
}

---OUTPUT---
Brute Force Approach:
Lowest Amount: 800
Highest Amount: 5000

Divide and Conquer:
Lowest Amount: 800
Highest Amount: 5000

Complexity:
Brute Force Time: O(n)
Divide and Conquer Time: O(n)
Divide and Conquer Space: O(log n)
Brute Force Space: O(1)

----EXPLANATION---
1. Brute Force: Checks each array element to find the lowest and highest amounts.
2. Divide and Conquer: Divides the array into smaller parts and finds minimum and maximum separately.
3. Recursion: Calls findMinMax() repeatedly to process smaller arrays.
4. Math.min() & Math.max(): Compare results and find the final minimum and maximum.
5. Complexity: Brute Force – O(n), Divide and Conquer – O(n), Space – O(log n).
