#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "syscall.h"

/* CMPT 332 GROUP 70 Change, Fall 2024 */
#include "utils.h"
extern uint64 getNumFreePages(void);

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  exit(n);
  return 0;  /* not reached */
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return fork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return wait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int n;

  argint(0, &n);
  addr = myproc()->sz;
  if(growproc(n) < 0)
    return -1;
  return addr;
}

uint64
sys_sleep(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  if(n < 0)
    n = 0;
  acquire(&tickslock);
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kill(pid);
}

/* return how many clock tick interrupts have occurred */
/* since start. */
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

uint64 sys_trace(void){
    int mask;
    if(argint(0, &mask) < 0){
    	return -1;
    }
    myproc()->trace_mask = mask;
    return 0;
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_acquire_lock(void) {
    acquire_lock();
    return 0;
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_release_lock(void) {
    release_lock();
    return 0;
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_cleanup_run_queue(void) {
    cleanup_run_queue();
    return 0;
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_getNumFreePages(void)
{
  return getNumFreePages();
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
int sys_symlink(void)
{
  char target[MAXPATH], path[MAXPATH];
  if (argstr(0, target, MAXPATH) < 0 || argstr(1, path, MAXPATH) < 0)
    return -1;

  printf("symlink(target: %s, path: %s)\n", target, path);
  return 0;
}
