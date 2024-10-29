#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

/* Possible states of a thread: */
#define FREE        0x0
#define RUNNING     0x1
#define RUNNABLE    0x2

#define STACK_SIZE  8192
#define MAX_THREAD  4
#define MAX_MUTEXES 10


struct thread {
  char       stack[STACK_SIZE]; /* the thread's stack */
  int        state;             /* FREE, RUNNING, RUNNABLE */
  uint64     sp;                /* stack pointer for context switch */
  uint64     ra;                /* return address for context switch */
};

typedef struct {
    int locked;          // 0 = unlocked, 1 = locked
    struct thread *owner; // Pointer to the owning thread (if any)
} mutex_t;

mutex_t all_mutexes[MAX_MUTEXES];
struct thread all_thread[MAX_THREAD];
struct thread *current_thread;
extern void thread_switch(uint64, uint64);

/* CMPT 332 GROUP 70 Change, Fall 2024 */
int started_mutex;
int counter_mutex;
              
void 
thread_init(void)
{
  // main() is thread 0, which will make the first invocation to
  // thread_schedule().  it needs a stack so that the first thread_switch() can
  // save thread 0's state.  thread_schedule() won't run the main thread ever
  // again, because its state is set to RUNNING, and thread_schedule() selects
  // a RUNNABLE thread.
  current_thread = &all_thread[0];
  current_thread->state = RUNNING;
}

void 
thread_schedule(void)
{
  struct thread *t, *next_thread;

  /* Find another runnable thread. */
  next_thread = 0;
  t = current_thread + 1;
  for(int i = 0; i < MAX_THREAD; i++){
    if(t >= all_thread + MAX_THREAD)
      t = all_thread;
    if(t->state == RUNNABLE) {
      next_thread = t;
      break;
    }
    t = t + 1;
  }

  if (next_thread == 0) {
    printf("thread_schedule: no runnable threads\n");
    exit(-1);
  }

  if (current_thread != next_thread) {         /* switch threads?  */
    struct thread *old_thread = current_thread;
    next_thread->state = RUNNING;
    /* CMPT 332 GROUP 70 Change, Fall 2024 */
    current_thread = next_thread;
    /* YOUR CODE HERE
     * Invoke thread_switch to switch from t to next_thread:
     * thread_switch(??, ??);
     */

    /* CMPT 332 GROUP 70 Change, Fall 2024 */
    thread_switch((uint64)&t->sp, (uint64)&next_thread->sp);
    old_thread->state = RUNNABLE;

  } else
    next_thread = 0;
}

void 
thread_create(void (*func)())
{
  struct thread *t;

  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
    if (t->state == FREE) break;
  }
  t->state = RUNNABLE;
  // YOUR CODE HERE
  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  uint64 stack_ptr = (uint64)(t->stack + STACK_SIZE);
  stack_ptr -= stack_ptr % 16;
  *(uint64 *)stack_ptr = (uint64)func;

  /*  Initialize the thread's registers, including the stack pointer (sp) and 
   *  return address (ra) */
  t->sp = stack_ptr;
  t->ra = (uint64)func;
  t->state = RUNNABLE;
}

void 
thread_yield(void)
{
  current_thread->state = RUNNABLE;
  thread_schedule();
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
int mtx_create(int locked) {
    for (int i = 0; i < MAX_MUTEXES; i++) {
        if (all_mutexes[i].owner == 0) {  /* Check if the mutex is available */
            all_mutexes[i].locked = locked;
            all_mutexes[i].owner = 0;     /* No thread owns the lock initially */
            return i;                     /* Mutex ID is the index */
        }
    }
    return -1;  /* Return -1 if no available mutexes */
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void mtx_lock(int mutex_id) {
    if (mutex_id < 0 || mutex_id >= MAX_MUTEXES) return; /* Invalid mutex ID */

    mutex_t *mutex = &all_mutexes[mutex_id];
    while (__sync_lock_test_and_set(&mutex->locked, 1)) {
        thread_yield();  /* Yield until the mutex is unlocked */
    }
    mutex->owner = current_thread;  /* Set current thread as the owner */
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void mtx_unlock(int mutex_id) {
    if (mutex_id < 0 || mutex_id >= MAX_MUTEXES) return; /* Invalid mutex ID */

    mutex_t *mutex = &all_mutexes[mutex_id];
    if (mutex->owner == current_thread) {  /* Ensure the current thread holds the lock */
        mutex->owner = 0;                  /* Release ownership */
        __sync_lock_release(&mutex->locked); /* Unlock the mutex */
    }
}

volatile int a_started, b_started, c_started;
volatile int a_n, b_n, c_n;

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void 
thread_a(void)
{
  int i;
  printf("thread_a started\n");
  mtx_lock(started_mutex);
  a_started = 1;
  mtx_unlock(started_mutex);
  while(b_started == 0 || c_started == 0)
    thread_yield();
  
  for (i = 0; i < 100; i++) {
    mtx_lock(counter_mutex);
    printf("thread_a %d\n", i);
    a_n += 1;
    mtx_unlock(counter_mutex);
    thread_yield();
  }
  printf("thread_a: exit after %d\n", a_n);

  current_thread->state = FREE;
  thread_schedule();
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void 
thread_b(void)
{
  int i;
  printf("thread_b started\n");
  mtx_lock(started_mutex);
  b_started = 1;
  mtx_unlock(started_mutex);
  while(a_started == 0 || c_started == 0)
    thread_yield();
  
  for (i = 0; i < 100; i++) {
    mtx_lock(started_mutex);
    printf("thread_b %d\n", i);
    b_n += 1;
    mtx_unlock(counter_mutex);
    thread_yield();
  }
  printf("thread_b: exit after %d\n", b_n);

  current_thread->state = FREE;
  thread_schedule();
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void 
thread_c(void)
{
  int i;
  printf("thread_c started\n");
  mtx_lock(started_mutex);
  c_started = 1;
  mtx_unlock(started_mutex);
  while(a_started == 0 || b_started == 0)
    thread_yield();
  
  for (i = 0; i < 100; i++) {
    mtx_lock(started_mutex);
    printf("thread_c %d\n", i);
    c_n += 1;
    mtx_unlock(started_mutex);
    thread_yield();
  }
  printf("thread_c: exit after %d\n", c_n);

  current_thread->state = FREE;
  thread_schedule();
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
int 
main(int argc, char *argv[]) 
{
  started_mutex = mtx_create(0);
  counter_mutex = mtx_create(0);
  a_started = b_started = c_started = 0;
  a_n = b_n = c_n = 0;
  thread_init();
  thread_create(thread_a);
  thread_create(thread_b);
  thread_create(thread_c);
  thread_schedule();
  exit(0);
}

