package com.hexaware;
import java.util.HashMap;
import java.util.ArrayList;
class Transaction {
    int transactionId;
    String account;
    double amount;
    String merchant;
    long time;
    Transaction(int id, String account, double amount,String merchant, long time) {
        this.transactionId = id;
        this.account = account;
        this.amount = amount;
        this.merchant = merchant;
        this.time = time;
    }
}
public class Day1_Set2_Task3 {
    public static void main(String[] args) {
        Transaction[] transactions = {
            new Transaction(101, "ACC01", 500, "Amazon", 1000),
            new Transaction(102, "ACC02", 800, "Flipkart", 1100),
            new Transaction(103, "ACC01", 500, "Amazon", 1040),
            new Transaction(104, "ACC03", 300, "Myntra", 1200),
            new Transaction(105, "ACC02", 800, "Flipkart", 1250)
        };
        HashMap<String, ArrayList<Transaction>> map = new HashMap<>();
        System.out.println("Duplicate Transactions:");
        for (Transaction t : transactions) {
            String key = t.account + "_" + t.amount + "_" + t.merchant;
            if (map.containsKey(key)) {
                ArrayList<Transaction> previous = map.get(key);
                for (Transaction old : previous) {
                    long difference = Math.abs(t.time - old.time);
                    if (difference <= 60) {
                        System.out.println("Duplicate Transaction ID: "+ t.transactionId);
                        System.out.println("Original Transaction ID: "+ old.transactionId);
                    }
                }
                previous.add(t);
            } else {
                ArrayList<Transaction> list =
                        new ArrayList<>();
                list.add(t);
                map.put(key, list);
            }
        }
        System.out.println("\nComplexity:");
        System.out.println("Average Time: O(n)");
        System.out.println("Space Complexity: O(n)");
    }
}

---OUTPUT---
Duplicate Transactions:
Duplicate Transaction ID: 103
Original Transaction ID: 101

Complexity:
Average Time: O(n)
Space Complexity: O(n)
