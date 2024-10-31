#include <stdio.h>
#include <stdlib.h>
#include <os.h>
#include <BestFit.h>
#include <BestFitMonitor.h>
#include <Monitor.h>
#include <list.h>

/* INITIALIZATION CODE */
#define OKtoFree 0
#define OKtoAllocate 1
#define numConds 2
#define maxAllocation 640

LIST* memBlocks = NULL;
static int busyAllocating = 0;

void Initialize(void) {
    MonInit(numConds);

    block.start = 0;
    block.size = maxAllocation;
    block.allocated = 0;

    memBlocks = ListCreate();
    ListAdd(memBlocks, &block);

    printf("Initialization complete: Free list starts with %d bytes.\n", maxAllocation);
}

void AllocateMem(int size) {
    MonEnter();
    while (busyAllocating) {
        MonWait(OKtoAllocate);
    }

    busyAllocating = 1;
    allocate_best_fit(size);
    busyAllocating = 0;

    MonSignal(OKtoAllocate);
    MonLeave();
}

void FreeMem(int address) {
    MonEnter();

    free_block(address);
    MonSignal(OKtoAllocate);

    MonLeave();
}

void allocate_best_fit(int size) {
    int bestSize;
    int curSize;
    int bestIndex;
    int curIndex;
    int foundSpace;
    int i;
    Block curBlock;

    ListFirst(memBlocks);
    bestSize = maxAllocation + 1;

    for (;;) {
        curBlock = ListCurr(memBlocks);
        curSize = curBlock.size;
        if (curSize >= size && curBlock.allocated == 0) {
            if (curSize < bestSize) {
                foundSpace = 1;
                bestSize = curSize;
                bestFitPrev = prev;
                betsIndex = curIndex;
            }
        }
        curIndex += 1;
    }

    if (foundSpace != 1) {
        printf("Allocation failed. No suitable block found.\n");
        return;
    }
    else {
        ListFirst(memBlocks)
        for (i=0; i < bestIndex; i++) {
            ListNext(memblocks);
        }
        curBlock = ListCurr(memBlocks);
        if (curBlock.size != size) {
        curBlock.size -= size;
        } else {
            curblock.allocated = 1;
            return;
        }

        block.start = curBlock.start + curBlock.size;
        block.size = size;
        block.allocated = 1;
        ListAdd(memBlocks, &block);

    printf("Allocated %d bytes at address %d.\n", size, block.start);
}

void free_block(int address) {

    /* free logic here */

    printf("Freed memory at address %d.\n", address);
}

