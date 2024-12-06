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
    
    seed = time(NULL) ^ (unsigned int)(long)arg;

    srand(seed);

    for (i = 0; i < NUM_OPERATIONS; i++) {
        RttMonEnter();
        virtualAddress = generateZipfAddress(TOTAL_PAGES, SKEW);
	size = rand() % MAX_OPERATION_SIZE + 1;

        if (rand() % 100 < 70) {
            readPageClock(virtualAddress, size);
        } else {
            writePageClock(virtualAddress, size);
        }
	RttMonLeave();
        RttSleep(rand() % MAX_SLEEP_TIME);
    }
    RttMonEnter();
    threadsCompleted++;
    if (threadsCompleted == NUM_THREADS) {
        RttMonSignal(completionConditionClock); /* Notify the main thread */
    }
    RttMonLeave();
}

RTTTHREAD programThreadSC(void *arg) {
    int i;
    unsigned int seed;
    int virtualAddress;
    int size;

    seed = time(NULL) ^ (unsigned int)(long)arg;

    srand(seed);

    for (i = 0; i < NUM_OPERATIONS; i++) {
        RttMonEnter();
        virtualAddress = generateZipfAddress(TOTAL_PAGES, SKEW);
        size = rand() % MAX_OPERATION_SIZE + 1;

        if (rand() % 100 < 70) {
            readPageSC(virtualAddress, size);
        } else {
            writePageSC(virtualAddress, size);
        }
	RttMonLeave();
        RttSleep(rand() % MAX_SLEEP_TIME);
    }

    RttMonEnter();
    threadsCompleted++;
    if (threadsCompleted == NUM_THREADS) {
        RttMonSignal(completionConditionSC);
    }
    RttMonLeave();
}

/* Main simulation function */
int mainp(int argc, char *argv[]) {
    int i;
    RttSchAttr attrsClock;
    RttSchAttr attrsSC;
    RttThreadId *threadsClock;
    RttThreadId *threadsSC;


    /* Runtime configurable parameters with fallback to macros */
    int wordSize = WORD_SIZE;
    int numThreads = NUM_THREADS;
    int pageSize = PAGE_SIZE;
    int memorySize = MEMORY_SIZE;
    int totalPages = TOTAL_PAGES;
    int numOperations = NUM_OPERATIONS;
    int maxMemoryFrames = MAX_MEMORY_FRAMES;
    double skew = SKEW;

    if (argc == 9) {
        wordSize = atoi(argv[1]);
        numThreads = atoi(argv[2]);
        pageSize = atoi(argv[3]);
        memorySize = atoi(argv[4]);
        totalPages = atoi(argv[5]);
        numOperations = atoi(argv[6]);
        maxMemoryFrames = atoi(argv[7]);
        skew = atof(argv[8]);
    }

    printf("Simulation Parameters:\n");
    printf("WORD_SIZE=%d, NUM_THREADS=%d, PAGE_SIZE=%d, MEMORY_SIZE=%d, ",
		    wordSize, numThreads, pageSize, memorySize); 
    printf("TOTAL_PAGES=%d, NUM_OPERATIONS=%d, MAX_MEMORY_FRAMES=%d, ", 
		    totalPages, numOperations, maxMemoryFrames);
    printf("SKEW=%f\n", skew);

    /* Allocate memory for thread arrays */
    threadsClock = (RttThreadId *)malloc(NUM_THREADS * sizeof(RttThreadId));
    threadsSC = (RttThreadId *)malloc(NUM_THREADS * sizeof(RttThreadId));

    if (threadsClock == NULL || threadsSC == NULL) {
        fprintf(stderr, "Failed to allocate memory for thread arrays.\n");
        exit(EXIT_FAILURE);
    }

    /* Initialize thread attributes */
    attrsClock.startingtime = RTTZEROTIME;
    attrsClock.deadline = RTTNODEADLINE;
    attrsClock.priority = RTTHIGH;

    attrsSC.startingtime = RTTZEROTIME;
    attrsSC.deadline = RTTNODEADLINE;
    attrsSC.priority = RTTHIGH;

    /* Initialize monitor and simulation data structures */
    RttMonInit(NUM_THREADS);
    initPageTableClock();
    initMemoryFramesClock();

    /* Run simulation with Clock Page Replacement Algorithm */
    printf("Running simulation with Clock Page Replacement Algorithm\n");
    for (i = 0; i < NUM_THREADS; i++) {
        if (RttCreate(&threadsClock[i], programThreadClock, 16000, "ClockPRA",
                      (void *)1, attrsClock, RTTUSR) != 0) {
            printf("Error creating Clock thread %d\n", i);
            exit(EXIT_FAILURE);
        }
    }

    RttMonEnter();
    while (threadsCompleted < NUM_THREADS) {
        RttMonWait(completionConditionClock);
    }
    RttMonLeave();

    threadsCompleted = 0;


    /* Initialize Second Chance simulation data structures */
    initPageTableSC();
    initMemoryFramesSC();

    /* Run simulation with Second Chance Page Replacement Algorithm */
    printf("Running sim with Second Chance Page Replacement Algorithm\n");
    for (i = 0; i < NUM_THREADS; i++) {
        if (RttCreate(&threadsSC[i], programThreadSC, 16000, "SCPRA",
                      (void *)2, attrsSC, RTTUSR) != 0) {
            printf("Error creating SC thread %d\n", i);
            exit(EXIT_FAILURE);
        }
    }

    RttMonEnter();
    while (threadsCompleted < NUM_THREADS) {
        RttMonWait(completionConditionSC);
    }
    RttMonLeave();

    threadsCompleted = 0;

    printSimulationResultsClock();
    printSimulationResultsSC();

    /* commented because i don't need to use it rn,
     * just displaying usage */
    /* logSimulationResultsClock();
    logSimulationResultsSC(); */  

    /* Clean up resources */
    free(threadsClock);
    free(threadsSC);

    return 0;
}
