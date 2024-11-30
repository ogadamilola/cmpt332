# Dami Adetula ola746 11279065 Lab 9

CC = gcc
CFLAGS = -Wall -Wextra -pedantic -std=gnu90

# Kernel module
obj-m += pipe-driver.o

all:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) modules
	make driver-PC

# driver-PC
driver-PC: driver-PC.c
	$(CC) $(CFLAGS) -o driver-PC driver-PC.c

clean:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) clean
	rm -f driver-PC
