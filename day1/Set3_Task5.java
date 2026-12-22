package com.hexaware;
import java.util.Arrays;
import java.util.Comparator;
class DoctorAppointment {
    int appointmentId;
    int startTime;
    int endTime;
    DoctorAppointment(int id, int start, int end) {
        appointmentId = id;
        startTime = start;
        endTime = end;
    }
}
public class Day1_Set3_Task5 {
    static int findPrevious(DoctorAppointment[] arr, int index) {
        int low = 0;
        int high = index - 1;
        int result = -1;
        while (low <= high) {
            int mid = (low + high) / 2;
            if (arr[mid].endTime <= arr[index].startTime) {
                result = mid;
                low = mid + 1;
            } else {
                high = mid - 1;
            }
        }
        return result;
    }
    public static void main(String[] args) {
        DoctorAppointment[] appointments = {
            new DoctorAppointment(101, 900, 1000),
            new DoctorAppointment(102, 930, 1100),
            new DoctorAppointment(103, 1000, 1030),
            new DoctorAppointment(104, 1030, 1130),
            new DoctorAppointment(105, 1100, 1200),
            new DoctorAppointment(106, 1200, 1300),
            new DoctorAppointment(107, 1130, 1230),
            new DoctorAppointment(108, 1300, 1400),
            new DoctorAppointment(109, 830, 915),
            new DoctorAppointment(110, 1400, 1500)
        };
        Arrays.sort(appointments, Comparator.comparingInt(a -> a.endTime));
        System.out.println("Appointments Sorted by End Time:");
        for (DoctorAppointment a : appointments) {
            System.out.println("ID: " + a.appointmentId + " Start: " + a.startTime + " End: " + a.endTime);
        }
        int n = appointments.length;
        int[] dp = new int[n];
        int[] previous = new int[n];
        for (int i = 0; i < n; i++) {
            previous[i] = findPrevious(appointments, i);
        }
        dp[0] = 1;
        for (int i = 1; i < n; i++) {
            int include = 1;
            if (previous[i] != -1) {
                include = 1 + dp[previous[i]];
            }
            int exclude = dp[i - 1];
            dp[i] = Math.max(include, exclude);
        }
        System.out.println("\nDynamic Programming:\nMaximum Appointments: " + dp[n - 1]);
        int greedyCount = 0;
        int lastEnd = -1;
        for (int i = 0; i < n; i++) {
            if (appointments[i].startTime >= lastEnd) {
                greedyCount++;
                lastEnd = appointments[i].endTime;
            }
        }
        System.out.println("\nGreedy Approach:\nMaximum Appointments: " + greedyCount);
        System.out.println("\nComplexity:\nSorting: O(n log n)\nDP: O(n log n)\nDP Space: O(n)\nGreedy Selection: O(n)\nGreedy Space: O(1)");
    }
}

---OUTPUT--
Appointments Sorted by End Time:
ID: 109 Start: 830 End: 915
ID: 101 Start: 900 End: 1000
ID: 103 Start: 1000 End: 1030
ID: 102 Start: 930 End: 1100
ID: 104 Start: 1030 End: 1130
ID: 105 Start: 1100 End: 1200
ID: 107 Start: 1130 End: 1230
ID: 106 Start: 1200 End: 1300
ID: 108 Start: 1300 End: 1400
ID: 110 Start: 1400 End: 1500

Dynamic Programming:
Maximum Appointments: 6

Greedy Approach:
Maximum Appointments: 6

Complexity:
Sorting: O(n log n)
DP: O(n log n)
DP Space: O(n)
Greedy Selection: O(n)
Greedy Space: O(1)

EXPLANATION
1. DoctorAppointment Class: Stores appointment ID, start time and end time.
2. Sorting: Sorts appointments based on their ending time using Arrays.sort().
3. findPrevious(): Uses Binary Search to find the previous non-overlapping appointment.
4. Dynamic Programming: Uses a dp array to find the maximum number of non-overlapping appointments.
5. Greedy Approach: Selects appointments that do not overlap and compares the result with Dynamic Programming.
