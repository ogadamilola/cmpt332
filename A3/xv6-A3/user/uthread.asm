
user/_uthread:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <thread_init>:
int started_mutex;
int counter_mutex;
              
void 
thread_init(void)
{
   0:	1141                	addi	sp,sp,-16
   2:	e422                	sd	s0,8(sp)
   4:	0800                	addi	s0,sp,16
  // main() is thread 0, which will make the first invocation to
  // thread_schedule().  it needs a stack so that the first thread_switch() can
  // save thread 0's state.  thread_schedule() won't run the main thread ever
  // again, because its state is set to RUNNING, and thread_schedule() selects
  // a RUNNABLE thread.
  current_thread = &all_thread[0];
   6:	00001797          	auipc	a5,0x1
   a:	4a278793          	addi	a5,a5,1186 # 14a8 <all_thread>
   e:	82f1b223          	sd	a5,-2012(gp) # 13f8 <current_thread>
  current_thread->state = RUNNING;
  12:	4785                	li	a5,1
  14:	00003717          	auipc	a4,0x3
  18:	48f72a23          	sw	a5,1172(a4) # 34a8 <__global_pointer$+0x18d4>
}
  1c:	6422                	ld	s0,8(sp)
  1e:	0141                	addi	sp,sp,16
  20:	8082                	ret

0000000000000022 <thread_schedule>:

void 
thread_schedule(void)
{
  22:	1101                	addi	sp,sp,-32
  24:	ec06                	sd	ra,24(sp)
  26:	e822                	sd	s0,16(sp)
  28:	e426                	sd	s1,8(sp)
  2a:	e04a                	sd	s2,0(sp)
  2c:	1000                	addi	s0,sp,32
  struct thread *t, *next_thread;

  /* Find another runnable thread. */
  next_thread = 0;
  t = current_thread + 1;
  2e:	8241b483          	ld	s1,-2012(gp) # 13f8 <current_thread>
  32:	6589                	lui	a1,0x2
  34:	05e1                	addi	a1,a1,24 # 2018 <__global_pointer$+0x444>
  36:	95a6                	add	a1,a1,s1
  38:	4791                	li	a5,4
  for(int i = 0; i < MAX_THREAD; i++){
    if(t >= all_thread + MAX_THREAD)
  3a:	00009817          	auipc	a6,0x9
  3e:	4ce80813          	addi	a6,a6,1230 # 9508 <base>
      t = all_thread;
    if(t->state == RUNNABLE) {
  42:	6509                	lui	a0,0x2
  44:	4609                	li	a2,2
      next_thread = t;
      break;
    }
    t = t + 1;
  46:	6689                	lui	a3,0x2
  48:	06e1                	addi	a3,a3,24 # 2018 <__global_pointer$+0x444>
  4a:	a809                	j	5c <thread_schedule+0x3a>
    if(t->state == RUNNABLE) {
  4c:	00a58733          	add	a4,a1,a0
  50:	4318                	lw	a4,0(a4)
  52:	02c70563          	beq	a4,a2,7c <thread_schedule+0x5a>
    t = t + 1;
  56:	95b6                	add	a1,a1,a3
  for(int i = 0; i < MAX_THREAD; i++){
  58:	37fd                	addiw	a5,a5,-1
  5a:	cb81                	beqz	a5,6a <thread_schedule+0x48>
    if(t >= all_thread + MAX_THREAD)
  5c:	ff05e8e3          	bltu	a1,a6,4c <thread_schedule+0x2a>
      t = all_thread;
  60:	00001597          	auipc	a1,0x1
  64:	44858593          	addi	a1,a1,1096 # 14a8 <all_thread>
  68:	b7d5                	j	4c <thread_schedule+0x2a>
  }

  if (next_thread == 0) {
    printf("thread_schedule: no runnable threads\n");
  6a:	00001517          	auipc	a0,0x1
  6e:	c9650513          	addi	a0,a0,-874 # d00 <malloc+0xe8>
  72:	2fb000ef          	jal	b6c <printf>
    exit(-1);
  76:	557d                	li	a0,-1
  78:	6bc000ef          	jal	734 <exit>
  }

  if (current_thread != next_thread) {         /* switch threads?  */
  7c:	02b48463          	beq	s1,a1,a4 <thread_schedule+0x82>
    struct thread *old_thread = current_thread;
    next_thread->state = RUNNING;
  80:	6909                	lui	s2,0x2
  82:	012587b3          	add	a5,a1,s2
  86:	4705                	li	a4,1
  88:	c398                	sw	a4,0(a5)
    /* CMPT 332 GROUP 70 Change, Fall 2024 */
    current_thread = next_thread;
  8a:	82b1b223          	sd	a1,-2012(gp) # 13f8 <current_thread>
     * Invoke thread_switch to switch from t to next_thread:
     * thread_switch(??, ??);
     */

    /* CMPT 332 GROUP 70 Change, Fall 2024 */
    thread_switch((uint64)&t->sp, (uint64)&next_thread->sp);
  8e:	6789                	lui	a5,0x2
  90:	07a1                	addi	a5,a5,8 # 2008 <__global_pointer$+0x434>
  92:	00f58533          	add	a0,a1,a5
  96:	85aa                	mv	a1,a0
  98:	410000ef          	jal	4a8 <thread_switch>
    old_thread->state = RUNNABLE;
  9c:	9926                	add	s2,s2,s1
  9e:	4789                	li	a5,2
  a0:	00f92023          	sw	a5,0(s2) # 2000 <__global_pointer$+0x42c>

  } else
    next_thread = 0;
}
  a4:	60e2                	ld	ra,24(sp)
  a6:	6442                	ld	s0,16(sp)
  a8:	64a2                	ld	s1,8(sp)
  aa:	6902                	ld	s2,0(sp)
  ac:	6105                	addi	sp,sp,32
  ae:	8082                	ret

00000000000000b0 <thread_create>:

void 
thread_create(void (*func)())
{
  b0:	1141                	addi	sp,sp,-16
  b2:	e422                	sd	s0,8(sp)
  b4:	0800                	addi	s0,sp,16
  struct thread *t;

  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  b6:	00001797          	auipc	a5,0x1
  ba:	3f278793          	addi	a5,a5,1010 # 14a8 <all_thread>
    if (t->state == FREE) break;
  be:	6609                	lui	a2,0x2
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  c0:	6689                	lui	a3,0x2
  c2:	06e1                	addi	a3,a3,24 # 2018 <__global_pointer$+0x444>
  c4:	00009597          	auipc	a1,0x9
  c8:	44458593          	addi	a1,a1,1092 # 9508 <base>
    if (t->state == FREE) break;
  cc:	00c78733          	add	a4,a5,a2
  d0:	4318                	lw	a4,0(a4)
  d2:	c701                	beqz	a4,da <thread_create+0x2a>
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  d4:	97b6                	add	a5,a5,a3
  d6:	feb79be3          	bne	a5,a1,cc <thread_create+0x1c>
  }
  t->state = RUNNABLE;
  // YOUR CODE HERE
  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  uint64 stack_ptr = (uint64)(t->stack + STACK_SIZE);
  da:	6709                	lui	a4,0x2
  dc:	97ba                	add	a5,a5,a4
  stack_ptr -= stack_ptr % 16;
  de:	ff07f713          	andi	a4,a5,-16
  *(uint64 *)stack_ptr = (uint64)func;
  e2:	e308                	sd	a0,0(a4)

  /*  Initialize the thread's registers, including the stack pointer (sp) and 
   *  return address (ra) */
  t->sp = stack_ptr;
  e4:	e798                	sd	a4,8(a5)
  t->ra = (uint64)func;
  e6:	eb88                	sd	a0,16(a5)
  t->state = RUNNABLE;
  e8:	4709                	li	a4,2
  ea:	c398                	sw	a4,0(a5)
}
  ec:	6422                	ld	s0,8(sp)
  ee:	0141                	addi	sp,sp,16
  f0:	8082                	ret

00000000000000f2 <thread_yield>:

void 
thread_yield(void)
{
  f2:	1141                	addi	sp,sp,-16
  f4:	e406                	sd	ra,8(sp)
  f6:	e022                	sd	s0,0(sp)
  f8:	0800                	addi	s0,sp,16
  current_thread->state = RUNNABLE;
  fa:	8241b783          	ld	a5,-2012(gp) # 13f8 <current_thread>
  fe:	6709                	lui	a4,0x2
 100:	97ba                	add	a5,a5,a4
 102:	4709                	li	a4,2
 104:	c398                	sw	a4,0(a5)
  thread_schedule();
 106:	f1dff0ef          	jal	22 <thread_schedule>
}
 10a:	60a2                	ld	ra,8(sp)
 10c:	6402                	ld	s0,0(sp)
 10e:	0141                	addi	sp,sp,16
 110:	8082                	ret

0000000000000112 <mtx_create>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
int mtx_create(int locked) {
 112:	1141                	addi	sp,sp,-16
 114:	e422                	sd	s0,8(sp)
 116:	0800                	addi	s0,sp,16
 118:	862a                	mv	a2,a0
    for (int i = 0; i < MAX_MUTEXES; i++) {
 11a:	83c18793          	addi	a5,gp,-1988 # 1410 <all_mutexes+0x8>
 11e:	4501                	li	a0,0
 120:	46a9                	li	a3,10
        if (all_mutexes[i].owner == 0) {  /* Check if the mutex is available */
 122:	6398                	ld	a4,0(a5)
 124:	cb09                	beqz	a4,136 <mtx_create+0x24>
    for (int i = 0; i < MAX_MUTEXES; i++) {
 126:	2505                	addiw	a0,a0,1
 128:	07c1                	addi	a5,a5,16
 12a:	fed51ce3          	bne	a0,a3,122 <mtx_create+0x10>
            all_mutexes[i].locked = locked;
            all_mutexes[i].owner = 0;     /* No thread owns the lock initially */
            return i;                     /* Mutex ID is the index */
        }
    }
    return -1;  /* Return -1 if no available mutexes */
 12e:	557d                	li	a0,-1
}
 130:	6422                	ld	s0,8(sp)
 132:	0141                	addi	sp,sp,16
 134:	8082                	ret
            all_mutexes[i].locked = locked;
 136:	00451713          	slli	a4,a0,0x4
 13a:	83418793          	addi	a5,gp,-1996 # 1408 <all_mutexes>
 13e:	97ba                	add	a5,a5,a4
 140:	c390                	sw	a2,0(a5)
            all_mutexes[i].owner = 0;     /* No thread owns the lock initially */
 142:	0007b423          	sd	zero,8(a5)
            return i;                     /* Mutex ID is the index */
 146:	b7ed                	j	130 <mtx_create+0x1e>

0000000000000148 <mtx_lock>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void mtx_lock(int mutex_id) {
    if (mutex_id < 0 || mutex_id >= MAX_MUTEXES) return; /* Invalid mutex ID */
 148:	47a5                	li	a5,9
 14a:	04a7e663          	bltu	a5,a0,196 <mtx_lock+0x4e>
void mtx_lock(int mutex_id) {
 14e:	7179                	addi	sp,sp,-48
 150:	f406                	sd	ra,40(sp)
 152:	f022                	sd	s0,32(sp)
 154:	ec26                	sd	s1,24(sp)
 156:	e84a                	sd	s2,16(sp)
 158:	e44e                	sd	s3,8(sp)
 15a:	1800                	addi	s0,sp,48
 15c:	89aa                	mv	s3,a0

    mutex_t *mutex = &all_mutexes[mutex_id];
    while (__sync_lock_test_and_set(&mutex->locked, 1)) {
 15e:	00451793          	slli	a5,a0,0x4
 162:	83418493          	addi	s1,gp,-1996 # 1408 <all_mutexes>
 166:	94be                	add	s1,s1,a5
 168:	4905                	li	s2,1
 16a:	a019                	j	170 <mtx_lock+0x28>
        thread_yield();  /* Yield until the mutex is unlocked */
 16c:	f87ff0ef          	jal	f2 <thread_yield>
    while (__sync_lock_test_and_set(&mutex->locked, 1)) {
 170:	87ca                	mv	a5,s2
 172:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
 176:	2781                	sext.w	a5,a5
 178:	fbf5                	bnez	a5,16c <mtx_lock+0x24>
    }
    mutex->owner = current_thread;  /* Set current thread as the owner */
 17a:	0992                	slli	s3,s3,0x4
 17c:	83418793          	addi	a5,gp,-1996 # 1408 <all_mutexes>
 180:	97ce                	add	a5,a5,s3
 182:	8241b703          	ld	a4,-2012(gp) # 13f8 <current_thread>
 186:	e798                	sd	a4,8(a5)
}
 188:	70a2                	ld	ra,40(sp)
 18a:	7402                	ld	s0,32(sp)
 18c:	64e2                	ld	s1,24(sp)
 18e:	6942                	ld	s2,16(sp)
 190:	69a2                	ld	s3,8(sp)
 192:	6145                	addi	sp,sp,48
 194:	8082                	ret
 196:	8082                	ret

0000000000000198 <mtx_unlock>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void mtx_unlock(int mutex_id) {
 198:	1141                	addi	sp,sp,-16
 19a:	e422                	sd	s0,8(sp)
 19c:	0800                	addi	s0,sp,16
    if (mutex_id < 0 || mutex_id >= MAX_MUTEXES) return; /* Invalid mutex ID */
 19e:	47a5                	li	a5,9
 1a0:	00a7ec63          	bltu	a5,a0,1b8 <mtx_unlock+0x20>

    mutex_t *mutex = &all_mutexes[mutex_id];
    if (mutex->owner == current_thread) {  /* Ensure the current thread holds the lock */
 1a4:	00451693          	slli	a3,a0,0x4
 1a8:	83418793          	addi	a5,gp,-1996 # 1408 <all_mutexes>
 1ac:	97b6                	add	a5,a5,a3
 1ae:	6794                	ld	a3,8(a5)
 1b0:	8241b783          	ld	a5,-2012(gp) # 13f8 <current_thread>
 1b4:	00f68563          	beq	a3,a5,1be <mtx_unlock+0x26>
        mutex->owner = 0;                  /* Release ownership */
        __sync_lock_release(&mutex->locked); /* Unlock the mutex */
    }
}
 1b8:	6422                	ld	s0,8(sp)
 1ba:	0141                	addi	sp,sp,16
 1bc:	8082                	ret
        mutex->owner = 0;                  /* Release ownership */
 1be:	00451713          	slli	a4,a0,0x4
 1c2:	83418793          	addi	a5,gp,-1996 # 1408 <all_mutexes>
 1c6:	97ba                	add	a5,a5,a4
 1c8:	0007b423          	sd	zero,8(a5)
        __sync_lock_release(&mutex->locked); /* Unlock the mutex */
 1cc:	0f50000f          	fence	iorw,ow
 1d0:	0807a02f          	amoswap.w	zero,zero,(a5)
 1d4:	b7d5                	j	1b8 <mtx_unlock+0x20>

00000000000001d6 <thread_a>:
volatile int a_n, b_n, c_n;

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void 
thread_a(void)
{
 1d6:	7139                	addi	sp,sp,-64
 1d8:	fc06                	sd	ra,56(sp)
 1da:	f822                	sd	s0,48(sp)
 1dc:	f426                	sd	s1,40(sp)
 1de:	f04a                	sd	s2,32(sp)
 1e0:	ec4e                	sd	s3,24(sp)
 1e2:	e852                	sd	s4,16(sp)
 1e4:	e456                	sd	s5,8(sp)
 1e6:	0080                	addi	s0,sp,64
  int i;
  printf("thread_a started\n");
 1e8:	00001517          	auipc	a0,0x1
 1ec:	b4050513          	addi	a0,a0,-1216 # d28 <malloc+0x110>
 1f0:	17d000ef          	jal	b6c <printf>
  mtx_lock(started_mutex);
 1f4:	82018493          	addi	s1,gp,-2016 # 13f4 <started_mutex>
 1f8:	4088                	lw	a0,0(s1)
 1fa:	f4fff0ef          	jal	148 <mtx_lock>
  a_started = 1;
 1fe:	4785                	li	a5,1
 200:	80f1ac23          	sw	a5,-2024(gp) # 13ec <a_started>
  mtx_unlock(started_mutex);
 204:	4088                	lw	a0,0(s1)
 206:	f93ff0ef          	jal	198 <mtx_unlock>
  while(b_started == 0 || c_started == 0)
 20a:	81418493          	addi	s1,gp,-2028 # 13e8 <b_started>
 20e:	81018913          	addi	s2,gp,-2032 # 13e4 <c_started>
 212:	a019                	j	218 <thread_a+0x42>
    thread_yield();
 214:	edfff0ef          	jal	f2 <thread_yield>
  while(b_started == 0 || c_started == 0)
 218:	409c                	lw	a5,0(s1)
 21a:	2781                	sext.w	a5,a5
 21c:	dfe5                	beqz	a5,214 <thread_a+0x3e>
 21e:	00092783          	lw	a5,0(s2)
 222:	2781                	sext.w	a5,a5
 224:	dbe5                	beqz	a5,214 <thread_a+0x3e>
  
  for (i = 0; i < 100; i++) {
 226:	4481                	li	s1,0
    mtx_lock(counter_mutex);
 228:	81c18993          	addi	s3,gp,-2020 # 13f0 <counter_mutex>
    printf("thread_a %d\n", i);
 22c:	00001a97          	auipc	s5,0x1
 230:	b14a8a93          	addi	s5,s5,-1260 # d40 <malloc+0x128>
    a_n += 1;
 234:	80c18913          	addi	s2,gp,-2036 # 13e0 <a_n>
  for (i = 0; i < 100; i++) {
 238:	06400a13          	li	s4,100
    mtx_lock(counter_mutex);
 23c:	0009a503          	lw	a0,0(s3)
 240:	f09ff0ef          	jal	148 <mtx_lock>
    printf("thread_a %d\n", i);
 244:	85a6                	mv	a1,s1
 246:	8556                	mv	a0,s5
 248:	125000ef          	jal	b6c <printf>
    a_n += 1;
 24c:	00092783          	lw	a5,0(s2)
 250:	2785                	addiw	a5,a5,1
 252:	00f92023          	sw	a5,0(s2)
    mtx_unlock(counter_mutex);
 256:	0009a503          	lw	a0,0(s3)
 25a:	f3fff0ef          	jal	198 <mtx_unlock>
    thread_yield();
 25e:	e95ff0ef          	jal	f2 <thread_yield>
  for (i = 0; i < 100; i++) {
 262:	2485                	addiw	s1,s1,1
 264:	fd449ce3          	bne	s1,s4,23c <thread_a+0x66>
  }
  printf("thread_a: exit after %d\n", a_n);
 268:	80c1a583          	lw	a1,-2036(gp) # 13e0 <a_n>
 26c:	00001517          	auipc	a0,0x1
 270:	ae450513          	addi	a0,a0,-1308 # d50 <malloc+0x138>
 274:	0f9000ef          	jal	b6c <printf>

  current_thread->state = FREE;
 278:	8241b783          	ld	a5,-2012(gp) # 13f8 <current_thread>
 27c:	6709                	lui	a4,0x2
 27e:	97ba                	add	a5,a5,a4
 280:	0007a023          	sw	zero,0(a5)
  thread_schedule();
 284:	d9fff0ef          	jal	22 <thread_schedule>
}
 288:	70e2                	ld	ra,56(sp)
 28a:	7442                	ld	s0,48(sp)
 28c:	74a2                	ld	s1,40(sp)
 28e:	7902                	ld	s2,32(sp)
 290:	69e2                	ld	s3,24(sp)
 292:	6a42                	ld	s4,16(sp)
 294:	6aa2                	ld	s5,8(sp)
 296:	6121                	addi	sp,sp,64
 298:	8082                	ret

000000000000029a <thread_b>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void 
thread_b(void)
{
 29a:	7139                	addi	sp,sp,-64
 29c:	fc06                	sd	ra,56(sp)
 29e:	f822                	sd	s0,48(sp)
 2a0:	f426                	sd	s1,40(sp)
 2a2:	f04a                	sd	s2,32(sp)
 2a4:	ec4e                	sd	s3,24(sp)
 2a6:	e852                	sd	s4,16(sp)
 2a8:	e456                	sd	s5,8(sp)
 2aa:	e05a                	sd	s6,0(sp)
 2ac:	0080                	addi	s0,sp,64
  int i;
  printf("thread_b started\n");
 2ae:	00001517          	auipc	a0,0x1
 2b2:	ac250513          	addi	a0,a0,-1342 # d70 <malloc+0x158>
 2b6:	0b7000ef          	jal	b6c <printf>
  mtx_lock(started_mutex);
 2ba:	82018493          	addi	s1,gp,-2016 # 13f4 <started_mutex>
 2be:	4088                	lw	a0,0(s1)
 2c0:	e89ff0ef          	jal	148 <mtx_lock>
  b_started = 1;
 2c4:	4785                	li	a5,1
 2c6:	80f1aa23          	sw	a5,-2028(gp) # 13e8 <b_started>
  mtx_unlock(started_mutex);
 2ca:	4088                	lw	a0,0(s1)
 2cc:	ecdff0ef          	jal	198 <mtx_unlock>
  while(a_started == 0 || c_started == 0)
 2d0:	81818493          	addi	s1,gp,-2024 # 13ec <a_started>
 2d4:	81018913          	addi	s2,gp,-2032 # 13e4 <c_started>
 2d8:	a019                	j	2de <thread_b+0x44>
    thread_yield();
 2da:	e19ff0ef          	jal	f2 <thread_yield>
  while(a_started == 0 || c_started == 0)
 2de:	409c                	lw	a5,0(s1)
 2e0:	2781                	sext.w	a5,a5
 2e2:	dfe5                	beqz	a5,2da <thread_b+0x40>
 2e4:	00092783          	lw	a5,0(s2)
 2e8:	2781                	sext.w	a5,a5
 2ea:	dbe5                	beqz	a5,2da <thread_b+0x40>
  
  for (i = 0; i < 100; i++) {
 2ec:	4481                	li	s1,0
    mtx_lock(started_mutex);
 2ee:	82018b13          	addi	s6,gp,-2016 # 13f4 <started_mutex>
    printf("thread_b %d\n", i);
 2f2:	00001a97          	auipc	s5,0x1
 2f6:	a96a8a93          	addi	s5,s5,-1386 # d88 <malloc+0x170>
    b_n += 1;
 2fa:	00001917          	auipc	s2,0x1
 2fe:	0e290913          	addi	s2,s2,226 # 13dc <b_n>
    mtx_unlock(counter_mutex);
 302:	81c18a13          	addi	s4,gp,-2020 # 13f0 <counter_mutex>
  for (i = 0; i < 100; i++) {
 306:	06400993          	li	s3,100
    mtx_lock(started_mutex);
 30a:	000b2503          	lw	a0,0(s6)
 30e:	e3bff0ef          	jal	148 <mtx_lock>
    printf("thread_b %d\n", i);
 312:	85a6                	mv	a1,s1
 314:	8556                	mv	a0,s5
 316:	057000ef          	jal	b6c <printf>
    b_n += 1;
 31a:	00092783          	lw	a5,0(s2)
 31e:	2785                	addiw	a5,a5,1
 320:	00f92023          	sw	a5,0(s2)
    mtx_unlock(counter_mutex);
 324:	000a2503          	lw	a0,0(s4)
 328:	e71ff0ef          	jal	198 <mtx_unlock>
    thread_yield();
 32c:	dc7ff0ef          	jal	f2 <thread_yield>
  for (i = 0; i < 100; i++) {
 330:	2485                	addiw	s1,s1,1
 332:	fd349ce3          	bne	s1,s3,30a <thread_b+0x70>
  }
  printf("thread_b: exit after %d\n", b_n);
 336:	00001597          	auipc	a1,0x1
 33a:	0a65a583          	lw	a1,166(a1) # 13dc <b_n>
 33e:	00001517          	auipc	a0,0x1
 342:	a5a50513          	addi	a0,a0,-1446 # d98 <malloc+0x180>
 346:	027000ef          	jal	b6c <printf>

  current_thread->state = FREE;
 34a:	8241b783          	ld	a5,-2012(gp) # 13f8 <current_thread>
 34e:	6709                	lui	a4,0x2
 350:	97ba                	add	a5,a5,a4
 352:	0007a023          	sw	zero,0(a5)
  thread_schedule();
 356:	ccdff0ef          	jal	22 <thread_schedule>
}
 35a:	70e2                	ld	ra,56(sp)
 35c:	7442                	ld	s0,48(sp)
 35e:	74a2                	ld	s1,40(sp)
 360:	7902                	ld	s2,32(sp)
 362:	69e2                	ld	s3,24(sp)
 364:	6a42                	ld	s4,16(sp)
 366:	6aa2                	ld	s5,8(sp)
 368:	6b02                	ld	s6,0(sp)
 36a:	6121                	addi	sp,sp,64
 36c:	8082                	ret

000000000000036e <thread_c>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void 
thread_c(void)
{
 36e:	7139                	addi	sp,sp,-64
 370:	fc06                	sd	ra,56(sp)
 372:	f822                	sd	s0,48(sp)
 374:	f426                	sd	s1,40(sp)
 376:	f04a                	sd	s2,32(sp)
 378:	ec4e                	sd	s3,24(sp)
 37a:	e852                	sd	s4,16(sp)
 37c:	e456                	sd	s5,8(sp)
 37e:	0080                	addi	s0,sp,64
  int i;
  printf("thread_c started\n");
 380:	00001517          	auipc	a0,0x1
 384:	a3850513          	addi	a0,a0,-1480 # db8 <malloc+0x1a0>
 388:	7e4000ef          	jal	b6c <printf>
  mtx_lock(started_mutex);
 38c:	82018493          	addi	s1,gp,-2016 # 13f4 <started_mutex>
 390:	4088                	lw	a0,0(s1)
 392:	db7ff0ef          	jal	148 <mtx_lock>
  c_started = 1;
 396:	4785                	li	a5,1
 398:	80f1a823          	sw	a5,-2032(gp) # 13e4 <c_started>
  mtx_unlock(started_mutex);
 39c:	4088                	lw	a0,0(s1)
 39e:	dfbff0ef          	jal	198 <mtx_unlock>
  while(a_started == 0 || b_started == 0)
 3a2:	81818493          	addi	s1,gp,-2024 # 13ec <a_started>
 3a6:	81418913          	addi	s2,gp,-2028 # 13e8 <b_started>
 3aa:	a019                	j	3b0 <thread_c+0x42>
    thread_yield();
 3ac:	d47ff0ef          	jal	f2 <thread_yield>
  while(a_started == 0 || b_started == 0)
 3b0:	409c                	lw	a5,0(s1)
 3b2:	2781                	sext.w	a5,a5
 3b4:	dfe5                	beqz	a5,3ac <thread_c+0x3e>
 3b6:	00092783          	lw	a5,0(s2)
 3ba:	2781                	sext.w	a5,a5
 3bc:	dbe5                	beqz	a5,3ac <thread_c+0x3e>
  
  for (i = 0; i < 100; i++) {
 3be:	4481                	li	s1,0
    mtx_lock(started_mutex);
 3c0:	82018993          	addi	s3,gp,-2016 # 13f4 <started_mutex>
    printf("thread_c %d\n", i);
 3c4:	00001a97          	auipc	s5,0x1
 3c8:	a0ca8a93          	addi	s5,s5,-1524 # dd0 <malloc+0x1b8>
    c_n += 1;
 3cc:	00001917          	auipc	s2,0x1
 3d0:	00c90913          	addi	s2,s2,12 # 13d8 <c_n>
  for (i = 0; i < 100; i++) {
 3d4:	06400a13          	li	s4,100
    mtx_lock(started_mutex);
 3d8:	0009a503          	lw	a0,0(s3)
 3dc:	d6dff0ef          	jal	148 <mtx_lock>
    printf("thread_c %d\n", i);
 3e0:	85a6                	mv	a1,s1
 3e2:	8556                	mv	a0,s5
 3e4:	788000ef          	jal	b6c <printf>
    c_n += 1;
 3e8:	00092783          	lw	a5,0(s2)
 3ec:	2785                	addiw	a5,a5,1
 3ee:	00f92023          	sw	a5,0(s2)
    mtx_unlock(started_mutex);
 3f2:	0009a503          	lw	a0,0(s3)
 3f6:	da3ff0ef          	jal	198 <mtx_unlock>
    thread_yield();
 3fa:	cf9ff0ef          	jal	f2 <thread_yield>
  for (i = 0; i < 100; i++) {
 3fe:	2485                	addiw	s1,s1,1
 400:	fd449ce3          	bne	s1,s4,3d8 <thread_c+0x6a>
  }
  printf("thread_c: exit after %d\n", c_n);
 404:	00001597          	auipc	a1,0x1
 408:	fd45a583          	lw	a1,-44(a1) # 13d8 <c_n>
 40c:	00001517          	auipc	a0,0x1
 410:	9d450513          	addi	a0,a0,-1580 # de0 <malloc+0x1c8>
 414:	758000ef          	jal	b6c <printf>

  current_thread->state = FREE;
 418:	8241b783          	ld	a5,-2012(gp) # 13f8 <current_thread>
 41c:	6709                	lui	a4,0x2
 41e:	97ba                	add	a5,a5,a4
 420:	0007a023          	sw	zero,0(a5)
  thread_schedule();
 424:	bffff0ef          	jal	22 <thread_schedule>
}
 428:	70e2                	ld	ra,56(sp)
 42a:	7442                	ld	s0,48(sp)
 42c:	74a2                	ld	s1,40(sp)
 42e:	7902                	ld	s2,32(sp)
 430:	69e2                	ld	s3,24(sp)
 432:	6a42                	ld	s4,16(sp)
 434:	6aa2                	ld	s5,8(sp)
 436:	6121                	addi	sp,sp,64
 438:	8082                	ret

000000000000043a <main>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
int 
main(int argc, char *argv[]) 
{
 43a:	1141                	addi	sp,sp,-16
 43c:	e406                	sd	ra,8(sp)
 43e:	e022                	sd	s0,0(sp)
 440:	0800                	addi	s0,sp,16
  started_mutex = mtx_create(0);
 442:	4501                	li	a0,0
 444:	ccfff0ef          	jal	112 <mtx_create>
 448:	82a1a023          	sw	a0,-2016(gp) # 13f4 <started_mutex>
  counter_mutex = mtx_create(0);
 44c:	4501                	li	a0,0
 44e:	cc5ff0ef          	jal	112 <mtx_create>
 452:	80a1ae23          	sw	a0,-2020(gp) # 13f0 <counter_mutex>
  a_started = b_started = c_started = 0;
 456:	8001a823          	sw	zero,-2032(gp) # 13e4 <c_started>
 45a:	8001aa23          	sw	zero,-2028(gp) # 13e8 <b_started>
 45e:	8001ac23          	sw	zero,-2024(gp) # 13ec <a_started>
  a_n = b_n = c_n = 0;
 462:	00001797          	auipc	a5,0x1
 466:	f607ab23          	sw	zero,-138(a5) # 13d8 <c_n>
 46a:	00001797          	auipc	a5,0x1
 46e:	f607a923          	sw	zero,-142(a5) # 13dc <b_n>
 472:	8001a623          	sw	zero,-2036(gp) # 13e0 <a_n>
  thread_init();
 476:	b8bff0ef          	jal	0 <thread_init>
  thread_create(thread_a);
 47a:	00000517          	auipc	a0,0x0
 47e:	d5c50513          	addi	a0,a0,-676 # 1d6 <thread_a>
 482:	c2fff0ef          	jal	b0 <thread_create>
  thread_create(thread_b);
 486:	00000517          	auipc	a0,0x0
 48a:	e1450513          	addi	a0,a0,-492 # 29a <thread_b>
 48e:	c23ff0ef          	jal	b0 <thread_create>
  thread_create(thread_c);
 492:	00000517          	auipc	a0,0x0
 496:	edc50513          	addi	a0,a0,-292 # 36e <thread_c>
 49a:	c17ff0ef          	jal	b0 <thread_create>
  thread_schedule();
 49e:	b85ff0ef          	jal	22 <thread_schedule>
  exit(0);
 4a2:	4501                	li	a0,0
 4a4:	290000ef          	jal	734 <exit>

00000000000004a8 <thread_switch>:

	.globl thread_switch
thread_switch:
	/* YOUR CODE HERE */
     /* CMPT 332 GROUP 70 Change, Fall 2024 */
    sd ra, 0(a0)          # Save return address of current thread
 4a8:	00153023          	sd	ra,0(a0)
    sd sp, 8(a0)          # Save stack pointer of current thread
 4ac:	00253423          	sd	sp,8(a0)

    # Save callee-saved registers
    sd s0, 16(a0)
 4b0:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
 4b2:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
 4b4:	03253023          	sd	s2,32(a0)

    # Restore the next thread’s saved registers
    ld ra, 0(a1)          # Load return address for next thread
 4b8:	0005b083          	ld	ra,0(a1)
    ld sp, 8(a1)          # Load stack pointer for next thread
 4bc:	0085b103          	ld	sp,8(a1)

    # Restore callee-saved registers
    ld s0, 16(a1)
 4c0:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
 4c2:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
 4c4:	0205b903          	ld	s2,32(a1)
	ret    /* return to ra */
 4c8:	8082                	ret

00000000000004ca <start>:
/* */
/* wrapper so that it's OK if main() does not call exit(). */
/* */
void
start()
{
 4ca:	1141                	addi	sp,sp,-16
 4cc:	e406                	sd	ra,8(sp)
 4ce:	e022                	sd	s0,0(sp)
 4d0:	0800                	addi	s0,sp,16
  extern int main();
  main();
 4d2:	f69ff0ef          	jal	43a <main>
  exit(0);
 4d6:	4501                	li	a0,0
 4d8:	25c000ef          	jal	734 <exit>

00000000000004dc <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 4dc:	1141                	addi	sp,sp,-16
 4de:	e422                	sd	s0,8(sp)
 4e0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 4e2:	87aa                	mv	a5,a0
 4e4:	0585                	addi	a1,a1,1
 4e6:	0785                	addi	a5,a5,1
 4e8:	fff5c703          	lbu	a4,-1(a1)
 4ec:	fee78fa3          	sb	a4,-1(a5)
 4f0:	fb75                	bnez	a4,4e4 <strcpy+0x8>
    ;
  return os;
}
 4f2:	6422                	ld	s0,8(sp)
 4f4:	0141                	addi	sp,sp,16
 4f6:	8082                	ret

00000000000004f8 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 4f8:	1141                	addi	sp,sp,-16
 4fa:	e422                	sd	s0,8(sp)
 4fc:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 4fe:	00054783          	lbu	a5,0(a0)
 502:	cb91                	beqz	a5,516 <strcmp+0x1e>
 504:	0005c703          	lbu	a4,0(a1)
 508:	00f71763          	bne	a4,a5,516 <strcmp+0x1e>
    p++, q++;
 50c:	0505                	addi	a0,a0,1
 50e:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 510:	00054783          	lbu	a5,0(a0)
 514:	fbe5                	bnez	a5,504 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 516:	0005c503          	lbu	a0,0(a1)
}
 51a:	40a7853b          	subw	a0,a5,a0
 51e:	6422                	ld	s0,8(sp)
 520:	0141                	addi	sp,sp,16
 522:	8082                	ret

0000000000000524 <strlen>:

uint
strlen(const char *s)
{
 524:	1141                	addi	sp,sp,-16
 526:	e422                	sd	s0,8(sp)
 528:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 52a:	00054783          	lbu	a5,0(a0)
 52e:	cf91                	beqz	a5,54a <strlen+0x26>
 530:	0505                	addi	a0,a0,1
 532:	87aa                	mv	a5,a0
 534:	86be                	mv	a3,a5
 536:	0785                	addi	a5,a5,1
 538:	fff7c703          	lbu	a4,-1(a5)
 53c:	ff65                	bnez	a4,534 <strlen+0x10>
 53e:	40a6853b          	subw	a0,a3,a0
 542:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 544:	6422                	ld	s0,8(sp)
 546:	0141                	addi	sp,sp,16
 548:	8082                	ret
  for(n = 0; s[n]; n++)
 54a:	4501                	li	a0,0
 54c:	bfe5                	j	544 <strlen+0x20>

000000000000054e <memset>:

void*
memset(void *dst, int c, uint n)
{
 54e:	1141                	addi	sp,sp,-16
 550:	e422                	sd	s0,8(sp)
 552:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 554:	ca19                	beqz	a2,56a <memset+0x1c>
 556:	87aa                	mv	a5,a0
 558:	1602                	slli	a2,a2,0x20
 55a:	9201                	srli	a2,a2,0x20
 55c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 560:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 564:	0785                	addi	a5,a5,1
 566:	fee79de3          	bne	a5,a4,560 <memset+0x12>
  }
  return dst;
}
 56a:	6422                	ld	s0,8(sp)
 56c:	0141                	addi	sp,sp,16
 56e:	8082                	ret

0000000000000570 <strchr>:

char*
strchr(const char *s, char c)
{
 570:	1141                	addi	sp,sp,-16
 572:	e422                	sd	s0,8(sp)
 574:	0800                	addi	s0,sp,16
  for(; *s; s++)
 576:	00054783          	lbu	a5,0(a0)
 57a:	cb99                	beqz	a5,590 <strchr+0x20>
    if(*s == c)
 57c:	00f58763          	beq	a1,a5,58a <strchr+0x1a>
  for(; *s; s++)
 580:	0505                	addi	a0,a0,1
 582:	00054783          	lbu	a5,0(a0)
 586:	fbfd                	bnez	a5,57c <strchr+0xc>
      return (char*)s;
  return 0;
 588:	4501                	li	a0,0
}
 58a:	6422                	ld	s0,8(sp)
 58c:	0141                	addi	sp,sp,16
 58e:	8082                	ret
  return 0;
 590:	4501                	li	a0,0
 592:	bfe5                	j	58a <strchr+0x1a>

0000000000000594 <gets>:

char*
gets(char *buf, int max)
{
 594:	711d                	addi	sp,sp,-96
 596:	ec86                	sd	ra,88(sp)
 598:	e8a2                	sd	s0,80(sp)
 59a:	e4a6                	sd	s1,72(sp)
 59c:	e0ca                	sd	s2,64(sp)
 59e:	fc4e                	sd	s3,56(sp)
 5a0:	f852                	sd	s4,48(sp)
 5a2:	f456                	sd	s5,40(sp)
 5a4:	f05a                	sd	s6,32(sp)
 5a6:	ec5e                	sd	s7,24(sp)
 5a8:	1080                	addi	s0,sp,96
 5aa:	8baa                	mv	s7,a0
 5ac:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 5ae:	892a                	mv	s2,a0
 5b0:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 5b2:	4aa9                	li	s5,10
 5b4:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 5b6:	89a6                	mv	s3,s1
 5b8:	2485                	addiw	s1,s1,1
 5ba:	0344d663          	bge	s1,s4,5e6 <gets+0x52>
    cc = read(0, &c, 1);
 5be:	4605                	li	a2,1
 5c0:	faf40593          	addi	a1,s0,-81
 5c4:	4501                	li	a0,0
 5c6:	186000ef          	jal	74c <read>
    if(cc < 1)
 5ca:	00a05e63          	blez	a0,5e6 <gets+0x52>
    buf[i++] = c;
 5ce:	faf44783          	lbu	a5,-81(s0)
 5d2:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 5d6:	01578763          	beq	a5,s5,5e4 <gets+0x50>
 5da:	0905                	addi	s2,s2,1
 5dc:	fd679de3          	bne	a5,s6,5b6 <gets+0x22>
    buf[i++] = c;
 5e0:	89a6                	mv	s3,s1
 5e2:	a011                	j	5e6 <gets+0x52>
 5e4:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 5e6:	99de                	add	s3,s3,s7
 5e8:	00098023          	sb	zero,0(s3)
  return buf;
}
 5ec:	855e                	mv	a0,s7
 5ee:	60e6                	ld	ra,88(sp)
 5f0:	6446                	ld	s0,80(sp)
 5f2:	64a6                	ld	s1,72(sp)
 5f4:	6906                	ld	s2,64(sp)
 5f6:	79e2                	ld	s3,56(sp)
 5f8:	7a42                	ld	s4,48(sp)
 5fa:	7aa2                	ld	s5,40(sp)
 5fc:	7b02                	ld	s6,32(sp)
 5fe:	6be2                	ld	s7,24(sp)
 600:	6125                	addi	sp,sp,96
 602:	8082                	ret

0000000000000604 <stat>:

int
stat(const char *n, struct stat *st)
{
 604:	1101                	addi	sp,sp,-32
 606:	ec06                	sd	ra,24(sp)
 608:	e822                	sd	s0,16(sp)
 60a:	e04a                	sd	s2,0(sp)
 60c:	1000                	addi	s0,sp,32
 60e:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 610:	4581                	li	a1,0
 612:	162000ef          	jal	774 <open>
  if(fd < 0)
 616:	02054263          	bltz	a0,63a <stat+0x36>
 61a:	e426                	sd	s1,8(sp)
 61c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 61e:	85ca                	mv	a1,s2
 620:	16c000ef          	jal	78c <fstat>
 624:	892a                	mv	s2,a0
  close(fd);
 626:	8526                	mv	a0,s1
 628:	134000ef          	jal	75c <close>
  return r;
 62c:	64a2                	ld	s1,8(sp)
}
 62e:	854a                	mv	a0,s2
 630:	60e2                	ld	ra,24(sp)
 632:	6442                	ld	s0,16(sp)
 634:	6902                	ld	s2,0(sp)
 636:	6105                	addi	sp,sp,32
 638:	8082                	ret
    return -1;
 63a:	597d                	li	s2,-1
 63c:	bfcd                	j	62e <stat+0x2a>

000000000000063e <atoi>:

int
atoi(const char *s)
{
 63e:	1141                	addi	sp,sp,-16
 640:	e422                	sd	s0,8(sp)
 642:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 644:	00054683          	lbu	a3,0(a0)
 648:	fd06879b          	addiw	a5,a3,-48
 64c:	0ff7f793          	zext.b	a5,a5
 650:	4625                	li	a2,9
 652:	02f66863          	bltu	a2,a5,682 <atoi+0x44>
 656:	872a                	mv	a4,a0
  n = 0;
 658:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 65a:	0705                	addi	a4,a4,1 # 2001 <__global_pointer$+0x42d>
 65c:	0025179b          	slliw	a5,a0,0x2
 660:	9fa9                	addw	a5,a5,a0
 662:	0017979b          	slliw	a5,a5,0x1
 666:	9fb5                	addw	a5,a5,a3
 668:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 66c:	00074683          	lbu	a3,0(a4)
 670:	fd06879b          	addiw	a5,a3,-48
 674:	0ff7f793          	zext.b	a5,a5
 678:	fef671e3          	bgeu	a2,a5,65a <atoi+0x1c>
  return n;
}
 67c:	6422                	ld	s0,8(sp)
 67e:	0141                	addi	sp,sp,16
 680:	8082                	ret
  n = 0;
 682:	4501                	li	a0,0
 684:	bfe5                	j	67c <atoi+0x3e>

0000000000000686 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 686:	1141                	addi	sp,sp,-16
 688:	e422                	sd	s0,8(sp)
 68a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 68c:	02b57463          	bgeu	a0,a1,6b4 <memmove+0x2e>
    while(n-- > 0)
 690:	00c05f63          	blez	a2,6ae <memmove+0x28>
 694:	1602                	slli	a2,a2,0x20
 696:	9201                	srli	a2,a2,0x20
 698:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 69c:	872a                	mv	a4,a0
      *dst++ = *src++;
 69e:	0585                	addi	a1,a1,1
 6a0:	0705                	addi	a4,a4,1
 6a2:	fff5c683          	lbu	a3,-1(a1)
 6a6:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 6aa:	fef71ae3          	bne	a4,a5,69e <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 6ae:	6422                	ld	s0,8(sp)
 6b0:	0141                	addi	sp,sp,16
 6b2:	8082                	ret
    dst += n;
 6b4:	00c50733          	add	a4,a0,a2
    src += n;
 6b8:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 6ba:	fec05ae3          	blez	a2,6ae <memmove+0x28>
 6be:	fff6079b          	addiw	a5,a2,-1 # 1fff <__global_pointer$+0x42b>
 6c2:	1782                	slli	a5,a5,0x20
 6c4:	9381                	srli	a5,a5,0x20
 6c6:	fff7c793          	not	a5,a5
 6ca:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 6cc:	15fd                	addi	a1,a1,-1
 6ce:	177d                	addi	a4,a4,-1
 6d0:	0005c683          	lbu	a3,0(a1)
 6d4:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 6d8:	fee79ae3          	bne	a5,a4,6cc <memmove+0x46>
 6dc:	bfc9                	j	6ae <memmove+0x28>

00000000000006de <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 6de:	1141                	addi	sp,sp,-16
 6e0:	e422                	sd	s0,8(sp)
 6e2:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 6e4:	ca05                	beqz	a2,714 <memcmp+0x36>
 6e6:	fff6069b          	addiw	a3,a2,-1
 6ea:	1682                	slli	a3,a3,0x20
 6ec:	9281                	srli	a3,a3,0x20
 6ee:	0685                	addi	a3,a3,1
 6f0:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 6f2:	00054783          	lbu	a5,0(a0)
 6f6:	0005c703          	lbu	a4,0(a1)
 6fa:	00e79863          	bne	a5,a4,70a <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 6fe:	0505                	addi	a0,a0,1
    p2++;
 700:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 702:	fed518e3          	bne	a0,a3,6f2 <memcmp+0x14>
  }
  return 0;
 706:	4501                	li	a0,0
 708:	a019                	j	70e <memcmp+0x30>
      return *p1 - *p2;
 70a:	40e7853b          	subw	a0,a5,a4
}
 70e:	6422                	ld	s0,8(sp)
 710:	0141                	addi	sp,sp,16
 712:	8082                	ret
  return 0;
 714:	4501                	li	a0,0
 716:	bfe5                	j	70e <memcmp+0x30>

0000000000000718 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 718:	1141                	addi	sp,sp,-16
 71a:	e406                	sd	ra,8(sp)
 71c:	e022                	sd	s0,0(sp)
 71e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 720:	f67ff0ef          	jal	686 <memmove>
}
 724:	60a2                	ld	ra,8(sp)
 726:	6402                	ld	s0,0(sp)
 728:	0141                	addi	sp,sp,16
 72a:	8082                	ret

000000000000072c <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 72c:	4885                	li	a7,1
 ecall
 72e:	00000073          	ecall
 ret
 732:	8082                	ret

0000000000000734 <exit>:
.global exit
exit:
 li a7, SYS_exit
 734:	4889                	li	a7,2
 ecall
 736:	00000073          	ecall
 ret
 73a:	8082                	ret

000000000000073c <wait>:
.global wait
wait:
 li a7, SYS_wait
 73c:	488d                	li	a7,3
 ecall
 73e:	00000073          	ecall
 ret
 742:	8082                	ret

0000000000000744 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 744:	4891                	li	a7,4
 ecall
 746:	00000073          	ecall
 ret
 74a:	8082                	ret

000000000000074c <read>:
.global read
read:
 li a7, SYS_read
 74c:	4895                	li	a7,5
 ecall
 74e:	00000073          	ecall
 ret
 752:	8082                	ret

0000000000000754 <write>:
.global write
write:
 li a7, SYS_write
 754:	48c1                	li	a7,16
 ecall
 756:	00000073          	ecall
 ret
 75a:	8082                	ret

000000000000075c <close>:
.global close
close:
 li a7, SYS_close
 75c:	48d5                	li	a7,21
 ecall
 75e:	00000073          	ecall
 ret
 762:	8082                	ret

0000000000000764 <kill>:
.global kill
kill:
 li a7, SYS_kill
 764:	4899                	li	a7,6
 ecall
 766:	00000073          	ecall
 ret
 76a:	8082                	ret

000000000000076c <exec>:
.global exec
exec:
 li a7, SYS_exec
 76c:	489d                	li	a7,7
 ecall
 76e:	00000073          	ecall
 ret
 772:	8082                	ret

0000000000000774 <open>:
.global open
open:
 li a7, SYS_open
 774:	48bd                	li	a7,15
 ecall
 776:	00000073          	ecall
 ret
 77a:	8082                	ret

000000000000077c <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 77c:	48c5                	li	a7,17
 ecall
 77e:	00000073          	ecall
 ret
 782:	8082                	ret

0000000000000784 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 784:	48c9                	li	a7,18
 ecall
 786:	00000073          	ecall
 ret
 78a:	8082                	ret

000000000000078c <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 78c:	48a1                	li	a7,8
 ecall
 78e:	00000073          	ecall
 ret
 792:	8082                	ret

0000000000000794 <link>:
.global link
link:
 li a7, SYS_link
 794:	48cd                	li	a7,19
 ecall
 796:	00000073          	ecall
 ret
 79a:	8082                	ret

000000000000079c <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 79c:	48d1                	li	a7,20
 ecall
 79e:	00000073          	ecall
 ret
 7a2:	8082                	ret

00000000000007a4 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 7a4:	48a5                	li	a7,9
 ecall
 7a6:	00000073          	ecall
 ret
 7aa:	8082                	ret

00000000000007ac <dup>:
.global dup
dup:
 li a7, SYS_dup
 7ac:	48a9                	li	a7,10
 ecall
 7ae:	00000073          	ecall
 ret
 7b2:	8082                	ret

00000000000007b4 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 7b4:	48ad                	li	a7,11
 ecall
 7b6:	00000073          	ecall
 ret
 7ba:	8082                	ret

00000000000007bc <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 7bc:	48b1                	li	a7,12
 ecall
 7be:	00000073          	ecall
 ret
 7c2:	8082                	ret

00000000000007c4 <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 7c4:	48b5                	li	a7,13
 ecall
 7c6:	00000073          	ecall
 ret
 7ca:	8082                	ret

00000000000007cc <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 7cc:	48b9                	li	a7,14
 ecall
 7ce:	00000073          	ecall
 ret
 7d2:	8082                	ret

00000000000007d4 <trace>:
.global trace
trace:
 li a7, SYS_trace
 7d4:	48d9                	li	a7,22
 ecall
 7d6:	00000073          	ecall
 ret
 7da:	8082                	ret

00000000000007dc <acquire_lock>:
.global acquire_lock
acquire_lock:
 li a7, SYS_acquire_lock
 7dc:	48e1                	li	a7,24
 ecall
 7de:	00000073          	ecall
 ret
 7e2:	8082                	ret

00000000000007e4 <release_lock>:
.global release_lock
release_lock:
 li a7, SYS_release_lock
 7e4:	48e5                	li	a7,25
 ecall
 7e6:	00000073          	ecall
 ret
 7ea:	8082                	ret

00000000000007ec <cleanup_run_queue>:
.global cleanup_run_queue
cleanup_run_queue:
 li a7, SYS_cleanup_run_queue
 7ec:	48e9                	li	a7,26
 ecall
 7ee:	00000073          	ecall
 ret
 7f2:	8082                	ret

00000000000007f4 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 7f4:	1101                	addi	sp,sp,-32
 7f6:	ec06                	sd	ra,24(sp)
 7f8:	e822                	sd	s0,16(sp)
 7fa:	1000                	addi	s0,sp,32
 7fc:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 800:	4605                	li	a2,1
 802:	fef40593          	addi	a1,s0,-17
 806:	f4fff0ef          	jal	754 <write>
}
 80a:	60e2                	ld	ra,24(sp)
 80c:	6442                	ld	s0,16(sp)
 80e:	6105                	addi	sp,sp,32
 810:	8082                	ret

0000000000000812 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 812:	7139                	addi	sp,sp,-64
 814:	fc06                	sd	ra,56(sp)
 816:	f822                	sd	s0,48(sp)
 818:	f426                	sd	s1,40(sp)
 81a:	0080                	addi	s0,sp,64
 81c:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 81e:	c299                	beqz	a3,824 <printint+0x12>
 820:	0805c963          	bltz	a1,8b2 <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 824:	2581                	sext.w	a1,a1
  neg = 0;
 826:	4881                	li	a7,0
 828:	fc040693          	addi	a3,s0,-64
  }

  i = 0;
 82c:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 82e:	2601                	sext.w	a2,a2
 830:	00000517          	auipc	a0,0x0
 834:	5d850513          	addi	a0,a0,1496 # e08 <digits>
 838:	883a                	mv	a6,a4
 83a:	2705                	addiw	a4,a4,1
 83c:	02c5f7bb          	remuw	a5,a1,a2
 840:	1782                	slli	a5,a5,0x20
 842:	9381                	srli	a5,a5,0x20
 844:	97aa                	add	a5,a5,a0
 846:	0007c783          	lbu	a5,0(a5)
 84a:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 84e:	0005879b          	sext.w	a5,a1
 852:	02c5d5bb          	divuw	a1,a1,a2
 856:	0685                	addi	a3,a3,1
 858:	fec7f0e3          	bgeu	a5,a2,838 <printint+0x26>
  if(neg)
 85c:	00088c63          	beqz	a7,874 <printint+0x62>
    buf[i++] = '-';
 860:	fd070793          	addi	a5,a4,-48
 864:	00878733          	add	a4,a5,s0
 868:	02d00793          	li	a5,45
 86c:	fef70823          	sb	a5,-16(a4)
 870:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
 874:	02e05a63          	blez	a4,8a8 <printint+0x96>
 878:	f04a                	sd	s2,32(sp)
 87a:	ec4e                	sd	s3,24(sp)
 87c:	fc040793          	addi	a5,s0,-64
 880:	00e78933          	add	s2,a5,a4
 884:	fff78993          	addi	s3,a5,-1
 888:	99ba                	add	s3,s3,a4
 88a:	377d                	addiw	a4,a4,-1
 88c:	1702                	slli	a4,a4,0x20
 88e:	9301                	srli	a4,a4,0x20
 890:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 894:	fff94583          	lbu	a1,-1(s2)
 898:	8526                	mv	a0,s1
 89a:	f5bff0ef          	jal	7f4 <putc>
  while(--i >= 0)
 89e:	197d                	addi	s2,s2,-1
 8a0:	ff391ae3          	bne	s2,s3,894 <printint+0x82>
 8a4:	7902                	ld	s2,32(sp)
 8a6:	69e2                	ld	s3,24(sp)
}
 8a8:	70e2                	ld	ra,56(sp)
 8aa:	7442                	ld	s0,48(sp)
 8ac:	74a2                	ld	s1,40(sp)
 8ae:	6121                	addi	sp,sp,64
 8b0:	8082                	ret
    x = -xx;
 8b2:	40b005bb          	negw	a1,a1
    neg = 1;
 8b6:	4885                	li	a7,1
    x = -xx;
 8b8:	bf85                	j	828 <printint+0x16>

00000000000008ba <vprintf>:
}

/* Print to the given fd. Only understands %d, %x, %p, %s. */
void
vprintf(int fd, const char *fmt, va_list ap)
{
 8ba:	711d                	addi	sp,sp,-96
 8bc:	ec86                	sd	ra,88(sp)
 8be:	e8a2                	sd	s0,80(sp)
 8c0:	e0ca                	sd	s2,64(sp)
 8c2:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 8c4:	0005c903          	lbu	s2,0(a1)
 8c8:	26090863          	beqz	s2,b38 <vprintf+0x27e>
 8cc:	e4a6                	sd	s1,72(sp)
 8ce:	fc4e                	sd	s3,56(sp)
 8d0:	f852                	sd	s4,48(sp)
 8d2:	f456                	sd	s5,40(sp)
 8d4:	f05a                	sd	s6,32(sp)
 8d6:	ec5e                	sd	s7,24(sp)
 8d8:	e862                	sd	s8,16(sp)
 8da:	e466                	sd	s9,8(sp)
 8dc:	8b2a                	mv	s6,a0
 8de:	8a2e                	mv	s4,a1
 8e0:	8bb2                	mv	s7,a2
  state = 0;
 8e2:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 8e4:	4481                	li	s1,0
 8e6:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 8e8:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 8ec:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 8f0:	06c00c93          	li	s9,108
 8f4:	a005                	j	914 <vprintf+0x5a>
        putc(fd, c0);
 8f6:	85ca                	mv	a1,s2
 8f8:	855a                	mv	a0,s6
 8fa:	efbff0ef          	jal	7f4 <putc>
 8fe:	a019                	j	904 <vprintf+0x4a>
    } else if(state == '%'){
 900:	03598263          	beq	s3,s5,924 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 904:	2485                	addiw	s1,s1,1
 906:	8726                	mv	a4,s1
 908:	009a07b3          	add	a5,s4,s1
 90c:	0007c903          	lbu	s2,0(a5)
 910:	20090c63          	beqz	s2,b28 <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
 914:	0009079b          	sext.w	a5,s2
    if(state == 0){
 918:	fe0994e3          	bnez	s3,900 <vprintf+0x46>
      if(c0 == '%'){
 91c:	fd579de3          	bne	a5,s5,8f6 <vprintf+0x3c>
        state = '%';
 920:	89be                	mv	s3,a5
 922:	b7cd                	j	904 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 924:	00ea06b3          	add	a3,s4,a4
 928:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 92c:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 92e:	c681                	beqz	a3,936 <vprintf+0x7c>
 930:	9752                	add	a4,a4,s4
 932:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 936:	03878f63          	beq	a5,s8,974 <vprintf+0xba>
      } else if(c0 == 'l' && c1 == 'd'){
 93a:	05978963          	beq	a5,s9,98c <vprintf+0xd2>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 93e:	07500713          	li	a4,117
 942:	0ee78363          	beq	a5,a4,a28 <vprintf+0x16e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 946:	07800713          	li	a4,120
 94a:	12e78563          	beq	a5,a4,a74 <vprintf+0x1ba>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 94e:	07000713          	li	a4,112
 952:	14e78a63          	beq	a5,a4,aa6 <vprintf+0x1ec>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
 956:	07300713          	li	a4,115
 95a:	18e78a63          	beq	a5,a4,aee <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 95e:	02500713          	li	a4,37
 962:	04e79563          	bne	a5,a4,9ac <vprintf+0xf2>
        putc(fd, '%');
 966:	02500593          	li	a1,37
 96a:	855a                	mv	a0,s6
 96c:	e89ff0ef          	jal	7f4 <putc>
        /* Unknown % sequence.  Print it to draw attention. */
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
 970:	4981                	li	s3,0
 972:	bf49                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 974:	008b8913          	addi	s2,s7,8
 978:	4685                	li	a3,1
 97a:	4629                	li	a2,10
 97c:	000ba583          	lw	a1,0(s7)
 980:	855a                	mv	a0,s6
 982:	e91ff0ef          	jal	812 <printint>
 986:	8bca                	mv	s7,s2
      state = 0;
 988:	4981                	li	s3,0
 98a:	bfad                	j	904 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 98c:	06400793          	li	a5,100
 990:	02f68963          	beq	a3,a5,9c2 <vprintf+0x108>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 994:	06c00793          	li	a5,108
 998:	04f68263          	beq	a3,a5,9dc <vprintf+0x122>
      } else if(c0 == 'l' && c1 == 'u'){
 99c:	07500793          	li	a5,117
 9a0:	0af68063          	beq	a3,a5,a40 <vprintf+0x186>
      } else if(c0 == 'l' && c1 == 'x'){
 9a4:	07800793          	li	a5,120
 9a8:	0ef68263          	beq	a3,a5,a8c <vprintf+0x1d2>
        putc(fd, '%');
 9ac:	02500593          	li	a1,37
 9b0:	855a                	mv	a0,s6
 9b2:	e43ff0ef          	jal	7f4 <putc>
        putc(fd, c0);
 9b6:	85ca                	mv	a1,s2
 9b8:	855a                	mv	a0,s6
 9ba:	e3bff0ef          	jal	7f4 <putc>
      state = 0;
 9be:	4981                	li	s3,0
 9c0:	b791                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 9c2:	008b8913          	addi	s2,s7,8
 9c6:	4685                	li	a3,1
 9c8:	4629                	li	a2,10
 9ca:	000ba583          	lw	a1,0(s7)
 9ce:	855a                	mv	a0,s6
 9d0:	e43ff0ef          	jal	812 <printint>
        i += 1;
 9d4:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 9d6:	8bca                	mv	s7,s2
      state = 0;
 9d8:	4981                	li	s3,0
        i += 1;
 9da:	b72d                	j	904 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 9dc:	06400793          	li	a5,100
 9e0:	02f60763          	beq	a2,a5,a0e <vprintf+0x154>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 9e4:	07500793          	li	a5,117
 9e8:	06f60963          	beq	a2,a5,a5a <vprintf+0x1a0>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 9ec:	07800793          	li	a5,120
 9f0:	faf61ee3          	bne	a2,a5,9ac <vprintf+0xf2>
        printint(fd, va_arg(ap, uint64), 16, 0);
 9f4:	008b8913          	addi	s2,s7,8
 9f8:	4681                	li	a3,0
 9fa:	4641                	li	a2,16
 9fc:	000ba583          	lw	a1,0(s7)
 a00:	855a                	mv	a0,s6
 a02:	e11ff0ef          	jal	812 <printint>
        i += 2;
 a06:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 a08:	8bca                	mv	s7,s2
      state = 0;
 a0a:	4981                	li	s3,0
        i += 2;
 a0c:	bde5                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 a0e:	008b8913          	addi	s2,s7,8
 a12:	4685                	li	a3,1
 a14:	4629                	li	a2,10
 a16:	000ba583          	lw	a1,0(s7)
 a1a:	855a                	mv	a0,s6
 a1c:	df7ff0ef          	jal	812 <printint>
        i += 2;
 a20:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 a22:	8bca                	mv	s7,s2
      state = 0;
 a24:	4981                	li	s3,0
        i += 2;
 a26:	bdf9                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 0);
 a28:	008b8913          	addi	s2,s7,8
 a2c:	4681                	li	a3,0
 a2e:	4629                	li	a2,10
 a30:	000ba583          	lw	a1,0(s7)
 a34:	855a                	mv	a0,s6
 a36:	dddff0ef          	jal	812 <printint>
 a3a:	8bca                	mv	s7,s2
      state = 0;
 a3c:	4981                	li	s3,0
 a3e:	b5d9                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a40:	008b8913          	addi	s2,s7,8
 a44:	4681                	li	a3,0
 a46:	4629                	li	a2,10
 a48:	000ba583          	lw	a1,0(s7)
 a4c:	855a                	mv	a0,s6
 a4e:	dc5ff0ef          	jal	812 <printint>
        i += 1;
 a52:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 a54:	8bca                	mv	s7,s2
      state = 0;
 a56:	4981                	li	s3,0
        i += 1;
 a58:	b575                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 a5a:	008b8913          	addi	s2,s7,8
 a5e:	4681                	li	a3,0
 a60:	4629                	li	a2,10
 a62:	000ba583          	lw	a1,0(s7)
 a66:	855a                	mv	a0,s6
 a68:	dabff0ef          	jal	812 <printint>
        i += 2;
 a6c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 a6e:	8bca                	mv	s7,s2
      state = 0;
 a70:	4981                	li	s3,0
        i += 2;
 a72:	bd49                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 16, 0);
 a74:	008b8913          	addi	s2,s7,8
 a78:	4681                	li	a3,0
 a7a:	4641                	li	a2,16
 a7c:	000ba583          	lw	a1,0(s7)
 a80:	855a                	mv	a0,s6
 a82:	d91ff0ef          	jal	812 <printint>
 a86:	8bca                	mv	s7,s2
      state = 0;
 a88:	4981                	li	s3,0
 a8a:	bdad                	j	904 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a8c:	008b8913          	addi	s2,s7,8
 a90:	4681                	li	a3,0
 a92:	4641                	li	a2,16
 a94:	000ba583          	lw	a1,0(s7)
 a98:	855a                	mv	a0,s6
 a9a:	d79ff0ef          	jal	812 <printint>
        i += 1;
 a9e:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 aa0:	8bca                	mv	s7,s2
      state = 0;
 aa2:	4981                	li	s3,0
        i += 1;
 aa4:	b585                	j	904 <vprintf+0x4a>
 aa6:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 aa8:	008b8d13          	addi	s10,s7,8
 aac:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 ab0:	03000593          	li	a1,48
 ab4:	855a                	mv	a0,s6
 ab6:	d3fff0ef          	jal	7f4 <putc>
  putc(fd, 'x');
 aba:	07800593          	li	a1,120
 abe:	855a                	mv	a0,s6
 ac0:	d35ff0ef          	jal	7f4 <putc>
 ac4:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 ac6:	00000b97          	auipc	s7,0x0
 aca:	342b8b93          	addi	s7,s7,834 # e08 <digits>
 ace:	03c9d793          	srli	a5,s3,0x3c
 ad2:	97de                	add	a5,a5,s7
 ad4:	0007c583          	lbu	a1,0(a5)
 ad8:	855a                	mv	a0,s6
 ada:	d1bff0ef          	jal	7f4 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 ade:	0992                	slli	s3,s3,0x4
 ae0:	397d                	addiw	s2,s2,-1
 ae2:	fe0916e3          	bnez	s2,ace <vprintf+0x214>
        printptr(fd, va_arg(ap, uint64));
 ae6:	8bea                	mv	s7,s10
      state = 0;
 ae8:	4981                	li	s3,0
 aea:	6d02                	ld	s10,0(sp)
 aec:	bd21                	j	904 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 aee:	008b8993          	addi	s3,s7,8
 af2:	000bb903          	ld	s2,0(s7)
 af6:	00090f63          	beqz	s2,b14 <vprintf+0x25a>
        for(; *s; s++)
 afa:	00094583          	lbu	a1,0(s2)
 afe:	c195                	beqz	a1,b22 <vprintf+0x268>
          putc(fd, *s);
 b00:	855a                	mv	a0,s6
 b02:	cf3ff0ef          	jal	7f4 <putc>
        for(; *s; s++)
 b06:	0905                	addi	s2,s2,1
 b08:	00094583          	lbu	a1,0(s2)
 b0c:	f9f5                	bnez	a1,b00 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 b0e:	8bce                	mv	s7,s3
      state = 0;
 b10:	4981                	li	s3,0
 b12:	bbcd                	j	904 <vprintf+0x4a>
          s = "(null)";
 b14:	00000917          	auipc	s2,0x0
 b18:	2ec90913          	addi	s2,s2,748 # e00 <malloc+0x1e8>
        for(; *s; s++)
 b1c:	02800593          	li	a1,40
 b20:	b7c5                	j	b00 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 b22:	8bce                	mv	s7,s3
      state = 0;
 b24:	4981                	li	s3,0
 b26:	bbf9                	j	904 <vprintf+0x4a>
 b28:	64a6                	ld	s1,72(sp)
 b2a:	79e2                	ld	s3,56(sp)
 b2c:	7a42                	ld	s4,48(sp)
 b2e:	7aa2                	ld	s5,40(sp)
 b30:	7b02                	ld	s6,32(sp)
 b32:	6be2                	ld	s7,24(sp)
 b34:	6c42                	ld	s8,16(sp)
 b36:	6ca2                	ld	s9,8(sp)
    }
  }
}
 b38:	60e6                	ld	ra,88(sp)
 b3a:	6446                	ld	s0,80(sp)
 b3c:	6906                	ld	s2,64(sp)
 b3e:	6125                	addi	sp,sp,96
 b40:	8082                	ret

0000000000000b42 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 b42:	715d                	addi	sp,sp,-80
 b44:	ec06                	sd	ra,24(sp)
 b46:	e822                	sd	s0,16(sp)
 b48:	1000                	addi	s0,sp,32
 b4a:	e010                	sd	a2,0(s0)
 b4c:	e414                	sd	a3,8(s0)
 b4e:	e818                	sd	a4,16(s0)
 b50:	ec1c                	sd	a5,24(s0)
 b52:	03043023          	sd	a6,32(s0)
 b56:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 b5a:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 b5e:	8622                	mv	a2,s0
 b60:	d5bff0ef          	jal	8ba <vprintf>
}
 b64:	60e2                	ld	ra,24(sp)
 b66:	6442                	ld	s0,16(sp)
 b68:	6161                	addi	sp,sp,80
 b6a:	8082                	ret

0000000000000b6c <printf>:

void
printf(const char *fmt, ...)
{
 b6c:	711d                	addi	sp,sp,-96
 b6e:	ec06                	sd	ra,24(sp)
 b70:	e822                	sd	s0,16(sp)
 b72:	1000                	addi	s0,sp,32
 b74:	e40c                	sd	a1,8(s0)
 b76:	e810                	sd	a2,16(s0)
 b78:	ec14                	sd	a3,24(s0)
 b7a:	f018                	sd	a4,32(s0)
 b7c:	f41c                	sd	a5,40(s0)
 b7e:	03043823          	sd	a6,48(s0)
 b82:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 b86:	00840613          	addi	a2,s0,8
 b8a:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 b8e:	85aa                	mv	a1,a0
 b90:	4505                	li	a0,1
 b92:	d29ff0ef          	jal	8ba <vprintf>
}
 b96:	60e2                	ld	ra,24(sp)
 b98:	6442                	ld	s0,16(sp)
 b9a:	6125                	addi	sp,sp,96
 b9c:	8082                	ret

0000000000000b9e <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 b9e:	1141                	addi	sp,sp,-16
 ba0:	e422                	sd	s0,8(sp)
 ba2:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 ba4:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 ba8:	82c1b783          	ld	a5,-2004(gp) # 1400 <freep>
 bac:	a02d                	j	bd6 <free+0x38>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 bae:	4618                	lw	a4,8(a2)
 bb0:	9f2d                	addw	a4,a4,a1
 bb2:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 bb6:	6398                	ld	a4,0(a5)
 bb8:	6310                	ld	a2,0(a4)
 bba:	a83d                	j	bf8 <free+0x5a>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 bbc:	ff852703          	lw	a4,-8(a0)
 bc0:	9f31                	addw	a4,a4,a2
 bc2:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 bc4:	ff053683          	ld	a3,-16(a0)
 bc8:	a091                	j	c0c <free+0x6e>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 bca:	6398                	ld	a4,0(a5)
 bcc:	00e7e463          	bltu	a5,a4,bd4 <free+0x36>
 bd0:	00e6ea63          	bltu	a3,a4,be4 <free+0x46>
{
 bd4:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 bd6:	fed7fae3          	bgeu	a5,a3,bca <free+0x2c>
 bda:	6398                	ld	a4,0(a5)
 bdc:	00e6e463          	bltu	a3,a4,be4 <free+0x46>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 be0:	fee7eae3          	bltu	a5,a4,bd4 <free+0x36>
  if(bp + bp->s.size == p->s.ptr){
 be4:	ff852583          	lw	a1,-8(a0)
 be8:	6390                	ld	a2,0(a5)
 bea:	02059813          	slli	a6,a1,0x20
 bee:	01c85713          	srli	a4,a6,0x1c
 bf2:	9736                	add	a4,a4,a3
 bf4:	fae60de3          	beq	a2,a4,bae <free+0x10>
    bp->s.ptr = p->s.ptr->s.ptr;
 bf8:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 bfc:	4790                	lw	a2,8(a5)
 bfe:	02061593          	slli	a1,a2,0x20
 c02:	01c5d713          	srli	a4,a1,0x1c
 c06:	973e                	add	a4,a4,a5
 c08:	fae68ae3          	beq	a3,a4,bbc <free+0x1e>
    p->s.ptr = bp->s.ptr;
 c0c:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 c0e:	82f1b623          	sd	a5,-2004(gp) # 1400 <freep>
}
 c12:	6422                	ld	s0,8(sp)
 c14:	0141                	addi	sp,sp,16
 c16:	8082                	ret

0000000000000c18 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 c18:	7139                	addi	sp,sp,-64
 c1a:	fc06                	sd	ra,56(sp)
 c1c:	f822                	sd	s0,48(sp)
 c1e:	f426                	sd	s1,40(sp)
 c20:	ec4e                	sd	s3,24(sp)
 c22:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 c24:	02051493          	slli	s1,a0,0x20
 c28:	9081                	srli	s1,s1,0x20
 c2a:	04bd                	addi	s1,s1,15
 c2c:	8091                	srli	s1,s1,0x4
 c2e:	0014899b          	addiw	s3,s1,1
 c32:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 c34:	82c1b503          	ld	a0,-2004(gp) # 1400 <freep>
 c38:	c905                	beqz	a0,c68 <malloc+0x50>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 c3a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 c3c:	4798                	lw	a4,8(a5)
 c3e:	08977663          	bgeu	a4,s1,cca <malloc+0xb2>
 c42:	f04a                	sd	s2,32(sp)
 c44:	e852                	sd	s4,16(sp)
 c46:	e456                	sd	s5,8(sp)
 c48:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 c4a:	8a4e                	mv	s4,s3
 c4c:	0009871b          	sext.w	a4,s3
 c50:	6685                	lui	a3,0x1
 c52:	00d77363          	bgeu	a4,a3,c58 <malloc+0x40>
 c56:	6a05                	lui	s4,0x1
 c58:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 c5c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 c60:	82c18913          	addi	s2,gp,-2004 # 1400 <freep>
  if(p == (char*)-1)
 c64:	5afd                	li	s5,-1
 c66:	a835                	j	ca2 <malloc+0x8a>
 c68:	f04a                	sd	s2,32(sp)
 c6a:	e852                	sd	s4,16(sp)
 c6c:	e456                	sd	s5,8(sp)
 c6e:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 c70:	00009797          	auipc	a5,0x9
 c74:	89878793          	addi	a5,a5,-1896 # 9508 <base>
 c78:	82f1b623          	sd	a5,-2004(gp) # 1400 <freep>
 c7c:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 c7e:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 c82:	b7e1                	j	c4a <malloc+0x32>
        prevp->s.ptr = p->s.ptr;
 c84:	6398                	ld	a4,0(a5)
 c86:	e118                	sd	a4,0(a0)
 c88:	a8a9                	j	ce2 <malloc+0xca>
  hp->s.size = nu;
 c8a:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 c8e:	0541                	addi	a0,a0,16
 c90:	f0fff0ef          	jal	b9e <free>
  return freep;
 c94:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 c98:	cd39                	beqz	a0,cf6 <malloc+0xde>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 c9a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 c9c:	4798                	lw	a4,8(a5)
 c9e:	02977263          	bgeu	a4,s1,cc2 <malloc+0xaa>
    if(p == freep)
 ca2:	00093703          	ld	a4,0(s2)
 ca6:	853e                	mv	a0,a5
 ca8:	fef719e3          	bne	a4,a5,c9a <malloc+0x82>
  p = sbrk(nu * sizeof(Header));
 cac:	8552                	mv	a0,s4
 cae:	b0fff0ef          	jal	7bc <sbrk>
  if(p == (char*)-1)
 cb2:	fd551ce3          	bne	a0,s5,c8a <malloc+0x72>
        return 0;
 cb6:	4501                	li	a0,0
 cb8:	7902                	ld	s2,32(sp)
 cba:	6a42                	ld	s4,16(sp)
 cbc:	6aa2                	ld	s5,8(sp)
 cbe:	6b02                	ld	s6,0(sp)
 cc0:	a02d                	j	cea <malloc+0xd2>
 cc2:	7902                	ld	s2,32(sp)
 cc4:	6a42                	ld	s4,16(sp)
 cc6:	6aa2                	ld	s5,8(sp)
 cc8:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 cca:	fae48de3          	beq	s1,a4,c84 <malloc+0x6c>
        p->s.size -= nunits;
 cce:	4137073b          	subw	a4,a4,s3
 cd2:	c798                	sw	a4,8(a5)
        p += p->s.size;
 cd4:	02071693          	slli	a3,a4,0x20
 cd8:	01c6d713          	srli	a4,a3,0x1c
 cdc:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 cde:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 ce2:	82a1b623          	sd	a0,-2004(gp) # 1400 <freep>
      return (void*)(p + 1);
 ce6:	01078513          	addi	a0,a5,16
  }
}
 cea:	70e2                	ld	ra,56(sp)
 cec:	7442                	ld	s0,48(sp)
 cee:	74a2                	ld	s1,40(sp)
 cf0:	69e2                	ld	s3,24(sp)
 cf2:	6121                	addi	sp,sp,64
 cf4:	8082                	ret
 cf6:	7902                	ld	s2,32(sp)
 cf8:	6a42                	ld	s4,16(sp)
 cfa:	6aa2                	ld	s5,8(sp)
 cfc:	6b02                	ld	s6,0(sp)
 cfe:	b7f5                	j	cea <malloc+0xd2>
