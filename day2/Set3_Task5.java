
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
EXPLANATION
1. The route variable stores the delivery route as a string.
2. split("[^a-zA-Z0-9]+") separates the route into individual hub names.
3. left starts from the first hub, and right starts from the last hub.
4. The while loop compares both ends using equals() and moves towards the centre.
5. If all matching positions are equal, the route is a palindrome; otherwise, it is not.
