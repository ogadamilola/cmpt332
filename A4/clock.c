/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <Monitor.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <pageReplacementSimCommon.h>

MemoryFrame memoryFramesClock[MAX_MEMORY_FRAMES];
Page pageTableClock[TOTAL_PAGES];


/* Arrays to keep track of R/W in Clock */
int pageReadCountClock[TOTAL_PAGES] = {0};
int pageWriteCountClock[TOTAL_PAGES] = {0};


int clockHand = 0;
int totalPageFaultsClock = 0;


void initPageTableClock() {
    int i;
    for (i = 0; i < TOTAL_PAGES; i++) {
        pageTableClock[i].pageNumber = i;
        pageTableClock[i].inMemory = 0;
        pageTableClock[i].isValid = 0;
        pageTableClock[i].isReadOnly = 0;
        pageTableClock[i].modifiedBit = 0;
    }
}

void initMemoryFramesClock() {
    int i;
    for (i = 0; i < MAX_MEMORY_FRAMES; i++) {
        /* no page is currently loaded */
        memoryFramesClock[i].pageNumber = -1;
        memoryFramesClock[i].isValid = 0;
        memoryFramesClock[i].referenceBit = 0;
        memoryFramesClock[i].modifiedBit = 0;
    }
}

int clockPageReplacement(int requestedPage) {
    int victimPage;
    int foundFrame = 0; /* Flag to indicate a suitable frame has been found */

    while (!foundFrame) {
        if (!memoryFramesClock[clockHand].isValid ||
            !memoryFramesClock[clockHand].useBit) {
            /* If frame is empty or the use bit is not set, use this frame */
            foundFrame = 1;
        } else {
            /* Clear the use bit and move to the next frame */
            memoryFramesClock[clockHand].useBit = 0;
            clockHand = (clockHand + 1) % MAX_MEMORY_FRAMES;
        }
    }

    victimPage = memoryFramesClock[clockHand].pageNumber;

    if (memoryFramesClock[clockHand].isValid) {
        printf("Evicting page %d from frame %d\n", victimPage, clockHand);
        writeToDisk(victimPage);
    }

    /* Load the requested page into the frame */
    memoryFramesClock[clockHand].pageNumber = requestedPage;
    memoryFramesClock[clockHand].isValid = 1;
    memoryFramesClock[clockHand].useBit = 1;
    memoryFramesClock[clockHand].modifiedBit = 0;

    return clockHand;
}

void readPageClock(int virtualAddress, int size) {
    int pageNumber;
    int i;
    Page *page;
    int address;
    int frameNumber = -1;

    printf("readPageClock: size = %d\n", size);
    printf("readPageClock: virtualAddress = %d\n", virtualAddress);
    printf("Thread entering monitor at readPageClock.\n");
    RttMonEnter();
    printf("Thread entered monitor at readPageClock.\n");

    for (i = 0; i < size; i++) {
	printf("Starting readPageClock with size = %d\n", size);
        address = virtualAddress + (i * sizeof(int));
	printf("Calculated address = %d\n", address);
        pageNumber = convertAddressToPageNumber(address);
	printf("Got pageNumber = %d from convertAddressToPageNumber.\n", pageNumber);
        printf("readPageClock: Iteration %d of %d\n", i + 1, size);

        if (pageNumber >= 0 && pageNumber < TOTAL_PAGES) {
            page = &pageTableClock[pageNumber];

            if (page->inMemory) {
                printf("ReadPageClock: Reading page %d\n", pageNumber);
                pageReadCountClock[pageNumber]++;
                printf("ReadPageClock: Retrieved data from page %d\n", pageNumber);
                /* RttSleep(SIMULATED_READ_LATENCY); */
            } else {
		printf("Enetering handle page fault\n");
                printf("ReadPageClock: Page fault at page %d\n", pageNumber);
                frameNumber = handlePageFault(pageNumber, CLOCK, &totalPageFaultsClock);
		printf("Exiting Handle page fault");

                if (frameNumber >= 0) {
                    printf("ReadPageClock: Loaded page %d into frame %d\n", pageNumber, frameNumber);
                    page->inMemory = 1;
                } else {
                    printf("ReadPageClock: Failed to handle page fault for page %d\n", pageNumber);
                }
            }
        } else {
            printf("Invalid page reference: %d\n", pageNumber);
        }
    }

    printf("Exiting readPageClock\n");
    RttMonLeave();
    printf("Thread exited monitor at readPageClock.\n");
}


void writePageClock(int virtualAddress, int size) {
    int pageNumber;
    int i;
    int address;
    Page *page;
    int frameNumber = -1;

    printf("Thread entering monitor at writePageClock.\n");
    RttMonEnter();
    printf("Thread entered monitor at writePageClock.\n");

    for (i = 0; i < size; i++) {
        address = virtualAddress + (i * sizeof(int));
        pageNumber = convertAddressToPageNumber(address);
        printf("writePageClock: Iteration %d of %d\n", i + 1, size);

        if (pageNumber >= 0 && pageNumber < TOTAL_PAGES) {
            page = &pageTableClock[pageNumber];

            if (page->inMemory) {
                printf("WritePageClock: Writing to page %d\n", pageNumber);
                pageWriteCountClock[pageNumber]++;
                page->modifiedBit = 1;
                /* RttSleep(SIMULATED_WRITE_LATENCY); */
            } else {
                printf("WritePageClock: Page fault at page %d\n", pageNumber);
                frameNumber = handlePageFault(pageNumber, CLOCK, &totalPageFaultsClock);

                if (frameNumber >= 0 && frameNumber < MAX_MEMORY_FRAMES) {
                    printf("WritePageClock: Loaded page %d into frame %d\n", pageNumber, frameNumber);
                    page->inMemory = 1;
                    page->modifiedBit = 1;

                    memoryFramesClock[frameNumber].pageNumber = pageNumber;
                    memoryFramesClock[frameNumber].isValid = 1;
                    memoryFramesClock[frameNumber].modifiedBit = 1;
                } else {
                    printf("WritePageClock: Invalid frame number: %d\n", frameNumber);
                }
            }
        } else {
            printf("Invalid page reference: %d\n", pageNumber);
        }
    }

    printf("Exiting writePageClock\n");
    RttMonLeave();
    printf("Thread exited monitor at writePageClock.\n");
}


void printSimulationResultsClock() {
    int i;
    printf("\nSimulation Results: Clock Replacement\n");
    printf("===================\n");

    for (i = 0; i < TOTAL_PAGES; i++) {
        printf("Page %d - Reads: %d, Writes: %d\n", i, \
         pageReadCountClock[i], pageWriteCountClock[i]);
    }
    printf("Total Page Faults: %d\n", totalPageFaultsClock);
}

