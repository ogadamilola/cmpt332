/* Dami Adetula ola746 11279065 
 * Zach Sousa zss473 11302839
 */

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"


int Square(int N) {
  if (N == 0) { 
    return 0;
  }
  return Square(N - 1) + N + N - 1;
}

void compute_and_sleep(int sleep_time, int num_squares) {
  for (int i = 0; i < num_squares; i++) {
    int result = Square(100);
    printf("Process %d: Square(100) = %d\n", getpid(), result);
  }
  printf("Process %d will now sleep for %d seconds.\n", getpid(), sleep_time);
  sleep(sleep_time * 100);
}

int main(int argc, char *argv[]) {
  int num_processes = 5;
  int num_squares = 5;

  printf("Starting scheduler test...\n");

  for (int i = 0; i < num_processes; i++) {
    int pid = fork();
    if (pid < 0) {
      printf("Fork failed\n");
      exit(1);
    } else if (pid == 0) {
      /* Child process */
      /* Sleep time increases with process number */
      int sleep_time = i + 1;
      compute_and_sleep(sleep_time, num_squares);
      exit(0);
    }
  }

  for (int i = 0; i < num_processes; i++) {
    wait(0);
  }

  printf("Scheduler test completed.\n");
  exit(0);
}

