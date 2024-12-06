/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <Monitor.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <pageReplacementSimCommon.h>

/* Arrays of page table/memory frames */
MemoryFrame memoryFramesSC[MAX_MEMORY_FRAMES];
Page pageTableSC[TOTAL_PAGES];

/* Arrays to keep track of R/W in Second Chance */
int pageReadCountSC[TOTAL_PAGES] = {0};
int pageWriteCountSC[TOTAL_PAGES] = {0};

/* Pointer to the current position in the circular queue of frames */
int secondChancePointer = 0;

/* Total page faults that occured */
int totalPageFaultsSC = 0;


/* Initializes the page table for the Second Chance algorithm.
   Sets default values indicating pages are not in memory. */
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

/* Initializes the memory frames for the Second Chance algorithm.
   Clears all frames, leaving no pages loaded. */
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

/* Implements the Second Chance page replacement algorithm.
   Evicts and replaces pages in memory during a page fault.
   Parameters:
     - requestedPage: The page number being requested.
   Returns:
     - The frame number assigned to the requested page. */
int secondChancePageReplacement(int requestedPage) {
    MemoryFrame *currentFrame;
    int victimPage;
    int frameUsed = -1;
    int startPointer = secondChancePointer; /* To detect a full loop */
    int maxIterations = MAX_MEMORY_FRAMES; /* Prevent infinite loop */
    int foundFrame = 0;

    printf("Second Chance: Starting replacement for requested page %d\n",
		    requestedPage);

    while (!foundFrame && maxIterations-- > 0) {
        currentFrame = &memoryFramesSC[secondChancePointer];
        printf("Second Chance: Checking frame %d ", secondChancePointer); 
	printf("isValid = %d, referenceBit = %d)\n", 
			currentFrame->isValid, currentFrame->referenceBit);

        if (!currentFrame->isValid || currentFrame->referenceBit == 0) {
            /* If frame is empty or reference bit is 0, use this frame */
            foundFrame = 1;
        } else {
            /* Page has been referenced, give it a second chance */
            currentFrame->referenceBit = 0;
            secondChancePointer = (secondChancePointer + 1) % 
		    MAX_MEMORY_FRAMES;

            /* Check if we completed a full loop */
            if (secondChancePointer == startPointer) {
                printf("SC: Completed a full cycle w/o finding a frame.\n");
            }
        }
    }

    if (!foundFrame) {
        printf("SC: Failed to find a replacement frame after full cycle.\n");
        return -1;
    }

    /* Evict and replace the page at secondChancePointer */
    victimPage = memoryFramesSC[secondChancePointer].pageNumber;

    if (memoryFramesSC[secondChancePointer].isValid) {
        printf("Second Chance: Evicting page %d from frame %d\n",
               victimPage, secondChancePointer);
    }

    if (memoryFramesSC[secondChancePointer].isValid &&
        memoryFramesSC[secondChancePointer].modifiedBit) {
        printf("SC: Writing modified page %d to disk before eviction\n",
               victimPage);
        writeToDisk(victimPage);
    }

    /* Replace the victim page with the requested page */
    memoryFramesSC[secondChancePointer].pageNumber = requestedPage;
    memoryFramesSC[secondChancePointer].isValid = 1;
    memoryFramesSC[secondChancePointer].referenceBit = 1;
    memoryFramesSC[secondChancePointer].modifiedBit = 0;

    frameUsed = secondChancePointer;

    /* Advance the pointer for the next replacement */
    secondChancePointer = (secondChancePointer + 1) % MAX_MEMORY_FRAMES;

    printf("Second Chance: Placed requested page %d into frame %d\n", 
		    requestedPage, frameUsed);

    return frameUsed;
}

/* Handles writing data to a page using the Second Chance algorithm.
   Triggers a page fault and replacement if the page is not in memory.
   Parameters:
     - virtualAddress: The virtual address of the page being accessed.
     - size: The number of words being written.
   Returns:
     - Nothing. */
void writePageSC(int virtualAddress, int size) {
    int pageNumber;
    int i;
    int address;
    Page *page;
    int frameNumber = -1;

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
                frameNumber = handlePageFault(pageNumber, SECOND_CHANCE, 
				&totalPageFaultsSC);
                if (frameNumber >= 0) {
                    printf("WritePageSC: ");
		    printf("Loaded page %d into frame %d for writing\n", 
				    pageNumber, frameNumber);

                    /* Update page and frame metadata */
                    page->inMemory = 1;
                    page->modifiedBit = 1;

                    memoryFramesSC[frameNumber].pageNumber = pageNumber;
                    memoryFramesSC[frameNumber].isValid = 1;
                    memoryFramesSC[frameNumber].modifiedBit = 1;
                } else {
                    printf("WritePageSC: ");
		    printf("Failed to handle page fault for page %d\n", 
				    pageNumber);
                }
            }
        } else {
            printf("Invalid page reference: %d\n", pageNumber);
        }
    }
}

/* Handles reading data from a page using the Second Chance algorithm.
   Triggers a page fault and replacement if the page is not in memory.
   Parameters:
     - virtualAddress: The virtual address of the page being accessed.
     - size: The number of words being read.
   Returns:
     - Nothing. */
void readPageSC(int virtualAddress, int size) {
    int pageNumber;
    int i;
    Page *page;
    int address;
    int frameNumber = -1;

    for (i = 0; i < size; i++) {
        address = virtualAddress + (i * sizeof(int));
        pageNumber = convertAddressToPageNumber(address);

        if (pageNumber >= 0 && pageNumber < TOTAL_PAGES) {

            page = &pageTableSC[pageNumber];
            if (page->inMemory) {
                /* Page is in memory, proceed with read operation */
                printf("ReadPageSC: Reading page: %d\n", pageNumber);
                pageReadCountSC[pageNumber]++;
                printf("ReadPageSC: Retrieved data from page: %d\n", 
				pageNumber);
                RttSleep(SIMULATED_READ_LATENCY);
            } else {
                /* Page fault handling */
                printf("ReadPageSC: Page fault at page: %d\n", pageNumber);
                frameNumber = handlePageFault(pageNumber, SECOND_CHANCE, 
				&totalPageFaultsSC);
                if (frameNumber >= 0) {
                    printf("ReadPageSC: Loaded page %d into frame %d\n", 
				    pageNumber, frameNumber);
                    page->inMemory = 1;
                } else {
                    printf("ReadPageSC: ");
		    printf("Failed to handle page fault for page %d\n", 
				    pageNumber);
                }
            }
        } else {
            printf("Invalid page reference: %d\n", pageNumber);
        }
    }
}

/* Prints simulation results for the Second Chance algorithm.
   Includes read/write counts and total page faults. */
void printSimulationResultsSC() {
    int i;
    float readRate, writeRate, faultRate;
    int totalReads = 0, totalWrites = 0;

    printf("\nSimulation Results: Second Chance Replacement\n");
    printf("===============================================\n");
    for (i = 0; i < TOTAL_PAGES; i++) {
        printf("Page %d - Reads: %d, Writes: %d\n", i, 
			pageReadCountSC[i], pageWriteCountSC[i]);
    }

    readRate = (float)totalReads / NUM_OPERATIONS * 100.0;
    writeRate = (float)totalWrites / NUM_OPERATIONS * 100.0;
    faultRate = (float)totalPageFaultsSC / NUM_OPERATIONS * 100.0;

    printf("Total Page Faults: %d\n", totalPageFaultsSC);
    printf("Read Rate: %.2f%%\n", readRate);
    printf("Write Rate: %.2f%%\n", writeRate);
    printf("Page Fault Rate: %.2f%%\n", faultRate);

}

/* Outputs simulation results for the Second Chance algorithm
 * to a file RESULTS_FILE */
void logSimulationResultsSC() {
    FILE *file;
    FILE *original_stdout;
    file = fopen(RESULTS_FILE, "a");
    if (file == NULL) {
        fprintf(stderr, "Error: Unable to open results file.\n");
        return;
    }

    original_stdout = stdout;
    stdout = file;
    printSimulationResultsSC();
    stdout = original_stdout;
    fclose(file);
}
