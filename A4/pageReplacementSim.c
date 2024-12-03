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
#include <pageReplacementSimCommon.h>


RTTTHREAD programThreadClock(void *arg) {
    int i;
    unsigned int seed;
    int virtualAddress;
    int size;
    seed = time(NULL) ^ (unsigned int)(long)arg;

    srand(seed);

    for (i = 0; i < NUM_OPERATIONS; i++) {
        RttP(sem1);
        virtualAddress = rand() % (TOTAL_PAGES * PAGE_SIZE);
        size = rand() % MAX_OPERATION_SIZE + 1;

        if (rand() % 2 == 0) {
            readPageClock(virtualAddress, size);
        } else {
            writePageClock(virtualAddress, size);
        }

        RttSleep(rand() % MAX_SLEEP_TIME);
        RttV(sem1);
    }
    RttV(ClockCompletionSem);

}

RTTTHREAD programThreadSC(void *arg) {
    int i;
    unsigned int seed;
    int virtualAddress;
    int size;
    seed = time(NULL) ^ (unsigned int)(long)arg;

    srand(seed);

    for (i = 0; i < NUM_OPERATIONS; i++) {
        RttP(sem2);
        virtualAddress = rand() % (TOTAL_PAGES * PAGE_SIZE);
        size = rand() % MAX_OPERATION_SIZE + 1;

        if (rand() % 2 == 0) {
            readPageSC(virtualAddress, size);
        } else {
            writePageSC(virtualAddress, size);
        }

        RttSleep(rand() % MAX_SLEEP_TIME);
        RttV(sem2);
    }
    RttV(SCCompletionSem);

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

    RttFree(threadsClock);
    RttFree(threadsSC);

    return 0;
}

