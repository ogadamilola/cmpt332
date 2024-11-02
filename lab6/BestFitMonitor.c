#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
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
static int busyFreeing = 0;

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

int AllocateMem(int size) {
    int startAdr;
    MonEnter();
    while (busyFreeing) {
        MonWait(OKtoAllocate);
    }

    busyAllocating = 1;
    startAdr = allocate_best_fit(size);
    busyAllocating = 0;

    MonSignal(OKtoAllocate);
    MonLeave();

    return startAdr;
}

void FreeMem(int adr) {
    MonEnter();

    while (busyAllocating) {
        MonWait(OKtoFree);
    }

    busyFreeing = 1;
    free_block(adr);
    busyFreeing = 0;

    MonSignal(OKtoFree);

    MonLeave();
}

int allocate_best_fit(int size) {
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
        return -1;
    }

    ListFirst(memBlocks);
    for (i = 0; i < bestIndex; i++) {
        ListNext(memBlocks);
    }
    curBlock = (Block*)ListCurr(memBlocks);

    if (curBlock->size != size) {
        if (!newBlock) {
            fprintf(stderr, "Memory allocation failed\n");
            return -1;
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

    printf("Allocated %d bytes at address %d.\n", size, newBlock->start);
    return curBlock->start;
}


void free_block(int adr) {
    int i;
    Block *curBlock;
    Block *prevBlock;
    Block *nextBlock;

    ListFirst(memBlocks);
    while (ListCurr(memBlocks) != NULL) {
        curBlock = (Block*)ListCurr(memBlocks);
        if (curBlock->start == adr) {
            break;
        }
        ListNext(memBlocks);
    }

    if (curBlock == NULL || curBlock->start != adr) {
        printf("Error: Block not found at address %d\n", adr);
        return;
    }

    curBlock->allocated = 0;

    prevBlock = (Block*)ListPrev(memBlocks);
    if (prevBlock != NULL && prevBlock->allocated == 0) {
        prevBlock->size += curBlock->size;
        ListNext(memBlocks);
        ListRemove(memBlocks);
        curBlock = prevBlock;
        ListPrev(memBlocks);
    } else {
        ListNext(memBlocks);
    }

    nextBlock = (Block*)ListNext(memBlocks);
    if (nextBlock != NULL && nextBlock->allocated == 0) {
        curBlock->size += nextBlock->size;
        ListRemove(memBlocks);
    }
    ListPrev(memBlocks);

    ListFirst(memBlocks);
    for (i = 0; i < ListCount(memBlocks); i++) {
        curBlock = ListCurr(memBlocks);
        printf("(siz: %d, sta: %d, alo: %d)",
               curBlock->size, curBlock->start, curBlock->allocated);
        ListNext(memBlocks);
    }

    printf("\nFreed memory at address %d.\n", adr);
}

