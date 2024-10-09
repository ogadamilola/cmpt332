/* Zach Sousa
ZSS473
11302839
*/

#ifndef MONITOR_H
#define MONITOR_H

void RttMonInit(int con);
void RttMonEnter();
void RttMonLeave();
void RttMonWait(int CV);
void RttMonSignal(int CV);
void MonServer();

#endif
