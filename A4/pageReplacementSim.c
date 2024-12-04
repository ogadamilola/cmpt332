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
        RttMonEnter();
	printf("Thread %ld: Starting operation %d\n", (long)arg, i);
        virtualAddress = generateZipfAddress(TOTAL_PAGES, skew);
        size = rand() % MAX_OPERATION_SIZE + 1;

        if (rand() % 2 == 0) {
            readPageClock(virtualAddress, size);
        } else {
            writePageClock(virtualAddress, size);
        }

	RttMonLeave();
        RttSleep(rand() % MAX_SLEEP_TIME);
    }
    RttMonEnter();
    threadsCompleted++;
    printf("Thread %ld completed. threadsCompleted = %d\n", (long)arg, threadsCompleted);
    if (threadsCompleted == NUM_THREADS) {
	printf("All threads completed. Signaling main thread.\n");
        RttMonSignal(completionConditionClock); /* Notify the main thread */
    }
    RttMonLeave();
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
        RttMonEnter();
        virtualAddress = generateZipfAddress(TOTAL_PAGES, skew);
        size = rand() % MAX_OPERATION_SIZE + 1;

        if (rand() % 2 == 0) {
            readPageSC(virtualAddress, size);
        } else {
            writePageSC(virtualAddress, size);
        }

	RttMonLeave();
        RttSleep(rand() % MAX_SLEEP_TIME);
    }

    RttMonEnter();
    threadsCompleted++;
    printf("Thread %ld completed. threadsCompleted = %d\n", (long)arg, threadsCompleted);
    if (threadsCompleted == NUM_THREADS) {
	printf("All threads completed. Signaling main thread.\n");
        RttMonSignal(completionConditionSC);
    }
    RttMonLeave();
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

    RttMonEnter();
    while (threadsCompleted < NUM_THREADS) {
        RttMonWait(completionCondition); /* Wait for a signal from a worker thread */
    }
    RttMonLeave();

    threadsCompleted = 0;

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

    RttMonEnter();
    while (threadsCompleted < NUM_THREADS) {
        RttMonWait(completionCondition);
    }
    RttMonLeave();

    printSimulationResultsClock();
    printSimulationResultsSC();

    free(threadsClock);
    free(threadsSC);

    return 0;
}

