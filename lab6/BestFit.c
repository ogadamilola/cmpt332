#include <stdio.h>

#include <os.h>
#include <standards.h>

#include <BestFitMonitor.h>

#define maxSleepTime 20
#define maxAllocation 640
#define freeProbability 10
#define numberOfIterations 20

#define numThreads 5

PROCESS memthread(void *arg)
{
    int i;
    long myId;
    myId = (long) arg;

    for(i = 0; i < numberOfIterations; i++)
    {
        printf("%ld Allocating\n", myId);
        Allocate();
        Sleep((int) (rand() % SLEEPMAX));

        if (randRange(100) < freeProbability){
            printf("%ld Freeing\n", myId);
            Free()
        }

    }
}

int mainp()
{
    int i;
    PID temp
    setbuf(stdout, 0);

    srand(71);
    Initialize();

    for(i = 0; i < NUMTHREADS; i++){
        temp = Create((void(*)()) reader, &i, "R1", (void *) 1000,
              NORM, USR );
        if (temp == PNUL) perror("Create");
    }

    printf("All processes created\n");

    return(0);
}
