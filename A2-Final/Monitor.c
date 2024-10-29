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

    P(mutex);
    ListPrepend(enterq, &id);
    V(mutex);

    P(enter);
}

void MonLeave(){
    if (ListCount(urgentq) > 0) {
        P(mutex);
        ListTrim(urgentq);
        V(mutex);

        V(urgent);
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

    P(mutex);
    ListPrepend(cv_waitinglist[CV], &id);
    V(mutex);

    if(ListCount(urgentq) > 0){
        P(mutex);
        ListTrim(urgentq);
        V(mutex);
        V(urgent);
    } else {
        V(enter);
    }
    P(semcv[CV]);
}

void MonSignal(int CV){
    PID id = MyPid();
    if (CV < 0) {
        printf("Condition value cannot be negative!/n");
        return;
    }


    if (ListCount(cv_waitinglist[CV]) != 0){
        P(mutex);
        ListPrepend(urgentq, &id);
        ListTrim(cv_waitinglist[CV]);
        V(mutex);
        V(semcv[CV]);
        P(urgent);
    }
}
