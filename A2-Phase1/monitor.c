/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#include <standards.h>
#include <os.h>
#include <stdio.h>

void MonServer(){
    printf("Server Created");
    return;
}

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
    printf("Monitor Waiting");
    /* decrement the semaphore */
    return;
}

void MonSignal(int CV){
    printf("Monitor Signalled");
    /* increment the semaphore */
    return;
}
