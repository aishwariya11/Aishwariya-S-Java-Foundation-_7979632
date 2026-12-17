package com.hexaware;
import java.util.*;
public class Day1_Set1_Task2 {
    static void display(double[] arr) {
        for (double value : arr) {
            System.out.print(value + " ");
        }
        System.out.println();
    }
    static void bubbleSort(double[] arr) {
        int n = arr.length;
        for (int i = 0; i < n - 1; i++) {
            for (int j = 0; j < n - i - 1; j++) {
                if (arr[j] < arr[j + 1]) {
                    double temp = arr[j];
                    arr[j] = arr[j + 1];
                    arr[j + 1] = temp;
                }
            }
            if (i < 3) {
                System.out.print("Bubble Pass " + (i + 1) + ": ");
                display(arr);
            }
        }
    }
    static void mergeSort(double[] arr, int left, int right) {
        if (left < right) {
            int mid = (left + right) / 2;
            mergeSort(arr, left, mid);
            mergeSort(arr, mid + 1, right);
            merge(arr, left, mid, right);
        }
    }
    static void merge(double[] arr, int left, int mid, int right) {
        double[] temp = new double[right - left + 1];
        int i = left;
        int j = mid + 1;
        int k = 0;
        while (i <= mid && j <= right) {
            if (arr[i] >= arr[j]) {
                temp[k++] = arr[i++];
            } else {
                temp[k++] = arr[j++];
            }
        }
        while (i <= mid) {
            temp[k++] = arr[i++];
        }
        while (j <= right) {
            temp[k++] = arr[j++];
        }
        for (int x = 0; x < temp.length; x++) {
            arr[left + x] = temp[x];
        }
    }
    public static void main(String[] args) {
        double[] amounts = {
            2500, 1500, 3200, 800, 2500,
            1200, 4500, 1500, 2800, 900
        };
        double[] bubble = amounts.clone();
        double[] merge = amounts.clone();
        double[] builtIn = amounts.clone();
        System.out.println("Original Orders:");
        display(amounts);
        System.out.println("\nBubble Sort:");
        long start = System.nanoTime();
        bubbleSort(bubble);
        long bubbleTime = System.nanoTime() - start;
        System.out.println("Bubble Result:");
        display(bubble);
        System.out.println("\nMerge Sort:");
        start = System.nanoTime();
        mergeSort(merge, 0, merge.length - 1);
        long mergeTime = System.nanoTime() - start;
        System.out.println("Merge Result:");
        display(merge);
        System.out.println("\nBuilt-in Sort:");
        start = System.nanoTime();
        Arrays.sort(builtIn);
        for (int i = 0; i < builtIn.length / 2; i++) {
            double temp = builtIn[i];
            builtIn[i] = builtIn[builtIn.length - 1 - i];
            builtIn[builtIn.length - 1 - i] = temp;
        }
        long builtInTime = System.nanoTime() - start;
        display(builtIn);
        System.out.println("\nExecution Time:");
        System.out.println("Bubble: " + bubbleTime + " ns");
        System.out.println("Merge: " + mergeTime + " ns");
        System.out.println("Built-in: " + builtInTime + " ns");
    }
}

---OUTPUT---
Original Orders:
2500.0 1500.0 3200.0 800.0 2500.0 1200.0 4500.0 1500.0 2800.0 900.0 

Bubble Sort:
Bubble Pass 1: 2500.0 3200.0 1500.0 2500.0 1200.0 4500.0 1500.0 2800.0 900.0 800.0 
Bubble Pass 2: 3200.0 2500.0 2500.0 1500.0 4500.0 1500.0 2800.0 1200.0 900.0 800.0 
Bubble Pass 3: 3200.0 2500.0 2500.0 4500.0 1500.0 2800.0 1500.0 1200.0 900.0 800.0 
Bubble Result:
4500.0 3200.0 2800.0 2500.0 2500.0 1500.0 1500.0 1200.0 900.0 800.0 

Merge Sort:
Merge Result:
4500.0 3200.0 2800.0 2500.0 2500.0 1500.0 1500.0 1200.0 900.0 800.0 

Built-in Sort:
4500.0 3200.0 2800.0 2500.0 2500.0 1500.0 1500.0 1200.0 900.0 800.0 

Execution Time:
Bubble: 3621300 ns
Merge: 21500 ns
Built-in: 5984500 ns
