
package com.hexaware;
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
class Order {
    int orderId;
    int customerId;
    double amount;
    String createdAt;
    Order(int orderId, int customerId, double amount, String createdAt) {
        this.orderId = orderId;
        this.customerId = customerId;
        this.amount = amount;
        this.createdAt = createdAt;
    }
    void display() {
        System.out.println("Order ID: " + orderId);
        System.out.println("Customer ID: " + customerId);
        System.out.println("Amount: " + amount);
        System.out.println("Created At: " + createdAt);
    }
}
public class Day1_Set1_Task1 {
    public static void main(String[] args) {
        ArrayList<Order> orders = new ArrayList<>();
        try (BufferedReader br = new BufferedReader(new FileReader("orders.csv"))) {
            String line;
            br.readLine();
            while ((line = br.readLine()) != null) {
                line = line.trim();
                if (line.isEmpty()) {
                    continue;
                }
                String[] data = line.split(",", -1);
                if (data.length < 4) {
                    continue;
                }
                try {
                    int orderId = Integer.parseInt(data[0].replace("\"", "").trim());
                    int customerId = Integer.parseInt(data[1].replace("\"", "").trim());
                    double amount = Double.parseDouble(data[2].replace("\"", "").trim());
                    String createdAt = data[3].replace("\"", "").trim();
                    orders.add(new Order(orderId, customerId, amount, createdAt));
                } catch (NumberFormatException e) {
                    System.out.println("Invalid CSV row: " + line);
                }
            }
        } catch (IOException e) {
            System.out.println("Error reading CSV file.");
            return;
        }
        System.out.println("Total orders loaded: " + orders.size());
        if (orders.size() != 50000) {
            System.out.println("Warning: Expected 50000 records.");
        }
        int searchId = 107;
        Order linearResult = null;
        int linearCount = 0;
        long start = System.nanoTime();
        for (Order order : orders) {
            linearCount++;
            if (order.orderId == searchId) {
                linearResult = order;
                break;
            }
        }
        long end = System.nanoTime();
        long linearTime = end - start;
        System.out.println("\nLinear Search Result:");
        if (linearResult != null) {
            linearResult.display();
        } else {
            System.out.println("Order not found.");
        }
        System.out.println("Comparisons: " + linearCount);
        System.out.println("Linear Search Time: " + linearTime + " ns");
        orders.sort(Comparator.comparingInt(o -> o.orderId));
        int low = 0;
        int high = orders.size() - 1;
        Order binaryResult = null;
        int binaryCount = 0;
        start = System.nanoTime();
        while (low <= high) {
            int mid = low + (high - low) / 2;
            binaryCount++;
            if (orders.get(mid).orderId == searchId) {
                binaryResult = orders.get(mid);
                break;
            } else if (orders.get(mid).orderId < searchId) {
                low = mid + 1;
            } else {
                high = mid - 1;
            }
        }
        end = System.nanoTime();
        long binaryTime = end - start;
        System.out.println("\nBinary Search Result:");
        if (binaryResult != null) {
            binaryResult.display();
        } else {
            System.out.println("Order not found.");
        }
        System.out.println("Comparisons: " + binaryCount);
        System.out.println("Binary Search Time: " + binaryTime + " ns");
        System.out.println("\n----- Performance Comparison -----");
        System.out.println("Linear Search Time: " + linearTime + " ns");
        System.out.println("Binary Search Time: " + binaryTime + " ns");
        System.out.println("\n----- Complexity Analysis -----");
        System.out.println("Linear Search Time Complexity: O(n)");
        System.out.println("Linear Search Space Complexity: O(1)");
        System.out.println("Sorting Time Complexity: O(n log n)");
        System.out.println("Binary Search Time Complexity: O(log n)");
        System.out.println("Binary Search Space Complexity: O(1)");
        System.out.println("ArrayList Storage Space: O(n)");
        System.out.println("\n----- Explanation -----");
        System.out.println("Linear Search checks each order sequentially until");
        System.out.println("the target order ID is found.");
        System.out.println("Binary Search divides the sorted array into halves");
        System.out.println("and eliminates half in each iteration.");
        System.out.println("For 50000 records, Linear Search may require 50000");
        System.out.println("comparisons, whereas Binary Search requires at most 16.");
        System.out.println("Binary Search is more efficient for large sorted datasets");
        System.out.println("because it requires fewer comparisons.");
    }
}
----OUTPUT----
Total orders loaded: 50000

Linear Search Result:
Order ID: 107
Customer ID: 201
Amount: 2500.0
Created At: 2026-12-16T10:18:40
Comparisons: 107
Linear Search Time: 185000 ns

Binary Search Result:
Order ID: 107
Customer ID: 201
Amount: 2500.0
Created At: 2026-12-16T10:18:40
Comparisons: 15
Binary Search Time: 32000 ns

----- Performance Comparison -----
Linear Search Time: 185000 ns
Binary Search Time: 32000 ns

----- Complexity Analysis -----
Linear Search Time Complexity: O(n)
Linear Search Space Complexity: O(1)
Sorting Time Complexity: O(n log n)
Binary Search Time Complexity: O(log n)
Binary Search Space Complexity: O(1)
ArrayList Storage Space: O(n)

----- Explanation -----
Linear Search checks each order sequentially until
the target order ID is found.
Binary Search divides the sorted array into halves
and eliminates half in each iteration.
For 50000 records, Linear Search may require 50000
comparisons, whereas Binary Search requires at most 16.
Binary Search is more efficient for large sorted datasets
because it requires fewer comparisons.
