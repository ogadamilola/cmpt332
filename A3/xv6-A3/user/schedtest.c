/* Dami Adetula ola746 11279065
 * Zach Sousa zss473 11302839
 */

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"


/* Random number generator */
unsigned int next = 1;
int rand(void) {
  next = next * 1103515245 + 12345;
  return (unsigned int)(next / 65536) % 32768;
}

void srand(unsigned int seed) {
  next = seed;
}

int Square(int N) {
  if (N == 0) {
    return 0;
  }
  return Square(N - 1) + N + N - 1;
}

void compute_and_sleep(int process_id, int max_sleep_time, int max_square_calls) {
  /* Generate random sleep time and number of square calls */
  int sleep_time = rand() % max_sleep_time + 1;
  int num_squares = rand() % max_square_calls + 1;

  sleep(sleep_time * 100);

   for (int i = 0; i < num_squares; i++) {
    int result = Square(10);
    acquire_lock();
    printf("Process %d: Square(10) = %d\n", process_id, result);
    release_lock();
  }


  acquire_lock();
  printf("Process %d: Sleeping for %d seconds.\n", process_id, sleep_time);
  release_lock();

  acquire_lock();
  printf("Process %d: Finished computation.\n", process_id);
  release_lock();
}

int main(int argc, char *argv[]) {
  int num_processes = 3;
  int max_sleep_time = 5;
  int max_square_calls = 10;

  srand(getpid() + uptime());  /* Seed the random number generator */

  printf("Starting scheduler test...\n");

  for (int i = 0; i < num_processes; i++) {
    int pid = fork();
    if (pid < 0) {
      printf("Fork failed\n");
      exit(1);
    } else if (pid == 0) {
      /* Child process */
      compute_and_sleep(getpid(), max_sleep_time, max_square_calls);
      exit(0);
    }
  }

  for (int i = 0; i < num_processes; i++) {
    wait(0);
  }

  printf("Scheduler test completed.\n");
  cleanup_run_queue();

  exit(0);
}

