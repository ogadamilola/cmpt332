

#ifndef MONITOR_H
#define MONITOR_H

void RttMonInit(int con);
void RttMonEnter();
void RttMonLeave();
void RttMonWait(int CV);
void RttMonSignal(int CV);
void MonServer(int con);

#endif
