/* Dami Adetula ola746 11279065 */

#include <standards.h>
#include <os.h>
#include <stdlib.h>
#include <stdio.h>
#include <synch.h>
#define STACK_SIZE (2 << 22)

int waiting = 0;
int customers = 0;
int maxChairs;
int mutex;
int customerReady;
int barberReady;
int leaveShop;

void barber() {
    while (1) {
        /* Barber waits for a customer */
        P(customerReady);
        P(mutex);
        waiting -= 1;
        customers += 1;
        V(barberReady);
        V(mutex);

        /* Cut hair */
        printf("Barber is cutting hair.\n");
        Sleep(3 * 100);

        /* Haircut finished */
        printf("Barber finished haircut.\n");
        V(leaveShop);
        customers -= 1;
    }
}

void customer(int id) {
    P(mutex);  
    if (waiting < maxChairs) {
        waiting += 1;
        printf("Customer %d is waiting.\n", id);
        V(customerReady);
        V(mutex);

        P(barberReady);
        printf("Customer %d is getting a haircut.\n", id);

        /* Get haircut */
        P(leaveShop);
 	printf("Customer %d leaves the shop.\n", id);
    } else {
        V(mutex);
        printf("Customer %d leaves as no chairs are available.\n", id);
    }
}

void start(int numChairs, int numCustomers) {
    int i; 
    maxChairs = numChairs;
    

    /* Initialize semaphores */
    mutex = NewSem(1);
    customerReady = NewSem(0);
    barberReady = NewSem(0);
    leaveShop = NewSem(0);

    /* Create the barber process */
    Create(barber, STACK_SIZE, "barber", NULL, NORM, USR);

    /* Create customer processes */
    for (i = 0; i < numCustomers; i++) {
        int *customer_id = malloc(sizeof(int));
        if (customer_id == NULL) {
            printf("Error allocating memory.\n");
            exit(1);
        }
        *customer_id = i + 1;
        Create(customer, STACK_SIZE, "customer", (void*) customer_id,
		       	NORM, USR);
    }
}
