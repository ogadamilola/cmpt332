/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
/* #include <list.h> */
#include <rtthreads.h>
#include <RttCommon.h>

#define STACK_SIZE 16000

static RttThreadId serverThread, keyboardThread, 
       receiveThread, screenThread, transmitThread;

static RttSem sem;

RTTTHREAD Server(void* arg) {
    if (arg != NULL) {
        perror("Error in Thread Creation: Server");
    }
    printf("Created Server Thread\n");
}

RTTTHREAD keyboardInput(void* arg ){
    if (arg != NULL) {
        perror("Error in Thread Creation: keyboardInput");
    }
    printf("Created keyboardInput Thread\n");
}

RTTTHREAD udpReceiving(void* arg) {
    if (arg != NULL) {
        perror("Error in Thread Creation: udpReceiving");
    }
    printf("Created udpReceiving Thread\n");
}

RTTTHREAD screenPrinting(void* arg) {
    if (arg != NULL) {
        perror("Error in Thread Creation: screenPrinting");
    } 
    printf("Created screenPrinting Thread\n");
}

RTTTHREAD udpTransmitting(void* arg) {
    if (arg != NULL) {
        perror("Error in Thread Creation: udpTransmitting");
    }
    printf("Created udpTransmitting Thread\n");
}


int mainp() {
    RttSchAttr attrs;

    RttAllocSem(&sem, 1, RTTFCFS);

    attrs.startingtime = RTTZEROTIME;
    attrs.priority = RTTHIGH;
    attrs.deadline = RTTNODEADLINE;
    RttCreate(&serverThread, (void (*)())Server, STACK_SIZE, "Server",
                      (void *)NULL, attrs, RTTUSR);
    RttCreate(&keyboardThread, (void (*)())keyboardInput, STACK_SIZE, 
		    "Keyboard", (void *)NULL, attrs, RTTUSR);
    RttCreate(&receiveThread, (void (*)())udpReceiving, STACK_SIZE, 
		    "Receiving", (void *)NULL, attrs, RTTUSR);
    RttCreate(&screenThread, (void (*)())screenPrinting, STACK_SIZE, "Screen",
                      (void *)NULL, attrs, RTTUSR);
    RttCreate(&transmitThread, (void (*)())udpTransmitting, STACK_SIZE, 
		    "Transmit", (void *)NULL, attrs, RTTUSR);
    printf("Threads Created.\n");

    return 0;
}

