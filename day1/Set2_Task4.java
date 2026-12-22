package com.hexaware;
class BankReviewQueue {
    int[] arr = new int[5];
    int front = 0;
    int rear = -1;
    int count = 0;
    void enqueue(int value) {
        if (count == arr.length) {
            System.out.println("Queue is full");
            return;
        }
        rear = (rear + 1) % arr.length;
        arr[rear] = value;
        count++;
        System.out.println("Added to queue: " + value);
    }
    void dequeue() {
        if (count == 0) {
            System.out.println("Queue is empty");
            return;
        }
        System.out.println("Reviewed transaction: " + arr[front]);
        front = (front + 1) % arr.length;
        count--;
    }
}
class  BankAdjustmentStack{
    int[] arr = new int[5];
    int top = -1;
    void push(int value) {
        if (top == arr.length - 1) {
            System.out.println("Stack is full");
            return;
        }
        arr[++top] = value;
        System.out.println("Adjustment added: " + value);
    }
    void pop() {
        if (top == -1) {
            System.out.println("Stack is empty");
            return;
        }
        System.out.println("Reversed adjustment: " + arr[top--]);
    }
}
public class Day1_Set2_Task4 {
    public static void main(String[] args) {
        BankReviewQueue queue = new BankReviewQueue();
        System.out.println("Manual Review Queue:");
        queue.enqueue(101);
        queue.enqueue(102);
        queue.enqueue(103);
        queue.dequeue();
        queue.dequeue();
        BankAdjustmentStack stack = new BankAdjustmentStack();
        System.out.println("\nReverse Last Adjustment:");
        stack.push(201);
        stack.push(202);
        stack.push(203);
        stack.pop();
        stack.pop();
        System.out.println("\nComplexity:");
        System.out.println("Queue Enqueue: O(1)");
        System.out.println("Queue Dequeue: O(1)");
        System.out.println("Stack Push: O(1)");
        System.out.println("Stack Pop: O(1)");
        System.out.println("Space Complexity: O(n)");
    }
}

---OUTPUT---
Manual Review Queue:
Added to queue: 101
Added to queue: 102
Added to queue: 103
Reviewed transaction: 101
Reviewed transaction: 102

Reverse Last Adjustment:
Adjustment added: 201
Adjustment added: 202
Adjustment added: 203
Reversed adjustment: 203
Reversed adjustment: 202
    
Complexity:
Queue Enqueue: O(1)
Queue Dequeue: O(1)
Stack Push: O(1)
Stack Pop: O(1)
Space Complexity: O(n)

----EXPLANATION---
1. BankReviewQueue: Uses a circular queue and follows FIFO to review transactions.
2. Enqueue: Adds new transactions to the queue.
3. Dequeue: Removes the oldest transaction for review.
4. BankAdjustmentStack: Uses a stack and follows LIFO to reverse the latest adjustments.
5. Complexity: Enqueue, Dequeue, Push and Pop – O(1); Space Complexity – O(n).

