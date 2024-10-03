/* Dami Adetula ola746 11279065 */

#include <stdio.h>
#include <stdlib.h>
#include <barbershop.h>
#include <os.h>
#include <synch.h>

extern void start(int numChairs, int numCustomers);

int mainp(int argc, char *argv[]) {
    if (argc != 3) {
        printf("Usage: %s <number_of_chairs> 
	<number_of_customers>\n", argv[0]);
        return 1;
    }

    int numChairs = atoi(argv[1]); 
    int numCustomers = atoi(argv[2]);

    if (numChairs <= 0 || numCustomers <= 0) {
        printf("Error: Both number_of_chairs and number_of_customers
		       	must be greater than 0.\n");
        return 1;
    }

    /* Call the barbershop simulation defined in Lab3.c */
    printf("Starting barbershop simulation with %d chairs and %d customers.\n",
		    numChairs, numCustomers);
    start(numChairs, numCustomers);

    return 0;
}
