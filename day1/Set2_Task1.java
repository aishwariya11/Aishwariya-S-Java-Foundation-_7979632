package com.hexaware;
public class Day1_Set2_Task1 {
    public static int binarySearch(int[] ids, int target) {
        int low = 0;
        int high = ids.length - 1;
        int count = 0;
        while (low <= high) {
            int mid = (low + high) / 2;
            count++;
            if (ids[mid] == target) {
                return count;
            } else if (ids[mid] < target) {
                low = mid + 1;
            } else {
                high = mid - 1;
            }
        }
        return count;
    }
    public static int linearSearch(int[] ids, int target) {
        int count = 0;
        for (int i = 0; i < ids.length; i++) {
            count++;
            if (ids[i] == target) {
                return count;
            }
        }
        return count;
    }
    public static void main(String[] args) {
        int[] ids = new int[100000];
        for (int i = 0; i < ids.length; i++) {
            ids[i] = i + 1;
        }
        int target = 50000;
        System.out.println("Binary Search:");
        System.out.println("Target ID: " + target);
        System.out.println("Comparisons: " + binarySearch(ids, target));
        System.out.println("\nLinear Search:");
        System.out.println("Target ID: " + target);
        System.out.println("Comparisons: " + linearSearch(ids, target));
        long binaryTotal = 0;
        long linearTotal = 0;
        int binaryWorst = 0;
        int linearWorst = 0;
        for (int i = 1; i <= ids.length; i++) {
            int b = binarySearch(ids, i);
            int l = linearSearch(ids, i);
            binaryTotal += b;
            linearTotal += l;
            if (b > binaryWorst) {
                binaryWorst = b;
            }
            if (l > linearWorst) {
                linearWorst = l;
            }
        }
        System.out.println("\nComparison Analysis:");
        System.out.println("Binary Best Case: 1");
        System.out.println("Binary Average Case: " + (double) binaryTotal / ids.length);
        System.out.println("Binary Worst Case: " + binaryWorst);
        System.out.println("\nLinear Best Case: 1");
        System.out.println("Linear Average Case: " + (double) linearTotal / ids.length);
        System.out.println("Linear Worst Case: " + linearWorst);
        System.out.println("\nComplexity:");
        System.out.println("Binary Search: O(log n)");
        System.out.println("Linear Search: O(n)");
        System.out.println("Space Complexity: O(1) for both searches");
    }
}


---OUTPUT---
Binary Search:
Target ID: 50000
Comparisons: 1

Linear Search:
Target ID: 50000
Comparisons: 50000

Comparison Analysis:
Binary Best Case: 1
Binary Average Case: 15.68946
Binary Worst Case: 17

Linear Best Case: 1
Linear Average Case: 50000.5
Linear Worst Case: 100000

Complexity:
Binary Search: O(log n)
Linear Search: O(n)
Space Complexity: O(1) for both searches

----EXPLANATION---
1. Binary Search: Finds the target by repeatedly dividing the sorted array into two halves.
2. Linear Search: Checks each element one by one until the target is found.
3. Comparison Count: Counts how many times each search checks an element.
4. Comparison Analysis: Calculates best, average and worst-case comparisons for both searches.
5. Time Complexity: Binary Search – O(log n), Linear Search – O(n), Space Complexity – O(1) for both.
