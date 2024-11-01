/* Dami Adetula ola746 11279065 Lab 6 */
/**/
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <monitor.h>
#include <BestFitMonitor.h>

#define MAX_ALLOCATIONS 100

RttThreadId *threadId;
static RttSem sem; /* signal completion */

/* Default Simulation Parameters */
int numThreads = 5;
int maxSleepTime = 3;
int maxAllocation = 128;
int freeProbability = 50;
int numIterations = 10;

int **allocatedBlocks;
int *allocationsCount;

/* Allocates and frees memory in a loop */
void memoryRoutine(void *arg) {
    int i;
    int allocationSize;
    int sleepTime;
    int address;
    int allocatedAddress;
    int blockIndex;
    int threadIndex = (int)(intptr_t)arg;

    for (i = 0; i < numIterations; i++) {
        allocationSize = (rand() % maxAllocation) + 1;
        printf("Thread %d: Attempting to allocate %d bytes\n", 
			 threadIndex, allocationSize);

        allocatedAddress = BF_Allocate(allocationSize);

        /* Sleep for a random time */
        sleepTime = rand() % maxSleepTime + 1;
        RttSleep(sleepTime);

	if (allocatedAddress != -1) {

            allocatedBlocks[threadIndex][allocationsCount[threadIndex]++]
		    = allocatedAddress;
            printf("Thread %d: Allocated %d bytes at address %d\n", 
			    threadIndex, allocationSize, allocatedAddress);
        } else {
            printf("Thread %d: Allocation failed for %d bytes\n", threadIndex, 
			    allocationSize);
        }

        /* Decide whether to free memory based on freeProbability */
        if ((rand() % 100) < freeProbability && 
			allocationsCount[threadIndex] > 0) {
            blockIndex = rand() % allocationsCount[threadIndex];
            address = allocatedBlocks[threadIndex][blockIndex];
            printf("Thread %d: Freeing memory at address %d\n", 
			    threadIndex, address);
            Free(address);

            /* Remove the freed address from the list */
            allocatedBlocks[threadIndex][blockIndex] = 
		    allocatedBlocks[threadIndex]
		    [--allocationsCount[threadIndex]];
        }
    }
    RttV(sem);
    RttExit();
}

void mainp(int argc, char *argv[]) {
    int i;
    RttSchAttr threadAttrs;

    if (argc > 1) {
        numThreads = atoi(argv[1]);
    }
    if (argc > 2) { 
	maxSleepTime = atoi(argv[2]);
    }
    if (argc > 3) {
	maxAllocation = atoi(argv[3]);
    }
    if (argc > 4) { 
	freeProbability = atoi(argv[4]);
    }
    if (argc > 5) {
	numIterations = atoi(argv[5]);
    }

    printf("Starting simulation with %d threads\n", numThreads);
    printf("Max sleep time: %d seconds\n", maxSleepTime);
    printf("Max allocation size: %d bytes\n", maxAllocation);
    printf("Free probability: %d%%\n", freeProbability);
    printf("Number of iterations per thread: %d\n", numIterations);

    RttAllocSem(&sem, 0, RTTFCFS);
    RttMonInit(1);
    initializeMemory();

    threadId = malloc(numThreads * sizeof(RttThreadId));
    if (threadId == NULL) {
        perror("Error allocating memory for thread IDs.\n");
        exit(1);
    }
    allocatedBlocks = malloc(numThreads * sizeof(int *));
    allocationsCount = malloc(numThreads * sizeof(int));

    for (i = 0; i < numThreads; i++) {
        allocatedBlocks[i] = malloc(MAX_ALLOCATIONS * sizeof(int));
        if (allocatedBlocks[i] == NULL) {
            perror("Error allocating memory for tracking allocations.\n");
            exit(1);
        }
	allocationsCount[i] = 0;
    }

    threadAttrs.startingtime = RTTZEROTIME;
    threadAttrs.priority = RTTHIGH;
    threadAttrs.deadline = RTTNODEADLINE;

    for (i = 0; i < numThreads; i++) {
        if (RttCreate(&threadId[i], memoryRoutine, 16000, "MemoryThread", 
				(void *)(intptr_t)i, threadAttrs, 
				RTTUSR) == RTTFAILED) {
            perror("Error creating thread.\n");
	    free(threadId);
            exit(1);
        }

    }

    for (i = 0; i < numThreads; i++) {
        RttP(sem);
    }

    printf("Simulation complete\n");
    RttFreeSem(sem);
   

    for (i = 0; i < numThreads; i++) {
        free(allocatedBlocks[i]);
    }

    free(allocatedBlocks);
    free(allocationsCount);
    free(threadId);
}

