#include <stdio.h>
#include <os.h>
#include <standards.h>
#include <BestFitMonitor.h>
#include <BestFit.h>

#define maxSleepTime 200
#define freeProbability 50
#define numberOfIterations 20

#define numThreads 5

PROCESS memthread(void *arg)
{
    int i;
    int size;
    long myId;
    myId = (long) arg;

    for(i = 0; i < numberOfIterations; i++)
    {
        size = (rand() % (100));
        printf("%ld Allocating\n", myId);
        AllocateMem(size);
        Sleep((int) (rand() % maxSleepTime));

        if ((rand() % (101)) < freeProbability){
            printf("%ld Freeing\n", myId);
            FreeMem();
        }

    }
}

int mainp()
{
    PID temp;
    setbuf(stdout, 0);

    Initialize();

    temp = Create((void(*)()) memthread, 16000, "mem", (void *)1,
          NORM, USR );
    if (temp == PNUL) perror("Create");
    temp = Create((void(*)()) memthread, 16000, "mem", (void *)2,
      NORM, USR );
    if (temp == PNUL) perror("Create");
    temp = Create((void(*)()) memthread, 16000, "mem", (void *)3,
      NORM, USR );
    if (temp == PNUL) perror("Create");
    temp = Create((void(*)()) memthread, 16000, "mem", (void *)4,
      NORM, USR );
    if (temp == PNUL) perror("Create");


    printf("All processes created\n");

    return(0);
}
