#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <errno.h>


void producer() {
    int fd;
    ssize_t written;
    int i;

    const char *messageList[] = {"testing producer 1\n",
      "testing producer 2\n", "testing producer 3\n",
      "testing producer 4\n\n"};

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
        fprintf(stderr, "Usage: %s [producer|consumer]\n", argv[0]);
        return 1;
    }

    if (strcmp(argv[1], "producer") == 0) {
        producer();
    } else {
        fprintf(stderr, "Invalid argument. Use 'producer' or 'consumer'.\n");
        return 1;
    }
    return 0;
}
