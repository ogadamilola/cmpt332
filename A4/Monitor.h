/* Dami Adetula ola746 11279065 Lab 4 */
/* Zach Sousa zss473 11302839 */
#ifndef __MONITOR_H__
#define __MONITOR_H__

void RttMonInit(int numConds);

void RttMonEnter();

void RttMonLeave();

void RttMonWait(int cv);

void RttMonSignal(int cv);

void MonMonitor();

#endif
