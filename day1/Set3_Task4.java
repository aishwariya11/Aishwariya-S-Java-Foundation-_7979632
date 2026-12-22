package com.hexaware;
class HospitalQueue {
    int[] arr = new int[10];
    int front = 0;
    int rear = -1;
    int count = 0;
    void enqueue(int token) {
        if (count == arr.length) {
            System.out.println("Queue is full");
            return;
        }
        rear = (rear + 1) % arr.length;
        arr[rear] = token;
        count++;
        System.out.println("Token added: " + token);
    }
    void dequeue() {
        if (count == 0) {
            System.out.println("Queue is empty");
            return;
        }
        System.out.println("Patient called: " + arr[front]);
        front = (front + 1) % arr.length;
        count--;
    }
}
class PatientHistoryStack {
    int[] arr = new int[10];
    int top = -1;
    void push(int patientId) {
        if (top == arr.length - 1) {
            System.out.println("Stack is full");
            return;
        }
        arr[++top] = patientId;
        System.out.println("Patient viewed: " + patientId);
    }
    void pop() {
        if (top == -1) {
            System.out.println("History is empty");
            return;
        }
        System.out.println("Recently viewed patient: " + arr[top--]);
    }
}
public class Day1_Set3_Task4 {
    public static void main(String[] args) {
        HospitalQueue queue = new HospitalQueue();
        System.out.println("Walk-in Token Queue:");
        queue.enqueue(101);
        queue.enqueue(102);
        queue.enqueue(103);
        queue.dequeue();
        queue.dequeue();
        PatientHistoryStack stack = new PatientHistoryStack();
        System.out.println("\nRecent Patients History:");
        stack.push(201);
        stack.push(202);
        stack.push(203);
        stack.pop();
        stack.pop();
        System.out.println("\nComplexity:\nQueue Enqueue: O(1)\nQueue Dequeue: O(1)\nStack Push: O(1)\nStack Pop: O(1)\nSpace Complexity: O(n)");
    }
}

---OUTPUT---
Walk-in Token Queue:
Token added: 101
Token added: 102
Token added: 103
Patient called: 101
Patient called: 102

Recent Patients History:
Patient viewed: 201
Patient viewed: 202
Patient viewed: 203
Recently viewed patient: 203
Recently viewed patient: 202

Complexity:
Queue Enqueue: O(1)
Queue Dequeue: O(1)
Stack Push: O(1)
Stack Pop: O(1)
Space Complexity: O(n)

EXPLANATION
1. HospitalQueue: Uses a circular queue and follows FIFO to manage walk-in patient tokens.
2. Enqueue: Adds new patient tokens to the queue.
3. Dequeue: Calls patients in the order they joined the queue.
4. PatientHistoryStack: Uses LIFO to store and retrieve recently viewed patient records.
5. Complexity: Enqueue, Dequeue, Push and Pop – O(1); Space Complexity – O(n).
