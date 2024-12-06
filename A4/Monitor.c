/* Dami Adetula ola746 11279065 Lab 4 */
/* Zach Sousa zss473 11302839 */
#include <stdio.h>
#include <stdlib.h>

#include <rtthreads.h>
#include <RttCommon.h>

#include <Monitor.h>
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
            printf("Error: cvq sem number %d not created.\n", i);
	    exit(1);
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
            printf("Error: CV_queue list number %d not created.\n", i);
	    exit(1);
        }
    }
}

void RttMonEnter() {
    int pr, vr;
    QItem *add_item;

    /* aquire the mutex */
    pr = RttP(mutex);
    if (pr == RTTFAILED) {
        perror("Error: p(mutex) failed in RttMonEnter().\n");
    }

    /* if the monitor is busy, add the current thread to the enterq
     * and wait until eqSem is signaled */
    if (mon_busy) {
        add_item = (QItem*) malloc(sizeof(QItem));
        add_item->id = RttMyThreadId();
        if (ListPrepend(enterq, add_item) == -1) {
            perror("Error: ListPrepend() failed in RttMonEnter().\n");
        }

        vr = RttV(mutex);
        if(vr == RTTFAILED) {
            perror("Error: v(mutex) failed in RttMonEnter().\n");
        }

        pr = RttP(eqSem);
        if (pr == RTTFAILED) {
            perror("Error: p(eqSem) failed in RttMonEnter().\n");
        }
    }
    /* otherwise set the mon_busy to false */
    else {
        mon_busy = 1;
        vr = RttV(mutex);
        if (vr == RTTFAILED) {
            perror("Error: v(mutex) failed in RttMonEnter().\n");
        }
    }
}

/* causes the current thread to exit the monitor */
void RttMonLeave() {
    int pr, vr;
    QItem *removed_item;
    
    /* aquire the mutex */
    pr = RttP(mutex);
    if (pr == RTTFAILED) {
        perror("Error: p(mutex) failed in RttMonLeave().\n");
    }
    
    /* if there is any threads waiting in the urgentq, remove the first one
     * and signal uqSem */
    if (ListCount(urgentq) > 0) {
        removed_item = (QItem*) ListTrim(urgentq);
        vr = RttV(uqSem);
        if (vr == RTTFAILED) {
            perror("Error: v(uqSem) failed in RttMonLeave().\n");
        }
        free(removed_item);
    }
    /* if there are any threads waiting in the enterq, remove the first one
     * and signal eqSem */
    else if (ListCount(enterq) > 0) {
        removed_item = (QItem*) ListTrim(enterq);
        vr = RttV(eqSem);
        if (vr == RTTFAILED) {
            perror("Error: v(enter_reply) failed in RttMonLeave().\n");
        }
        free(removed_item);
    }
    /* if there are no more threads waiting to execute in the monitor,
     * set mon_busy to false */
    else {
        mon_busy = 0;
    }

    /* release the mutex */
    vr = RttV(mutex);
    if(vr == RTTFAILED) {
        perror("Error: v(mutex) failed in RttMonLeave().\n");
    }
}

void RttMonWait(int cv) {
    int pr, vr;
    QItem *add_item, *removed_item;

    if (cv <= 0 && cv > numCV) {
        perror("Error: cv is invalid in RttMonWait.\n");
    }

    /* aquire the mutex */
    pr = RttP(mutex);
    if (pr == RTTFAILED) {
        perror("Error: p(mutex) failed in RttMonWait().\n");
    }

    /* add the current threads id onto the specified cv queue */
    add_item = (QItem*) malloc(sizeof(QItem));
    add_item->id = RttMyThreadId();
    if (ListPrepend(CV_queues[cv], add_item) == -1) {
        perror("Error: ListPrepend() failed in RttMonWait().\n");
    }

    /* if there is any threads waiting in the urgentq, remove the first one
     * and signal uqSem */
    if (ListCount(urgentq) > 0) {
        removed_item = (QItem*) ListTrim(urgentq);
        vr = RttV(uqSem);
        if (vr == RTTFAILED) {
            perror("Error: v(signal_reply) failed in RttMonWait().\n");
        }
        free(removed_item);
        
        vr = RttV(mutex);
        if(vr == RTTFAILED) {
            perror("Error: v(mutex) failed in wait of RttMonWait().\n");
        }
    }
    /* if there are any threads waiting in the enterq, remove the first one
     * and signal eqSem */
    else if (ListCount(enterq) > 0) {
        removed_item = (QItem*) ListTrim(enterq);
        vr = RttV(eqSem);
        if (vr == RTTFAILED) {
            perror("Error: v(enter_reply) failed in RttMonWait().\n");
        }
        free(removed_item);
       
        vr = RttV(mutex);
        if(vr == RTTFAILED) {
            perror("Error: v(mutex) failed in wait of RttMonWait().\n");
        }
    }
    /* if there are no more threads waiting to execute in the monitor,
     * set mon_busy to false */
    else {
        mon_busy = 0;
        
        vr = RttV(mutex);
        if(vr == RTTFAILED) {
            perror("Error: v(mutex) failed in wait of RttMonWait().\n");
        }
    }

    /* wait until the specified cv's semaphore is signaled */
    pr = RttP(cvqSems[cv]);
    if (pr == RTTFAILED) {
        printf("Error: p(cvqSems[%d] failed in RttMonWait().\n", cv);
	exit(1);
    }
}

void RttMonSignal(int cv) {
    int pr, vr;
    QItem *add_item, *removed_item;

    if (cv <= 0 && cv > numCV) {
        perror("Error: cv is invalid in RttMonSignal().\n");
        return;
    }
    
    /* aquire the mutex */
    pr = RttP(mutex);
    if (pr == RTTFAILED) {
        perror("Error: p(mutex) failed in RttMonSignal().\n");
    }

    /* if the specified cv is non-empty, remove the first item from the queue
     * and add the current thread to the urgentq */
    if (ListCount(CV_queues[cv]) != 0) {
        removed_item = (QItem*) ListTrim(CV_queues[cv]);

        add_item = (QItem*) malloc(sizeof(QItem));
        add_item->id = RttMyThreadId();
        if (ListPrepend(urgentq, add_item) == -1) {
            perror("Error: ListPrepend() failed in signal statement "
                    "of MonMonitor().\n");
        }

        vr = RttV(cvqSems[cv]);
        if (vr == RTTFAILED) {
            printf("Error: v(cvqSem[%d]) failled in RttMonSignal().\n", cv);
            exit(1);
	}
        
        vr = RttV(mutex);
        if (vr == RTTFAILED) {
            perror("Error: v(mutex) failed in RttMonSignal().\n");
        }

        pr = RttP(uqSem);
        if (pr == RTTFAILED) {
            perror("Error: p(uqSem) failed in RttMonSignal().\n");
        }

        free(removed_item);
    }
    else {
        vr = RttV(mutex);
        if (vr == RTTFAILED) {
            perror("Error: v(mutex) failed in MonMonitor().\n");  
        }
    }
}
