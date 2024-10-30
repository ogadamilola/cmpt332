/* Dami Adetula ola746 11279065 */

#ifndef __MONITOR_H__
#define __MONITOR_H__

void RttMonInit(int numConds);

void RttMonEnter();

void RttMonLeave();

void RttMonWait(int cv);

void RttMonSignal(int cv);

void MonMonitor();

#endif
