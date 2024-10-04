#Zach Sousa
#Zss473
#11302839

#Keven Kelly
#klk808
#11243173

.PHONY: all clean

CC = gcc
CPPFLAGS = -I. -I/student/cmpt332/pthreads
LLFLAG = /student/cmpt332/pthreads/lib/Linuxx86_64/
CFLAGS = -g -pthread -std=gnu90 -Wall -pedantic

all: Lab3.executable

Lab3.executable: Lab3.synchproblem.o Lab3.testsynchproblem.o
	$(CC) $(CFLAGS) Lab3.synchproblem.o Lab3.testsynchproblem.o -o Lab3.executable -L$(LLFLAG) -lpthreads

Lab3.synchproblem.o: Lab3.synchproblem.c lab3.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -o Lab3.synchproblem.o Lab3.synchproblem.c -c

Lab3.testsynchproblem.o: Lab3.testsynchproblem.c lab3.h
	$(CC) $(CFLAGS) $(CPPFLAGS) -o Lab3.testsynchproblem.o Lab3.testsynchproblem.c -c

clean:
	rm -f Lab3.executable Lab3.synchproblem.o Lab3.testsynchproblem.o
