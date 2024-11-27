/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <Monitor.h>

typedef struct {
    int pageNumber;
    int inMemory; /* Flag to indicate if page is in memory*/
    int isValid;
    int isReadOnly;
    int modifiedBit;
} Page;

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
int pageReadCountClock[TOTAL_PAGES] = {0};
int pageWriteCountClock[TOTAL_PAGES] = {0};
int pageReadCountSC[TOTAL_PAGES] = {0};
int pageWriteCountSC[TOTAL_PAGES] = {0};

int clockHand = 0;
int secondChancePointer = 0;
int totalPageFaultsClock = 0;
int totalPageFaultsSC = 0;

static RttSem sem1;
static RttSem sem2;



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

