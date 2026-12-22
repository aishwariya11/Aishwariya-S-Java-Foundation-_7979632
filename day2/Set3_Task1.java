
package com.hexaware;
class Day2_Set3_Task1 {
    static class Node {
        String data;
        Node left, right;
        Node(String data) {
            this.data = data;
        }
    }
    static Node root;
    static Node insert(Node root, String data) {
        if (root == null) {
            return new Node(data);
        }
        if (data.compareTo(root.data) < 0) {
            root.left = insert(root.left, data);
        } else if (data.compareTo(root.data) > 0) {
            root.right = insert(root.right, data);
        }
        return root;
    }
    static boolean search(Node root, String key) {
        if (root == null) {
            return false;
        }
        if (root.data.equals(key)) {
            return true;
        }
        if (key.compareTo(root.data) < 0) {
            return search(root.left, key);
        }
        return search(root.right, key);
    }
    static void inorder(Node root) {
        if (root != null) {
            inorder(root.left);
            System.out.print(root.data + " ");
            inorder(root.right);
        }
    }
    static void preorder(Node root) {
        if (root != null) {
            System.out.print(root.data + " ");
            preorder(root.left);
            preorder(root.right);
        }
    }
    static void postorder(Node root) {
        if (root != null) {
            postorder(root.left);
            postorder(root.right);
            System.out.print(root.data + " ");
        }
    }
    static int height(Node root) {
        if (root == null) {
            return 0;
        }
        int left = height(root.left);
        int right = height(root.right);
        return 1 + Math.max(left, right);
    }
    public static void main(String[] args) {
        String hubs[] = {
            "H50", "H30", "H70", "H20", "H40",
            "H60", "H80", "H10", "H35", "H90"
        };
        for (String hub : hubs) {
            root = insert(root, hub);
        }
        System.out.println("Inorder Traversal:");
        inorder(root);
        System.out.println("\nPreorder Traversal:");
        preorder(root);
        System.out.println("\nPostorder Traversal:");
        postorder(root);
        System.out.println("\n\nTree Height: " + height(root));
        String key = "H60";
        System.out.println("Searching Hub: " + key);
        if (search(root, key)) {
            System.out.println("Hub Found");
        } else {
            System.out.println("Hub Not Found");
        }
        Node sortedRoot = null;
        String sorted[] = {
            "H10", "H20", "H30", "H40", "H50",
            "H60", "H70", "H80", "H90", "H100"
        };
        for (String hub : sorted) {
            sortedRoot = insert(sortedRoot, hub);
        }
        System.out.println("\nHeight with Sorted Input: " +
            height(sortedRoot));
    }
}
----OUTPUT---
H10 H20 H30 H35 H40 H50 H60 H70 H80 H90 
Preorder Traversal:
H50 H30 H20 H10 H40 H35 H70 H60 H80 H90 
Postorder Traversal:
H10 H20 H35 H40 H30 H60 H90 H80 H70 H50 

Tree Height: 4
Searching Hub: H60
Hub Found

Height with Sorted Input: 9

EXPLANATION
1. The Node class stores each logistics hub name with left and right child references.
2. The insert() method inserts hub names into a Binary Search Tree using compareTo() to arrange them alphabetically.
3. The search() method searches for a particular hub, while inorder(), preorder() and postorder() display different tree traversals.
4. The height() method calculates the maximum number of levels in the tree using recursion and Math.max().
5. The program compares tree heights for normal input and sorted input to show how insertion order affects BST performance.
