/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <list.h> 
#include <rtthreads.h>
#include <RttCommon.h>
#include <sys/socket.h>
#include <netdb.h>
#include <time.h>
#include <fcntl.h>
#include <sys/types.h>
#include <netdb.h>
#include <netinet/in.h>
#include <arpa/inet.h>

#define STACK_SIZE (2 << 22)
#define MAX_MESSAGE_LEN 1024

LIST *transmission_list;
LIST *printing_list;

static RttThreadId serverThread, keyboardThread, 
       receiveThread, screenThread, transmitThread;

int send_sock, recv_sock;
struct sockaddr_in my_addr, peer_addr;
socklen_t peer_addr_size;


struct UDPpacket;

typedef struct UDPpacket {
    char message[MAX_MESSAGE_LEN];
    time_t timestamp;
} PKT;

void format_time(time_t timestamp, char *time_str) {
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

    for (;;) {
        memset(time_str, 0, sizeof(time_str));

	if (RttReceive(&senderPid, &data, &data_len) != RTTOK) {
            perror("RttReceive error");
            continue; 
        }

	/*if (strcmp(data.message, "!exit!") == 0) {
            printf("Termination message received. Exiting Server.\n");
            break;
        } */

	if ((senderPid.hid == keyboardThread.hid) &&
            (senderPid.lid == keyboardThread.lid)){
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
        else if ((senderPid.hid == receiveThread.hid) &&
                 (senderPid.lid == receiveThread.lid)) {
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
        else if ((senderPid.hid == transmitThread.hid) &&
                 (senderPid.lid == transmitThread.lid)){
	    
	    /* printf("UDPTransmitter reached here!\n"); */ 

	    if (transmission_busy == 0){
                transmission_busy = 1;
                trim = (PKT *)ListTrim(transmission_list);
                transmission_busy = 0;
		if (trim) {
                strcpy(transmitter.message, trim->message);
                transmitter.timestamp = trim->timestamp;
                RttReply(senderPid, &transmitter, sizeof(transmitter));
		}
            }
	}

	/* If message is from Printer */
        else if ((senderPid.hid == screenThread.hid) &&
                 (senderPid.lid == screenThread.lid)){
            /* printf("Printer reached here!\n"); */

            if (printing_busy == 0){
                printing_busy = 1;
                trim = (PKT *)ListTrim(printing_list);
                printing_busy = 0;
		if (trim) {
                strcpy(printer.message, trim->message);
                printer.timestamp = trim->timestamp;
                RttReply(senderPid, &printer, sizeof(printer));
		}
            }
	}
    }
}

RTTTHREAD keyboardInput(void* arg) { 
    int temp;
    int flags;
    PKT sData;
    PKT rData;
    char buffer[MAX_MESSAGE_LEN];
    u_int slen;
    u_int rlen;
    if (arg != NULL) {
        perror("Error in Thread Creation: keyboardInput");
    }
    /* printf("Created keyboardInput Thread\n"); */

    for (;;) {
        /* Initialize all structures */
        memset(&sData, 0, sizeof(sData));
        memset(&rData, 0, sizeof(rData));

	/* Set to non-blocking */
        flags = fcntl(STDIN_FILENO, F_GETFL, 0);

	if (flags == -1) {
            perror("fcntl");
	}
	flags |= O_NONBLOCK;

	if (fcntl(STDIN_FILENO, F_SETFL, flags) == -1) {
            perror("fcntl");
	}

	/* Get input*/
        fgets(buffer, sizeof(buffer), stdin);

	slen = (u_int)sizeof(sData);
        rlen = (u_int)sizeof(rData);

	/* Send a message Server containing the input */
        if (strlen(buffer) <= 0){
	    RttUSleep(10000);
	} else {
        if (strcmp(buffer, "!exit!\n") == 0) {
	    /* Close the sockets and exit */
	    if (close(send_sock) == -1){ 
		perror("close");
	    }
	    if (close (recv_sock) == -1) {
		perror("close");
	    }
	    exit(0);
	}

	sData.timestamp = time(NULL); /* Get the time */
	strcpy(sData.message, buffer);
        temp = RttSend(serverThread, &sData, slen, &rData, &rlen);

        if (temp != RTTOK) {
	    perror("RTTSEND error");
	}
        memset(buffer, '\0', sizeof(buffer)); /* Clear the buffer */

	}
    }
}

RTTTHREAD udpReceiving(void* arg) {
    int temp;
    PKT sData;
    PKT rData;
    u_int slen;
    u_int rlen;
    PKT UDP_received;
    struct sockaddr_in peer_addrr;
    socklen_t peer_addrr_size;

    if (arg != NULL) {
        perror("Error in Thread Creation: udpReceiving");
    }
    /* printf("Created udpReceiving Thread\n"); */

    for (;;) {

        /* Recieve message from UDP */
        if (recvfrom(recv_sock, &UDP_received, sizeof(UDP_received), 0,
                     (struct sockaddr *)&peer_addrr, &peer_addrr_size) <= 0) {
            RttUSleep(10000);
        } else {
	    if (strlen(UDP_received.message) >= MAX_MESSAGE_LEN) {
                fprintf(stderr, "Received msg too big. Discarding msg.\n");
                continue;
            }

            strcpy(sData.message, UDP_received.message);

            slen = (u_int)sizeof(sData);
            rlen = (u_int)sizeof(rData);

	    sData.message[MAX_MESSAGE_LEN - 1] = '\0';
            sData.timestamp = UDP_received.timestamp;

            /* sData.timestamp = time(NULL); Get the time */

            /* Message the server with data received*/
            temp = RttSend(serverThread, &sData, slen, &rData, &rlen);
            if (temp != RTTOK) {
                perror("RTTSEND error");
	    }
            /* Clear the buffer */
            memset(&UDP_received, '\0', sizeof(UDP_received));
        }
    }
}

RTTTHREAD screenPrinting(void* arg) {
    int temp;
    PKT sData;
    PKT rData;
    PKT message_to_print;
    char time_str[9];
    u_int slen, rlen;

    if (arg != NULL) {
        perror("Error in Thread Creation: screenPrinting");
    } 
    /* printf("Created screenPrinting Thread\n"); */

    for (;;) {
        memset(time_str, 0, sizeof(time_str));
        slen = (u_int)sizeof(sData);
        rlen = (u_int)sizeof(rData);

        if (ListCount(printing_list) <= 0) {
            RttUSleep(10000);
	} else if (strlen(rData.message) >= MAX_MESSAGE_LEN) {
                fprintf(stderr, "Received msg too big. Discarding msg.\n");
	} else {
            /* Send message asking permission */
            strcpy(sData.message, "Permission");
            temp = RttSend(serverThread, &sData, slen, &rData, &rlen);

            if (temp != RTTOK) {
                perror("RTTSEND error");
	    }

            message_to_print = rData;
            format_time(message_to_print.timestamp, time_str);

            /* Print the message received */
            printf("Received: %s (Time: %s)\n",
	    message_to_print.message, time_str);
        }
    }
}

RTTTHREAD udpTransmitting(void* arg) {
    int temp;
    PKT sData;
    PKT rData;
    PKT UDP_transmitted;
    u_int slen, rlen;

    if (arg != NULL) {
        perror("Error in Thread Creation: udpTransmitting");
    }
    /* printf("Created udpTransmitting Thread\n"); */

    for (;;) {
        slen = (u_int)sizeof(sData);
        rlen = (u_int)sizeof(rData);

        if (ListCount(transmission_list) <= 0){
            RttUSleep(10000);
	} else if (strlen(rData.message) >= MAX_MESSAGE_LEN) {
                fprintf(stderr, "Received msg too big. Discarding msg.\n");
	} else {
            strcpy(sData.message, "Permission");

            /* Send message asking permission */
            temp = RttSend(serverThread, &sData, slen, &rData, &rlen);
            if (temp != RTTOK) {
                perror("RTTSEND error");
	    }

            strcpy(UDP_transmitted.message, rData.message);
            UDP_transmitted.timestamp = time(NULL); /* Get the time */

            /* Transmit the UDP datagram */
            if (sendto(send_sock, &UDP_transmitted, sizeof(UDP_transmitted), 0,
                       (struct sockaddr *)&peer_addr, peer_addr_size) < 0) {
                printf("SendTo\n");
            }
        }
    }
}

void init(int port1, int port2, char *hostname) {
    struct protoent *protocol;
    int flags;
    struct hostent *server;

    protocol = getprotobyname("udp");
    if (protocol == NULL) {
        perror("getprotobyname() error");
        exit(1);
    }

    /* gethostbyname: get the server's DNS entry */
    server = gethostbyname(hostname);
    if (server == NULL)
    {
        fprintf(stderr, "ERROR, no such host as %s\n", "hostname");
	exit(1);
    }

    /* Create UDP socket for sending */
    send_sock = socket(AF_INET, SOCK_DGRAM, protocol->p_proto);
    if (send_sock == -1) {
        perror("sendSocket() error");
	exit(1);
    } else {
        printf("Created UDP socket for sending\n");
    }
    /* Create UDP socket for receiving */
    recv_sock = socket(AF_INET, SOCK_DGRAM, protocol->p_proto);
    if (recv_sock == -1) {
        perror("recvSocket() error");
	exit(1);
    } else {
        printf("Created UDP socket for receiving\n");
    }

    /* init address members */

    /* my_addr */
    memset(&my_addr, 0, sizeof(my_addr));
    my_addr.sin_family = AF_INET;
    my_addr.sin_port = htons(port1);

    /* peer_addr */
    memset(&peer_addr, 0, sizeof(peer_addr));
    peer_addr.sin_family = AF_INET;

    memcpy(&peer_addr.sin_addr.s_addr, server->h_addr, server->h_length);
    peer_addr.sin_port = htons(port2);

    peer_addr_size = sizeof(peer_addr);

    /* Set socket to non-blocking mode */
    flags = fcntl(recv_sock, F_GETFL, 0);
    if (flags == -1) {
        perror("fcntl");
	exit(1);
    }
    

    flags |= O_NONBLOCK;
    if (fcntl(recv_sock, F_SETFL, flags) == -1) {
        perror("fcntl");
	exit(1);
    }

    /* Bind socket to receiver */
    if (bind(recv_sock, (struct sockaddr *)&my_addr, sizeof(my_addr)) == -1) {
        perror("bind() error");
	exit(1);
    }
}

int mainp(int argc, char *argv[]) {

    int tServer, tKeyboard, tReceive, 
	tScreen, tTransmit;
    int port1, port2;
    char *hostname;
    RttSchAttr attrs;

    if (argc < 3) {
        printf("Usage: %s port1 port2\n", argv[0]);
        return -1;
    }

    if (atoi(argv[1]) < 30001 || atoi(argv[1]) > 40000) {
	printf("Usage: Invalid source port number\n");
        return -1;
    }

    if (atoi(argv[3]) < 30001 || atoi(argv[3]) > 40000) {
        printf("Usage: Invalid destination port number\n");
        return -1;
    }

    port1 = atoi(argv[1]);
    port2 = atoi(argv[3]);
    hostname = argv[2];

    init(port1, port2, hostname);

    attrs.startingtime = RTTZEROTIME;
    attrs.priority = RTTHIGH;
    attrs.deadline = RTTNODEADLINE;


    tServer = RttCreate(&serverThread, (void (*)())Server, STACK_SIZE, 
		    "Server", (void *)NULL, attrs, RTTUSR);

    if (tServer == RTTFAILED) {
        perror("RttCreate");
    }

    tKeyboard = RttCreate(&keyboardThread, (void (*)())keyboardInput, 
		    STACK_SIZE, "Keyboard", (void *)NULL, attrs, RTTUSR);

    if (tKeyboard == RTTFAILED) {
        perror("RttCreate");
    }

    tReceive = RttCreate(&receiveThread, (void (*)())udpReceiving, STACK_SIZE, 
		    "Receiving", (void *)NULL, attrs, RTTUSR);
    if (tReceive == RTTFAILED) {
        perror("RttCreate");
    }

    tScreen = RttCreate(&screenThread, (void (*)())screenPrinting, 
		    STACK_SIZE, "Screen", (void *)NULL, attrs, RTTUSR);

    if (tScreen == RTTFAILED) {
        perror("RttCreate");
    }

    tTransmit = RttCreate(&transmitThread, (void (*)())udpTransmitting, 
		    STACK_SIZE, "Transmit", (void *)NULL, attrs, RTTUSR);

    if (tTransmit == RTTFAILED) {
        perror("RttCreate");
    }
    printf("All Processes Created.\n");

    return 0;
}

