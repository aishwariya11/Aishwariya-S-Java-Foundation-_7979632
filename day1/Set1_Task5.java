package com.hexaware;
public class Day1_Set1_Task5 {
    public static void main(String[] args) {
        int[] coins = {4, 3, 1};
        int amount = 6;
        int remaining = amount;
        int count = 0;
        System.out.println("Greedy Approach:");
        for (int coin : coins) {
            while (remaining >= coin) {
                remaining = remaining - coin;
                count++;
                System.out.println("Selected Coin: " + coin);
            }
        }
        System.out.println("Total Coins: " + count);
        System.out.println("\nDynamic Programming Approach:");
        int[] dp = new int[amount + 1];
        for (int i = 1; i <= amount; i++) {
            dp[i] = 999999;
        }
        dp[0] = 0;
        for (int i = 1; i <= amount; i++) {
            for (int coin : coins) {
                if (i >= coin) {
                    dp[i] = Math.min(dp[i],
                            dp[i - coin] + 1);
                }
            }
        }
        System.out.println("Minimum Coins: " + dp[amount]);
    }
}

---OUTPUT---
Selected Coin: 1
Selected Coin: 1
Total Coins: 3

Dynamic Programming Approach:
Minimum Coins: 2

-----EXPLANATION---
1. Greedy Approach: Selects coins one by one based on the given order until the amount becomes zero.
2. Remaining: Tracks the balance amount after selecting each coin.
3. Dynamic Programming: Uses a dp array to calculate the minimum number of coins for each amount.
4. Math.min(): Selects the minimum coins required by comparing possible combinations.
5. Final Output: Greedy uses 3 coins, whereas Dynamic Programming finds the minimum of 2 coins (3 + 3).
