#include <standards.h>
#include <os.h>
#include <stdio.h>



void MonEnter(){
    printf("Entering Monitor");
    return;
    }

void MonLeave(){
    printf("Leaving Monitor");
    return;
}

void MonWait(int CV){
    printf("Monitor Waiting");
    P(CV);
    return;
}

void MonSignal(int CV){
    printf("Monitor Signalled");
    V(CV);
    return;
}
