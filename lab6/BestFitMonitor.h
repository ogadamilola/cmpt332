/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#ifndef BESTFITMONITOR_H
#define BESTFITMONITOR_H

PROCESS memthread(void *arg);

void allocate_best_fit(int size);
void free_block(int address);
void Initialize(void);
void AllocateMem(int size);
void FreeMem(int address);

#endif
