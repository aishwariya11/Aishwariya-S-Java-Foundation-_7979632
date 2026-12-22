package com.hexaware;

import java.util.HashMap;

public class Day2_Set1_Task2 {
   public static class Node {
	   String key;
	   Node next;
	   Node(String key){
		   this.key = key;
	   }
   }
   static class HashTable{
	   Node table[];
	   HashTable(int size){
		   table = new Node[size];
	   }
	   int hash(String key) {
		   int sum=0;
		   for(int i=0;i<key.length();i++) {
			   sum += key.charAt(i);
		   }
		   return sum % table.length;
	   }
	   void insert(String key) {
		   int index = hash(key);
		   Node newNode = new Node(key);
		   newNode.next = table[index];
		   table[index]=newNode;
	   }
	   boolean search(String key) {
		   int index = hash(key);
		   Node current=table[index];
		   while(current != null) {
			   if(current.key.equals(key)) {
				   return true;
			   }
			   current = current.next;
		   }
		   return false;
	   }
   }
   public static void main(String[] args) {
	   HashTable ht = new HashTable(10);
	   ht.insert("SKU-101");
	   ht.insert("SKU-110");
	   System.out.println("Custom Hash Table:");
	   System.out.println("SKU-101 Index: "+ht.hash("SKU-101"));
	   System.out.println("SKU-110 Index: "+ht.hash("SKU-110"));
	   System.out.println("Collision Occured: " + (ht.hash("SKU-101") == ht.hash("SKU-110")));
	   System.out.println("Search SKU-101: " + ht.search("SKU-101"));
	   System.out.println("\nPerformance Comparison:");
	   HashTable custom = new HashTable(100000);
	   HashMap<String,Integer>map = new HashMap<>();
	   String skus[] = new String[100000];
	   for(int i=0;i<100000;i++) {
		   skus[i] = "SKU" + i;
		   custom.insert(skus[i]);
		   map.put(skus[i],i);
	   }
	   long start1 = System.nanoTime();
	   for(String sku : skus) {
		   custom.search(sku);
	   }
	   long end1 = System.nanoTime();
	   long customTime = end1 - start1;
	   long start2 = System.nanoTime();
	   for(String sku : skus) {
		   map.get(sku);

	   }
	   long end2 = System.nanoTime();
	   long mapTime = end2 - start2;
	   System.out.println("Custom Hash Table Lookup Time: "+customTime+" ns");
	   System.out.println("HashMap Lookup time: "+mapTime+" ns");
	   
   }
}
----OUTPUT---
Custom Hash Table:
SKU-101 Index: 4
SKU-110 Index: 4
Collision Occured: true
Search SKU-101: true

Performance Comparison:
Custom Hash Table Lookup Time: 11600 ns
HashMap Lookup time: 6800 ns

EXPLANATION
1. Node stores each SKU key and a reference to the next node.
2. HashTable creates an array and uses the hash() method to calculate the index.
3. insert() stores the SKU at the calculated index using chaining to handle collisions.
4. search() checks the linked list at that index to find the required SKU.
5. The program compares lookup time between the custom hash table and Java's built-in HashMap for 100,000 SKUs.
