/* Zach Sousa
Zss473
11302839

Keven Kelly
klk808
11243173 */

#include <standards.h>
#include <os.h>
#include <stdlib.h>
#include <stdio.h>


void load(int value){

  }

int main(int argc, char *argv[]) {
    int C;
    int n;

    int boarders;
    int unboarders;

    int boardQueue;
    int allAboard;
    int unboardQueue;
    int allAshore;
    int mutex1;
    int mutex2;

    C = atoi(argv[0]);
    n = atoi(argv[0]);

    if (C >= n) {
        printf("C must be strictly smaller then n")
        return 1;
    }
    else if (c <= 0 || n <= 0) {
        printf("C and n must both be greater then 0")
        return 1;
    }

    boardQueue = NewSem(C)
    allAboard = NewSem(1)
    unboardQueue = NewSem(2)
    allAshore = NewSem(3)
    mutex1 = NewSem(4)
    mutex2 = NewSem(5)

    return 0;
}