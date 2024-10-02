.PHONY: all clean

CC = gcc
CFLAGS = -g -pthread -std=gnu90 -Wall -pedantic
PTHREAD = /student/cmpt332/pthreads

all: Lab3.synchproblem

Lab3.synchproblem: Lab3.synchproblem.o
	$(CC) $(CFLAGS) Lab3.synchproblem.o -o Lab3.synchproblem

Lab3.synchproblem.o: Lab3.synchproblem.c
	$(CC) $(CFLAGS) $(CPPFLAGS) -o Lab3.synchproblem.o Lab3.synchproblem.c -c -I. -I$(PTHREAD)

clean:
	rm -f Lab3.synchproblem
