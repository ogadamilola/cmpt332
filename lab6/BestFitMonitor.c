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

Block block;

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
    int bestIndex = -1;
    int foundSpace = 0;
    int i;
    Block *curBlock;

    ListFirst(memBlocks);
    bestSize = maxAllocation + 1;

    for (i = 0; i < ListCount(memBlocks); i++) {
        curBlock = (Block*)ListCurr(memBlocks);
        curSize = curBlock->size;
        printf("%d ", curSize);

        if (curSize >= size && curBlock->allocated == 0) {
            if (curSize < bestSize) {
                foundSpace = 1;
                bestSize = curSize;
                bestIndex = i;
            }
        }
        ListNext(memBlocks);
    }

    if (!foundSpace) {
        printf("Allocation failed. No suitable block found.\n");
        return;
    }

    ListFirst(memBlocks);
    for (i = 0; i < bestIndex; i++) {
        ListNext(memBlocks);
    }
    curBlock = (Block*)ListCurr(memBlocks);

    if (curBlock->size != size) {
        Block *newBlock = (Block*)malloc(sizeof(Block));
        if (!newBlock) {
            fprintf(stderr, "Memory allocation failed\n");
            return;
        }

        newBlock->start = curBlock->start;
        newBlock->size = size;
        newBlock->allocated = 1;

        ListPrev(memBlocks);
        ListAdd(memBlocks, newBlock);

        curBlock->start += size;
        curBlock->size -= size;
    } else {
        curBlock->allocated = 1;
    }

    printf("Allocated %d bytes at address %d.\n", size, curBlock->start);
}


void free_block(int address) {
    int i;
    Block *curBlock;
    ListFirst(memBlocks);

    for (i = 0; i < address; i++) {
        ListNext(memBlocks);
    }
    curBlock = (Block*)ListCurr(memBlocks);
    curBlock->allocated = 0;

    printf("Freed memory at address %d.\n", address);
}

