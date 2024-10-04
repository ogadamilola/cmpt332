/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>
#include <os.h>
#include <square.h>

#define STACK_SIZE (2 << 22)


size_t* square_counts; /* Global array to track square calls per thread */
bool keepRunning = true;

typedef struct {
    int index;
    int size;      /* The size to compute squares */
    long elapsed;  /* Time taken by the thread */
} ThreadInfo;

/* Function for the child threads */
void childThread(void* arg) {
    int i;
    size_t count;
    long start_time;
    PID my_pid;
    long run_time;
    ThreadInfo* info = (ThreadInfo*)arg;
    count = 0;
    start_time = Time();
    my_pid = MyPid();      

    /* Child thread computes squares */
    for (i = 1; i <= info->size && keepRunning; i++) {
        Square(i);
        count++;
    }

    /* Get the elapsed time for the thread */
    run_time = (Time() - start_time) * 10;
    info->elapsed = run_time;
    square_counts[my_pid - 2] = count;

    /* Mark completion */
    printf("Thread %d: No. of Square calls: %lu, Elapsed time: %ld ms\n",
           info->index, square_counts[my_pid - 2], info->elapsed);
    Pexit();
}

/* Function for the parent thread */
void parentThread(int* args) {
    int i;
    int numThreads;
    int deadline;
    int size;
    PID* threads;
    ThreadInfo* threadInfo;

    /* Parse arguments */
    numThreads = args[0];
    deadline = args[1];
    size = args[2];

    /* Allocate memory for thread info and threads */
    threads = malloc(numThreads * sizeof(PID));
    threadInfo = malloc(numThreads * sizeof(ThreadInfo));
    square_counts = malloc(numThreads * sizeof(size_t));

    if (!threads || !threadInfo || !square_counts) {
        fprintf(stderr, "Error: Memory allocation failed\n");
        exit(1);
    }

    /* Create child threads */
    for (i = 0; i < numThreads; i++) {
        threadInfo[i].index = i;
        threadInfo[i].size = size;
        square_counts[i] = 0;

        /* Create each child thread */
        threads[i] = Create(childThread, STACK_SIZE,
			"childThread", &threadInfo[i], NORM, USR);
        if (threads[i] == PNUL) {
            fprintf(stderr, "Error creating thread %d\n", i);
            free(threads);
            free(threadInfo);
            free(square_counts);
            exit(1);
        }
        printf("Thread %d created.\n", i);
    }

    /* Parent thread sleeps until the deadline */
    printf("Parent thread sleeping for %d seconds.\n", deadline);
    Sleep(deadline * 100);

    /* Kill any threads still running after the deadline */
    for (i = 2; i < numThreads + 2; i++) {
        if (PExists(i)) {
            if (Kill(i) == PNUL) {
                fprintf(stderr, "Kill thread error for thread %d\n", i);
            }
            printf("Thread %d: No. of Square calls: %lu, Elapsed time: %d ms\n",
                   i, square_counts[i - 2], deadline * 1000);
        }
    }

    /* Clean up */
    free(threads);
    free(threadInfo);
    free(square_counts);
    Pexit();
}

int mainp(int argc, char *argv[]) {
    int* args;
    int numThreads;
    int deadline;
    int size;

    if (argc != 4) {
        fprintf(stderr, "Usage: %s <numThreads> <deadline> <size>\n", argv[0]);
        return 1;
    }

    /* Parse command-line arguments */
    numThreads = atoi(argv[1]);
    deadline = atoi(argv[2]);
    size = atoi(argv[3]);


    /* Allocate space for arguments */
    args = malloc(sizeof(int) * 3);
    args[0] = numThreads;
    args[1] = deadline;
    args[2] = size;

    /* Create the parent thread */
    if (Create(parentThread, STACK_SIZE, "parent_thread", args, HIGH, USR) 
		    == PNUL) {
        fprintf(stderr, "Error: Could not create parent thread\n");
        free(args);
        exit(EXIT_FAILURE);
    }

    return EXIT_SUCCESS;
}

