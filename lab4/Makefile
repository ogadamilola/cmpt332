.PHONY: all clean

CPPFLAGS = -I. -I/student/cmpt332/rtt/include -I/usr/include/tirpc
LLFLAGS = -L/student/cmpt332/rtt/lib/Linuxx86_64/ -lRtt -lRttUtils -ltirpc
CFLAGS = -g -std=gnu90 -Wall -pedantic $(CPPFLAGS)

monitor: reader-writer.o reader-writer-monitor.o monitor.o
	gcc $(CFLAGS) reader-writer.o reader-writer-monitor.o monitor.o -o monitor $(LLFLAGS)

reader-writer.o: reader-writer.c monitor.h
	gcc $(CFLAGS) -c reader-writer.c

reader-writer-monitor.o: reader-writer-monitor.c monitor.h
	gcc $(CFLAGS) -c reader-writer-monitor.c

monitor.o: monitor.c monitor.h
	gcc $(CFLAGS) -c monitor.c

clean:
	rm -f monitor reader-writer.o reader-writer-monitor.o monitor.o
