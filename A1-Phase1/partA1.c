/* Dami Adetula ola746 111279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <windows.h>

#define MAX_THREADS 8
#define MAX_DEADLINE 200
#define MAX_SIZE 1000

/* Global variables */
DWORD dwTlsIndex;
int keepRunning = 1;

/* Error handling function */
VOID errorExit (LPSTR lpszMessage) {
    fprintf(stderr, "%s %d\n", lpszMessage, GetLastError());
    ExitProcess(0);
}

/* Skeleton threadMain function */
DWORD WINAPI threadMain(LPVOID lpParam) {
    printf("Got to procedure threadMain\n");
    return EXIT_SUCCESS;
}

/* Increment function */
void incrFunc(){
    printf("Got to procedure incrFunc\n");
}

/* Argument parsing function */
int parseArgs(int* num_threads, int* deadline, int* size, int argc,
	       	char* argv[]) {
    if (argc != 4){
        printf("Error: Invalid number of arguments\n");
        return -1;
    }
    
    *num_threads = atoi(argv[1]);
    *deadline = atoi(argv[2]);
    *size = atoi(argv[3]);
    
    printf("Got to procedure parseArgs\n");
    return 0;
}

/* Argument error function */
void argError() {
    printf("Got to procedure argError\n");
}

int main(int argc, char* argv[]){
    HANDLE* thread_array;
    int num_threads, size, deadline;
    size_t i;

    /* Check argument parsing */
    if (parseArgs(&num_threads, &deadline, &size, argc, argv) != 0 ){
        argError();
        return EXIT_FAILURE;
    }

    /* Check maximum values */
    if (num_threads > MAX_THREADS)
        error_exit("Error: Maximum number of threads arg too high. 
			MAX_THREADS = 8\n");
    if (deadline > MAX_DEADLINE)
        error_exit("Error: Maximum deadline arg too high. 
			MAX_DEADLINE = 200 s\n");
    if (size > MAX_SIZE)
        error_exit("Error: Maximum size arg is too high. MAX_SIZE = 1000\n");

    /* Print confirmation for argument validation */
    printf("Arguments parsed: threads = %d, deadline = %d, size = %d\n", 
		    num_threads, deadline, size);

    /* Allocate space for thread array */
    thread_array = malloc(sizeof(HANDLE) * num_threads);
    if (thread_array == NULL){
        error_exit("Error: thread_array malloc error\n");
    }
    
    /* Allocate TLS index */
    if ((dwTlsIndex = TlsAlloc()) == TLS_OUT_OF_INDEXES) 
        error_exit("TlsAlloc error\n");
    
    /* Create threads */
    printf("Creating threads\n");
    for ( i = 0; i < num_threads; ++i){
        thread_array[i] = CreateThread(
                NULL,          /* security attributes */
                2<<22,         /* Stack size placeholder */
                Thread_Main,   /* thread function (skeleton) */
                &size,         /* ptr to thread function argument */
                0,             /* default creation flag */
                NULL);         /* thread identifier */
    }

    /* Sleep for the deadline */
    Sleep(1000 * deadline); /* Convert seconds to milliseconds */
    keepRunning = 0; /* Placeholder for signaling threads to stop */

    /* Wait for threads to complete */
    if (WaitForMultipleObjects(
            num_threads,                 /* number of threads in array */
            thread_array,            /* pointer to array of object handles */
            TRUE,                /* bWaitAll: TRUE to wait for all threads */
            INFINITE) == WAIT_FAILED){   /* wait until all threads return */
        error_exit("WaitForMultipleObjects error.\n");
    }

    /* Clean up */
    TlsFree(dwTlsIndex);        /* free allocated TLS memory */
    free(thread_array);         /* free thread array */  

    return EXIT_SUCCESS;
}

