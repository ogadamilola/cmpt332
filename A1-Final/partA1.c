/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <windows.h>
#include <square.h>  

#define MAX_THREADS 8
#define MAX_DEADLINE 200
#define MAX_SIZE 1000
#define STACK_SIZE (2 << 22)

/* Global variables */
DWORD dwTlsIndex;
int keepRunning = 1;

/* Error handling function */
VOID errorExit(LPSTR message) {
    DWORD errorCode = GetLastError();
    fprintf(stderr, "%s 0x%x\n", message, errorCode);
    ExitProcess(errorCode);
}

/* threadMain function */
DWORD WINAPI threadMain(LPVOID lpParam) {
    int* counter;
    int size = *(int*)lpParam;
    int result;
    int i;

    /* Retrieve the TLS value (counter) */
    counter = (int*)TlsGetValue(dwTlsIndex);
    if (counter == NULL) {
        counter = (int*)malloc(sizeof(int));
        if (counter == NULL) {
            errorExit("Error: malloc failed for counter in threadMain\n");
        }
        *counter = 0;

        /* Set the TLS value */
        if (!TlsSetValue(dwTlsIndex, counter)) {
            errorExit("Error: TlsSetValue failed in threadMain\n");
        }
    }

    /* Thread's work loop */
    while (keepRunning) {
        for (i = 1; i <= size; i++) {
            result = Square(i);
            printf("Thread %d: Square(%d) = %d\n", GetCurrentThreadId(), i,
			    result);
            (*counter)++;
        }
    }

    printf("Thread %d completed with counter: %d\n", GetCurrentThreadId(), 
		    *counter);

    /* Free the counter when done */
    free(counter);

    return EXIT_SUCCESS;
}

/* Argument parsing function */
int parseArgs(int* num_threads, int* deadline, int* size, int argc, 
		char* argv[]) {
    if (argc != 4) {
        printf("Error: Invalid number of arguments\n");
        return -1;
    }

    *num_threads = atoi(argv[1]);
    *deadline = atoi(argv[2]);
    *size = atoi(argv[3]);

    if (*num_threads <= 0 || *num_threads > MAX_THREADS) {
        printf("Error: Number of threads must be between 1 and %d\n", 
			MAX_THREADS);
        return -1;
    }

    if (*deadline <= 0 || *deadline > MAX_DEADLINE) {
        printf("Error: Deadline must be between 1 and %d seconds\n", 
			MAX_DEADLINE);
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
    int num_threads, size, deadline;
    size_t i;

    /* Check argument parsing */
    if (parseArgs(&num_threads, &deadline, &size, argc, argv) != 0) {
        return EXIT_FAILURE;
    }

    /* Print confirmation for argument validation */
    printf("Arguments parsed: threads = %d, deadline = %d, size = %d\n", 
		    num_threads, deadline, size);

    /* Allocate space for thread array */
    thread_array = malloc(sizeof(HANDLE) * num_threads);
    if (thread_array == NULL) {
        errorExit("Error: thread_array malloc error\n");
    }

    /* Allocate TLS index */
    if ((dwTlsIndex = TlsAlloc()) == TLS_OUT_OF_INDEXES)
        errorExit("TlsAlloc error\n");

    /* Create threads */
    printf("Creating threads\n");
    for (i = 0; i < num_threads; ++i) {
        thread_array[i] = CreateThread(
            NULL,
            STACK_SIZE,
            threadMain,
            &size,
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


    /* Clean up */
    TlsFree(dwTlsIndex);
    free(thread_array);

    printf("All threads have been signaled to stop. Program exiting.\n");

    return EXIT_SUCCESS;
}
