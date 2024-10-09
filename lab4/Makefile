#Zach Sousa
#ZSS473
#11302839

.PHONY: all clean

CPPFLAGS = -I. -I/student/cmpt332/rtt/include -I/usr/include/tirpc
LLFLAGS = -L. -L/student/cmpt332/rtt/lib/Linuxx86_64/ -lRtt -lRttUtils \
 -ltirpc -llist
CFLAGS = -g -std=gnu90 -Wall -Wextra -pedantic $(CPPFLAGS)

reader_writer: reader-writer.o reader-writer-monitor.o monitor.o list.h
	gcc $(CFLAGS) reader-writer.o reader-writer-monitor.o monitor.o -o \
 reader_writer $(LLFLAGS)

reader-writer.o: reader-writer.c monitor.h list.h
	gcc $(CFLAGS) -c reader-writer.c

reader-writer-monitor.o: reader-writer-monitor.c monitor.h list.h
	gcc $(CFLAGS) -c reader-writer-monitor.c

monitor.o: monitor.c monitor.h list.h
	gcc $(CFLAGS) -c monitor.c

clean:
	rm -f monitor reader_writer reader-writer.o reader-writer-monitor.o \
 monitor.o
