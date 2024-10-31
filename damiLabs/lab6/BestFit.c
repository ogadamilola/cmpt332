/* Dami Adetula ola746 11279065 Lab 6 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <BestFitMonitor.h>

/* Default Simulation Parameters */
int numThreads = 5;
int maxSleepTime = 3;
int maxAllocation = 128;
int freeProbability = 50;
int numIterations = 10;

/* Allocates and frees memory in a loop */
void memoryRoutine(void *arg) {
    for (int i = 0; i < numIterations; i++) {
        int allocationSize = (rand() % maxAllocation) + 1;
        printf("Thread %d: Attempting to allocate %d bytes\n", RttMyThreadId(),
		       	allocationSize);

        BF_Allocate(allocationSize);

        /* Sleep for a random time */
        int sleepTime = rand() % maxSleepTime + 1;
        RttSleep(sleepTime);

        /* Decide whether to free memory based on freeProbability */
        if ((rand() % 100) < freeProbability) {
            int address = rand() % TOTAL_MEMORY_SIZE;  /* Random seeding */
            printf("Thread %d: Freeing memory at address %d\n", 
			    RttMyThreadId(), address);
            Free(address);
        }
    }
    RttExit();
}

void mainp(int argc, char *argv[]) {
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

    printf("Starting simulation with %d threads, max sleep time %d,
		    max allocation %d, free probability %d%%,
		    %d iterations per thread\n",
           numThreads, maxSleepTime, maxAllocation, freeProbability, 
	   numIterations);

    RttMonInit(1);
    initializeMemory();

    RttSchAttr threadAttrs;
    threadAttrs.startingtime = RTTZEROTIME;
    threadAttrs.priority = RTTNORM;
    threadAttrs.deadline = RTTNODEADLINE;

    for (int i = 0; i < numThreads; i++) {
        RttThreadId threadId;
        if (RttCreate(&threadId, memoryRoutine, 16000, "MemoryThread", NULL, 
				threadAttrs, RTTUSR) == RTTFAILED) {
            perror("Error creating thread.\n");
            exit(1);
        }
    }

    printf("Simulation complete.\n");
}

