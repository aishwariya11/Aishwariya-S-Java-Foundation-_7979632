
package com.hexaware;
class Day2_Set2_Task2 {
    static class Node {
        String key;
        Node next;
        Node(String key) {
            this.key = key;
        }
    }
    static class HashTable {
        Node table[];
        HashTable(int size) {
            table = new Node[size];
        }
        String normalize(String value) {
            return value.replaceAll("\\s+", "").toUpperCase();
        }
        String createKey(String policy, String date) {
            return normalize(policy) + "|" + normalize(date);
        }
        int hash(String key) {
            int sum = 0;
            for (int i = 0; i < key.length(); i++) {
                sum += key.charAt(i);
            }
            return sum % table.length;
        }
        boolean insert(String policy, String date) {
            String key = createKey(policy, date);
            int index = hash(key);
            Node current = table[index];
            while (current != null) {
                if (current.key.equals(key)) {
                    return false;
                }
                current = current.next;
            }
            Node newNode = new Node(key);
            newNode.next = table[index];
            table[index] = newNode;
            return true;
        }
    }
    public static void main(String[] args) {
        HashTable ht = new HashTable(10);
        System.out.println("Insurance Claim Duplicate Detection:");
        if (ht.insert("POL100", "2026-12-10")) {
            System.out.println("Claim 1: New Claim");
        }
        if (ht.insert("POL200", "2026-12-10")) {
            System.out.println("Claim 2: New Claim");
        }
        if (ht.insert(" pol100 ", "2026-12-10")) {
            System.out.println("Claim 3: New Claim");
        } else {
            System.out.println("Claim 3: Duplicate Claim");
        }
        if (ht.insert("POL300", "2026-12-11")) {
            System.out.println("Claim 4: New Claim");
        }
        System.out.println("\nCollision Handling:");
        String key1 = ht.createKey("POL100", "2026-12-10");
        String key2 = ht.createKey("LOP100", "2026-12-10");
        System.out.println("Claim 1 Index: " + ht.hash(key1));
        System.out.println("Claim 2 Index: " + ht.hash(key2));
        if (ht.hash(key1) == ht.hash(key2)) {
            System.out.println("Collision Occurred");
            System.out.println("Handled Using Chaining");
        }
    }
}
---OUTPUT--
Insurance Claim Duplicate Detection:
Claim 1: New Claim
Claim 2: New Claim
Claim 3: Duplicate Claim
Claim 4: New Claim

Collision Handling:
Claim 1 Index: 2
Claim 2 Index: 2
Collision Occurred
Handled Using Chaining
    
EXPLANATION
1. The Node class stores the insurance claim key and a reference to the next node.
2. The normalize() method removes spaces and converts the policy details into uppercase.
3. The createKey() method combines the policy number and claim date to create a unique key.
4. The insert() method checks whether the key already exists; if it exists, it returns false as a duplicate claim.
5. The hash() method calculates the index, and collisions are handled using Separate Chaining with linked lists.
