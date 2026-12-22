package com.hexaware;
import java.util.ArrayDeque;
class MyStack {
    String[] data = new String[10];
    int top = -1;
    void push(String value) {
        if (top == data.length - 1) {
            System.out.println("Stack is full");
            return;
        }
        data[++top] = value;
    }
    String pop() {
        if (top == -1) {
            return "No edit available";
        }
        return data[top--];
    }
    boolean isEmpty() {
        return top == -1;
    }
}
class MyQueue {
    int[] data = new int[10];
    int front = 0;
    int rear = -1;
    int count = 0;
    void add(int orderId) {
        if (count == data.length) {
            System.out.println("Queue is full");
            return;
        }
        rear = (rear + 1) % data.length;
        data[rear] = orderId;
        count++;
    }
    int remove() {
        if (count == 0) {
            return -1;
        }
        int value = data[front];
        front = (front + 1) % data.length;
        count--;
        return value;
    }
    boolean isEmpty() {
        return count == 0;
    }
}
public class Day1_Set1_Task4{
    public static void main(String[] args) {
        MyStack edits = new MyStack();
        edits.push("Order 101 amount changed to 2500");
        edits.push("Order 102 amount changed to 1500");
        edits.push("Order 103 amount changed to 3200");
        System.out.println("Custom Stack:");
        System.out.println("Undo: " + edits.pop());
        MyQueue dispatch = new MyQueue();
        dispatch.add(101);
        dispatch.add(102);
        dispatch.add(103);
        System.out.println("\nCustom Queue:");
        System.out.println("Dispatch Order: "+ dispatch.remove());
        ArrayDeque<String> builtStack = new ArrayDeque<>();
        builtStack.push("Edit 101");
        builtStack.push("Edit 102");
        builtStack.push("Edit 103");
        System.out.println("\nBuilt-in Stack:");
        System.out.println("Undo: " + builtStack.pop());
        ArrayDeque<Integer> builtQueue = new ArrayDeque<>();
        builtQueue.offer(101);
        builtQueue.offer(102);
        builtQueue.offer(103);
        System.out.println("\nBuilt-in Queue:");
        System.out.println("Dispatch Order: "+ builtQueue.poll());
    }
}

---OUTPUT---
Custom Stack:
Undo: Order 103 amount changed to 3200

Custom Queue:
Dispatch Order: 101

Built-in Stack:
Undo: Edit 103

Built-in Queue:
Dispatch Order: 101

---EXPLANATION---
1. Custom Stack: Uses an array and follows LIFO (Last In, First Out) to perform undo operations.
2. Custom Queue: Uses a circular array and follows FIFO (First In, First Out) to dispatch orders.
3. push() and pop(): Add and remove elements from the Stack.
4. offer() and poll(): Add and remove elements from the built-in Queue using ArrayDeque.
5. Final Output: Stack removes Order 103 first, while Queue dispatches Order 101 first.
