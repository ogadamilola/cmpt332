/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#ifndef MONITOR_H
#define MONITOR_H

void MonEnter();
void MonLeave();
void MonSignal(int CV);
void MonWait(int CV);
void MonInit();
void MonServer();

#endif
