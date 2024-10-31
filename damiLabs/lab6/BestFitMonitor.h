/* Dami Adetula ola746 11279065 Lab 6 */


#ifndef BESTFITMONITOR_H

#define TOTAL_MEMORY_SIZE 1024

/* Struct Definitions */
typedef struct mem_block {
    int start;  /* Starting address of the memory block */
    int size;
} MemBlock;

void initializeMemory();
MemBlock* createNewBlock(int start, int size);
MemBlock* findAllocatedBlock(int address);
void coalesceFreeBlocks();
void BF_Allocate(int size);
void Free(int address);

#endif
