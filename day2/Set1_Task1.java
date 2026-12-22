
package com.hexaware;
class Day2_Set1_Task1 {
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
        } else {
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
    public static void main(String[] args) {
        String categories[] = {
            "Electronics", "Fashion", "Home", "Books", "Sports",
            "Beauty", "Toys", "Grocery", "Automotive", "Health",
            "Furniture", "Footwear", "Jewelry", "Kitchen", "Garden"
        };
        for (String category : categories) {
            root = insert(root, category);
        }
        System.out.println("Inorder Traversal:");
        inorder(root);
        System.out.println("\nPreorder Traversal:");
        preorder(root);
        System.out.println("\nPostorder Traversal:");
        postorder(root);
        String key = "Electronics";
        System.out.println("\n\nSearching Category: " + key);
        if (search(root, key)) {
            System.out.println("Category Found");
        } else {
            System.out.println("Category Not Found");
        }
    }
}
---OUTPUT---
Inorder Traversal:
Automotive Beauty Books Electronics Fashion Footwear Furniture Garden Grocery Health Home Jewelry Kitchen Sports Toys 

Preorder Traversal:
Electronics Books Beauty Automotive Fashion Home Grocery Furniture Footwear Garden Health Sports Jewelry Kitchen Toys 

Postorder Traversal:
Automotive Beauty Books Footwear Garden Furniture Health Grocery Kitchen Jewelry Toys Sports Home Fashion Electronics 

Searching Category: Electronics
Category Found

----EXPLANATION---
1. Node Class: Stores category names with left and right child references.
2. Insert: Inserts 15 product categories into the Binary Search Tree using alphabetical order.
3. Search: Searches for a category by comparing names and moving left or right.
4. Tree Traversals: Inorder prints left-root-right, Preorder prints root-left-right, and Postorder prints left-right-root.
5. Output: Displays all three traversals and checks whether the Electronics category exists.
