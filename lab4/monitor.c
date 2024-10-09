#include <list.h>
#include <rtthreads.h>
#include <monitor.h>
#include <stdlib.h>
#include <stdbool.h>

LIST *enterq;
LIST *urgentq;
LIST **cv_waitinglist;
RttThreadId serverID;
u_int len = 500;
RttThreadId threadID;

bool monBusy;

typedef enum {
    ENTER,
    LEAVE,
    WAIT,
    SIGNAL
} msgType;

typedef struct {
    msgType type;
    int CV;
} msgStruct;

msgStruct msg;



RTTTHREAD MonServer(void *arg) {
    int i;
    while (1) {
        RttReceive(&threadID, (void *)&msg, &len);
    }
}

void RttMonInit(int numConds){
    RttSchAttr attr;
    int temp;
    int i;

    attr.startingtime = RTTZEROTIME;
    attr.priority = RTTNORM;
    attr.deadline = RTTNODEADLINE;

    temp = RttCreate(&serverID, (void(*)()) MonServer, 65536, "Server", (void *) 1,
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
    msg.type = ENTER;

    temp = RttSend(serverID, (void *)&msg, len, (void *)&msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}
void RttMonLeave(){
    int temp;
    msg.type = LEAVE;

    temp = RttSend(serverID, (void *)&msg, len, (void *)&msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}

void RttMonWait(int CV){
    int temp;
    msg.type = WAIT;
    msg.CV = CV;

    temp = RttSend(serverID, (void *)&msg, len, (void *)&msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}

void RttMonSignal(int CV){
    int temp;
    msg.type = SIGNAL;
    msg.CV = CV;

    temp = RttSend(serverID, (void *)&msg, len, (void *)&msg, &len);
    if (temp == RTTFAILED) perror("RttSend");
}
