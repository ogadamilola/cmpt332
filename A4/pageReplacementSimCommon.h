/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#ifndef PAGE_REPLACEMENT_SIM_COMMON_H
#define PAGE_REPLACEMENT_SIM_COMMON_H

#define WORD_SIZE 4
#define MAX_OPERATION_SIZE (PAGE_SIZE / WORD_SIZE)
#define NUM_THREADS 5
#define PAGE_SIZE 20
#define MEMORY_SIZE 256
#define TOTAL_PAGES 5
#define NUM_OPERATIONS 1
#define MAX_MEMORY_FRAMES 256

#define CLOCK 1
#define SECOUND_CHANCE 2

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
int generateZipfAddress(int numPages);
void handlePageFault(int pageNumber, int replacementAlgorithm, 
		int *totalPageFaults);

#endif
