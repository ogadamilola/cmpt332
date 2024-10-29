/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#ifndef DINING_PHILOSOPHER_MONITOR_H
#define DINING_PHILOSOPHER_MONITOR_H

typedef enum { THINKING, HUNGRY, EATING } State;
extern State state[5];

void Initialize(void);
void GetForks(int philosopher);
void PutForks(int philosopher);
void Test(int i);

#endif
