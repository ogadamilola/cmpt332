/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <Monitor.h>
#include <secondChance.h>
#include <clock.h>
#include <pageReplacementSimCommon.h>

int threadsCompleted = 0;
int completionConditionClock = 0;
int completionConditionSC = 1;
int completionCondition = 0; /* Control variable for signaling */

RTTTHREAD programThreadClock(void *arg) {
    int i;
    unsigned int seed;
    int virtualAddress;
    int size;
    double skew = 1.0;
    
    seed = time(NULL) ^ (unsigned int)(long)arg;

    srand(seed);

    for (i = 0; i < NUM_OPERATIONS; i++) {
	printf("Thread %ld: Entering monitor 1 at PTClock\n", (long)arg);
        RttMonEnter();
	printf("Thread %ld: Entered monitor 1 at PTClock\n", (long)arg);
	printf("Thread %ld: Starting operation %d VA\n", (long)arg, i);
        virtualAddress = generateZipfAddress(TOTAL_PAGES, skew);
        printf("Thread %ld: Finished operation %d VA\n", (long)arg, i);
        printf("Thread %ld: Starting operation %d SIZING\n", (long)arg, i);
	size = rand() % MAX_OPERATION_SIZE + 1;
	printf("Thread %ld: Finished operation %d SIZING\n", (long)arg, i);
	printf("Thread %ld: Iteration %d - virtualAddress = %d, size = %d\n", (long)arg, i, virtualAddress, size);

        if (rand() % 2 == 0) {
	    printf("Thread %ld: Starting operation %d CALL READ\n", (long)arg, i);
            readPageClock(virtualAddress, size);
	    printf("Thread %ld: Finished operation %d CALL READ\n", (long)arg, i);
        } else {
	    printf("Thread %ld: Starting operation %d CALL WRITE\n", (long)arg, i);
            writePageClock(virtualAddress, size);
	    printf("Thread %ld: Finished operation %d CALL WRITE\n", (long)arg, i);
        }

	printf("Thread %ld: Exiting monitor 1 at PTClock\n", (long)arg);
	RttMonLeave();
	printf("Thread %ld: Exited monitor 1 at PTClock\n", (long)arg);
        /* RttSleep(rand() % MAX_SLEEP_TIME); */
    }
    printf("Thread %ld: Entering monitor 2 at PTClock\n", (long)arg);
    RttMonEnter();
    printf("Thread %ld: Entered monitor 2 at PTClock\n", (long)arg);
    threadsCompleted++;
    printf("Thread %ld completed. threadsCompleted = %d\n", (long)arg, threadsCompleted);
    if (threadsCompleted == NUM_THREADS) {
	printf("All threads completed. Signaling main thread.\n");
        RttMonSignal(completionConditionClock); /* Notify the main thread */
    }
    printf("Thread %ld: Exiting monitor 2 at PTClock\n", (long)arg);
    RttMonLeave();
    printf("Thread %ld: Exited monitor 2 at PTClock\n", (long)arg);
}

RTTTHREAD programThreadSC(void *arg) {
    int i;
    unsigned int seed;
    int virtualAddress;
    int size;
    double skew = 1.0;

    seed = time(NULL) ^ (unsigned int)(long)arg;

    srand(seed);

    for (i = 0; i < NUM_OPERATIONS; i++) {
	printf("Thread %ld: Entering monitor 1 at PTSC\n", (long)arg);
        RttMonEnter();
	printf("Thread %ld: Entered monitor 1 at PTSC\n", (long)arg);
        virtualAddress = generateZipfAddress(TOTAL_PAGES, skew);
        size = rand() % MAX_OPERATION_SIZE + 1;

        if (rand() % 2 == 0) {
            readPageSC(virtualAddress, size);
        } else {
            writePageSC(virtualAddress, size);
        }
	printf("Thread %ld: Exiting monitor 1 at PTSC\n", (long)arg);
	RttMonLeave();
	printf("Thread %ld: Exited monitor 1 at PTSC\n", (long)arg);
        /* RttSleep(rand() % MAX_SLEEP_TIME); */
    }

    printf("Thread %ld: Entering monitor 2 at PTSC\n", (long)arg);
    RttMonEnter();
    printf("Thread %ld: Entered monitor 2 at PTSC\n", (long)arg);
    threadsCompleted++;
    printf("Thread %ld completed. threadsCompleted = %d\n", (long)arg, threadsCompleted);
    if (threadsCompleted == NUM_THREADS) {
	printf("All threads completed. Signaling main thread.\n");
        RttMonSignal(completionConditionSC);
    }
    printf("Thread %ld: Exiting monitor 2 at PTSC\n", (long)arg);
    RttMonLeave();
    printf("Thread %ld: Exited monitor 2 at PTSC\n", (long)arg);
}


int mainp() {
    int i;
    RttSchAttr attrsClock;
    RttSchAttr attrsSC;
    RttThreadId *threadsClock;
    RttThreadId *threadsSC;

    threadsClock = (RttThreadId *)malloc(NUM_THREADS * sizeof(RttThreadId));
    threadsSC = (RttThreadId *)malloc(NUM_THREADS * sizeof(RttThreadId));

    if (threadsClock == NULL || threadsSC == NULL) {
        fprintf(stderr, "Failed to allocate memory for thread arrays.\n");
        exit(EXIT_FAILURE);
    }

    attrsClock.startingtime = RTTZEROTIME;
    attrsClock.deadline = RTTNODEADLINE;
    attrsClock.priority = RTTHIGH;

    attrsSC.startingtime = RTTZEROTIME;
    attrsSC.deadline = RTTNODEADLINE;
    attrsSC.priority = RTTHIGH;

    RttMonInit(NUM_THREADS);
    initPageTableClock();
    initMemoryFramesClock();

    printf("\nRunning simulation with Clock Page Replacement Algorithm\n");
    for (i = 0; i < NUM_THREADS; i++) {
        if (RttCreate(&threadsClock[i], programThreadClock, 16000, "ClockPRA",
                      (void *)1, attrsClock, RTTUSR) != 0) {
            fprintf(stderr, "Error creating Clock thread %d\n", i);
            exit(EXIT_FAILURE);
        }
    }

    printf("Thread entering monitor at main: Clock.\n");
    RttMonEnter();
    printf("Thread entered monitor at main: Clock.\n");
    while (threadsCompleted < NUM_THREADS) {
        RttMonWait(completionCondition); /* Wait for a signal from a worker thread */
    }
    printf("Thread exiting monitor at main: Clock.\n");
    RttMonLeave();
    printf("Thread exited monitor at main: Clock.\n");


    /*threadsCompleted = 0;

    initPageTableSC();
    initMemoryFramesSC();

    printf("\nRunning simulation with Second Chance Page Replacement Algorithm\n");
    for (i = 0; i < NUM_THREADS; i++) {
        if (RttCreate(&threadsSC[i], programThreadSC, 16000, "SCPRA",
                      (void *)2, attrsSC, RTTUSR) != 0) {
            fprintf(stderr, "Error creating SC thread %d\n", i);
            exit(EXIT_FAILURE);
        }
    }

    printf("Thread entering monitor at main: SC.\n");
    RttMonEnter();
    printf("Thread entered monitor at main: SC.\n");
    while (threadsCompleted < NUM_THREADS) {
	printf("Main thread waiting. threadsCompleted = %d\n", threadsCompleted);
        RttMonWait(completionCondition);
	printf("All threads completed. Main thread proceeding.\n");
    }
    printf("Thread exiting monitor at main: SC.\n");
    RttMonLeave();
    printf("Thread exited monitor at main: SC.\n"); */

    printSimulationResultsClock();
    /* printSimulationResultsSC(); */

    free(threadsClock);
    /* free(threadsSC); */

    return 0;
}

