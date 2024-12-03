/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <Monitor.h>
#include <secondChance.h>
#include <clock.h>

int convertAddressToPageNumber(int virtualAddress) {
    return virtualAddress / PAGE_SIZE;
}

void writeToDisk(int pageNumber) {
    printf("Writing page %d to disk.\n", pageNumber);
    RttSleep(SIMULATED_DISK_WRITE_LATENCY);
    printf("Page %d written to disk successfully.\n", pageNumber);
}

int generateZipfAddress(int numPages) {
    double randVal;
    double sum;
    static double denom

    denom = 0.0;
    if (denom == 0.0) {
        for (int i = 1; i <= numPages; i++) {
            denom += 1.0 / i;
        }
    }

    randVal = ((double)rand() / RAND_MAX) * denom;
    sum = 0.0;

    for (int i = 1; i <= numPages; i++) {
        sum += 1.0 / i;
        if (sum >= randVal) {
            return (i - 1) * PAGE_SIZE;
        }
    }
    return 0;
}

void handlePageFault(int pageNumber, int replacementAlgorithm, 
		int *totalPageFaults) {
    int frameNumber;

    (*totalPageFaults)++; /* Increment page fault counter */

    /* Select the appropriate page replacement algorithm */
    if (replacementAlgorithm == CLOCK) {
        frameNumber = clockPageReplacement(pageNumber);
    } else if (replacementAlgorithm == SECOND_CHANCE) {
        frameNumber = secondChancePageReplacement(pageNumber);
    } else {
        printf("Invalid replacement algorithm specified.\n");
        return;
    }

    printf("Page %d loaded into frame %d\n", pageNumber, frameNumber);
}
