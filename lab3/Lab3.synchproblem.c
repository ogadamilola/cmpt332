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

/* Globals */
int boarders;
int unboarders;

int boardQueue;
int allAboard;
int unboardQueue;
int allAshore;
int mutex1;
int mutex2;

void load(int value) {
    printf("Car is loading passengers.\n");
}

void run(int value) {
    printf("Car is running.\n");
    sleep(2);
}

void unload(int value) {
    printf("Car is unloading passengers.\n");
}

void board(int value) {
    printf("Passenger %d is boarding the car.\n", value);
}

void unboard(int value) {
    printf("Passenger %d is unboarding the car.\n", value);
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

void car(int value) {
    while (1) {
        // Car load sequence
        load(value);
        for (int i = 0; i < C; i++) {
            V(boardQueue);
        }
        P(allAboard);

        run(value);

        unload(value);
        for (int i = 0; i < C; i++) {
            V(unboardQueue);
        }
        P(allAshore);
    }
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

nt mainp(int argc, char *argv[]) {
    if (argc != 3) {
        printf("Usage: %s <C> <n>\n", argv[0]);
        return 1;
    }

    int C = atoi(argv[1]);  // Capacity of the car
    int n = atoi(argv[2]);  // Total number of passengers

    if (C >= n) {
        printf("C must be strictly smaller than n.\n");
        return 1;
    } else if (C <= 0 || n <= 0) {
        printf("C and n must both be greater than 0.\n");
        return 1;
    }

    // Initialize semaphores and create threads
    Create(init, 3072, "init", (void*) &C, NORM, USR);

    return 0;
}