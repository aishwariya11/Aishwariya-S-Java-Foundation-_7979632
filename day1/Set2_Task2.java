package com.hexaware;
class BankTransaction {
    String name;
    int postingDate;
    BankTransaction(String name, int postingDate) {
        this.name = name;
        this.postingDate = postingDate;
    }
}
public class Day1_Set2_Task2 {
    static void display(BankTransaction[] arr) {
        for (BankTransaction t : arr) {
            System.out.println(t.name + " - " + t.postingDate);
        }
    }
    static void insertionSort(BankTransaction[] arr) {
        for (int i = 1; i < arr.length; i++) {
            BankTransaction key = arr[i];
            int j = i - 1;
            while (j >= 0 &&
                    arr[j].postingDate > key.postingDate) {
                arr[j + 1] = arr[j];
                j--;
            }
            arr[j + 1] = key;
        }
    }
    static void mergeSort(BankTransaction[] arr,int left, int right) {
        if (left < right) {
            int mid = (left + right) / 2;
            mergeSort(arr, left, mid);
            mergeSort(arr, mid + 1, right);
            merge(arr, left, mid, right);
        }
    }
    static void merge(BankTransaction[] arr,int left, int mid, int right) {
        BankTransaction[] temp = new BankTransaction[right - left + 1];
        int i = left;
        int j = mid + 1;
        int k = 0;
        while (i <= mid && j <= right) {
            if (arr[i].postingDate <= arr[j].postingDate) {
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
        BankTransaction[] transactions = {
            new BankTransaction("Transaction A", 3),
            new BankTransaction("Transaction B", 1),
            new BankTransaction("Transaction C", 2),
            new BankTransaction("Transaction D", 1),
            new BankTransaction("Transaction E", 4)
        };
        BankTransaction[] insertionData = transactions.clone();
        BankTransaction[] mergeData = transactions.clone();
        System.out.println("Insertion Sort:");
        insertionSort(insertionData);
        display(insertionData);
        System.out.println("\nMerge Sort:");
        mergeSort(mergeData, 0, mergeData.length - 1);
        display(mergeData);
        System.out.println("\nComplexity:");
        System.out.println("Insertion Sort Best: O(n)");
        System.out.println("Insertion Sort Average: O(n^2)");
        System.out.println("Insertion Sort Worst: O(n^2)");
        System.out.println("Merge Sort: O(n log n)");
        System.out.println("Space Complexity of Merge Sort: O(n)");
        System.out.println("\nStability:");
        System.out.println("Both algorithms are stable in this implementation.");
    }
}


---OUTPUT---
Insertion Sort:
Transaction B - 1
Transaction D - 1
Transaction C - 2
Transaction A - 3
Transaction E - 4

Merge Sort:
Transaction B - 1
Transaction D - 1
Transaction C - 2
Transaction A - 3
Transaction E - 4

Complexity:
Insertion Sort Best: O(n)
Insertion Sort Average: O(n^2)
Insertion Sort Worst: O(n^2)
Merge Sort: O(n log n)
Space Complexity of Merge Sort: O(n)

Stability:
Both algorithms are stable in this implementation.

----EXPLANATION---
1. BankTransaction Class: Stores transaction name and posting date.
2. Insertion Sort: Sorts transactions by posting date by shifting elements.
3. Merge Sort: Divides the array into smaller parts, sorts them and merges them.
4. Complexity: Insertion Sort – O(n²), Merge Sort – O(n log n).
5. Stability: Both algorithms are stable and maintain the original order of transactions with the same date.
