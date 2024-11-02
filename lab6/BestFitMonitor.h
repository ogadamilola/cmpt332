/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#ifndef BESTFITMONITOR_H
#define BESTFITMONITOR_H

PROCESS memthread(void *arg);

int allocate_best_fit(int size);
void free_block(int adr);
void Initialize(void);
int AllocateMem(int size);
void FreeMem(int adr);

#endif
