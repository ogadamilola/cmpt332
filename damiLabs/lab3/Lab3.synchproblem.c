/* Dami Adetula ola746 11279065 */

#include <standards.h>
#include <os.h>
#include <stdlib.h>
#include <stdio.h>
#include <synch.h>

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
        Sleep(2);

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

int mainp(int argc, char *argv[]) {
    int i;
    if (argc != 3) {
        printf("Usage: %s <number_of_chairs> <number_of_customers>\n", argv[0]);
        return 1;
    }

    maxChairs = atoi(argv[1]);
    int numCustomers = atoi(argv[2]);

    if (maxChairs <= 0 || numCustomers <= 0) {
        printf("Both number_of_chairs and number_of_customers must be greater than 0.\n");
        return 1;
    }

    /* Initialize semaphores */
    mutex = NewSem(1);
    customerReady = NewSem(0);
    barberReady = NewSem(0);
    leaveShop = NewSem(0);

    /* Create the barber process */
    Create(barber, 3072, "barber", NULL, NORM, USR);

    /* Create customer processes */
    for (i = 0; i < numCustomers; i++) {
        int *customer_id = malloc(sizeof(int));
        if (customer_id == NULL) {
            printf("Error allocating memory.\n");
            exit(1);
        }
        *customer_id = i + 1;
        Create(customer, 3072, "customer", (void*) customer_id, NORM, USR);
    }

    return 0;
}
