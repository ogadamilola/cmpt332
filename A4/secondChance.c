/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <Monitor.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <pageReplacementSimCommon.h>

MemoryFrame memoryFramesSC[MAX_MEMORY_FRAMES];
Page pageTableSC[TOTAL_PAGES];

int pageReadCountSC[TOTAL_PAGES] = {0};
int pageWriteCountSC[TOTAL_PAGES] = {0};

int secondChancePointer = 0;

int totalPageFaultsSC = 0;

void initPageTableSC() {
    int i;
    for (i = 0; i < TOTAL_PAGES; i++) {
        pageTableSC[i].pageNumber = i;
        pageTableSC[i].inMemory = 0;
        pageTableSC[i].isValid = 0;
        pageTableSC[i].isReadOnly = 0;
        pageTableSC[i].modifiedBit = 0;
    }
}

void initMemoryFramesSC() {
    int i;
    for (i = 0; i < MAX_MEMORY_FRAMES; i++) {
        /* no page is currently loaded */
        memoryFramesSC[i].pageNumber = -1;
        memoryFramesSC[i].isValid = 0;
        memoryFramesSC[i].referenceBit = 0;
        memoryFramesSC[i].modifiedBit = 0;
    }
}

int secondChancePageReplacement(int requestedPage) {
    MemoryFrame *currentFrame;
    int frameUsed;
    int victimPage;
    int foundFrame = 0;

    while (!foundFrame) {
        currentFrame = &memoryFramesSC[secondChancePointer];

        if (!currentFrame->isValid || currentFrame->referenceBit == 0) {
            /* If frame is empty or reference bit is 0, use this frame */
            foundFrame = 1;
        } else {
            /* Page has been referenced, give it a second chance */
            currentFrame->referenceBit = 0;
            secondChancePointer =(secondChancePointer + 1) % MAX_MEMORY_FRAMES;
        }
    }

    /* Evict and replace the page at secondChancePointer */
    victimPage = memoryFramesSC[secondChancePointer].pageNumber;
    if (memoryFramesSC[secondChancePointer].isValid
     && memoryFramesSC[secondChancePointer].modifiedBit) {
        writeToDisk(victimPage);
    }

    memoryFramesSC[secondChancePointer].pageNumber = requestedPage;
    memoryFramesSC[secondChancePointer].isValid = 1;
    memoryFramesSC[secondChancePointer].referenceBit = 1;
    memoryFramesSC[secondChancePointer].modifiedBit = 0;

    frameUsed = secondChancePointer;
    secondChancePointer = (secondChancePointer + 1) % MAX_MEMORY_FRAMES; 

    return frameUsed;
}

void writePageSC(int virtualAddress, int size) {
    int pageNumber;
    int i;
    int address;
    Page *page;
    int frameNumber = -1;
    printf("Thread entering monitor at writePageSC.\n");
    RttMonEnter();
    printf("Thread entered monitor at writePageSC.\n");

    for (i = 0; i < size; i++) {
        address = virtualAddress + (i * sizeof(int));
        pageNumber = convertAddressToPageNumber(address);

        if (pageNumber >= 0 && pageNumber < TOTAL_PAGES) {

            page = &pageTableSC[pageNumber];
            if (page->inMemory) {
                /* Page is in memory, proceed with write operation */
                printf("WritePageSC: Writing to page: %d\n", pageNumber);
                pageWriteCountSC[pageNumber]++;
                page->modifiedBit = 1;
                RttSleep(SIMULATED_WRITE_LATENCY);
            } else {
                /* Page fault handling */
                printf("WritePageSC: Page fault at page: %d\n", pageNumber);
                frameNumber = handlePageFault(pageNumber, SECOND_CHANCE, &totalPageFaultsSC);
                if (frameNumber >= 0) {
                    printf("WritePageSC: Loaded page %d into frame %d for writing\n", pageNumber, frameNumber);

                    /* Update page and frame metadata */
                    page->inMemory = 1;
                    page->modifiedBit = 1;

                    memoryFramesSC[frameNumber].pageNumber = pageNumber;
                    memoryFramesSC[frameNumber].isValid = 1;
                    memoryFramesSC[frameNumber].modifiedBit = 1;
                } else {
                    printf("WritePageSC: Failed to handle page fault for page %d\n", pageNumber);
                }
            }
        } else {
            printf("Invalid page reference: %d\n", pageNumber);
        }
    }
    printf("Exiting monitor at writePageSC.\n");
    RttMonLeave();
    printf("Thread exited monitor at writePageSC.\n");
}


void readPageSC(int virtualAddress, int size) {
    int pageNumber;
    int i;
    Page *page;
    int address;
    int frameNumber = -1;
    printf("Thread entering monitor at readPageSC.\n");
    RttMonEnter();
    printf("Thread entered monitor at readPageSC.\n");

    for (i = 0; i < size; i++) {
        address = virtualAddress + (i * sizeof(int));
        pageNumber = convertAddressToPageNumber(address);

        if (pageNumber >= 0 && pageNumber < TOTAL_PAGES) {

            page = &pageTableSC[pageNumber];
            if (page->inMemory) {
                /* Page is in memory, proceed with read operation */
                printf("ReadPageSC: Reading page: %d\n", pageNumber);
                pageReadCountSC[pageNumber]++;
                printf("ReadPageSC: Retrieved data from page: %d\n", pageNumber);
                RttSleep(SIMULATED_READ_LATENCY);
            } else {
                /* Page fault handling */
                printf("ReadPageSC: Page fault at page: %d\n", pageNumber);
                frameNumber = handlePageFault(pageNumber, SECOND_CHANCE, &totalPageFaultsSC);
                if (frameNumber >= 0) {
                    printf("ReadPageSC: Loaded page %d into frame %d\n", pageNumber, frameNumber);
                    page->inMemory = 1;
                } else {
                    printf("ReadPageSC: Failed to handle page fault for page %d\n", pageNumber);
                }
            }
        } else {
            printf("Invalid page reference: %d\n", pageNumber);
        }
    }
    printf("Exiting monitor at readPageSC.\n");
    RttMonLeave();
    printf("Thread exited monitor at readPageSC.\n");
}

void printSimulationResultsSC() {
    int i;

    printf("\nSimulation Results: Second Chance Replacement\n");
    printf("===================\n");
    for (i = 0; i < TOTAL_PAGES; i++) {
        printf("Page %d - Reads: %d, Writes: %d\n", i, 
			pageReadCountSC[i], pageWriteCountSC[i]);
    }
    printf("Total Page Faults: %d\n", totalPageFaultsSC);

}

