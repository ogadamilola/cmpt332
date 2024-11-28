/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <Monitor.h>

#define WORD_SIZE 4 
#define MAX_OPERATION_SIZE (PAGE_SIZE / WORD_SIZE)
#define NUM_THREADS 5
#define PAGE_SIZE 20
#define MEMORY_SIZE 256
#define TOTAL_PAGES 5
#define NUM_OPERATIONS 1 
#define MAX_MEMORY_FRAMES 256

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

MemoryFrame memoryFramesClock[MAX_MEMORY_FRAMES];
Page pageTableClock[TOTAL_PAGES];

MemoryFrame memoryFramesSC[MAX_MEMORY_FRAMES];
Page pageTableSC[TOTAL_PAGES];

RttSem ClockCompletionSem;
RttSem SCCompletionSem;

/* Arrays to keep track of R/W in Clock */
int pageReadCountClock[TOTAL_PAGES] = {0};
int pageWriteCountClock[TOTAL_PAGES] = {0};

/* Arrays to keep track of R/W in SC */
int pageReadCountSC[TOTAL_PAGES] = {0};
int pageWriteCountSC[TOTAL_PAGES] = {0};

/* Pointers */
int clockHand = 0;
int secondChancePointer = 0;

int totalPageFaultsClock = 0;
int totalPageFaultsSC = 0;

static RttSem sem1;
static RttSem sem2;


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

int convertAddressToPageNumber(int virtualAddress) {
    return virtualAddress / PAGE_SIZE;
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



int mainp() {

    int i;
    RttSchAttr attrsClock;
    RttSchAttr attrsSC;
    RttThreadId *threadsClock;
    RttThreadId *threadsSC;

    attrsClock.startingtime = RTTZEROTIME;
    attrsClock.deadline = RTTNODEADLINE;
    attrsClock.priority = RTTHIGH;

    attrsSC.startingtime = RTTZEROTIME;
    attrsSC.deadline = RTTNODEADLINE;
    attrsSC.priority = RTTHIGH;


    /* Placeholders in here for now */


    RttMonInit(2);
    RttAllocSem(&sem1, 1, RTTFCFS);
    RttAllocSem(&sem2, 1, RTTFCFS);
    RttAllocSem(&ClockCompletionSem, 0, RTTFCFS);
    RttAllocSem(&SCCompletionSem, 0, RTTFCFS);

    RttFree(threadsClock);
    RttFree(threadsSC);
    RttFreeSem(sem1);
    RttFreeSem(sem2);
    RttFreeSem(ClockCompletionSem);
    RttFreeSem(SCCompletionSem);

    return 0;
}

