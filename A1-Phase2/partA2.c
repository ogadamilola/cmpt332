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

