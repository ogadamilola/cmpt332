#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <Monitor.h>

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
