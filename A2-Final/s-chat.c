/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
/* #include <list.h> */
#include <rtthreads.h>
#include <RttCommon.h>
#include <sys/socket.h>
#include <netdb.h>

#define STACK_SIZE 16000

static RttThreadId serverThread, keyboardThread, 
       receiveThread, screenThread, transmitThread;

static RttSem sem;

int send_sock, recv_sock;

struct UDPpacket;

typedef struct UDPpacket
{
    char message[MAX_MESSAGE_LEN];
    time_t timestamp;
} PKT;

void format_time(time_t timestamp, char *time_str)
{
    struct tm *timeinfo;

    /* Convert to local time */
    timeinfo = localtime(&timestamp);

    /* Format the time  */
    strftime(time_str, 9, "%H:%M:%S", timeinfo);
}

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

void init() {
    struct protoent *protocol;

    protocol = getprotobyname("udp");
    if (protocol == NULL) {
        perror("getprotobyname() error");
        exit(1);
    }

    /* Create UDP socket for sending */
    send_sock = socket(AF_INET, SOCK_DGRAM, protocol->p_proto);
    if (send_sock == -1) {
        perror("sendSocket() error");
    } else {
        printf("Created UDP socket for sending\n");
    }
    /* Create UDP socket for receiving */
    recv_sock = socket(AF_INET, SOCK_DGRAM, protocol->p_proto);
    if (recv_sock == -1) {
        perror("recvSocket() error");
    } else {
        printf("Created UDP socket for receiving\n");
    }
}

int mainp() {
    RttSchAttr attrs;

    RttAllocSem(&sem, 1, RTTFCFS);

    attrs.startingtime = RTTZEROTIME;
    attrs.priority = RTTHIGH;
    attrs.deadline = RTTNODEADLINE;

    init();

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
    /* printf("Threads Created.\n"); */

    return 0;
}

