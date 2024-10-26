/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <list.h> 
#include <rtthreads.h>
#include <RttCommon.h>
#include <sys/socket.h>
#include <netdb.h>
#include <time.h>

#define STACK_SIZE 16000
#define MAX_MESSAGE_LEN 1024

LIST *transmission_list;
LIST *printing_list;

static RttThreadId serverThread, keyboardThread, 
       receiveThread, screenThread, transmitThread;

int send_sock, recv_sock;
struct sockaddr_in my_addr, peer_addr;
socklen_t peer_addr_size;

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
    RttThreadId senderPid;
    int transmission_busy;
    int printing_busy;
    char replyMessage[MAX_MESSAGE_LEN];
    PKT data;
    PKT keyboard;
    PKT receiver;
    PKT transmitter;
    PKT printer;
    PKT *trim;
    char time_str[9];
    u_int data_len, reply_len;

    if (arg != NULL) {
        perror("Error in Thread Creation: Server");
    }
    /* printf("Created Server Thread\n"); */

    data_len = sizeof(data);
    reply_len = sizeof(replyMessage);
    transmission_list = ListCreate();
    printing_list = ListCreate();
    transmission_busy = 0;
    printing_busy = 0;

    for (;;){
        memset(time_str, 0, sizeof(time_str));
        RttReceive(&senderPid, &data, &data_len);

	if ((senderPid.hid == KeyBoardInput_pid.hid) &&
            (senderPid.lid == KeyBoardInput_pid.lid)){
	    keyboard = data;

	    /* printf("KeyBoard reached here!\n"); */

	    if (transmission_busy == 0){
	        transmission_busy = 1;
                ListPrepend(transmission_list, &keyboard);
                transmission_busy = 0;
                RttReply(senderPid, replyMessage, reply_len);
	    }
	}
	/* If message is from UDPReceiver */
        else if ((senderPid.hid == UDPReceiving_pid.hid) &&
                 (senderPid.lid == UDPReceiving_pid.lid)) {
	    receiver = data;
	    format_time(keyboard.timestamp, time_str);
            /* printf("UDPReceiver reached here!\n"); */

	    if (printing_busy == 0){
	        printing_busy = 1;
                ListPrepend(printing_list, &receiver);
                printing_busy = 0;
                RttReply(senderPid, replyMessage, reply_len);
	    }
	}
	/* If message is from UDPTransmitter */
        else if ((senderPid.hid == UDPTransmitting_pid.hid) &&
                 (senderPid.lid == UDPTransmitting_pid.lid)){
	    
	    /* printf("UDPTransmitter reached here!\n"); */

	    if (transmission_busy == 0){
                transmission_busy = 1;
                trim = (PKT *)ListTrim(transmission_list);
                transmission_busy = 0;
                strcpy(transmitter.message, trim->message);
                transmitter.timestamp = trim->timestamp;
                RttReply(senderPid, &transmitter, sizeof(transmitter));
            }
	}

	/* If message is from Printer */
        else if ((senderPid.hid == ScreenPrinting_pid.hid) &&
                 (senderPid.lid == ScreenPrinting_pid.lid)){
            /*  printf("Printer reached here!\n");    */

            if (printing_busy == 0){
                printing_busy = 1;
                trim = (PKT *)ListTrim(printing_list);
                printing_busy = 0;
                strcpy(printer.message, trim->message);
                printer.timestamp = trim->timestamp;
                RttReply(senderPid, &printer, sizeof(printer));
            }
	}
    }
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

