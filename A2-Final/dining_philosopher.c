/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <os.h>
#include <standards.h>
#include <dining_philosopher_monitor.h>

#define SLEEPMAX 200


PROCESS philosopher(void *arg) {
    long myId = (long) arg;

    for (;;) {
        printf("Philosopher %ld is thinking\n", myId);
        Sleep((int)(rand() % SLEEPMAX));

        printf("Philosopher %ld is hungry\n", myId);
        GetForks(myId);

        printf("Philosopher %ld is eating\n", myId);
        Sleep((int)(rand() % SLEEPMAX));

        PutForks(myId);
        printf("Philosopher %ld is done eating\n", myId);
    }
}


int mainp() {
    PID tempPid;
    setbuf(stdout, 0);
    srand(71);
    Initialize();

    tempPid = Create((void (*)())philosopher, 16000, "Philosopher",
                     (void *) 0, NORM, USR) == PNUL;
    if (tempPid == PNUL) perror("Create");
    tempPid = Create((void (*)())philosopher, 16000, "Philosopher",
                     (void *) 1, NORM, USR) == PNUL;
    if (tempPid == PNUL) perror("Create");
    tempPid = Create((void (*)())philosopher, 16000, "Philosopher",
                     (void *) 2, NORM, USR) == PNUL;
    if (tempPid == PNUL) perror("Create");
    tempPid = Create((void (*)())philosopher, 16000, "Philosopher",
                     (void *) 3, NORM, USR) == PNUL;
    if (tempPid == PNUL) perror("Create");
    tempPid = Create((void (*)())philosopher, 16000, "Philosopher",
                     (void *) 4, NORM, USR) == PNUL;
    if (tempPid == PNUL) perror("Create");



    printf("Dining Philosopher processes created\n");
    return 0;
}
