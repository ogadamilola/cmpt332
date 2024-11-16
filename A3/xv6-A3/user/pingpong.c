/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <unistd.h>
#include <sys/types.h>
#include <stdlib.h>

int main(void) {
	int p1[2], p2[2];
	pid_t childpid;
	char buf[1];
	

	if(pipe(p1) < 0 || pipe(p2)){
		printf("Error in creating pipes\n");
		exit(1);
	}

	childpid = fork();
	if(childpid < 0){
		printf("Error in fork\n");
		exit(1);
	}

	if(childpid == 0){ /*child process*/
		close(p1[1]);
		close(p2[0]);

		if(read(p1[0], buf, sizeof(buf)) < 0){
			printf("Error in reading from pipe\n");
			exit(1);
		}
		printf("%d: recieved ping\n", getpid());

		if(write(p2[1], buf, sizeof(buf)) < 0){
			printf("Error in writing to pipe\n");
			exit(1);
		}

		close(p1[0]);
		close(p2[1]);
		exit(0);
	}else{ /*parent process*/
		close(p1[0]);
		close(p2[1]);

		buf[0] = ' ';

		if(write(p1[1], buf, sizeof(buf)) < 0){
			printf("Error in writing to pipe\n");
			exit(1);
		}

		if(read(p2[0], buf, sizeof(buf)) < 0){
			printf("Error in reading from pipe\n");
			exit(1);
		}
		printf("%d: received pong\n", getpid());
	
		close(p1[1]);
		close(p2[0]);
		exit(0);
	}
}

