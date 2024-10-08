#include <list.h>
#include <rtthreads.h>
#include <monitor.h>
#include <stdlib.h>

LIST *enterq;
LIST *urgentq;
LIST **cv_waitinglist;
RttThreadId serverID;
void *msg;
void *out;
u_int len = 500;
RttThreadId threadID;






RTTTHREAD MonServer(void *arg) {
    while (1) {
        RttReceive(&threadID, out, &len);
    }
}

void RttMonInit(int numConds){
    RttSchAttr attr;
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
    int temp;
    msg = "Entering";
    temp = RttSend(serverID, msg, len, msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}

void RttMonLeave(){
    int temp;
    msg = "Leaving";
    temp = RttSend(serverID, msg, len, msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}

void RttMonWait(int CV){
    int temp;
    msg = "Wait";
    temp = RttSend(serverID, msg, len, msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}

void RttMonSignal(int CV){
    int temp;
    msg = "Signal";
    temp = RttSend(serverID, msg, len, msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}
