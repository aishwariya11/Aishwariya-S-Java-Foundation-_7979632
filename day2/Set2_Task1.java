package com.hexaware;

public class Day2_Set2_Task1 {
	static class Node{
		int data;
		Node left,right;
		Node(int data){
			this.data=data;
		}
	}
	static Node root;
	static Node insert(Node root,int data) {
		if(root == null) {
			return new Node(data);
		}
		if(data < root.data) {
			root.left = insert(root.left,data);
		}
		else if(data > root.data) {
			root.right = insert(root.right,data);
		}
		return root;
	
	}
	static boolean search(Node root,int key) {
		if(root == null) {
			return false;
		}
		if(root.data == key) {
			return true;
		}
		if(key < root.data) {
			return search(root.left,key);
		}
		return search(root.right,key);
	}
	static void inorder(Node root) {
		if(root != null) {
			inorder(root.left);
			System.out.print(root.data+" ");
			inorder(root.right);
		}
	}
	static void preorder(Node root) {
		if(root != null) {
			System.out.print(root.data+" ");
			preorder(root.left);
			preorder(root.right);
		}
	}
	static void postorder(Node root) {
		if(root != null) {
			postorder(root.left);
			postorder(root.right);
			System.out.print(root.data+" ");
		}
	}
	public static void main(String[] args) {
		int claims[] = {105,102,108,101,104,107,110,103,106,109};
		if(claims.length == 0) {
			System.out.println("No Claims Avail");
			return;
		}
		for(int id : claims) {
			root = insert(root,id);
		}
		System.out.println("Inorder Traversal:");
		inorder(root);
		System.out.println("\n\nPreorder Traversal:");
		preorder(root);
		System.out.println("\n\nPostorder traversal:");
		postorder(root);
		int key = 107;
		System.out.println("\n\nSearching claim ID: "+key);
		if(search(root,key)) {
			System.out.println("claim found");
		}
		else{
			System.out.println("Claim Not Found");
		}
	}

}
---OUTPUT---
Inorder Traversal:
101 102 103 104 105 106 107 108 109 110 

Preorder Traversal:
105 102 101 104 103 108 107 106 110 109 

Postorder traversal:
101 103 104 102 106 107 109 110 108 105 

Searching claim ID: 107
claim found

EXPLANATION
1. The Node class stores each insurance claim ID along with left and right child references.
2. The insert() method inserts claim IDs into a Binary Search Tree (BST), placing smaller values on the left and larger values on the right.
3. The search() method searches for a claim ID by comparing it with the current node.
4. inorder(), preorder() and postorder() display the claim IDs in three different traversal orders.
5. The main() method inserts 10 claim IDs, displays all traversals and searches for claim ID 107.
