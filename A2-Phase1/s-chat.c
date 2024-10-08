/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <list.h>
#include <rtthreads.h>
#include <RttCommon.h>

RTTTHREAD Server(void* arg){
    if (arg != NULL) {
        perror("Error in Thread Creation: Server");
    }
    printf("Created Server Thread\n");
}

RTTTHREAD keyboardInput(void* arg){
    if (arg != NULL) {
        perror("Error in Thread Creation: keyboardInput");
    }
    printf("Created keyboardInput Thread\n");
}

RTTTHREAD udpReceiving(void* arg){
    if (arg != NULL) {
        perror("Error in Thread Creation: udpReceiving");
    }
    printf("Created udpReceiving Thread\n");
}

RTTTHREAD screenPrinting(void* arg){
    if (arg != NULL) {
        perror("Error in Thread Creation: screenPrinting");
    }
    printf("Created screenPrinting Thread\n");
}

RTTTHREAD udpTransmitting(void* arg){
    if (arg != NULL) {
        perror("Error in Thread Creation: udpTransmitting");
    }
    printf("Created udpTransmitting Thread");
}




