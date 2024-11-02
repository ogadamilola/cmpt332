#include <stdio.h>
#include <stdint.h>
#include <os.h>
#include <standards.h>
#include <BestFitMonitor.h>
#include <BestFit.h>
#include <list.h>

#define maxSleepTime 200
#define freeProbability 50
#define numberOfIterations 20
#define numThreads 5

PROCESS memthread(void *arg)
{
    int i;
    int size;
    long myId;
    int randIndex;
    int alloReturn;
    int* addresses;
    int addressCount;

    myId = (long) arg;
    addressCount = 0;
    addresses = (int*)malloc(numberOfIterations * sizeof(int));

    if (!addresses) {
        fprintf(stderr, "Failed to allocate tracking array\n");
        return;
    }

    for(i = 0; i < numberOfIterations; i++)
    {
        size = (rand() % 100);
        printf("%ld Allocating\n", myId);
        alloReturn = AllocateMem(size);

        if (alloReturn >= 0) {
            addresses[addressCount++] = alloReturn;
        }

        Sleep((int) (rand() % maxSleepTime));

        /* Try to free memory with probability freeProbability */
        if ((rand() % 101) < freeProbability && addressCount > 0) {
            printf("%ld Freeing\n", myId);
            randIndex = rand() % addressCount;
            printf("Freeing address: %d\n", addresses[randIndex]);

            FreeMem(addresses[randIndex]);

            /* Remove the freed address from our tracking */
            addresses[randIndex] = addresses[--addressCount];
        }
    }
}

int mainp()
{
    PID temp;
    int i;

    setbuf(stdout, 0);
    Initialize();

    for(i = 1; i <= numThreads; i++) {
        temp = Create((void(*)()) memthread, 16000, "mem", (void *)(intptr_t)i,
              NORM, USR );
        if (temp == PNUL) {
            perror("Create");
            return 1;
        }
    }

    printf("All processes created\n");
    return(0);
}