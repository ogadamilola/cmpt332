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
LIST* allocatedTracker = NULL;
static int busyAllocating = 0;
static int busyFreeing = 0;

Block block;

void Initialize(void) {
    MonInit(numConds);

    block.start = 0;
    block.size = maxAllocation;
    block.allocated = 0;

    memBlocks = ListCreate();
    allocatedTracker = ListCreate();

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

void FreeMem() {
    MonEnter();

    while (busyFreeing) {
        MonWait(OKtoFree);
    }

    busyFreeing = 1;
    free_block();
    busyFreeing = 0;

    MonSignal(OKtoFree);

    MonLeave();
}

void allocate_best_fit(int size) {
    int bestSize;
    int curSize;
    int bestIndex = -1;
    int foundSpace = 0;
    int i;
    Block *curBlock;
    Block *newBlock;
    newBlock = (Block*)malloc(sizeof(Block));

    ListFirst(memBlocks);
    bestSize = maxAllocation + 1;

    for (i = 0; i < ListCount(memBlocks); i++) {
        curBlock = (Block*)ListCurr(memBlocks);
        curSize = curBlock->size;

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
        if (!newBlock) {
            fprintf(stderr, "Memory allocation failed\n");
            return;
        }

        newBlock->start = curBlock->start;
        newBlock->size = size;
        newBlock->allocated = 1;
        ListAdd(allocatedTracker, &newBlock);

        ListPrev(memBlocks);
        ListAdd(memBlocks, newBlock);

        curBlock->start += size;
        curBlock->size -= size;
    } else {
        curBlock->allocated = 1;
        ListAdd(allocatedTracker, &curBlock);
    }

    printf("Allocated %d bytes at address %d.\n", size, newBlock->start);
}


void free_block() {
    int i;
    Block *curBlock;
    Block *prevBlock;
    Block *nextBlock;
    Block *newBlock;

    ListFirst(allocatedTracker);
    for (i = 0; i < (rand() % (ListCount(allocatedTracker))); i++) {
        ListNext(allocatedTracker);
    }

    curBlock = (Block*)ListCurr(allocatedTracker);

    newBlock = (Block*)malloc(sizeof(Block));
    newBlock->start = curBlock->start;
    newBlock->size = curBlock->size;
    newBlock->allocated = 0;

    curBlock->allocated = 0;

    if ((prevBlock = (Block*)ListPrev(memBlocks)) != NULL && prevBlock->allocated == 0) {
        prevBlock->size += newBlock->size;
        ListNext(memBlocks);
        ListRemove(memBlocks);
        curBlock = prevBlock;
    }

    if ((nextBlock = (Block*)ListNext(memBlocks)) != NULL && nextBlock->allocated == 0) {
        curBlock->size += nextBlock->size;
        ListPrev(memBlocks);
        ListRemove(memBlocks);
    }

    printf("Freed memory at address %d.\n", curBlock->start);
}


