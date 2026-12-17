
package com.hexaware;
import java.util.*;
class Day2_Set3_Task2 {
    public static void main(String[] args) {
        HashMap<String, HashSet<String>> map = new HashMap<>();
        String tracking[] = {
            "TRK101", "TRK102", "TRK101", "TRK101", "TRK103"
        };
        String hubs[] = {
            "H1", "H2", "H1", "H3", "H2"
        };
        System.out.println("Parcel Tracking Details:");
        for (int i = 0; i < tracking.length; i++) {
            String parcel = tracking[i];
            String hub = hubs[i];
            if (!map.containsKey(parcel)) {
                map.put(parcel, new HashSet<String>());
            }
            HashSet<String> scannedHubs = map.get(parcel);
            if (scannedHubs.contains(hub)) {
                System.out.println(parcel + " at " + hub +
                    " : Duplicate Scan");
            } else {
                scannedHubs.add(hub);
                System.out.println(parcel + " at " + hub +
                    " : New Scan");
            }
        }
    }
}
---OUTPUT---
Parcel Tracking Details:
TRK101 at H1 : New Scan
TRK102 at H2 : New Scan
TRK101 at H1 : Duplicate Scan
TRK101 at H3 : New Scan
TRK103 at H2 : New Scan
 
