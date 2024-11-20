/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#ifndef UTILS_H
#define UTILS_H

#include "kernel/types.h"


/* SIMPLE MUTEX MECHANISM */
/* Using this to solve concurrency issues in printf */

void cleanup_run_queue();

void acquire_lock();
void release_lock();
void reset_lock();
void get_num_free_pages();


#endif 

