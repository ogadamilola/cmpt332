/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#ifndef PAGE_REPLACEMENT_SIM_COMMON_H
#define PAGE_REPLACEMENT_SIM_COMMON_H
/* All values except CLOCK, SECOND_CHANCE, and MAX_OPERATION_SIZE
 * are just for demo purposes */
#define WORD_SIZE 4
#define MAX_OPERATION_SIZE (PAGE_SIZE / WORD_SIZE)
#define NUM_THREADS 3
#define PAGE_SIZE 50
#define MEMORY_SIZE 128
#define TOTAL_PAGES 10
#define NUM_OPERATIONS 5
#define MAX_MEMORY_FRAMES 8
#define MAX_SLEEP_TIME 2
#define CLOCK 1
#define SECOND_CHANCE 2
#define SIMULATED_READ_LATENCY 0 /* change if you want to actually sim */
#define SIMULATED_WRITE_LATENCY 0 /* all zero cause i dont wanna die before */
#define SIMULATED_DISK_WRITE_LATENCY 0 /* i see the end results */
#define SKEW 1.0 /* zipf skew */
#define RESULTS_FILE "PartA.Results.txt" /* output file for testing */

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
int generateZipfAddress(int numPages, double skew);
int handlePageFault(int pageNumber, int replacementAlgorithm, 
		int *totalPageFaults);

#endif
