/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#ifndef CLOCK_H
#define CLOCK_H
void initPageTableClock();
void initMemoryFramesClock();
int clockPageReplacement(int requestedPage);
void writePageClock(int virtualAddress, int size);
void readPageClock(int virtualAddress, int size);
void printSimulationResultsClock();
void logSimulationResultsClock();
#endif
