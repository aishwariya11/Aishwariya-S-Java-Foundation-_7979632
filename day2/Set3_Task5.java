
package com.hexaware;
class Day2_Set3_Task5 {
    public static void main(String[] args) {
        String route = "H1-A2-B3-A2-H1";
        String hubs[] = route.split("[^a-zA-Z0-9]+");
        int left = 0;
        int right = hubs.length - 1;
        boolean palindrome = true;
        while (left < right) {
            if (!hubs[left].equals(hubs[right])) {
                palindrome = false;
                break;
            }
            left++;
            right--;
        }
        System.out.println("Delivery Route: " + route);
        if (palindrome) {
            System.out.println("The Route is a Palindrome");
        } else {
            System.out.println("The Route is Not a Palindrome");
        }
    }
}
----OUTPUT---
Delivery Route: H1-A2-B3-A2-H1
The Route is a Palindrome
