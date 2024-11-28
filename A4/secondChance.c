#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <Monitor.h>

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
