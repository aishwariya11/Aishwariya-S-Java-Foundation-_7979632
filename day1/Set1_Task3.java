
package com.hexaware;
import java.util.*;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
class OrderData {
    int orderId;
    int customerId;
    double amount;
    String createdAt;
    OrderData(int id, int customer, double amount, String time) {
        this.orderId = id;
        this.customerId = customer;
        this.amount = amount;
        this.createdAt = time;
    }
}
public class Day1_Set1_Task3 {
    public static void main(String[] args) {
        OrderData[] orders = {
            new OrderData(101, 201, 2500, "2026-12-16T10:15"),
            new OrderData(102, 202, 1500, "2026-12-16T10:16"),
            new OrderData(103, 203, 3200, "2026-12-16T10:17"),
            new OrderData(104, 204, 800, "2026-12-16T10:18"),
            new OrderData(105, 201, 2500, "2026-12-16T10:15"),
            new OrderData(106, 205, 1200, "2026-12-16T10:19"),
            new OrderData(107, 206, 4500, "2026-12-16T10:20"),
            new OrderData(108, 202, 1500, "2026-12-16T10:16"),
            new OrderData(109, 207, 2800, "2026-12-16T10:21"),
            new OrderData(110, 208, 900, "2026-12-16T10:22")
        };
        HashMap<String, Integer> orderMap = new HashMap<>();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
        System.out.println("Duplicate Orders:");
        for (OrderData order : orders) {
            LocalDateTime time = LocalDateTime.parse(order.createdAt, formatter);
            String minute = time.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"));
            String key = order.customerId + "-" + order.amount + "-" + minute;
            if (orderMap.containsKey(key)) {
                System.out.println("Duplicate Order ID: " + order.orderId);
                System.out.println("Original Order ID: " + orderMap.get(key));
            } else {
                orderMap.put(key, order.orderId);
            }
        }
        System.out.println("\nTime Complexity: O(n)");
        System.out.println("Space Complexity: O(n)");
    }
}
---OUTPUT---

Duplicate Orders:
Duplicate Order ID: 105
Original Order ID: 101
Duplicate Order ID: 108
Original Order ID: 102

Time Complexity: O(n)
Space Complexity: O(n)

----EXPLANATION---
1. OrderData Class: Stores order details such as order ID, customer ID, transaction amount and creation time.
2. Order Array: Creates 10 sample orders with different customer IDs, amounts and timestamps.
3. HashMap: Stores transaction details as keys and order IDs as values to check duplicate orders quickly.
4. Duplicate Detection: Combines customer ID, amount and timestamp into a key and checks whether the same key already exists in the HashMap.
5. Output: Displays the duplicate order ID and its original order ID, then prints the time and space complexity.
