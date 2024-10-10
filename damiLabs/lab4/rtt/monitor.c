/* Dami Adetula ola746 11279065 */

#include <stdio.h>
#include <stdlib.h>

#include <rtthreads.h>
#include <RttCommon.h>

#include <monitor.h>
#include <list.h>

/* Global Variables */
int numCV;
RttSem mutex, eqSem, uqSem, *cvqSems;
LIST *urgentq, *enterq;
LIST **CV_queues;
int  mon_busy;

/* Struct for queue items */
typedef struct q_item {
    RttThreadId id;
} QItem;

void RttMonInit(int numConds) {
    int i;

    if (numConds <=0) {
        perror("Error: number of conditions needs to be greater than 0.\n");
    }
    numCV = numConds;
    mon_busy = 0;

    /* creation of all semaphores needed */
    if (RttAllocSem(&mutex, 1, RTTFCFS) == RTTFAILED) {
        perror("Error: mutex semaphore not created.\n");
    }

    if (RttAllocSem(&eqSem, 0, RTTFCFS) == RTTFAILED) {
        perror("Error: enter_reply semaphore not created.\n");
    }

    if (RttAllocSem(&uqSem, 0, RTTFCFS) == RTTFAILED) {
        perror("Error: leave_reply semaphore not created.\n");
    }

    cvqSems = (RttSem*) malloc(numConds * sizeof(RttSem));
    for (i = 0; i < numConds; i += 1) {
        if (RttAllocSem(&cvqSems[i], 0, RTTFCFS) == RTTFAILED) {
            perror("Error: cvq sem number %d not created.\n", i);
        }
    }

    /* creation of all queues needed */
    urgentq = ListCreate();
    if (urgentq == NULL) {
        perror("Error: urgentq list not created.\n");
    }
    enterq = ListCreate();
    if (enterq == NULL) {
        perror("Error: enterq list not created.\n");
    }

    CV_queues = (LIST **) malloc(numConds * sizeof(LIST*));
    for (i = 0; i < numConds; i += 1) {
        CV_queues[i] = ListCreate();
        if (CV_queues[i] == NULL) {
            perror("Error: CV_queue list number %d not created.\n", i);
        }
    }
}


