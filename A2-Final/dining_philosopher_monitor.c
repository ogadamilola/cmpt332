/* Dami Adetula ola756 11279065
Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <os.h>
#include <dining_philosopher_monitor.h>
#include <Monitor.h>


/* INITIALIZATION CODE */
#define Fork1 0
#define Fork2 1
#define Fork3 2
#define Fork4 3
#define Fork5 4

#define numConds  5

State state[5];

void Initialize(void) {
    int i;
    MonInit(numConds);
    for (i = 0; i < 5; i++) {
        state[i] = THINKING;
    }
}

int left(int i) {
    return (i + 5 - 1) % 5;
}

int right(int i) {
    return (i + 1) % 5;
}

/* Philosopher picks up chopsticks if both neighbors are not eating */
void GetForks(int i) {
    MonEnter();

    state[i] = HUNGRY;
    Test(i);

    if (state[i] != EATING) {
        MonWait(i);
    }

    MonLeave();
}

/* Philosopher puts down chopsticks and signals neighbors */
void PutForks(int i) {
    MonEnter();

    state[i] = THINKING;
    Test(left(i));
    Test(right(i));

    MonLeave();
}

/* Checks if ith philosopher can start eating */
void Test(int i) {
    if (state[i] == HUNGRY &&
        state[left(i)] != EATING &&
        state[right(i)] != EATING) {

        state[i] = EATING;
        MonSignal(i);
        }
}
