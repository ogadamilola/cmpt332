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

int boarders;
int unboarders;

int boardQueue;
int allAboard;
int unboardQueue;
int allAshore;
int mutex1;
int mutex2;

void load(int value){

  }

void run(int value){

}

void unload(int value){

}

void board(int value){

}

void unboard(int value){

}

void init(int value){
    Create(car, 3072, "car", (void*) &C, NORM, USR);

    for (int i = 0; i < n; i++) {
        Create(passenger, 3072, "passenger", (void*) &i, NORM, USR);
    }

    boardQueue = NewSem(C)
    unboardQueue = NewSem(C)
    allAboard = NewSem(1)
    allAshore = NewSem(1)
    mutex1 = NewSem(1)
    mutex2 = NewSem(1)
}

void car(int value){
    load();
    boardQueue.V(C);
    allAboard.P()

    run()

    unload()
    unboardingQueue.V(C)
    allAshore.P()
}

void passenger(int value){
    boardQueue.P();
    board();

    mutex.P();
        boarders += 1;
        if (boarders == C) {
            allAboard.V();
            boarders = 0;
        }
    mutex.V();

    unboardQueue.P();
    unboard();

    mutex2.P()
        unboarders += 1;
        if (unboarders == C) {
            allAshore.V();
            unboarders = 0;
        }
    mutex2.V();

}

int mainp(int argc, char *argv[]) {
    int C;
    int n;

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

    Create(init, 3072, "init", (void) *argv[0], NORM, USR);

    return 0;
}