/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <Monitor.h>
#include <pageReplacementSimCommon.h>
#include <secondChance.h>
#include <clock.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <math.h>

int convertAddressToPageNumber(int virtualAddress) {
    int pageNum;
    printf("Converting address %d to page number.\n", virtualAddress);
    pageNum = virtualAddress/PAGE_SIZE;
    printf("Converted address %d to page number %d.\n", virtualAddress, pageNum);
    return pageNum;
}

void writeToDisk(int pageNumber) {
    printf("Writing page %d to disk.\n", pageNumber);
    RttSleep(SIMULATED_DISK_WRITE_LATENCY);
    printf("Page %d written to disk successfully.\n", pageNumber);
}

int generateZipfAddress(int numPages, double s) {
    double randVal;
    double sum;
    int i;
    static double *denom = NULL;

    /* Precompute harmonic sums for the skew factor s */
    if (denom == NULL) {
        denom = (double *)malloc((numPages + 1) * sizeof(double));
        denom[0] = 0.0; /* Base case */
        for (i = 1; i <= numPages; i++) {
            denom[i] = denom[i - 1] + 1.0 / pow(i, s);
        }
    }

    /* Generate a random value scaled to the normalized range */
    randVal = ((double)rand() / RAND_MAX) * denom[numPages];
    sum = 0.0;

    /* Determine the page index corresponding to the random value */
    for (i = 1; i <= numPages; i++) {
        sum = denom[i];
        if (sum >= randVal) {
            return (i - 1) * PAGE_SIZE;
        }
    }

    return 0;
}

int handlePageFault(int pageNumber, int replacementAlgorithm, int *totalPageFaults) {
    int frameNumber = -1;
    printf("handlePageFault: Processing page fault for pageNumber = %d\n", pageNumber);

    (*totalPageFaults)++;

    if (replacementAlgorithm == CLOCK) {
        frameNumber = clockPageReplacement(pageNumber);
    } else if (replacementAlgorithm == SECOND_CHANCE) {
        frameNumber = secondChancePageReplacement(pageNumber);
    } else {
        printf("Invalid replacement algorithm specified.\n");
    }

    printf("handlePageFault: Frame assigned = %d\n", frameNumber);
    return frameNumber;
}

