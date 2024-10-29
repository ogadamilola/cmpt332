/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#include <list.h>
#include <standards.h>
#include <os.h>
#include <stdio.h>
#include <stdlib.h>


int enter, urgent, mutex;
LIST* enterq;
LIST* urgentq;
LIST** cv_waitinglist;
int* semcv;

void MonInit(int numConds){
    int i;
    if (numConds < 0) {
        printf("Condition value cannot be negative!/n");
        return;
    }

    /* Initializes semaphores and queues */

    enter = NewSem(1);
    urgent = NewSem(0);
    mutex = NewSem(1);

    enterq = ListCreate();
    urgentq = ListCreate();

    cv_waitinglist = (LIST **)malloc(numConds * sizeof(LIST *));
    semcv = (int *)malloc(numConds * sizeof(int));


    for(i = 0; i < numConds; i++){
        semcv[i] = NewSem(0);
        cv_waitinglist[i] = ListCreate();
    }
}

void MonEnter(){
    PID id = MyPid();

    /* prepends thread to enterq */

    P(mutex);
    ListPrepend(enterq, &id);
    V(mutex);

    P(enter);
}

void MonLeave(){
    /* If urgent q is not empty handles
 *     will handle those first */

    if (ListCount(urgentq) > 0) {
        P(mutex);
        ListTrim(urgentq);
        V(mutex);

        V(urgent);

    /* else handles enterq */

    } else {
        V(enter);
    }

    P(mutex);
    ListTrim(enterq);
    V(mutex);
}

void MonWait(int CV){
    PID id = MyPid();
    if (CV < 0) {
        printf("Condition value cannot be negative!/n");
        return;
    }

    /* Prepends CV type to cvwaitlist */

    P(mutex);
    ListPrepend(cv_waitinglist[CV], &id);
    V(mutex);

    /* If urgent q is not empty handles
*     will handle those first */

    if(ListCount(urgentq) > 0){
        P(mutex);
        ListTrim(urgentq);
        V(mutex);
        V(urgent);
    } else {

        /* releases enter lock */
        V(enter);
    }

    /* grabs semcv[cv] lock */

    P(semcv[CV]);
}

void MonSignal(int CV){
    PID id = MyPid();
    if (CV < 0) {
        printf("Condition value cannot be negative!/n");
        return;
    }

    /* Handles any thread waiting on cv lock */

    if (ListCount(cv_waitinglist[CV]) != 0){
        P(mutex);
        ListPrepend(urgentq, &id);
        ListTrim(cv_waitinglist[CV]);
        V(mutex);
        V(semcv[CV]);
        P(urgent);
    }
}
