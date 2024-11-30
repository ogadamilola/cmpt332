# Dami Adetula ola746 11279065 Lab 9

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90

# Kernel module
obj-m += pipe-driver.o

# Test program
TEST_PROGRAM = driver-PC

all:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) modules

# Compile the test program
$(TEST_PROGRAM): $(TEST_PROGRAM).c
	$(CC) $(CFLAGS) -o $(TEST_PROGRAM) $(TEST_PROGRAM).c

clean:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) clean
	rm -f $(TEST_PROGRAM)
