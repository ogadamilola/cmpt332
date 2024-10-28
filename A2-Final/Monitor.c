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

void MonInit(int numConds){
    int i;
    enter = NewSem(1);
    urgent = NewSem(0);
    mutex = NewSem(1);
    printf("Initializing Monitor");

    enterq = ListCreate();
    urgentq = ListCreate();

    printf("%d", ListCount(enterq));

    cv_waitinglist = (LIST **)malloc(numConds * sizeof(LIST *));


    for(i = 0; i < numConds; i++){
        cv_waitinglist[i] = ListCreate();
    }
}

void MonEnter(){
    PID id = MyPid();

    P(mutex);
    ListPrepend(enterq, (void *)(long)&id);
    V(mutex);

    P(enter);
}

void MonLeave(){
    printf("Leaving Monitor");
    if (ListCount(urgentq) != 0) {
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
    if (CV < 0) {
        printf("Condition value cannot be negative!");
        return;
    }
    printf("Monitor Waiting");
    return;
}

void MonSignal(int CV){
    printf("Monitor Signalled");
    if (CV < 0) {
        printf("Condition value cannot be negative!");
        return;
    }
    return;
}
