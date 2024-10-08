#include <list.h>
#include <rtthreads.h>

LIST *enterq;
LIST *urgentq;
LIST *cv_waitinglist;

void RttMonInit(int con){
    RttSchAttr attrs;
    attr.startingtime = RTTZEROTIME;
    attr.priority = RTTNORM;
    attr.deadline = RTTNODEADLINE;

    RttThreadId = serverID

    int RttCreate(&serverID, thr, 16000, "server", (void *)1, attrs, RTTUSR);

    enterq = ListCreate();
    urgentq = ListCreate();
    cv_waitinglist = ListCreate();

    return;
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

void MonServer(int con){
    return;
}