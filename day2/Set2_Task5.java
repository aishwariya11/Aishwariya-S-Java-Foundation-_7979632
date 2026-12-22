
package com.hexaware;
import java.util.Arrays;
class Day2_Set2_Task5 {
    public static void main(String[] args) {
        int region1[] = {101, 103, 105, 107, 109};
        int region2[] = {102, 104, 106, 108, 110};
        int result[] = new int[region1.length + region2.length];
        int i = 0;
        int j = 0;
        int k = 0;
        while (i < region1.length && j < region2.length) {
            if (region1[i] <= region2[j]) {
                result[k] = region1[i];
                i++;
            } else {
                result[k] = region2[j];
                j++;
            }
            k++;
        }
        while (i < region1.length) {
            result[k] = region1[i];
            i++;
            k++;
        }
        while (j < region2.length) {
            result[k] = region2[j];
            j++;
            k++;
        }
        System.out.println("Region 1 Claims: " +
            Arrays.toString(region1));
        System.out.println("Region 2 Claims: " +
            Arrays.toString(region2));
        System.out.println("Merged Sorted Claims:");
        System.out.println(Arrays.toString(result));
    }
}
---OUTPUT--
Region 1 Claims: [101, 103, 105, 107, 109]
Region 2 Claims: [102, 104, 106, 108, 110]
Merged Sorted Claims:
[101, 102, 103, 104, 105, 106, 107, 108, 109, 110]
    
EXPLANATION
1. region1[] and region2[] store sorted insurance claim IDs from two different regions.
2. The result[] array stores all claim IDs from both regions.
3. Three pointers i, j and k track the positions in the two input arrays and the result array.
4. The first while loop compares both arrays and inserts the smaller value into the result array.
5. The remaining two while loops copy any leftover elements, and Arrays.toString() displays the merged sorted array.
