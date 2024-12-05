/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#ifndef PAGE_REPLACEMENT_SIM_COMMON_H
#define PAGE_REPLACEMENT_SIM_COMMON_H

#define WORD_SIZE 4
#define MAX_OPERATION_SIZE 1
/* (PAGE_SIZE / WORD_SIZE) */
#define NUM_THREADS 5
#define PAGE_SIZE 20
#define MEMORY_SIZE 256
#define TOTAL_PAGES 5
#define NUM_OPERATIONS 1
#define MAX_MEMORY_FRAMES 256
#define MAX_SLEEP_TIME 10
#define CLOCK 1
#define SECOND_CHANCE 2
#define SIMULATED_READ_LATENCY 1
#define SIMULATED_WRITE_LATENCY 1
#define SIMULATED_DISK_WRITE_LATENCY 1


/* Data structure to simulate for a page */
typedef struct {
    int pageNumber;
    int inMemory; /* Flag to indicate if page is in memory*/
    int isValid;
    int isReadOnly;
    int modifiedBit;
} Page;

/* Struct to simulate a MemoryFrame */
typedef struct {
    int pageNumber;
    int isValid;
    int useBit;
    int referenceBit;
    int modifiedBit;
} MemoryFrame;


int convertAddressToPageNumber(int virtualAddress);
void writeToDisk(int pageNumber);
int generateZipfAddress(int numPages, double s);
int handlePageFault(int pageNumber, int replacementAlgorithm, 
		int *totalPageFaults);

#endif
