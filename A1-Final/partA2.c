/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>
#include <square.h>     
#include <os.h>


typedef struct {
    int index;
    int counter;   /* Count of invocations of Square */
    int size;      /* The size to compute squares */
    bool finished; /* Whether the thread is finished */
} ThreadInfo;

/* Global flag to signal threads when to stop */
bool keepRunning = true;

/* Function to print thread stats */
void printStats(ThreadInfo* info, long elapsed) {
    printf("Thread %d:\n", info->index);
    printf("\tElapsed Time: %ld ms\n", elapsed);
    printf("\tNumber of Invocations of Square(): %d\n", info->counter);
}

/* Function to count invocations of Square
 * Increments counter for each invocation of Square
 */
int SquareCounter(int N, int* counter) {
    (*counter)++;
    return Square(N);
}

/* Thread function */
void PThread(void* arg) {
    ThreadInfo* info = (ThreadInfo*)arg;
    long elapsed;
    int i;
    info->counter = 0;
    
    /* Start timer for this thread */
    StartETimer(0);

    /* Thread's work loop */
    while (keepRunning) {
        for (i = 1; i <= info->size; i++) {
            SquareCounter(i, &info->counter);
        }
    }

    /* Get elapsed time for the thread */
    elapsed = GetETimer(0);

    /* Print stats once the thread completes */
    printStats(info, elapsed);

    /* Mark the thread as finished */
    info->finished = true;
}

/* Check if an argument is a valid positive integer */
int validInt(const char* str) {
    char* endptr;
    long value = strtol(str, &endptr, 10);
    if (*endptr != '\0' || value <= 0) {
        return 0;
    }
    return 1;
}

int main(int argc, char *argv[]) {
    PID* threads;
    ThreadInfo* threadInfo;
    int numThreads, deadline, size, i;
    char stack[512];

    /* Validate command-line arguments */
    if (argc != 4) {
        fprintf(stderr, "Usage: %s threads deadline size\n", argv[0]);
        return 1;
    }

    /* Validate input arguments */
    if (!validInt(argv[1]) || !validInt(argv[2]) || !validInt(argv[3])) {
        fprintf(stderr, "Error: All arguments must be valid positive ints. \
		       	\n");
        return 1;
    }

    numThreads = atoi(argv[1]);
    deadline = atoi(argv[2]);
    size = atoi(argv[3]);

    /* Allocate memory for thread array and thread info */
    threads = (PID*)malloc(numThreads * sizeof(PID));
    threadInfo = (ThreadInfo*)malloc(numThreads * sizeof(ThreadInfo));

    /* Initialize threads */
    for (i = 0; i < numThreads; i++) {
        threadInfo[i].index = i;
        threadInfo[i].size = size;
        threadInfo[i].finished = false;

        printf("Creating thread %d\n", i);

        /* Create thread using UBC Pthreads Create() function */
        if (Create(PThread, 512, stack, &threadInfo[i], 0, 0) != 0) {
            perror("Error creating thread");
            free(threads);
            free(threadInfo);
            return 1;
        }
    }

    /* Wait for the deadline */
    Sleep(deadline * 1000);
    keepRunning = false;  /* Signal threads to stop */

    /* Cancel unfinished threads and print stats */
    for (i = 0; i < numThreads; i++) {
        if (!threadInfo[i].finished) {
            printf("Canceling thread %d\n", i);
            Kill(threads[i]);
        }
    }

    /* Clean up */
    free(threads);
    free(threadInfo);

    printf("All threads have completed.\n");
    return 0;
}

