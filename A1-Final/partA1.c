/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <windows.h>
#include <square.h>

#define MAX_THREADS 100
#define MAX_DEADLINE 200
#define MAX_SIZE 10000
#define STACK_SIZE (2 << 22)

/* Global variables */
int keepRunning = 1;
int* counters;
FILETIME* startTimes;  /* Array to store start time of each thread */

/* Struct to pass arguments to each thread */
typedef struct {
    int threadId;
    int size;
} ThreadArgs;

/* Error handling function */
VOID errorExit(LPSTR message) {
    DWORD errorCode = GetLastError();
    fprintf(stderr, "%s 0x%x\n", message, errorCode);
    ExitProcess(errorCode);
}

/* threadMain function */
DWORD WINAPI threadMain(LPVOID lpParam) {
    ThreadArgs* args = (ThreadArgs*)lpParam;
    int size = args->size;
    int i;
    int result;
    int threadId = args->threadId;
    FILETIME end_time;
    ULARGE_INTEGER start, end;
    unsigned long elapsed;
    result = 0;

    /* Get the start time for this thread */
    GetSystemTimeAsFileTime(&startTimes[threadId]);

    /* Thread's work loop */
    /* while (keepRunning) { */
        for (i = 1; i <= size; i++) {
            result += Square(i);
            counters[threadId]++;
	}

    /* Calculate and print elapsed time */
    GetSystemTimeAsFileTime(&end_time);

    start.LowPart = startTimes[threadId].dwLowDateTime;
    start.HighPart = startTimes[threadId].dwHighDateTime;
    end.LowPart = end_time.dwLowDateTime;
    end.HighPart = end_time.dwHighDateTime;

    elapsed = (end.QuadPart - start.QuadPart) / 10000;

    printf("Thread %d: Elapsed Time: %lu ms, Invocations of Square(): %d\n",
           threadId, elapsed, counters[threadId]);

    return EXIT_SUCCESS;
}

/* Argument parsing function */
int parseArgs(size_t* num_threads, int* deadline, int* size, int argc,
              char* argv[]) {
    if (argc != 4) {
        printf("Error: Invalid number of arguments\n");
        return -1;
    }

    *num_threads = atoi(argv[1]);
    *deadline = atoi(argv[2]);
    *size = atoi(argv[3]);

    if (*num_threads <= 0 || *num_threads > MAX_THREADS) {
        printf("Error: Number of threads must be between 1 and %u\n", MAX_THREADS);
        return -1;
    }

    if (*deadline <= 0 || *deadline > MAX_DEADLINE) {
        printf("Error: Deadline must be between 1 and %d seconds\n", MAX_DEADLINE);
        return -1;
    }

    if (*size <= 0 || *size > MAX_SIZE) {
        printf("Error: Size must be between 1 and %d\n", MAX_SIZE);
        return -1;
    }

    return 0;
}

int main(int argc, char* argv[]) {
    HANDLE* thread_array;
    ThreadArgs* thread_args;  /* Array of thread args to pass to each thread */
    int size, deadline;
    size_t i, num_threads;

    /* Check argument parsing */
    if (parseArgs(&num_threads, &deadline, &size, argc, argv) != 0) {
        return EXIT_FAILURE;
    }

    /* Print confirmation for argument validation */
    printf("Arguments parsed: threads = %lu, deadline = %d, size = %d\n",
           num_threads, deadline, size);

    /* Allocate space for thread array and counters */
    thread_array = malloc(sizeof(HANDLE) * num_threads);
    thread_args = malloc(sizeof(ThreadArgs) * num_threads);
    counters = calloc(num_threads, sizeof(int));
    startTimes = malloc(sizeof(FILETIME) * num_threads);

    if (thread_array == NULL || thread_args == NULL || counters == NULL || startTimes == NULL) {
        errorExit("Error: malloc error\n");
    }

    /* Create threads */
    printf("Creating threads\n");
    for (i = 0; i < num_threads; ++i) {
        thread_args[i].threadId = i;  /* Assign thread args */
        thread_args[i].size = size;

        thread_array[i] = CreateThread(
            NULL,
            STACK_SIZE,
            threadMain,
            &thread_args[i],  /* Pass thread ID */
            0,
            NULL
        );

        if (thread_array[i] == NULL) {
            errorExit("Error: Thread creation failed\n");
        }
    }

    /* Sleep for the deadline */
    Sleep(1000 * deadline);
    keepRunning = 0;  /* Signal threads to stop after deadline */

    /* Wait for threads to finish */
    WaitForMultipleObjects(num_threads, thread_array, TRUE, INFINITE);

    /* Clean up */
    free(thread_array);
    free(thread_args);
    free(counters);
    free(startTimes);

    printf("All threads have completed. Program exiting.\n");

    return EXIT_SUCCESS;
}



