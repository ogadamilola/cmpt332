.PHONY: all clean

CC = gcc
CPPFLAGS = -I. -I/student/cmpt332/pthreads
LLFLAG = /student/cmpt332/pthreads/lib/Linuxx86_64/
CFLAGS = -g -pthread -std=gnu90 -Wall -pedantic

all: Lab3.synchproblem

Lab3.synchproblem: Lab3.synchproblem.o
	$(CC) $(CFLAGS) Lab3.synchproblem.o -o Lab3.synchproblem -L$(LLFLAG) -lpthreads

Lab3.synchproblem.o: Lab3.synchproblem.c
	$(CC) $(CFLAGS) $(CPPFLAGS) -o Lab3.synchproblem.o Lab3.synchproblem.c -c -I.

clean:
	rm -f Lab3.synchproblem
