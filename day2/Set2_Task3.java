
package com.hexaware;
import java.util.*;
class Day2_Set2_Task3 {
    static Map<String, List<String>> graph = new LinkedHashMap<>();
    static void addStage(String stage) {
        graph.put(stage, new ArrayList<>());
    }
    static void addPath(String from, String to) {
        graph.get(from).add(to);
    }
    static void bfs(String start, String end) {
        Queue<String> queue = new LinkedList<>();
        Map<String, String> parent = new HashMap<>();
        Set<String> visited = new HashSet<>();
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
            System.out.println("No Path Found");
            return;
        }
        List<String> path = new ArrayList<>();
        String current = end;
        while (current != null) {
            path.add(current);
            current = parent.get(current);
        }
        Collections.reverse(path);
        System.out.println("Shortest Path: " + path);
    }
    static boolean dfs(String current, Map<String, Integer> visited) {
        visited.put(current, 1);
        for (String next : graph.get(current)) {
            if (visited.getOrDefault(next, 0) == 1) {
                return true;
            }
            if (visited.getOrDefault(next, 0) == 0) {
                if (dfs(next, visited)) {
                    return true;
                }
            }
        }
        visited.put(current, 2);
        return false;
    }
    static boolean detectCycle() {
        Map<String, Integer> visited = new HashMap<>();
        for (String stage : graph.keySet()) {
            if (visited.getOrDefault(stage, 0) == 0) {
                if (dfs(stage, visited)) {
                    return true;
                }
            }
        }
        return false;
    }
    public static void main(String[] args) {
        addStage("Registration");
        addStage("Assessment");
        addStage("Survey");
        addStage("Settlement");
        addPath("Registration", "Assessment");
        addPath("Assessment", "Survey");
        addPath("Assessment", "Settlement");
        addPath("Survey", "Settlement");
        System.out.println("Claim Approval Stages:");
        bfs("Registration", "Settlement");
        if (detectCycle()) {
            System.out.println("Circular Dependency Detected");
        } else {
            System.out.println("No Circular Dependency");
        }
        addPath("Settlement", "Assessment");
        System.out.println("\nAfter Adding a Loop:");
        if (detectCycle()) {
            System.out.println("Circular Dependency Detected");
        } else {
            System.out.println("No Circular Dependency");
        }
    }
}
---OUTPUT---
Claim Approval Stages:
Shortest Path: [Registration, Assessment, Settlement]
No Circular Dependency

After Adding a Loop:
Circular Dependency Detected

EXPLANATION
1. LinkedHashMap stores insurance claim approval stages and their connections as a directed graph.
2. addStage() adds a new stage, and addPath() creates a connection between two stages.
3. bfs() uses a Queue to find the shortest path from Registration to Settlement and a parent map to reconstruct the path.
4. dfs() uses recursion and three states (0 = unvisited, 1 = visiting, 2 = visited) to detect cycles.
5. detectCycle() checks all stages, and the program adds a loop to verify circular dependency detection.
