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
        try (BufferedReader br = new BufferedReader(
                new FileReader("orders.csv"))) {
            String line;
            br.readLine();
            while ((line = br.readLine()) != null) {
                line = line.trim();
                if (line.isEmpty()) {
                    continue;
                }
                String[] data = line.split(",", -1);
                if (data.length < 4) {
                    System.out.println("Skipped invalid row: " + line);
                    continue;
                }
                try {
                    int orderId = Integer.parseInt(
                            data[0].replace("\"", "").trim());
                    int customerId = Integer.parseInt(
                            data[1].replace("\"", "").trim());
                    double amount = Double.parseDouble(
                            data[2].replace("\"", "").trim());
                    String createdAt =
                            data[3].replace("\"", "").trim();
                    Order order = new Order(
                            orderId, customerId, amount, createdAt);
                    orders.add(order);
                } catch (NumberFormatException e) {
                    System.out.println("Skipped invalid row: " + line);
                }
            }
        } catch (IOException e) {
            System.out.println("Error reading CSV file.");
            e.printStackTrace();
            return;
        }
        System.out.println("Total orders loaded: " + orders.size());
        int searchId = 107;
        Order linearResult = null;
        long start = System.nanoTime();
        for (Order order : orders) {
            if (order.orderId == searchId) {
                linearResult = order;
                break;
            }
        }
        long end = System.nanoTime();
        System.out.println("\nLinear Search Result:");
        if (linearResult != null) {
            linearResult.display();
        } else {
            System.out.println("Order not found.");
        }
        System.out.println("Linear Search Time: " + (end - start) + " ns");
        orders.sort(Comparator.comparingInt(o -> o.orderId));
        int low = 0;
        int high = orders.size() - 1;
        Order binaryResult = null;
        start = System.nanoTime();
        while (low <= high) {
            int mid = low + (high - low) / 2;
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
        System.out.println("\nBinary Search Result:");
        if (binaryResult != null) {
            binaryResult.display();
        } else {
            System.out.println("Order not found.");
        }
        System.out.println("Binary Search Time: " + (end - start) + " ns");
        System.out.println("\nTime Complexity:");
        System.out.println("Linear Search: O(n)");
        System.out.println("Sorting: O(n log n) average");
        System.out.println("Binary Search: O(log n)");
        System.out.println("Space Complexity: O(n)");
    }
}

--- OUTPUT ---

Total orders loaded: 10

Linear Search Result:
Order ID: 107
Customer ID: 201
Amount: 2500.0
Created At: 2026-12-16T10:18:40
Linear Search Time: 67000 ns

Binary Search Result:
Order ID: 107
Customer ID: 201
Amount: 2500.0
Created At: 2026-12-16T10:18:40
Binary Search Time: 11500 ns

Time Complexity:
Linear Search: O(n)
Sorting: O(n log n) average
Binary Search: O(log n)
Space Complexity: O(n)

