
package com.hexaware;
import java.util.*;
class Day2_Set3_Task3 {
    static Map<String, List<String>> graph = new LinkedHashMap<>();
    static void addHub(String hub) {
        graph.put(hub, new ArrayList<>());
    }
    static void addRoute(String a, String b) {
        graph.get(a).add(b);
        graph.get(b).add(a);
    }
    static void bfs(String start, String end) {
        Queue<String> queue = new LinkedList<>();
        HashMap<String, String> parent = new HashMap<>();
        HashSet<String> visited = new HashSet<>();
        queue.add(start);
        visited.add(start);
        while (!queue.isEmpty()) {
            String current = queue.poll();
            if (current.equals(end)) {
                break;
            }
            for (String next : graph.get(current)) {
                if (!visited.contains(next)) {
                    visited.add(next);
                    parent.put(next, current);
                    queue.add(next);
                }
            }
        }
        if (!visited.contains(end)) {
            System.out.println("No Route Found");
            return;
        }
        ArrayList<String> path = new ArrayList<>();
        String current = end;
        while (current != null) {
            path.add(current);
            current = parent.get(current);
        }
        Collections.reverse(path);
        System.out.println("Shortest Route: " + path);
        System.out.println("Minimum Hops: " + (path.size() - 1));
    }
    static void dfs(String current, HashSet<String> visited) {
        visited.add(current);
        System.out.print(current + " ");
        for (String next : graph.get(current)) {
            if (!visited.contains(next)) {
                dfs(next, visited);
            }
        }
    }
    public static void main(String[] args) {
        for (int i = 1; i <= 10; i++) {
            addHub("H" + i);
        }
        addRoute("H1", "H2");
        addRoute("H1", "H3");
        addRoute("H2", "H4");
        addRoute("H2", "H5");
        addRoute("H3", "H6");
        addRoute("H4", "H7");
        addRoute("H5", "H7");
        addRoute("H6", "H8");
        addRoute("H7", "H9");
        addRoute("H8", "H9");
        addRoute("H9", "H10");
        System.out.println("Adjacency List:");
        for (String hub : graph.keySet()) {
            System.out.println(hub + " -> " + graph.get(hub));
        }
        System.out.println("\nBFS Shortest Route:");
        bfs("H1", "H10");
        System.out.println("\nDFS Reachable Hubs from H1:");
        dfs("H1", new HashSet<String>());
        System.out.println();
    }
}
---OUTPUT---
Adjacency List:
H1 -> [H2, H3]
H2 -> [H1, H4, H5]
H3 -> [H1, H6]
H4 -> [H2, H7]
H5 -> [H2, H7]
H6 -> [H3, H8]
H7 -> [H4, H5, H9]
H8 -> [H6, H9]
H9 -> [H7, H8, H10]
H10 -> [H9]

BFS Shortest Route:
Shortest Route: [H1, H2, H4, H7, H9, H10]
Minimum Hops: 5

DFS Reachable Hubs from H1:
H1 H2 H4 H7 H5 H9 H8 H6 H3 H10 

EXPLANATION
1. LinkedHashMap stores 10 logistics hubs and their connected routes using an adjacency list.
2. addHub() creates a hub, and addRoute() connects two hubs in both directions, making it an undirected graph.
3. bfs() uses a Queue to find the shortest route from H1 to H10 and a parent HashMap to reconstruct the path.
4. dfs() uses recursion and a HashSet to visit all reachable hubs without visiting the same hub twice.
5. The main() method creates the routes, displays the adjacency list, finds the shortest route and prints all reachable hubs
