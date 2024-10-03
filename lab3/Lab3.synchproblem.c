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
#include <synch.h>


int boarders = 0;
int unboarders = 0;
int boardQueue;
int allAboard;
int unboardQueue;
int allAshore;

int mutex1;
int mutex2;

int C;
int n;

void load(int value) {
    printf("Car is loading passengers.\n");
}

void run(int value) {
    printf("Car is running.\n");
    Sleep(2);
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

void init(int value) {
    boardQueue = NewSem(0);
    unboardQueue = NewSem(0);
    allAboard = NewSem(1);
    allAshore = NewSem(1);
    mutex1 = NewSem(1);
    mutex2 = NewSem(1);
}

void car(int value) {
    int i;
    while (1) {
        load(value);
        for (i = 0; i < C; i++) {
            V(boardQueue);
        }
        P(allAboard);

        run(value);

        unload(value);
        for (i = 0; i < C; i++) {
            V(unboardQueue);
        }
        P(allAshore);
    }
}

void passenger(int value) {
    P(boardQueue);
    board(value);

    P(mutex1);
    boarders += 1;
    if (boarders == C) {
        V(allAboard);
        boarders = 0;
    }
    V(mutex1);

    P(unboardQueue);
    unboard(value);

    P(mutex2);
    unboarders += 1;
    if (unboarders == C) {
        V(allAshore);
        unboarders = 0;
    }
    V(mutex2);
}

int mainp(int argc, char *argv[]) {
    int i;
    if (argc != 3) {
        printf("Usage: %s <C> <n>\n", argv[0]);
        return 1;
    }

    C = atoi(argv[1]);
    n = atoi(argv[2]);

    if (C >= n) {
        printf("C must be strictly smaller than n.\n");
        return 1;
    } else if (C <= 0 || n <= 0) {
        printf("C and n must both be greater than 0.\n");
        return 1;
    }

    Create(init, 3072, "init\n", (void*) &C, NORM, USR);

    Create(car, 3072, "car\n", (void*) &C, NORM, USR);

    for (i = 0; i < n; i++) {
        int *passenger_id = malloc(sizeof(int));
        if (passenger_id == NULL) {
            printf("Error allocating memory.\n");
            exit(1);
        }
        *passenger_id = i;
        Create(passenger, 3072, "pass", (void*) passenger_id, NORM, USR);
    }
    return 0;
}
