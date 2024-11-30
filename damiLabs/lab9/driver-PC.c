/* Dami Adetula ola746 11279065 Lab 9 */

#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <errno.h>

void run_producer() {
    /* Open the write-only FIFO device */
    int fd;
    ssize_t written; 
    int i;
    const char *messages[] = {"testing producer\n",
      "ugh\n", "does the pain and suffering ever end?", 
      "i keep seeing things that aren't there\n"};
      
    fd = open("/dev/vfifo0", O_WRONLY);
    if (fd < 0) {
        perror("Producer: Failed to open /dev/vfifo0");
        exit(1);
    }

    /* Messages to send */
    
    for (i = 0; i < 3; i++) {
        written = write(fd, messages[i], strlen(messages[i]));
        if (written < 0) {
            perror("Producer: Write failed");
            close(fd);
            exit(1);
        }
        printf("Producer: Wrote '%s' (%lu bytes)\n", messages[i], written);
        sleep(1);
    }

    close(fd);
    printf("Producer: Finished writing.\n");
}

void run_consumer() {
    /* Open the read-only FIFO device */
    int fd;
    char buffer[128];
    ssize_t bytes_read;

    fd = open("/dev/vfifo1", O_RDONLY);
    if (fd < 0) {
        perror("Consumer: Failed to open /dev/vfifo1");
        exit(1);
    }

    while (1) {
        /* Read from the FIFO device */
        bytes_read = read(fd, buffer, sizeof(buffer) - 1);
        if (bytes_read < 0) {
            perror("Consumer: Read failed");
            close(fd);
            exit(1);
        } else if (bytes_read == 0) {
            printf("Consumer: No more data (EOF).\n");
            break;
        }

        buffer[bytes_read] = '\0';
        printf("Consumer: Read '%s' (%lu bytes)\n", buffer, bytes_read);
    }

    close(fd);
    printf("Consumer: Finished reading.\n");
}

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s [producer|consumer]\n", argv[0]);
        return 1;
    }

    if (strcmp(argv[1], "producer") == 0) {
        run_producer();
    } else if (strcmp(argv[1], "consumer") == 0) {
        run_consumer();
    } else {
        fprintf(stderr, "Invalid argument. Use 'producer' or 'consumer'.\n");
        return 1;
    }
    return 0;
}
