
package com.hexaware;
import java.util.*;
class Day2_Set1_Task3 {
    static Map<String, List<String>> graph = new LinkedHashMap<>();
    static void addService(String name) {
        graph.put(name, new ArrayList<>());
    }
    static void addDependency(String from, String to) {
        graph.get(from).add(to);
    }
    static void bfs(String start) {
        Queue<String> queue = new LinkedList<>();
        Set<String> visited = new HashSet<>();
        queue.add(start);
        visited.add(start);
        System.out.print("BFS Traversal: ");
        while (!queue.isEmpty()) {
            String current = queue.poll();
            System.out.print(current + " ");
            for (String next : graph.get(current)) {
                if (!visited.contains(next)) {
                    visited.add(next);
                    queue.add(next);
                }
            }
        }
        System.out.println();
    }
    static void dfs(String current, Set<String> visited) {
        visited.add(current);
        System.out.print(current + " ");
        for (String next : graph.get(current)) {
            if (!visited.contains(next)) {
                dfs(next, visited);
            }
        }
    }
    static List<String> topologicalSort() {
        Map<String, Integer> indegree = new LinkedHashMap<>();
        for (String service : graph.keySet()) {
            indegree.put(service, 0);
        }
        for (String service : graph.keySet()) {
            for (String next : graph.get(service)) {
                indegree.put(next, indegree.get(next) + 1);
            }
        }
        Queue<String> queue = new LinkedList<>();
        for (String service : graph.keySet()) {
            if (indegree.get(service) == 0) {
                queue.add(service);
            }
        }
        List<String> order = new ArrayList<>();
        while (!queue.isEmpty()) {
            String current = queue.poll();
            order.add(current);
            for (String next : graph.get(current)) {
                indegree.put(next, indegree.get(next) - 1);
                if (indegree.get(next) == 0) {
                    queue.add(next);
                }
            }
        }
        return order;
    }
    static boolean hasCycle() {
        Set<String> visited = new HashSet<>();
        Set<String> path = new HashSet<>();
        for (String service : graph.keySet()) {
            if (cycleCheck(service, visited, path)) {
                return true;
            }
        }
        return false;
    }
    static boolean cycleCheck(String current, Set<String> visited,
                              Set<String> path) {
        if (path.contains(current)) {
            return true;
        }
        if (visited.contains(current)) {
            return false;
        }
        visited.add(current);
        path.add(current);
        for (String next : graph.get(current)) {
            if (cycleCheck(next, visited, path)) {
                return true;
            }
        }
        path.remove(current);
        return false;
    }
    public static void main(String[] args) {
        addService("Cart");
        addService("Pricing");
        addService("Inventory");
        addService("Authentication");
        addService("Notification");
        addDependency("Cart", "Pricing");
        addDependency("Cart", "Authentication");
        addDependency("Pricing", "Inventory");
        addDependency("Inventory", "Notification");
        addDependency("Authentication", "Notification");
        bfs("Cart");
        System.out.print("DFS Traversal: ");
        dfs("Cart", new HashSet<>());
        System.out.println();
        List<String> order = topologicalSort();
        System.out.println("Deployment Order: " + order);
        if (hasCycle()) {
            System.out.println("Circular Dependency Detected");
        } else {
            System.out.println("No Circular Dependency");
        }
        addDependency("Notification", "Cart");
        System.out.println("After Adding Circular Dependency:");
        if (hasCycle()) {
            System.out.println("Circular Dependency Detected");
        } else {
            System.out.println("No Circular Dependency");
        }
    }
}
---OUTPUT---
BFS Traversal: Cart Pricing Authentication Inventory Notification 
DFS Traversal: Cart Pricing Inventory Notification Authentication 
Deployment Order: [Cart, Pricing, Authentication, Inventory, Notification]
No Circular Dependency
After Adding Circular Dependency:
Circular Dependency Detected

EXPLANATION
1. LinkedHashMap stores microservices and their dependencies in insertion order.
2. addService() creates a service, and addDependency() connects one service to another.
3. bfs() uses a Queue to visit connected services level by level, while dfs() uses recursion to explore one path deeply.
4. topologicalSort() uses indegree and a Queue to find a valid service deployment order.
5. hasCycle() uses DFS with visited and path sets to detect circular dependencies.
