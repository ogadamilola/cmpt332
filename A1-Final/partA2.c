/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <unistd.h>
#include <stdbool.h>
#include <sys/time.h>
#include <square.h>


typedef struct {
    int index;
    int counter;                 /* Count of invocations of Square */
    struct timeval start_time;    /* Start time for the thread */
    int size;                    /* The size to compute squares */
    bool finished;               /* Whether the thread is finished */
} ThreadInfo;


bool keepRunning = true;


/* Function to print thread stats */
void printStats(ThreadInfo* info) {
    struct timeval end_time;
    long elapsed;
    gettimeofday(&end_time, NULL);
    elapsed = (end_time.tv_sec - info->start_time.tv_sec) * 1000 +
              (end_time.tv_usec - info->start_time.tv_usec) / 1000;
    printf("Thread %d (unfinished):\n", info->index);
    printf("\tElapsed Time: %ld ms\n", elapsed);
    printf("\tNumber of Invocations of Square(): %d\n", info->counter);
}


/* Function to count invocations of Square
 * increments counter for each invocation of Square
 */
int SquareCounter(int N, int* counter) {
    (*counter)++;
    return Square(N);  
}


/* Thread function */
void* PThread(void* arg) {
    ThreadInfo* info = (ThreadInfo*)arg;
    int i;

    info->counter = 0;

    while (keepRunning) {
        for (i = 1; i <= info->size; i++) {
            SquareCounter(i, &info->counter);
        }
    }

    info->finished = true;
    return NULL;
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
    int numThreads, deadline, size, i;
    pthread_t* threads;
    ThreadInfo* threadInfo;

    /* Validate command-line arguments */
    if (argc != 4) {
        fprintf(stderr, "Usage: %s threads deadline size\n", argv[0]);
        return 1;
    }

    /* Validate input arguments */
    if (!validInt(argv[1]) || !validInt(argv[2]) || !validInt(argv[3])) {
        fprintf(stderr, "Error: All arguments must be valid positive integers.\
		       	\n");
        return 1;
    }

    numThreads = atoi(argv[1]);
    deadline = atoi(argv[2]);
    size = atoi(argv[3]);

    /* Allocate memory for thread array and thread info */
    threads = (pthread_t*)malloc(numThreads * sizeof(pthread_t));
    threadInfo = (ThreadInfo*)malloc(numThreads * sizeof(ThreadInfo));

    /* Initialize threads */
    for (i = 0; i < numThreads; i++) {
        threadInfo[i].index = i;
        threadInfo[i].size = size;
        threadInfo[i].finished = false;
        gettimeofday(&threadInfo[i].start_time, NULL);
	printf("Creating thread %d\n", i);

        if (pthread_create(&threads[i], NULL, PThread, &threadInfo[i]) != 0) {
            perror("Error creating thread");
            free(threads);
            free(threadInfo);
            return 1;
        }
    }

    /* Wait for the deadline */
    sleep(deadline);
    keepRunning = false;  /*  Signal threads to stop */

    /* Cancel unfinished threads and print stats */
    for (i = 0; i < numThreads; i++) {
        if (!threadInfo[i].finished) {
	    printf("Canceling thread %d\n", i);
            pthread_cancel(threads[i]);
        }
	printStats(&threadInfo[i]);
    }

    /* Clean up */
    free(threads);
    free(threadInfo);

    printf("All threads have completed.\n");
    return 0;
}
