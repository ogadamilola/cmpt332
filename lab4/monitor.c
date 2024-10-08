#include <list.h>
#include <rtthreads.h>
#include <monitor.h>
#include <stdlib.h>

LIST *enterq;
LIST *urgentq;
LIST **cv_waitinglist;



RTTTHREAD MonServer(void *arg){
    return;
}

void RttMonInit(int numConds){
    RttSchAttr attr;
    RttThreadId serverID;
    int temp;
    int i;

    attr.startingtime = RTTZEROTIME;
    attr.priority = RTTNORM;
    attr.deadline = RTTNODEADLINE;

    temp = RttCreate(&serverID, (void(*)()) MonServer,65536,"Server", (void *) 1000,
              attr, RTTUSR );
    if (temp == RTTFAILED) perror("RttCreate");

    enterq = ListCreate();
    urgentq = ListCreate();
    cv_waitinglist = (LIST **)malloc(numConds * sizeof(LIST *));

    for (i = 0; i < numConds; i++) {
        cv_waitinglist[i] = ListCreate();
    }
}

void RttMonEnter(){
    return;
}

void RttMonLeave(){
    return;
}

void RttMonWait(int CV){
    return;
}

void RttMonSignal(int CV){
    return;
}
