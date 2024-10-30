#include <stdio.h>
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
}

void Allocate()
{
    MonEnter();

    /* if there is a writer */
    if (busyAllocating)
    {
        MonWait(OKtoAllocate);
    }
    /* once we are signaled, we can continue.
     * There will be at least one reader, so we can be assured
     * that no writers will get to go. No other readers will get
     * to go if we do not signal the rest of the readers, so each
     * reader that wakes up does a signal on OKtoRead. This will be OK
     * since the last signal will have no effect on a late-coming
     * reader.
     */
    numAllocaters++;
    printf("starting value of numAllocaters = %d\n", numAllocaters);

    MonSignal(OKtoAllocate);

    MonLeave();

}


void Free()
{
    MonEnter();

    /* if there are any readers or a writer */
    if ((numAllocaters != 0) || busyAllocating)
        MonWait(OKtoFree);
    busyAllocating = 1;
    MonLeave();
}
