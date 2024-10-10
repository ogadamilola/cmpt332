/* Dami Adetula ola746 11279065
Zach Sousa zss473 11302839 */

#ifndef READER_WRITER_MONITOR_H
#define READER_WRITER_MONITOR_H

PROCESS reader(void *arg);
PROCESS writer(void *arg);

void Initialize(void);
void StartRead();
void StopRead();
void StartWrite();
void StopWrite();

#endif
