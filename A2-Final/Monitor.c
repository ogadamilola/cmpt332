/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#include <standards.h>
#include <os.h>
#include <stdio.h>
#include <list.h>

// shared data
int enter, urgent, mutex;
LIST* enterq, urgentq;
LIST** cvlist;
int* semcv;

void MonInit(){
    printf("Initializing Monitor");
    return;
}

void MonEnter(){
    printf("Entering Monitor");
    return;
    }

void MonLeave(){
    printf("Leaving Monitor");
    return;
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
