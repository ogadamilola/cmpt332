.PHONY: all clean

CPPFLAGS = -Wall -Wextra -pedantic -std=gnu90 -lm -g -c \
    -I. -I/student/cmpt332/rtt/include -I/usr/include/tirpc
LLFLAGS = -L. -L/student/cmpt332/rtt/lib/Linuxx86_64/ -lRtt -lRttUtils \
    -ltirpc -llist
CFLAGS = -g -std=gnu90 -Wall -Wextra -pedantic

all: reader-writer

reader-writer: reader-writer.o reader-writer-monitor.o monitor.o
	gcc $(CFLAGS) -o reader-writer reader-writer.o reader-writer-monitor.o monitor.o $(LLFLAGS)

reader-writer.o: reader-writer.c monitor.h list.h
	gcc $(CPPFLAGS) -c reader-writer.c

reader-writer-monitor.o: reader-writer-monitor.c monitor.h list.h
	gcc $(CPPFLAGS) -c reader-writer-monitor.c

monitor.o: monitor.c monitor.h list.h
	gcc $(CPPFLAGS) -c monitor.c

clean:
	rm -f reader-writer reader-writer.o reader-writer-monitor.o monitor.o
