/* Dami Adetula ola746 11279065 Lab 6 */

#include <stdio.h>
#include <stdlib.h>
#include <limits.h>
#include <rtthreads.h>
#include <RttCommon.h>
#include <monitor.h>
#include <list.h>
#include <BestFitMonitor.h>

LIST *freeMemoryList;
LIST *allocatedMemoryList;

/* Initialize the memory by creating one large free block */
void initializeMemory() {
    MemBlock *initialBlock;
    initialBlock = createNewBlock(0, TOTAL_MEMORY_SIZE);
    freeMemoryList = ListCreate();
    allocatedMemoryList = ListCreate();
    if (ListAppend(freeMemoryList, initialBlock) == -1) {
        perror("Error: Initial block not added to free memory list.\n");
        exit(1);
    }
}

/* Create a new memory block */
MemBlock* createNewBlock(int start, int size) {
    MemBlock *block; 
    block = (MemBlock*)malloc(sizeof(MemBlock));
    if (block == NULL) {
        perror("Error: Memory allocation for new block failed.\n");
        exit(1);
    }
    block->start = start;
    block->size = size;
    return block;
}

/* Find an allocated block by its start address */
MemBlock* findAllocatedBlock(int address) {
    MemBlock *block;
    ListFirst(allocatedMemoryList);
    block = ListCurr(allocatedMemoryList);
    while (block != NULL) {
        if (block->start == address) {
            ListRemove(allocatedMemoryList);
            return block;
        }
        block = ListNext(allocatedMemoryList);
    }
    return NULL;
}

/* Coalesces free blocks to minimize fragmentation */
void coalesceFreeBlocks() {
    MemBlock *current;
    MemBlock *next;
    ListFirst(freeMemoryList);
    current = ListCurr(freeMemoryList);

    while (current != NULL && ListNext(freeMemoryList) != NULL) {
        next = ListCurr(freeMemoryList);
        if (current->start + current->size == next->start) {
            /* Merge blocks */
            current->size += next->size;
            ListRemove(freeMemoryList);
        } else {
            current = next;
        }
    }
}

void BF_Allocate(int size) {
    MemBlock *currentBlock;
    MemBlock *allocatedBlock;
    MemBlock *bestBlock;
    int minSizeDifference;

    RttMonEnter();
    bestBlock = NULL;
    minSizeDifference = INT_MAX;

    /* Find the best-fit block */
    ListFirst(freeMemoryList);
    currentBlock = ListCurr(freeMemoryList);
    while (currentBlock != NULL) {
        if (currentBlock->size >= size && 
			(currentBlock->size - size) < minSizeDifference) {
            bestBlock = currentBlock;
            minSizeDifference = currentBlock->size - size;
        }
        currentBlock = ListNext(freeMemoryList);
    }

    if (bestBlock != NULL) {
        /* Allocate memory by adjusting the block */
        int startAddress = bestBlock->start;
        if (bestBlock->size > size) {
            bestBlock->start += size;
            bestBlock->size -= size;
        } else {
            ListRemove(freeMemoryList);  /* Perfect fit */
        }
        allocatedBlock = createNewBlock(startAddress, size);
        ListAppend(allocatedMemoryList, allocatedBlock);
    } else {
        /* No suitable block, wait for memory to be freed */
        RttMonWait(0); 
    }
    RttMonLeave();
}

/* Free allocated memory */
void Free(int address) {
    MemBlock *blockToFree;
    RttMonEnter();

    blockToFree = findAllocatedBlock(address);
    if (blockToFree == NULL) {
        printf("Error: Invalid address in Free.\n");
        RttMonLeave();
        return;
    }

    /* Free the block by moving it back to the freeMemoryList */
    ListAppend(freeMemoryList, blockToFree);
    coalesceFreeBlocks();  /* Merge blocks */

    RttMonSignal(0);
    RttMonLeave();
}

