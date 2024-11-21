
user/_schedtest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <rand>:
#include "user/user.h"


/* Random number generator */
unsigned int next = 1;
int rand(void) {
   0:	1141                	addi	sp,sp,-16
   2:	e422                	sd	s0,8(sp)
   4:	0800                	addi	s0,sp,16
  next = next * 1103515245 + 12345;
   6:	00001717          	auipc	a4,0x1
   a:	ffa70713          	addi	a4,a4,-6 # 1000 <next>
   e:	431c                	lw	a5,0(a4)
  10:	41c65537          	lui	a0,0x41c65
  14:	e6d5051b          	addiw	a0,a0,-403 # 41c64e6d <base+0x41c63e4d>
  18:	02f5053b          	mulw	a0,a0,a5
  1c:	678d                	lui	a5,0x3
  1e:	0397879b          	addiw	a5,a5,57 # 3039 <base+0x2019>
  22:	9d3d                	addw	a0,a0,a5
  24:	c308                	sw	a0,0(a4)
  return (unsigned int)(next / 65536) % 32768;
  26:	1506                	slli	a0,a0,0x21
}
  28:	9145                	srli	a0,a0,0x31
  2a:	6422                	ld	s0,8(sp)
  2c:	0141                	addi	sp,sp,16
  2e:	8082                	ret

0000000000000030 <srand>:

void srand(unsigned int seed) {
  30:	1141                	addi	sp,sp,-16
  32:	e422                	sd	s0,8(sp)
  34:	0800                	addi	s0,sp,16
  next = seed;
  36:	00001797          	auipc	a5,0x1
  3a:	fca7a523          	sw	a0,-54(a5) # 1000 <next>
}
  3e:	6422                	ld	s0,8(sp)
  40:	0141                	addi	sp,sp,16
  42:	8082                	ret

0000000000000044 <Square>:

int Square(int N) {
  44:	1101                	addi	sp,sp,-32
  46:	ec06                	sd	ra,24(sp)
  48:	e822                	sd	s0,16(sp)
  4a:	e426                	sd	s1,8(sp)
  4c:	1000                	addi	s0,sp,32
  4e:	84aa                	mv	s1,a0
  if (N == 0) {
  50:	e519                	bnez	a0,5e <Square+0x1a>
    return 0;
  }
  return Square(N - 1) + N + N - 1;
}
  52:	8526                	mv	a0,s1
  54:	60e2                	ld	ra,24(sp)
  56:	6442                	ld	s0,16(sp)
  58:	64a2                	ld	s1,8(sp)
  5a:	6105                	addi	sp,sp,32
  5c:	8082                	ret
  return Square(N - 1) + N + N - 1;
  5e:	357d                	addiw	a0,a0,-1
  60:	fe5ff0ef          	jal	44 <Square>
  64:	9d25                	addw	a0,a0,s1
  66:	9ca9                	addw	s1,s1,a0
  68:	34fd                	addiw	s1,s1,-1
  6a:	b7e5                	j	52 <Square+0xe>

000000000000006c <compute_and_sleep>:

void compute_and_sleep(int process_id, int max_sleep_time, int max_square_calls) {
  6c:	7139                	addi	sp,sp,-64
  6e:	fc06                	sd	ra,56(sp)
  70:	f822                	sd	s0,48(sp)
  72:	f426                	sd	s1,40(sp)
  74:	ec4e                	sd	s3,24(sp)
  76:	e852                	sd	s4,16(sp)
  78:	e05a                	sd	s6,0(sp)
  7a:	0080                	addi	s0,sp,64
  7c:	89aa                	mv	s3,a0
  7e:	84ae                	mv	s1,a1
  80:	8a32                	mv	s4,a2
  /* Generate random sleep time and number of square calls */
  int sleep_time = rand() % max_sleep_time + 1;
  82:	f7fff0ef          	jal	0 <rand>
  86:	029564bb          	remw	s1,a0,s1
  8a:	2485                	addiw	s1,s1,1
  8c:	00048b1b          	sext.w	s6,s1
  int num_squares = rand() % max_square_calls + 1;
  90:	f71ff0ef          	jal	0 <rand>
  94:	03456a3b          	remw	s4,a0,s4

  sleep(sleep_time * 100);
  98:	06400513          	li	a0,100
  9c:	0295053b          	mulw	a0,a0,s1
  a0:	3f8000ef          	jal	498 <sleep>

   for (int i = 0; i < num_squares; i++) {
  a4:	020a4b63          	bltz	s4,da <compute_and_sleep+0x6e>
  a8:	f04a                	sd	s2,32(sp)
  aa:	e456                	sd	s5,8(sp)
  ac:	4901                	li	s2,0
    int result = Square(10);
    acquire_lock();
    printf("Process %d: Square(10) = %d\n", process_id, result);
  ae:	00001a97          	auipc	s5,0x1
  b2:	942a8a93          	addi	s5,s5,-1726 # 9f0 <malloc+0xfc>
    int result = Square(10);
  b6:	4529                	li	a0,10
  b8:	f8dff0ef          	jal	44 <Square>
  bc:	84aa                	mv	s1,a0
    acquire_lock();
  be:	3f2000ef          	jal	4b0 <acquire_lock>
    printf("Process %d: Square(10) = %d\n", process_id, result);
  c2:	8626                	mv	a2,s1
  c4:	85ce                	mv	a1,s3
  c6:	8556                	mv	a0,s5
  c8:	778000ef          	jal	840 <printf>
    release_lock();
  cc:	3ec000ef          	jal	4b8 <release_lock>
   for (int i = 0; i < num_squares; i++) {
  d0:	2905                	addiw	s2,s2,1
  d2:	ff2a52e3          	bge	s4,s2,b6 <compute_and_sleep+0x4a>
  d6:	7902                	ld	s2,32(sp)
  d8:	6aa2                	ld	s5,8(sp)
  }


  acquire_lock();
  da:	3d6000ef          	jal	4b0 <acquire_lock>
  printf("Process %d: Sleeping for %d seconds.\n", process_id, sleep_time);
  de:	865a                	mv	a2,s6
  e0:	85ce                	mv	a1,s3
  e2:	00001517          	auipc	a0,0x1
  e6:	93650513          	addi	a0,a0,-1738 # a18 <malloc+0x124>
  ea:	756000ef          	jal	840 <printf>
  release_lock();
  ee:	3ca000ef          	jal	4b8 <release_lock>

  acquire_lock();
  f2:	3be000ef          	jal	4b0 <acquire_lock>
  printf("Process %d: Finished computation.\n", process_id);
  f6:	85ce                	mv	a1,s3
  f8:	00001517          	auipc	a0,0x1
  fc:	94850513          	addi	a0,a0,-1720 # a40 <malloc+0x14c>
 100:	740000ef          	jal	840 <printf>
  release_lock();
 104:	3b4000ef          	jal	4b8 <release_lock>
}
 108:	70e2                	ld	ra,56(sp)
 10a:	7442                	ld	s0,48(sp)
 10c:	74a2                	ld	s1,40(sp)
 10e:	69e2                	ld	s3,24(sp)
 110:	6a42                	ld	s4,16(sp)
 112:	6b02                	ld	s6,0(sp)
 114:	6121                	addi	sp,sp,64
 116:	8082                	ret

0000000000000118 <main>:

int main(int argc, char *argv[]) {
 118:	1101                	addi	sp,sp,-32
 11a:	ec06                	sd	ra,24(sp)
 11c:	e822                	sd	s0,16(sp)
 11e:	e426                	sd	s1,8(sp)
 120:	1000                	addi	s0,sp,32
  int num_processes = 3;
  int max_sleep_time = 5;
  int max_square_calls = 10;

  srand(getpid() + uptime());  /* Seed the random number generator */
 122:	366000ef          	jal	488 <getpid>
 126:	84aa                	mv	s1,a0
 128:	378000ef          	jal	4a0 <uptime>
 12c:	9ca9                	addw	s1,s1,a0
  next = seed;
 12e:	00001797          	auipc	a5,0x1
 132:	ec97a923          	sw	s1,-302(a5) # 1000 <next>

  printf("Starting scheduler test...\n");
 136:	00001517          	auipc	a0,0x1
 13a:	93250513          	addi	a0,a0,-1742 # a68 <malloc+0x174>
 13e:	702000ef          	jal	840 <printf>
 142:	448d                	li	s1,3

  for (int i = 0; i < num_processes; i++) {
    int pid = fork();
 144:	2bc000ef          	jal	400 <fork>
    if (pid < 0) {
 148:	02054963          	bltz	a0,17a <main+0x62>
      printf("Fork failed\n");
      exit(1);
    } else if (pid == 0) {
 14c:	c121                	beqz	a0,18c <main+0x74>
  for (int i = 0; i < num_processes; i++) {
 14e:	34fd                	addiw	s1,s1,-1
 150:	f8f5                	bnez	s1,144 <main+0x2c>
      exit(0);
    }
  }

  for (int i = 0; i < num_processes; i++) {
    wait(0);
 152:	4501                	li	a0,0
 154:	2bc000ef          	jal	410 <wait>
 158:	4501                	li	a0,0
 15a:	2b6000ef          	jal	410 <wait>
 15e:	4501                	li	a0,0
 160:	2b0000ef          	jal	410 <wait>
  }

  printf("Scheduler test completed.\n");
 164:	00001517          	auipc	a0,0x1
 168:	93450513          	addi	a0,a0,-1740 # a98 <malloc+0x1a4>
 16c:	6d4000ef          	jal	840 <printf>
  cleanup_run_queue();
 170:	350000ef          	jal	4c0 <cleanup_run_queue>

  exit(0);
 174:	4501                	li	a0,0
 176:	292000ef          	jal	408 <exit>
      printf("Fork failed\n");
 17a:	00001517          	auipc	a0,0x1
 17e:	90e50513          	addi	a0,a0,-1778 # a88 <malloc+0x194>
 182:	6be000ef          	jal	840 <printf>
      exit(1);
 186:	4505                	li	a0,1
 188:	280000ef          	jal	408 <exit>
      compute_and_sleep(getpid(), max_sleep_time, max_square_calls);
 18c:	2fc000ef          	jal	488 <getpid>
 190:	4629                	li	a2,10
 192:	4595                	li	a1,5
 194:	ed9ff0ef          	jal	6c <compute_and_sleep>
      exit(0);
 198:	4501                	li	a0,0
 19a:	26e000ef          	jal	408 <exit>

000000000000019e <start>:
/* */
/* wrapper so that it's OK if main() does not call exit(). */
/* */
void
start()
{
 19e:	1141                	addi	sp,sp,-16
 1a0:	e406                	sd	ra,8(sp)
 1a2:	e022                	sd	s0,0(sp)
 1a4:	0800                	addi	s0,sp,16
  extern int main();
  main();
 1a6:	f73ff0ef          	jal	118 <main>
  exit(0);
 1aa:	4501                	li	a0,0
 1ac:	25c000ef          	jal	408 <exit>

00000000000001b0 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 1b0:	1141                	addi	sp,sp,-16
 1b2:	e422                	sd	s0,8(sp)
 1b4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 1b6:	87aa                	mv	a5,a0
 1b8:	0585                	addi	a1,a1,1
 1ba:	0785                	addi	a5,a5,1
 1bc:	fff5c703          	lbu	a4,-1(a1)
 1c0:	fee78fa3          	sb	a4,-1(a5)
 1c4:	fb75                	bnez	a4,1b8 <strcpy+0x8>
    ;
  return os;
}
 1c6:	6422                	ld	s0,8(sp)
 1c8:	0141                	addi	sp,sp,16
 1ca:	8082                	ret

00000000000001cc <strcmp>:

int
strcmp(const char *p, const char *q)
{
 1cc:	1141                	addi	sp,sp,-16
 1ce:	e422                	sd	s0,8(sp)
 1d0:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 1d2:	00054783          	lbu	a5,0(a0)
 1d6:	cb91                	beqz	a5,1ea <strcmp+0x1e>
 1d8:	0005c703          	lbu	a4,0(a1)
 1dc:	00f71763          	bne	a4,a5,1ea <strcmp+0x1e>
    p++, q++;
 1e0:	0505                	addi	a0,a0,1
 1e2:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 1e4:	00054783          	lbu	a5,0(a0)
 1e8:	fbe5                	bnez	a5,1d8 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 1ea:	0005c503          	lbu	a0,0(a1)
}
 1ee:	40a7853b          	subw	a0,a5,a0
 1f2:	6422                	ld	s0,8(sp)
 1f4:	0141                	addi	sp,sp,16
 1f6:	8082                	ret

00000000000001f8 <strlen>:

uint
strlen(const char *s)
{
 1f8:	1141                	addi	sp,sp,-16
 1fa:	e422                	sd	s0,8(sp)
 1fc:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 1fe:	00054783          	lbu	a5,0(a0)
 202:	cf91                	beqz	a5,21e <strlen+0x26>
 204:	0505                	addi	a0,a0,1
 206:	87aa                	mv	a5,a0
 208:	86be                	mv	a3,a5
 20a:	0785                	addi	a5,a5,1
 20c:	fff7c703          	lbu	a4,-1(a5)
 210:	ff65                	bnez	a4,208 <strlen+0x10>
 212:	40a6853b          	subw	a0,a3,a0
 216:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 218:	6422                	ld	s0,8(sp)
 21a:	0141                	addi	sp,sp,16
 21c:	8082                	ret
  for(n = 0; s[n]; n++)
 21e:	4501                	li	a0,0
 220:	bfe5                	j	218 <strlen+0x20>

0000000000000222 <memset>:

void*
memset(void *dst, int c, uint n)
{
 222:	1141                	addi	sp,sp,-16
 224:	e422                	sd	s0,8(sp)
 226:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 228:	ca19                	beqz	a2,23e <memset+0x1c>
 22a:	87aa                	mv	a5,a0
 22c:	1602                	slli	a2,a2,0x20
 22e:	9201                	srli	a2,a2,0x20
 230:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 234:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 238:	0785                	addi	a5,a5,1
 23a:	fee79de3          	bne	a5,a4,234 <memset+0x12>
  }
  return dst;
}
 23e:	6422                	ld	s0,8(sp)
 240:	0141                	addi	sp,sp,16
 242:	8082                	ret

0000000000000244 <strchr>:

char*
strchr(const char *s, char c)
{
 244:	1141                	addi	sp,sp,-16
 246:	e422                	sd	s0,8(sp)
 248:	0800                	addi	s0,sp,16
  for(; *s; s++)
 24a:	00054783          	lbu	a5,0(a0)
 24e:	cb99                	beqz	a5,264 <strchr+0x20>
    if(*s == c)
 250:	00f58763          	beq	a1,a5,25e <strchr+0x1a>
  for(; *s; s++)
 254:	0505                	addi	a0,a0,1
 256:	00054783          	lbu	a5,0(a0)
 25a:	fbfd                	bnez	a5,250 <strchr+0xc>
      return (char*)s;
  return 0;
 25c:	4501                	li	a0,0
}
 25e:	6422                	ld	s0,8(sp)
 260:	0141                	addi	sp,sp,16
 262:	8082                	ret
  return 0;
 264:	4501                	li	a0,0
 266:	bfe5                	j	25e <strchr+0x1a>

0000000000000268 <gets>:

char*
gets(char *buf, int max)
{
 268:	711d                	addi	sp,sp,-96
 26a:	ec86                	sd	ra,88(sp)
 26c:	e8a2                	sd	s0,80(sp)
 26e:	e4a6                	sd	s1,72(sp)
 270:	e0ca                	sd	s2,64(sp)
 272:	fc4e                	sd	s3,56(sp)
 274:	f852                	sd	s4,48(sp)
 276:	f456                	sd	s5,40(sp)
 278:	f05a                	sd	s6,32(sp)
 27a:	ec5e                	sd	s7,24(sp)
 27c:	1080                	addi	s0,sp,96
 27e:	8baa                	mv	s7,a0
 280:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 282:	892a                	mv	s2,a0
 284:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 286:	4aa9                	li	s5,10
 288:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 28a:	89a6                	mv	s3,s1
 28c:	2485                	addiw	s1,s1,1
 28e:	0344d663          	bge	s1,s4,2ba <gets+0x52>
    cc = read(0, &c, 1);
 292:	4605                	li	a2,1
 294:	faf40593          	addi	a1,s0,-81
 298:	4501                	li	a0,0
 29a:	186000ef          	jal	420 <read>
    if(cc < 1)
 29e:	00a05e63          	blez	a0,2ba <gets+0x52>
    buf[i++] = c;
 2a2:	faf44783          	lbu	a5,-81(s0)
 2a6:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 2aa:	01578763          	beq	a5,s5,2b8 <gets+0x50>
 2ae:	0905                	addi	s2,s2,1
 2b0:	fd679de3          	bne	a5,s6,28a <gets+0x22>
    buf[i++] = c;
 2b4:	89a6                	mv	s3,s1
 2b6:	a011                	j	2ba <gets+0x52>
 2b8:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 2ba:	99de                	add	s3,s3,s7
 2bc:	00098023          	sb	zero,0(s3)
  return buf;
}
 2c0:	855e                	mv	a0,s7
 2c2:	60e6                	ld	ra,88(sp)
 2c4:	6446                	ld	s0,80(sp)
 2c6:	64a6                	ld	s1,72(sp)
 2c8:	6906                	ld	s2,64(sp)
 2ca:	79e2                	ld	s3,56(sp)
 2cc:	7a42                	ld	s4,48(sp)
 2ce:	7aa2                	ld	s5,40(sp)
 2d0:	7b02                	ld	s6,32(sp)
 2d2:	6be2                	ld	s7,24(sp)
 2d4:	6125                	addi	sp,sp,96
 2d6:	8082                	ret

00000000000002d8 <stat>:

int
stat(const char *n, struct stat *st)
{
 2d8:	1101                	addi	sp,sp,-32
 2da:	ec06                	sd	ra,24(sp)
 2dc:	e822                	sd	s0,16(sp)
 2de:	e04a                	sd	s2,0(sp)
 2e0:	1000                	addi	s0,sp,32
 2e2:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 2e4:	4581                	li	a1,0
 2e6:	162000ef          	jal	448 <open>
  if(fd < 0)
 2ea:	02054263          	bltz	a0,30e <stat+0x36>
 2ee:	e426                	sd	s1,8(sp)
 2f0:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 2f2:	85ca                	mv	a1,s2
 2f4:	16c000ef          	jal	460 <fstat>
 2f8:	892a                	mv	s2,a0
  close(fd);
 2fa:	8526                	mv	a0,s1
 2fc:	134000ef          	jal	430 <close>
  return r;
 300:	64a2                	ld	s1,8(sp)
}
 302:	854a                	mv	a0,s2
 304:	60e2                	ld	ra,24(sp)
 306:	6442                	ld	s0,16(sp)
 308:	6902                	ld	s2,0(sp)
 30a:	6105                	addi	sp,sp,32
 30c:	8082                	ret
    return -1;
 30e:	597d                	li	s2,-1
 310:	bfcd                	j	302 <stat+0x2a>

0000000000000312 <atoi>:

int
atoi(const char *s)
{
 312:	1141                	addi	sp,sp,-16
 314:	e422                	sd	s0,8(sp)
 316:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 318:	00054683          	lbu	a3,0(a0)
 31c:	fd06879b          	addiw	a5,a3,-48
 320:	0ff7f793          	zext.b	a5,a5
 324:	4625                	li	a2,9
 326:	02f66863          	bltu	a2,a5,356 <atoi+0x44>
 32a:	872a                	mv	a4,a0
  n = 0;
 32c:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 32e:	0705                	addi	a4,a4,1
 330:	0025179b          	slliw	a5,a0,0x2
 334:	9fa9                	addw	a5,a5,a0
 336:	0017979b          	slliw	a5,a5,0x1
 33a:	9fb5                	addw	a5,a5,a3
 33c:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 340:	00074683          	lbu	a3,0(a4)
 344:	fd06879b          	addiw	a5,a3,-48
 348:	0ff7f793          	zext.b	a5,a5
 34c:	fef671e3          	bgeu	a2,a5,32e <atoi+0x1c>
  return n;
}
 350:	6422                	ld	s0,8(sp)
 352:	0141                	addi	sp,sp,16
 354:	8082                	ret
  n = 0;
 356:	4501                	li	a0,0
 358:	bfe5                	j	350 <atoi+0x3e>

000000000000035a <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 35a:	1141                	addi	sp,sp,-16
 35c:	e422                	sd	s0,8(sp)
 35e:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 360:	02b57463          	bgeu	a0,a1,388 <memmove+0x2e>
    while(n-- > 0)
 364:	00c05f63          	blez	a2,382 <memmove+0x28>
 368:	1602                	slli	a2,a2,0x20
 36a:	9201                	srli	a2,a2,0x20
 36c:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 370:	872a                	mv	a4,a0
      *dst++ = *src++;
 372:	0585                	addi	a1,a1,1
 374:	0705                	addi	a4,a4,1
 376:	fff5c683          	lbu	a3,-1(a1)
 37a:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 37e:	fef71ae3          	bne	a4,a5,372 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 382:	6422                	ld	s0,8(sp)
 384:	0141                	addi	sp,sp,16
 386:	8082                	ret
    dst += n;
 388:	00c50733          	add	a4,a0,a2
    src += n;
 38c:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 38e:	fec05ae3          	blez	a2,382 <memmove+0x28>
 392:	fff6079b          	addiw	a5,a2,-1
 396:	1782                	slli	a5,a5,0x20
 398:	9381                	srli	a5,a5,0x20
 39a:	fff7c793          	not	a5,a5
 39e:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 3a0:	15fd                	addi	a1,a1,-1
 3a2:	177d                	addi	a4,a4,-1
 3a4:	0005c683          	lbu	a3,0(a1)
 3a8:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 3ac:	fee79ae3          	bne	a5,a4,3a0 <memmove+0x46>
 3b0:	bfc9                	j	382 <memmove+0x28>

00000000000003b2 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 3b2:	1141                	addi	sp,sp,-16
 3b4:	e422                	sd	s0,8(sp)
 3b6:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 3b8:	ca05                	beqz	a2,3e8 <memcmp+0x36>
 3ba:	fff6069b          	addiw	a3,a2,-1
 3be:	1682                	slli	a3,a3,0x20
 3c0:	9281                	srli	a3,a3,0x20
 3c2:	0685                	addi	a3,a3,1
 3c4:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 3c6:	00054783          	lbu	a5,0(a0)
 3ca:	0005c703          	lbu	a4,0(a1)
 3ce:	00e79863          	bne	a5,a4,3de <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 3d2:	0505                	addi	a0,a0,1
    p2++;
 3d4:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 3d6:	fed518e3          	bne	a0,a3,3c6 <memcmp+0x14>
  }
  return 0;
 3da:	4501                	li	a0,0
 3dc:	a019                	j	3e2 <memcmp+0x30>
      return *p1 - *p2;
 3de:	40e7853b          	subw	a0,a5,a4
}
 3e2:	6422                	ld	s0,8(sp)
 3e4:	0141                	addi	sp,sp,16
 3e6:	8082                	ret
  return 0;
 3e8:	4501                	li	a0,0
 3ea:	bfe5                	j	3e2 <memcmp+0x30>

00000000000003ec <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 3ec:	1141                	addi	sp,sp,-16
 3ee:	e406                	sd	ra,8(sp)
 3f0:	e022                	sd	s0,0(sp)
 3f2:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 3f4:	f67ff0ef          	jal	35a <memmove>
}
 3f8:	60a2                	ld	ra,8(sp)
 3fa:	6402                	ld	s0,0(sp)
 3fc:	0141                	addi	sp,sp,16
 3fe:	8082                	ret

0000000000000400 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 400:	4885                	li	a7,1
 ecall
 402:	00000073          	ecall
 ret
 406:	8082                	ret

0000000000000408 <exit>:
.global exit
exit:
 li a7, SYS_exit
 408:	4889                	li	a7,2
 ecall
 40a:	00000073          	ecall
 ret
 40e:	8082                	ret

0000000000000410 <wait>:
.global wait
wait:
 li a7, SYS_wait
 410:	488d                	li	a7,3
 ecall
 412:	00000073          	ecall
 ret
 416:	8082                	ret

0000000000000418 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 418:	4891                	li	a7,4
 ecall
 41a:	00000073          	ecall
 ret
 41e:	8082                	ret

0000000000000420 <read>:
.global read
read:
 li a7, SYS_read
 420:	4895                	li	a7,5
 ecall
 422:	00000073          	ecall
 ret
 426:	8082                	ret

0000000000000428 <write>:
.global write
write:
 li a7, SYS_write
 428:	48c1                	li	a7,16
 ecall
 42a:	00000073          	ecall
 ret
 42e:	8082                	ret

0000000000000430 <close>:
.global close
close:
 li a7, SYS_close
 430:	48d5                	li	a7,21
 ecall
 432:	00000073          	ecall
 ret
 436:	8082                	ret

0000000000000438 <kill>:
.global kill
kill:
 li a7, SYS_kill
 438:	4899                	li	a7,6
 ecall
 43a:	00000073          	ecall
 ret
 43e:	8082                	ret

0000000000000440 <exec>:
.global exec
exec:
 li a7, SYS_exec
 440:	489d                	li	a7,7
 ecall
 442:	00000073          	ecall
 ret
 446:	8082                	ret

0000000000000448 <open>:
.global open
open:
 li a7, SYS_open
 448:	48bd                	li	a7,15
 ecall
 44a:	00000073          	ecall
 ret
 44e:	8082                	ret

0000000000000450 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 450:	48c5                	li	a7,17
 ecall
 452:	00000073          	ecall
 ret
 456:	8082                	ret

0000000000000458 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 458:	48c9                	li	a7,18
 ecall
 45a:	00000073          	ecall
 ret
 45e:	8082                	ret

0000000000000460 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 460:	48a1                	li	a7,8
 ecall
 462:	00000073          	ecall
 ret
 466:	8082                	ret

0000000000000468 <link>:
.global link
link:
 li a7, SYS_link
 468:	48cd                	li	a7,19
 ecall
 46a:	00000073          	ecall
 ret
 46e:	8082                	ret

0000000000000470 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 470:	48d1                	li	a7,20
 ecall
 472:	00000073          	ecall
 ret
 476:	8082                	ret

0000000000000478 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 478:	48a5                	li	a7,9
 ecall
 47a:	00000073          	ecall
 ret
 47e:	8082                	ret

0000000000000480 <dup>:
.global dup
dup:
 li a7, SYS_dup
 480:	48a9                	li	a7,10
 ecall
 482:	00000073          	ecall
 ret
 486:	8082                	ret

0000000000000488 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 488:	48ad                	li	a7,11
 ecall
 48a:	00000073          	ecall
 ret
 48e:	8082                	ret

0000000000000490 <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 490:	48b1                	li	a7,12
 ecall
 492:	00000073          	ecall
 ret
 496:	8082                	ret

0000000000000498 <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 498:	48b5                	li	a7,13
 ecall
 49a:	00000073          	ecall
 ret
 49e:	8082                	ret

00000000000004a0 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 4a0:	48b9                	li	a7,14
 ecall
 4a2:	00000073          	ecall
 ret
 4a6:	8082                	ret

00000000000004a8 <trace>:
.global trace
trace:
 li a7, SYS_trace
 4a8:	48d9                	li	a7,22
 ecall
 4aa:	00000073          	ecall
 ret
 4ae:	8082                	ret

00000000000004b0 <acquire_lock>:
.global acquire_lock
acquire_lock:
 li a7, SYS_acquire_lock
 4b0:	48e1                	li	a7,24
 ecall
 4b2:	00000073          	ecall
 ret
 4b6:	8082                	ret

00000000000004b8 <release_lock>:
.global release_lock
release_lock:
 li a7, SYS_release_lock
 4b8:	48e5                	li	a7,25
 ecall
 4ba:	00000073          	ecall
 ret
 4be:	8082                	ret

00000000000004c0 <cleanup_run_queue>:
.global cleanup_run_queue
cleanup_run_queue:
 li a7, SYS_cleanup_run_queue
 4c0:	48e9                	li	a7,26
 ecall
 4c2:	00000073          	ecall
 ret
 4c6:	8082                	ret

00000000000004c8 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 4c8:	1101                	addi	sp,sp,-32
 4ca:	ec06                	sd	ra,24(sp)
 4cc:	e822                	sd	s0,16(sp)
 4ce:	1000                	addi	s0,sp,32
 4d0:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 4d4:	4605                	li	a2,1
 4d6:	fef40593          	addi	a1,s0,-17
 4da:	f4fff0ef          	jal	428 <write>
}
 4de:	60e2                	ld	ra,24(sp)
 4e0:	6442                	ld	s0,16(sp)
 4e2:	6105                	addi	sp,sp,32
 4e4:	8082                	ret

00000000000004e6 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 4e6:	7139                	addi	sp,sp,-64
 4e8:	fc06                	sd	ra,56(sp)
 4ea:	f822                	sd	s0,48(sp)
 4ec:	f426                	sd	s1,40(sp)
 4ee:	0080                	addi	s0,sp,64
 4f0:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 4f2:	c299                	beqz	a3,4f8 <printint+0x12>
 4f4:	0805c963          	bltz	a1,586 <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 4f8:	2581                	sext.w	a1,a1
  neg = 0;
 4fa:	4881                	li	a7,0
 4fc:	fc040693          	addi	a3,s0,-64
  }

  i = 0;
 500:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 502:	2601                	sext.w	a2,a2
 504:	00000517          	auipc	a0,0x0
 508:	5bc50513          	addi	a0,a0,1468 # ac0 <digits>
 50c:	883a                	mv	a6,a4
 50e:	2705                	addiw	a4,a4,1
 510:	02c5f7bb          	remuw	a5,a1,a2
 514:	1782                	slli	a5,a5,0x20
 516:	9381                	srli	a5,a5,0x20
 518:	97aa                	add	a5,a5,a0
 51a:	0007c783          	lbu	a5,0(a5)
 51e:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 522:	0005879b          	sext.w	a5,a1
 526:	02c5d5bb          	divuw	a1,a1,a2
 52a:	0685                	addi	a3,a3,1
 52c:	fec7f0e3          	bgeu	a5,a2,50c <printint+0x26>
  if(neg)
 530:	00088c63          	beqz	a7,548 <printint+0x62>
    buf[i++] = '-';
 534:	fd070793          	addi	a5,a4,-48
 538:	00878733          	add	a4,a5,s0
 53c:	02d00793          	li	a5,45
 540:	fef70823          	sb	a5,-16(a4)
 544:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
 548:	02e05a63          	blez	a4,57c <printint+0x96>
 54c:	f04a                	sd	s2,32(sp)
 54e:	ec4e                	sd	s3,24(sp)
 550:	fc040793          	addi	a5,s0,-64
 554:	00e78933          	add	s2,a5,a4
 558:	fff78993          	addi	s3,a5,-1
 55c:	99ba                	add	s3,s3,a4
 55e:	377d                	addiw	a4,a4,-1
 560:	1702                	slli	a4,a4,0x20
 562:	9301                	srli	a4,a4,0x20
 564:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 568:	fff94583          	lbu	a1,-1(s2)
 56c:	8526                	mv	a0,s1
 56e:	f5bff0ef          	jal	4c8 <putc>
  while(--i >= 0)
 572:	197d                	addi	s2,s2,-1
 574:	ff391ae3          	bne	s2,s3,568 <printint+0x82>
 578:	7902                	ld	s2,32(sp)
 57a:	69e2                	ld	s3,24(sp)
}
 57c:	70e2                	ld	ra,56(sp)
 57e:	7442                	ld	s0,48(sp)
 580:	74a2                	ld	s1,40(sp)
 582:	6121                	addi	sp,sp,64
 584:	8082                	ret
    x = -xx;
 586:	40b005bb          	negw	a1,a1
    neg = 1;
 58a:	4885                	li	a7,1
    x = -xx;
 58c:	bf85                	j	4fc <printint+0x16>

000000000000058e <vprintf>:
}

/* Print to the given fd. Only understands %d, %x, %p, %s. */
void
vprintf(int fd, const char *fmt, va_list ap)
{
 58e:	711d                	addi	sp,sp,-96
 590:	ec86                	sd	ra,88(sp)
 592:	e8a2                	sd	s0,80(sp)
 594:	e0ca                	sd	s2,64(sp)
 596:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 598:	0005c903          	lbu	s2,0(a1)
 59c:	26090863          	beqz	s2,80c <vprintf+0x27e>
 5a0:	e4a6                	sd	s1,72(sp)
 5a2:	fc4e                	sd	s3,56(sp)
 5a4:	f852                	sd	s4,48(sp)
 5a6:	f456                	sd	s5,40(sp)
 5a8:	f05a                	sd	s6,32(sp)
 5aa:	ec5e                	sd	s7,24(sp)
 5ac:	e862                	sd	s8,16(sp)
 5ae:	e466                	sd	s9,8(sp)
 5b0:	8b2a                	mv	s6,a0
 5b2:	8a2e                	mv	s4,a1
 5b4:	8bb2                	mv	s7,a2
  state = 0;
 5b6:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 5b8:	4481                	li	s1,0
 5ba:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 5bc:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 5c0:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 5c4:	06c00c93          	li	s9,108
 5c8:	a005                	j	5e8 <vprintf+0x5a>
        putc(fd, c0);
 5ca:	85ca                	mv	a1,s2
 5cc:	855a                	mv	a0,s6
 5ce:	efbff0ef          	jal	4c8 <putc>
 5d2:	a019                	j	5d8 <vprintf+0x4a>
    } else if(state == '%'){
 5d4:	03598263          	beq	s3,s5,5f8 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 5d8:	2485                	addiw	s1,s1,1
 5da:	8726                	mv	a4,s1
 5dc:	009a07b3          	add	a5,s4,s1
 5e0:	0007c903          	lbu	s2,0(a5)
 5e4:	20090c63          	beqz	s2,7fc <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
 5e8:	0009079b          	sext.w	a5,s2
    if(state == 0){
 5ec:	fe0994e3          	bnez	s3,5d4 <vprintf+0x46>
      if(c0 == '%'){
 5f0:	fd579de3          	bne	a5,s5,5ca <vprintf+0x3c>
        state = '%';
 5f4:	89be                	mv	s3,a5
 5f6:	b7cd                	j	5d8 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 5f8:	00ea06b3          	add	a3,s4,a4
 5fc:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 600:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 602:	c681                	beqz	a3,60a <vprintf+0x7c>
 604:	9752                	add	a4,a4,s4
 606:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 60a:	03878f63          	beq	a5,s8,648 <vprintf+0xba>
      } else if(c0 == 'l' && c1 == 'd'){
 60e:	05978963          	beq	a5,s9,660 <vprintf+0xd2>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 612:	07500713          	li	a4,117
 616:	0ee78363          	beq	a5,a4,6fc <vprintf+0x16e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 61a:	07800713          	li	a4,120
 61e:	12e78563          	beq	a5,a4,748 <vprintf+0x1ba>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 622:	07000713          	li	a4,112
 626:	14e78a63          	beq	a5,a4,77a <vprintf+0x1ec>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
 62a:	07300713          	li	a4,115
 62e:	18e78a63          	beq	a5,a4,7c2 <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 632:	02500713          	li	a4,37
 636:	04e79563          	bne	a5,a4,680 <vprintf+0xf2>
        putc(fd, '%');
 63a:	02500593          	li	a1,37
 63e:	855a                	mv	a0,s6
 640:	e89ff0ef          	jal	4c8 <putc>
        /* Unknown % sequence.  Print it to draw attention. */
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
 644:	4981                	li	s3,0
 646:	bf49                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 648:	008b8913          	addi	s2,s7,8
 64c:	4685                	li	a3,1
 64e:	4629                	li	a2,10
 650:	000ba583          	lw	a1,0(s7)
 654:	855a                	mv	a0,s6
 656:	e91ff0ef          	jal	4e6 <printint>
 65a:	8bca                	mv	s7,s2
      state = 0;
 65c:	4981                	li	s3,0
 65e:	bfad                	j	5d8 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 660:	06400793          	li	a5,100
 664:	02f68963          	beq	a3,a5,696 <vprintf+0x108>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 668:	06c00793          	li	a5,108
 66c:	04f68263          	beq	a3,a5,6b0 <vprintf+0x122>
      } else if(c0 == 'l' && c1 == 'u'){
 670:	07500793          	li	a5,117
 674:	0af68063          	beq	a3,a5,714 <vprintf+0x186>
      } else if(c0 == 'l' && c1 == 'x'){
 678:	07800793          	li	a5,120
 67c:	0ef68263          	beq	a3,a5,760 <vprintf+0x1d2>
        putc(fd, '%');
 680:	02500593          	li	a1,37
 684:	855a                	mv	a0,s6
 686:	e43ff0ef          	jal	4c8 <putc>
        putc(fd, c0);
 68a:	85ca                	mv	a1,s2
 68c:	855a                	mv	a0,s6
 68e:	e3bff0ef          	jal	4c8 <putc>
      state = 0;
 692:	4981                	li	s3,0
 694:	b791                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 696:	008b8913          	addi	s2,s7,8
 69a:	4685                	li	a3,1
 69c:	4629                	li	a2,10
 69e:	000ba583          	lw	a1,0(s7)
 6a2:	855a                	mv	a0,s6
 6a4:	e43ff0ef          	jal	4e6 <printint>
        i += 1;
 6a8:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 6aa:	8bca                	mv	s7,s2
      state = 0;
 6ac:	4981                	li	s3,0
        i += 1;
 6ae:	b72d                	j	5d8 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 6b0:	06400793          	li	a5,100
 6b4:	02f60763          	beq	a2,a5,6e2 <vprintf+0x154>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 6b8:	07500793          	li	a5,117
 6bc:	06f60963          	beq	a2,a5,72e <vprintf+0x1a0>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 6c0:	07800793          	li	a5,120
 6c4:	faf61ee3          	bne	a2,a5,680 <vprintf+0xf2>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6c8:	008b8913          	addi	s2,s7,8
 6cc:	4681                	li	a3,0
 6ce:	4641                	li	a2,16
 6d0:	000ba583          	lw	a1,0(s7)
 6d4:	855a                	mv	a0,s6
 6d6:	e11ff0ef          	jal	4e6 <printint>
        i += 2;
 6da:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 6dc:	8bca                	mv	s7,s2
      state = 0;
 6de:	4981                	li	s3,0
        i += 2;
 6e0:	bde5                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6e2:	008b8913          	addi	s2,s7,8
 6e6:	4685                	li	a3,1
 6e8:	4629                	li	a2,10
 6ea:	000ba583          	lw	a1,0(s7)
 6ee:	855a                	mv	a0,s6
 6f0:	df7ff0ef          	jal	4e6 <printint>
        i += 2;
 6f4:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 6f6:	8bca                	mv	s7,s2
      state = 0;
 6f8:	4981                	li	s3,0
        i += 2;
 6fa:	bdf9                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 0);
 6fc:	008b8913          	addi	s2,s7,8
 700:	4681                	li	a3,0
 702:	4629                	li	a2,10
 704:	000ba583          	lw	a1,0(s7)
 708:	855a                	mv	a0,s6
 70a:	dddff0ef          	jal	4e6 <printint>
 70e:	8bca                	mv	s7,s2
      state = 0;
 710:	4981                	li	s3,0
 712:	b5d9                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 714:	008b8913          	addi	s2,s7,8
 718:	4681                	li	a3,0
 71a:	4629                	li	a2,10
 71c:	000ba583          	lw	a1,0(s7)
 720:	855a                	mv	a0,s6
 722:	dc5ff0ef          	jal	4e6 <printint>
        i += 1;
 726:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 728:	8bca                	mv	s7,s2
      state = 0;
 72a:	4981                	li	s3,0
        i += 1;
 72c:	b575                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 72e:	008b8913          	addi	s2,s7,8
 732:	4681                	li	a3,0
 734:	4629                	li	a2,10
 736:	000ba583          	lw	a1,0(s7)
 73a:	855a                	mv	a0,s6
 73c:	dabff0ef          	jal	4e6 <printint>
        i += 2;
 740:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 742:	8bca                	mv	s7,s2
      state = 0;
 744:	4981                	li	s3,0
        i += 2;
 746:	bd49                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 16, 0);
 748:	008b8913          	addi	s2,s7,8
 74c:	4681                	li	a3,0
 74e:	4641                	li	a2,16
 750:	000ba583          	lw	a1,0(s7)
 754:	855a                	mv	a0,s6
 756:	d91ff0ef          	jal	4e6 <printint>
 75a:	8bca                	mv	s7,s2
      state = 0;
 75c:	4981                	li	s3,0
 75e:	bdad                	j	5d8 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 760:	008b8913          	addi	s2,s7,8
 764:	4681                	li	a3,0
 766:	4641                	li	a2,16
 768:	000ba583          	lw	a1,0(s7)
 76c:	855a                	mv	a0,s6
 76e:	d79ff0ef          	jal	4e6 <printint>
        i += 1;
 772:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 774:	8bca                	mv	s7,s2
      state = 0;
 776:	4981                	li	s3,0
        i += 1;
 778:	b585                	j	5d8 <vprintf+0x4a>
 77a:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 77c:	008b8d13          	addi	s10,s7,8
 780:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 784:	03000593          	li	a1,48
 788:	855a                	mv	a0,s6
 78a:	d3fff0ef          	jal	4c8 <putc>
  putc(fd, 'x');
 78e:	07800593          	li	a1,120
 792:	855a                	mv	a0,s6
 794:	d35ff0ef          	jal	4c8 <putc>
 798:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 79a:	00000b97          	auipc	s7,0x0
 79e:	326b8b93          	addi	s7,s7,806 # ac0 <digits>
 7a2:	03c9d793          	srli	a5,s3,0x3c
 7a6:	97de                	add	a5,a5,s7
 7a8:	0007c583          	lbu	a1,0(a5)
 7ac:	855a                	mv	a0,s6
 7ae:	d1bff0ef          	jal	4c8 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 7b2:	0992                	slli	s3,s3,0x4
 7b4:	397d                	addiw	s2,s2,-1
 7b6:	fe0916e3          	bnez	s2,7a2 <vprintf+0x214>
        printptr(fd, va_arg(ap, uint64));
 7ba:	8bea                	mv	s7,s10
      state = 0;
 7bc:	4981                	li	s3,0
 7be:	6d02                	ld	s10,0(sp)
 7c0:	bd21                	j	5d8 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 7c2:	008b8993          	addi	s3,s7,8
 7c6:	000bb903          	ld	s2,0(s7)
 7ca:	00090f63          	beqz	s2,7e8 <vprintf+0x25a>
        for(; *s; s++)
 7ce:	00094583          	lbu	a1,0(s2)
 7d2:	c195                	beqz	a1,7f6 <vprintf+0x268>
          putc(fd, *s);
 7d4:	855a                	mv	a0,s6
 7d6:	cf3ff0ef          	jal	4c8 <putc>
        for(; *s; s++)
 7da:	0905                	addi	s2,s2,1
 7dc:	00094583          	lbu	a1,0(s2)
 7e0:	f9f5                	bnez	a1,7d4 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 7e2:	8bce                	mv	s7,s3
      state = 0;
 7e4:	4981                	li	s3,0
 7e6:	bbcd                	j	5d8 <vprintf+0x4a>
          s = "(null)";
 7e8:	00000917          	auipc	s2,0x0
 7ec:	2d090913          	addi	s2,s2,720 # ab8 <malloc+0x1c4>
        for(; *s; s++)
 7f0:	02800593          	li	a1,40
 7f4:	b7c5                	j	7d4 <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 7f6:	8bce                	mv	s7,s3
      state = 0;
 7f8:	4981                	li	s3,0
 7fa:	bbf9                	j	5d8 <vprintf+0x4a>
 7fc:	64a6                	ld	s1,72(sp)
 7fe:	79e2                	ld	s3,56(sp)
 800:	7a42                	ld	s4,48(sp)
 802:	7aa2                	ld	s5,40(sp)
 804:	7b02                	ld	s6,32(sp)
 806:	6be2                	ld	s7,24(sp)
 808:	6c42                	ld	s8,16(sp)
 80a:	6ca2                	ld	s9,8(sp)
    }
  }
}
 80c:	60e6                	ld	ra,88(sp)
 80e:	6446                	ld	s0,80(sp)
 810:	6906                	ld	s2,64(sp)
 812:	6125                	addi	sp,sp,96
 814:	8082                	ret

0000000000000816 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 816:	715d                	addi	sp,sp,-80
 818:	ec06                	sd	ra,24(sp)
 81a:	e822                	sd	s0,16(sp)
 81c:	1000                	addi	s0,sp,32
 81e:	e010                	sd	a2,0(s0)
 820:	e414                	sd	a3,8(s0)
 822:	e818                	sd	a4,16(s0)
 824:	ec1c                	sd	a5,24(s0)
 826:	03043023          	sd	a6,32(s0)
 82a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 82e:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 832:	8622                	mv	a2,s0
 834:	d5bff0ef          	jal	58e <vprintf>
}
 838:	60e2                	ld	ra,24(sp)
 83a:	6442                	ld	s0,16(sp)
 83c:	6161                	addi	sp,sp,80
 83e:	8082                	ret

0000000000000840 <printf>:

void
printf(const char *fmt, ...)
{
 840:	711d                	addi	sp,sp,-96
 842:	ec06                	sd	ra,24(sp)
 844:	e822                	sd	s0,16(sp)
 846:	1000                	addi	s0,sp,32
 848:	e40c                	sd	a1,8(s0)
 84a:	e810                	sd	a2,16(s0)
 84c:	ec14                	sd	a3,24(s0)
 84e:	f018                	sd	a4,32(s0)
 850:	f41c                	sd	a5,40(s0)
 852:	03043823          	sd	a6,48(s0)
 856:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 85a:	00840613          	addi	a2,s0,8
 85e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 862:	85aa                	mv	a1,a0
 864:	4505                	li	a0,1
 866:	d29ff0ef          	jal	58e <vprintf>
}
 86a:	60e2                	ld	ra,24(sp)
 86c:	6442                	ld	s0,16(sp)
 86e:	6125                	addi	sp,sp,96
 870:	8082                	ret

0000000000000872 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 872:	1141                	addi	sp,sp,-16
 874:	e422                	sd	s0,8(sp)
 876:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 878:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 87c:	00000797          	auipc	a5,0x0
 880:	7947b783          	ld	a5,1940(a5) # 1010 <freep>
 884:	a02d                	j	8ae <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 886:	4618                	lw	a4,8(a2)
 888:	9f2d                	addw	a4,a4,a1
 88a:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 88e:	6398                	ld	a4,0(a5)
 890:	6310                	ld	a2,0(a4)
 892:	a83d                	j	8d0 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 894:	ff852703          	lw	a4,-8(a0)
 898:	9f31                	addw	a4,a4,a2
 89a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 89c:	ff053683          	ld	a3,-16(a0)
 8a0:	a091                	j	8e4 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8a2:	6398                	ld	a4,0(a5)
 8a4:	00e7e463          	bltu	a5,a4,8ac <free+0x3a>
 8a8:	00e6ea63          	bltu	a3,a4,8bc <free+0x4a>
{
 8ac:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8ae:	fed7fae3          	bgeu	a5,a3,8a2 <free+0x30>
 8b2:	6398                	ld	a4,0(a5)
 8b4:	00e6e463          	bltu	a3,a4,8bc <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8b8:	fee7eae3          	bltu	a5,a4,8ac <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 8bc:	ff852583          	lw	a1,-8(a0)
 8c0:	6390                	ld	a2,0(a5)
 8c2:	02059813          	slli	a6,a1,0x20
 8c6:	01c85713          	srli	a4,a6,0x1c
 8ca:	9736                	add	a4,a4,a3
 8cc:	fae60de3          	beq	a2,a4,886 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 8d0:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 8d4:	4790                	lw	a2,8(a5)
 8d6:	02061593          	slli	a1,a2,0x20
 8da:	01c5d713          	srli	a4,a1,0x1c
 8de:	973e                	add	a4,a4,a5
 8e0:	fae68ae3          	beq	a3,a4,894 <free+0x22>
    p->s.ptr = bp->s.ptr;
 8e4:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8e6:	00000717          	auipc	a4,0x0
 8ea:	72f73523          	sd	a5,1834(a4) # 1010 <freep>
}
 8ee:	6422                	ld	s0,8(sp)
 8f0:	0141                	addi	sp,sp,16
 8f2:	8082                	ret

00000000000008f4 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 8f4:	7139                	addi	sp,sp,-64
 8f6:	fc06                	sd	ra,56(sp)
 8f8:	f822                	sd	s0,48(sp)
 8fa:	f426                	sd	s1,40(sp)
 8fc:	ec4e                	sd	s3,24(sp)
 8fe:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 900:	02051493          	slli	s1,a0,0x20
 904:	9081                	srli	s1,s1,0x20
 906:	04bd                	addi	s1,s1,15
 908:	8091                	srli	s1,s1,0x4
 90a:	0014899b          	addiw	s3,s1,1
 90e:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 910:	00000517          	auipc	a0,0x0
 914:	70053503          	ld	a0,1792(a0) # 1010 <freep>
 918:	c915                	beqz	a0,94c <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 91a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 91c:	4798                	lw	a4,8(a5)
 91e:	08977a63          	bgeu	a4,s1,9b2 <malloc+0xbe>
 922:	f04a                	sd	s2,32(sp)
 924:	e852                	sd	s4,16(sp)
 926:	e456                	sd	s5,8(sp)
 928:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 92a:	8a4e                	mv	s4,s3
 92c:	0009871b          	sext.w	a4,s3
 930:	6685                	lui	a3,0x1
 932:	00d77363          	bgeu	a4,a3,938 <malloc+0x44>
 936:	6a05                	lui	s4,0x1
 938:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 93c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 940:	00000917          	auipc	s2,0x0
 944:	6d090913          	addi	s2,s2,1744 # 1010 <freep>
  if(p == (char*)-1)
 948:	5afd                	li	s5,-1
 94a:	a081                	j	98a <malloc+0x96>
 94c:	f04a                	sd	s2,32(sp)
 94e:	e852                	sd	s4,16(sp)
 950:	e456                	sd	s5,8(sp)
 952:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 954:	00000797          	auipc	a5,0x0
 958:	6cc78793          	addi	a5,a5,1740 # 1020 <base>
 95c:	00000717          	auipc	a4,0x0
 960:	6af73a23          	sd	a5,1716(a4) # 1010 <freep>
 964:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 966:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 96a:	b7c1                	j	92a <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 96c:	6398                	ld	a4,0(a5)
 96e:	e118                	sd	a4,0(a0)
 970:	a8a9                	j	9ca <malloc+0xd6>
  hp->s.size = nu;
 972:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 976:	0541                	addi	a0,a0,16
 978:	efbff0ef          	jal	872 <free>
  return freep;
 97c:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 980:	c12d                	beqz	a0,9e2 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 982:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 984:	4798                	lw	a4,8(a5)
 986:	02977263          	bgeu	a4,s1,9aa <malloc+0xb6>
    if(p == freep)
 98a:	00093703          	ld	a4,0(s2)
 98e:	853e                	mv	a0,a5
 990:	fef719e3          	bne	a4,a5,982 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 994:	8552                	mv	a0,s4
 996:	afbff0ef          	jal	490 <sbrk>
  if(p == (char*)-1)
 99a:	fd551ce3          	bne	a0,s5,972 <malloc+0x7e>
        return 0;
 99e:	4501                	li	a0,0
 9a0:	7902                	ld	s2,32(sp)
 9a2:	6a42                	ld	s4,16(sp)
 9a4:	6aa2                	ld	s5,8(sp)
 9a6:	6b02                	ld	s6,0(sp)
 9a8:	a03d                	j	9d6 <malloc+0xe2>
 9aa:	7902                	ld	s2,32(sp)
 9ac:	6a42                	ld	s4,16(sp)
 9ae:	6aa2                	ld	s5,8(sp)
 9b0:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 9b2:	fae48de3          	beq	s1,a4,96c <malloc+0x78>
        p->s.size -= nunits;
 9b6:	4137073b          	subw	a4,a4,s3
 9ba:	c798                	sw	a4,8(a5)
        p += p->s.size;
 9bc:	02071693          	slli	a3,a4,0x20
 9c0:	01c6d713          	srli	a4,a3,0x1c
 9c4:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 9c6:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 9ca:	00000717          	auipc	a4,0x0
 9ce:	64a73323          	sd	a0,1606(a4) # 1010 <freep>
      return (void*)(p + 1);
 9d2:	01078513          	addi	a0,a5,16
  }
}
 9d6:	70e2                	ld	ra,56(sp)
 9d8:	7442                	ld	s0,48(sp)
 9da:	74a2                	ld	s1,40(sp)
 9dc:	69e2                	ld	s3,24(sp)
 9de:	6121                	addi	sp,sp,64
 9e0:	8082                	ret
 9e2:	7902                	ld	s2,32(sp)
 9e4:	6a42                	ld	s4,16(sp)
 9e6:	6aa2                	ld	s5,8(sp)
 9e8:	6b02                	ld	s6,0(sp)
 9ea:	b7f5                	j	9d6 <malloc+0xe2>
