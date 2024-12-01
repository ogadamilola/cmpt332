/*
Zach Sousa
Zss473
11302839
 */
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <errno.h>


void consumer() {
    int fd;
    char buffer[128];
    ssize_t bytes_read;

    fd = open("/dev/vfifo1", O_RDONLY);
    if (fd < 0) {
        perror("Consumer: failed to open /dev/vfifo1");
        exit(1);
    }

    while (1) {
        bytes_read = read(fd, buffer, sizeof(buffer) - 1);
        if (bytes_read < 0) {
            perror("Consumer: read fail");
            close(fd);
            exit(1);
        } else if (bytes_read == 0) {
            printf("Consumer: end of file reached\n");
            break;
        }

        buffer[bytes_read] = '\0';
        printf("Consumer: read '%s' (%lu bytes)\n", buffer, bytes_read);
    }

    close(fd);
    printf("Consumer: finished\n");
}

void producer() {
    int fd;
    ssize_t written;
    int i;

    const char *messageList[] = {"producer test 1\n",
      "producer test 2\n", "producer test 3\n"};

    fd = open("/dev/vfifo0", O_WRONLY);
    if (fd < 0) {
        perror("Producer: failed to open /dev/vfifo0");
        exit(1);
    }

    for (i = 0; i < 3; i++) {
        written = write(fd, messageList[i], strlen(messageList[i]));
        if (written < 0) {
            perror("Producer: write failed");
            close(fd);
            exit(1);
        }
        printf("Producer: wrote '%s' (%lu bytes)\n", messageList[i], written);
        sleep(1);
    }

    close(fd);
    printf("Producer: finished\n");
}

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s (producer | consumer)\n", argv[0]);
        return 1;
    }

    if (strcmp(argv[1], "producer") == 0) {
        producer();
    } else if (strcmp(argv[1], "consumer") == 0) {
        consumer();
    } else {
        fprintf(stderr, "Invalid argument.\n");
        return 1;
    }
    return 0;
}
