/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#include <list.h>
#include <standards.h>
#include <os.h>
#include <stdio.h>

int enter, urgent, mutex;
LIST* enterq;
LIST* urgentq;
LIST** cvlist;
int* semcv;

void MonInit(int cv){
    int i;
    printf("Initializing Monitor");
    enter = 1;
    urgent = 0;
    mutex = 1;
    enterq = ListCreate();
    urgentq = ListCreate();

    for(i = 0; i < cv; i++){
        semcv[i] = 0;
        cvlist[i] = ListCreate();
    }
}

void MonEnter(){
    PID id = MyPid();

    P(mutex);
    ListPrepend(enterq, (void *)(long)id);
    P(mutex);

    P(enter);
    }

void MonLeave(){
    printf("Leaving Monitor");
    if (urgent > 0) {
        V(urgent);
    } else {
        V(mutex);
    }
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
