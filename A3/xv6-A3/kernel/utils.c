/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

/* SIMPLE MUTEX MECHANISM */
/* DIDNT FINISH IN A2 SO USING THIS HERE 
 * TO SLOVE CONCURRENCY ISSUES IN PRINTF */

#include "kernel/types.h"
static int lock = 0;

void acquire_lock() {
    while (__sync_lock_test_and_set(&lock, 1)) {
        /* Busy-wait until the lock is released */
    }
}

void release_lock() {
    __sync_lock_release(&lock);
}

void reset_lock() {
    lock = 0;
}


