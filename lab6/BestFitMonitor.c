#include <stdio.h>
#include <stdlib.h>
#include <os.h>

#include <Monitor.h>

/* INITIALIZATION CODE */
#define OKtoFree 1
#define OKtoAllocate  0
#define numConds  2

static int numAllocaters = 0;
static int busyAllocating = 0;

/* MONITOR PROCEDURES */
void Initialize(void)
{
    MonInit(numConds);

    freeList = (Block *)malloc(sizeof(Block));
    freeList->start = 0;
    freeList->size = totalMemory;
    freeList->next = NULL;
}


void AllocateMem(int size) {
    MonEnter();
    while (!is_memory_available(size)) {
        MonWait(OKtoAllocate);
    }
    allocate_best_fit(size);
    MonLeave();
}


void FreeMem(int address) {
    MonEnter();
    free_block(address);
    MonSignal(OKtoAllocate);
    MonLeave();
}
