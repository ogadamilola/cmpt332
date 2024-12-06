/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#ifndef SECOND_CHANCE_H
#define SECOND_CHANCE_H
void initPageTableSC();
void initMemoryFramesSC();
int secondChancePageReplacement(int requestedPage);
void writePageSC(int virtualAddress, int size);
void readPageSC(int virtualAddress, int size);
void printSimulationResultsSC();
void logSimulationResultsSC();
#endif
