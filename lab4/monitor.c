/* Zach Sousa
ZSS473
11302839
*/

#include <list.h>
#include <rtthreads.h>
#include <monitor.h>
#include <stdlib.h>

LIST *enterq;
LIST *urgentq;
LIST **cv_waitinglist;
RttThreadId serverID;
u_int len = 500;
RttThreadId threadID;

int monBusy;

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



RTTTHREAD MonServer() {
    int i;
    while (1) {
        RttReceive(&threadID, (void *)&msg, &len);
        switch (msg.type) {
            case ENTER:
                printf("entering: ");
                if (monBusy) {
                    ListAdd(enterq, &threadID);
                    RttReply(threadID, &msg, len);
                }
                else {
                   monBusy = 1;
                   RttReply(threadID, &msg, len);
                }
                break;
            case LEAVE:
                printf("leaving: ");
                if (ListCount(urgentq) != 0) {
                    ListFirst(urgentq);
                    ListRemove(urgentq);
                    RttReply(threadID, &msg, len);
                } else if (ListCount(enterq) != 0) {
                    ListFirst(enterq);
                    ListRemove(enterq);
                    RttReply(threadID, &msg, len);
                } else {
                    monBusy = 0;
                    RttReply(threadID, &msg, len);
                }
                break;
            case WAIT:
                printf("wait: ");
                ListLast(cv_waitinglist[msg.CV]);
                ListAdd(cv_waitinglist[msg.CV], &threadID);
                if (ListCount(urgentq) != 0) {
                    ListFirst(urgentq);
                    ListRemove(urgentq);
                    RttReply(threadID, &msg, len);
                } else if (ListCount(enterq) != 0) {
                    ListFirst(enterq);
                    ListRemove(enterq);
                    RttReply(threadID, &msg, len);
                } else {
                    monBusy = 0;
                    RttReply(threadID, &msg, len);
                }
                break;
            case SIGNAL:
                printf("signal: ");
                for (i = 0; i < (int)(sizeof(cv_waitinglist) / 4); i++) {
                    if (ListCount(cv_waitinglist[i]) != 0) {
                        ListFirst(cv_waitinglist[i]);
                        ListRemove(cv_waitinglist[i]);
                        ListLast(urgentq);
                        ListAdd(urgentq, &threadID);
                        RttReply(threadID, &msg, len);
                    } else {
                        RttReply(threadID, &msg, len);
                    }
                }
                break;
        }
    }
}

void RttMonInit(int numConds){
    RttSchAttr attr;
    int temp;
    int i;

    attr.startingtime = RTTZEROTIME;
    attr.priority = RTTNORM;
    attr.deadline = RTTNODEADLINE;

    temp = RttCreate(&serverID, (void(*)()) MonServer, 65536, "Server",
                     (void *) 1, attr, RTTUSR );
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
