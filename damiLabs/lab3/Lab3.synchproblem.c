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
