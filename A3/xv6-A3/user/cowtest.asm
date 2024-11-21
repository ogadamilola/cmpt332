
user/_cowtest:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <simpletest>:
/* allocate more than half of physical memory, */
/* then fork. this will fail in the default */
/* kernel, which does not support copy-on-write. */
void
simpletest()
{
   0:	7179                	addi	sp,sp,-48
   2:	f406                	sd	ra,40(sp)
   4:	f022                	sd	s0,32(sp)
   6:	ec26                	sd	s1,24(sp)
   8:	e84a                	sd	s2,16(sp)
   a:	e44e                	sd	s3,8(sp)
   c:	1800                	addi	s0,sp,48
  uint64 phys_size = PHYSTOP - KERNBASE;
  int sz = (phys_size / 3) * 2;

  printf("simple: ");
   e:	00001517          	auipc	a0,0x1
  12:	c0250513          	addi	a0,a0,-1022 # c10 <malloc+0x102>
  16:	245000ef          	jal	a5a <printf>
  
  char *p = sbrk(sz);
  1a:	05555537          	lui	a0,0x5555
  1e:	55450513          	addi	a0,a0,1364 # 5555554 <base+0x554f544>
  22:	688000ef          	jal	6aa <sbrk>
  if(p == (char*)0xffffffffffffffffL){
  26:	57fd                	li	a5,-1
  28:	04f50b63          	beq	a0,a5,7e <simpletest+0x7e>
  2c:	84aa                	mv	s1,a0
    printf("sbrk(%d) failed\n", sz);
    exit(-1);
  }

  for(char *q = p; q < p + sz; q += 4096){
  2e:	05556937          	lui	s2,0x5556
  32:	992a                	add	s2,s2,a0
  34:	6985                	lui	s3,0x1
    *(int*)q = getpid();
  36:	66c000ef          	jal	6a2 <getpid>
  3a:	c088                	sw	a0,0(s1)
  for(char *q = p; q < p + sz; q += 4096){
  3c:	94ce                	add	s1,s1,s3
  3e:	ff249ce3          	bne	s1,s2,36 <simpletest+0x36>
  }

  int pid = fork();
  42:	5d8000ef          	jal	61a <fork>
  if(pid < 0){
  46:	04054963          	bltz	a0,98 <simpletest+0x98>
    printf("fork() failed\n");
    exit(-1);
  }

  if(pid == 0)
  4a:	c125                	beqz	a0,aa <simpletest+0xaa>
    exit(0);

  wait(0);
  4c:	4501                	li	a0,0
  4e:	5dc000ef          	jal	62a <wait>

  if(sbrk(-sz) == (char*)0xffffffffffffffffL){
  52:	faaab537          	lui	a0,0xfaaab
  56:	aac50513          	addi	a0,a0,-1364 # fffffffffaaaaaac <base+0xfffffffffaaa4a9c>
  5a:	650000ef          	jal	6aa <sbrk>
  5e:	57fd                	li	a5,-1
  60:	04f50763          	beq	a0,a5,ae <simpletest+0xae>
    printf("sbrk(-%d) failed\n", sz);
    exit(-1);
  }

  printf("ok\n");
  64:	00001517          	auipc	a0,0x1
  68:	bfc50513          	addi	a0,a0,-1028 # c60 <malloc+0x152>
  6c:	1ef000ef          	jal	a5a <printf>
}
  70:	70a2                	ld	ra,40(sp)
  72:	7402                	ld	s0,32(sp)
  74:	64e2                	ld	s1,24(sp)
  76:	6942                	ld	s2,16(sp)
  78:	69a2                	ld	s3,8(sp)
  7a:	6145                	addi	sp,sp,48
  7c:	8082                	ret
    printf("sbrk(%d) failed\n", sz);
  7e:	055555b7          	lui	a1,0x5555
  82:	55458593          	addi	a1,a1,1364 # 5555554 <base+0x554f544>
  86:	00001517          	auipc	a0,0x1
  8a:	b9a50513          	addi	a0,a0,-1126 # c20 <malloc+0x112>
  8e:	1cd000ef          	jal	a5a <printf>
    exit(-1);
  92:	557d                	li	a0,-1
  94:	58e000ef          	jal	622 <exit>
    printf("fork() failed\n");
  98:	00001517          	auipc	a0,0x1
  9c:	ba050513          	addi	a0,a0,-1120 # c38 <malloc+0x12a>
  a0:	1bb000ef          	jal	a5a <printf>
    exit(-1);
  a4:	557d                	li	a0,-1
  a6:	57c000ef          	jal	622 <exit>
    exit(0);
  aa:	578000ef          	jal	622 <exit>
    printf("sbrk(-%d) failed\n", sz);
  ae:	055555b7          	lui	a1,0x5555
  b2:	55458593          	addi	a1,a1,1364 # 5555554 <base+0x554f544>
  b6:	00001517          	auipc	a0,0x1
  ba:	b9250513          	addi	a0,a0,-1134 # c48 <malloc+0x13a>
  be:	19d000ef          	jal	a5a <printf>
    exit(-1);
  c2:	557d                	li	a0,-1
  c4:	55e000ef          	jal	622 <exit>

00000000000000c8 <threetest>:
/* this causes more than half of physical memory */
/* to be allocated, so it also checks whether */
/* copied pages are freed. */
void
threetest()
{
  c8:	7179                	addi	sp,sp,-48
  ca:	f406                	sd	ra,40(sp)
  cc:	f022                	sd	s0,32(sp)
  ce:	ec26                	sd	s1,24(sp)
  d0:	e84a                	sd	s2,16(sp)
  d2:	e44e                	sd	s3,8(sp)
  d4:	e052                	sd	s4,0(sp)
  d6:	1800                	addi	s0,sp,48
  uint64 phys_size = PHYSTOP - KERNBASE;
  int sz = phys_size / 4;
  int pid1, pid2;

  printf("three: ");
  d8:	00001517          	auipc	a0,0x1
  dc:	b9050513          	addi	a0,a0,-1136 # c68 <malloc+0x15a>
  e0:	17b000ef          	jal	a5a <printf>
  
  char *p = sbrk(sz);
  e4:	02000537          	lui	a0,0x2000
  e8:	5c2000ef          	jal	6aa <sbrk>
  if(p == (char*)0xffffffffffffffffL){
  ec:	57fd                	li	a5,-1
  ee:	06f50963          	beq	a0,a5,160 <threetest+0x98>
  f2:	84aa                	mv	s1,a0
    printf("sbrk(%d) failed\n", sz);
    exit(-1);
  }

  pid1 = fork();
  f4:	526000ef          	jal	61a <fork>
  if(pid1 < 0){
  f8:	06054f63          	bltz	a0,176 <threetest+0xae>
    printf("fork failed\n");
    exit(-1);
  }
  if(pid1 == 0){
  fc:	c551                	beqz	a0,188 <threetest+0xc0>
      *(int*)q = 9999;
    }
    exit(0);
  }

  for(char *q = p; q < p + sz; q += 4096){
  fe:	020009b7          	lui	s3,0x2000
 102:	99a6                	add	s3,s3,s1
 104:	8926                	mv	s2,s1
 106:	6a05                	lui	s4,0x1
    *(int*)q = getpid();
 108:	59a000ef          	jal	6a2 <getpid>
 10c:	00a92023          	sw	a0,0(s2) # 5556000 <base+0x554fff0>
  for(char *q = p; q < p + sz; q += 4096){
 110:	9952                	add	s2,s2,s4
 112:	ff391be3          	bne	s2,s3,108 <threetest+0x40>
  }

  wait(0);
 116:	4501                	li	a0,0
 118:	512000ef          	jal	62a <wait>

  sleep(1);
 11c:	4505                	li	a0,1
 11e:	594000ef          	jal	6b2 <sleep>

  for(char *q = p; q < p + sz; q += 4096){
 122:	6a05                	lui	s4,0x1
    if(*(int*)q != getpid()){
 124:	0004a903          	lw	s2,0(s1)
 128:	57a000ef          	jal	6a2 <getpid>
 12c:	0ca91c63          	bne	s2,a0,204 <threetest+0x13c>
  for(char *q = p; q < p + sz; q += 4096){
 130:	94d2                	add	s1,s1,s4
 132:	ff3499e3          	bne	s1,s3,124 <threetest+0x5c>
      printf("wrong content\n");
      exit(-1);
    }
  }

  if(sbrk(-sz) == (char*)0xffffffffffffffffL){
 136:	fe000537          	lui	a0,0xfe000
 13a:	570000ef          	jal	6aa <sbrk>
 13e:	57fd                	li	a5,-1
 140:	0cf50b63          	beq	a0,a5,216 <threetest+0x14e>
    printf("sbrk(-%d) failed\n", sz);
    exit(-1);
  }

  printf("ok\n");
 144:	00001517          	auipc	a0,0x1
 148:	b1c50513          	addi	a0,a0,-1252 # c60 <malloc+0x152>
 14c:	10f000ef          	jal	a5a <printf>
}
 150:	70a2                	ld	ra,40(sp)
 152:	7402                	ld	s0,32(sp)
 154:	64e2                	ld	s1,24(sp)
 156:	6942                	ld	s2,16(sp)
 158:	69a2                	ld	s3,8(sp)
 15a:	6a02                	ld	s4,0(sp)
 15c:	6145                	addi	sp,sp,48
 15e:	8082                	ret
    printf("sbrk(%d) failed\n", sz);
 160:	020005b7          	lui	a1,0x2000
 164:	00001517          	auipc	a0,0x1
 168:	abc50513          	addi	a0,a0,-1348 # c20 <malloc+0x112>
 16c:	0ef000ef          	jal	a5a <printf>
    exit(-1);
 170:	557d                	li	a0,-1
 172:	4b0000ef          	jal	622 <exit>
    printf("fork failed\n");
 176:	00001517          	auipc	a0,0x1
 17a:	afa50513          	addi	a0,a0,-1286 # c70 <malloc+0x162>
 17e:	0dd000ef          	jal	a5a <printf>
    exit(-1);
 182:	557d                	li	a0,-1
 184:	49e000ef          	jal	622 <exit>
    pid2 = fork();
 188:	492000ef          	jal	61a <fork>
    if(pid2 < 0){
 18c:	02054c63          	bltz	a0,1c4 <threetest+0xfc>
    if(pid2 == 0){
 190:	e139                	bnez	a0,1d6 <threetest+0x10e>
      for(char *q = p; q < p + (sz/5)*4; q += 4096){
 192:	0199a9b7          	lui	s3,0x199a
 196:	99a6                	add	s3,s3,s1
 198:	8926                	mv	s2,s1
 19a:	6a05                	lui	s4,0x1
        *(int*)q = getpid();
 19c:	506000ef          	jal	6a2 <getpid>
 1a0:	00a92023          	sw	a0,0(s2)
      for(char *q = p; q < p + (sz/5)*4; q += 4096){
 1a4:	9952                	add	s2,s2,s4
 1a6:	ff391be3          	bne	s2,s3,19c <threetest+0xd4>
      for(char *q = p; q < p + (sz/5)*4; q += 4096){
 1aa:	6a05                	lui	s4,0x1
        if(*(int*)q != getpid()){
 1ac:	0004a903          	lw	s2,0(s1)
 1b0:	4f2000ef          	jal	6a2 <getpid>
 1b4:	02a91f63          	bne	s2,a0,1f2 <threetest+0x12a>
      for(char *q = p; q < p + (sz/5)*4; q += 4096){
 1b8:	94d2                	add	s1,s1,s4
 1ba:	ff3499e3          	bne	s1,s3,1ac <threetest+0xe4>
      exit(-1);
 1be:	557d                	li	a0,-1
 1c0:	462000ef          	jal	622 <exit>
      printf("fork failed");
 1c4:	00001517          	auipc	a0,0x1
 1c8:	abc50513          	addi	a0,a0,-1348 # c80 <malloc+0x172>
 1cc:	08f000ef          	jal	a5a <printf>
      exit(-1);
 1d0:	557d                	li	a0,-1
 1d2:	450000ef          	jal	622 <exit>
    for(char *q = p; q < p + (sz/2); q += 4096){
 1d6:	01000737          	lui	a4,0x1000
 1da:	9726                	add	a4,a4,s1
      *(int*)q = 9999;
 1dc:	6789                	lui	a5,0x2
 1de:	70f78793          	addi	a5,a5,1807 # 270f <junk3+0x6ff>
    for(char *q = p; q < p + (sz/2); q += 4096){
 1e2:	6685                	lui	a3,0x1
      *(int*)q = 9999;
 1e4:	c09c                	sw	a5,0(s1)
    for(char *q = p; q < p + (sz/2); q += 4096){
 1e6:	94b6                	add	s1,s1,a3
 1e8:	fee49ee3          	bne	s1,a4,1e4 <threetest+0x11c>
    exit(0);
 1ec:	4501                	li	a0,0
 1ee:	434000ef          	jal	622 <exit>
          printf("wrong content\n");
 1f2:	00001517          	auipc	a0,0x1
 1f6:	a9e50513          	addi	a0,a0,-1378 # c90 <malloc+0x182>
 1fa:	061000ef          	jal	a5a <printf>
          exit(-1);
 1fe:	557d                	li	a0,-1
 200:	422000ef          	jal	622 <exit>
      printf("wrong content\n");
 204:	00001517          	auipc	a0,0x1
 208:	a8c50513          	addi	a0,a0,-1396 # c90 <malloc+0x182>
 20c:	04f000ef          	jal	a5a <printf>
      exit(-1);
 210:	557d                	li	a0,-1
 212:	410000ef          	jal	622 <exit>
    printf("sbrk(-%d) failed\n", sz);
 216:	020005b7          	lui	a1,0x2000
 21a:	00001517          	auipc	a0,0x1
 21e:	a2e50513          	addi	a0,a0,-1490 # c48 <malloc+0x13a>
 222:	039000ef          	jal	a5a <printf>
    exit(-1);
 226:	557d                	li	a0,-1
 228:	3fa000ef          	jal	622 <exit>

000000000000022c <filetest>:
char junk3[4096];

/* test whether copyout() simulates COW faults. */
void
filetest()
{
 22c:	7179                	addi	sp,sp,-48
 22e:	f406                	sd	ra,40(sp)
 230:	f022                	sd	s0,32(sp)
 232:	ec26                	sd	s1,24(sp)
 234:	e84a                	sd	s2,16(sp)
 236:	1800                	addi	s0,sp,48
  printf("file: ");
 238:	00001517          	auipc	a0,0x1
 23c:	a6850513          	addi	a0,a0,-1432 # ca0 <malloc+0x192>
 240:	01b000ef          	jal	a5a <printf>
  
  buf[0] = 99;
 244:	06300793          	li	a5,99
 248:	00003717          	auipc	a4,0x3
 24c:	dcf70423          	sb	a5,-568(a4) # 3010 <buf>

  for(int i = 0; i < 4; i++){
 250:	fc042c23          	sw	zero,-40(s0)
    if(pipe(fds) != 0){
 254:	00002497          	auipc	s1,0x2
 258:	dac48493          	addi	s1,s1,-596 # 2000 <fds>
  for(int i = 0; i < 4; i++){
 25c:	490d                	li	s2,3
    if(pipe(fds) != 0){
 25e:	8526                	mv	a0,s1
 260:	3d2000ef          	jal	632 <pipe>
 264:	e92d                	bnez	a0,2d6 <filetest+0xaa>
      printf("pipe() failed\n");
      exit(-1);
    }
    int pid = fork();
 266:	3b4000ef          	jal	61a <fork>
    if(pid < 0){
 26a:	06054f63          	bltz	a0,2e8 <filetest+0xbc>
      printf("fork failed\n");
      exit(-1);
    }
    if(pid == 0){
 26e:	c551                	beqz	a0,2fa <filetest+0xce>
        printf("error: read the wrong value\n");
        exit(1);
      }
      exit(0);
    }
    if(write(fds[1], &i, sizeof(i)) != sizeof(i)){
 270:	4611                	li	a2,4
 272:	fd840593          	addi	a1,s0,-40
 276:	40c8                	lw	a0,4(s1)
 278:	3ca000ef          	jal	642 <write>
 27c:	4791                	li	a5,4
 27e:	0cf51f63          	bne	a0,a5,35c <filetest+0x130>
  for(int i = 0; i < 4; i++){
 282:	fd842783          	lw	a5,-40(s0)
 286:	2785                	addiw	a5,a5,1
 288:	0007871b          	sext.w	a4,a5
 28c:	fcf42c23          	sw	a5,-40(s0)
 290:	fce957e3          	bge	s2,a4,25e <filetest+0x32>
      printf("error: write failed\n");
      exit(-1);
    }
  }

  int xstatus = 0;
 294:	fc042e23          	sw	zero,-36(s0)
 298:	4491                	li	s1,4
  for(int i = 0; i < 4; i++) {
    wait(&xstatus);
 29a:	fdc40513          	addi	a0,s0,-36
 29e:	38c000ef          	jal	62a <wait>
    if(xstatus != 0) {
 2a2:	fdc42783          	lw	a5,-36(s0)
 2a6:	0c079463          	bnez	a5,36e <filetest+0x142>
  for(int i = 0; i < 4; i++) {
 2aa:	34fd                	addiw	s1,s1,-1
 2ac:	f4fd                	bnez	s1,29a <filetest+0x6e>
      exit(1);
    }
  }

  if(buf[0] != 99){
 2ae:	00003717          	auipc	a4,0x3
 2b2:	d6274703          	lbu	a4,-670(a4) # 3010 <buf>
 2b6:	06300793          	li	a5,99
 2ba:	0af71d63          	bne	a4,a5,374 <filetest+0x148>
    printf("error: child overwrote parent\n");
    exit(1);
  }

  printf("ok\n");
 2be:	00001517          	auipc	a0,0x1
 2c2:	9a250513          	addi	a0,a0,-1630 # c60 <malloc+0x152>
 2c6:	794000ef          	jal	a5a <printf>
}
 2ca:	70a2                	ld	ra,40(sp)
 2cc:	7402                	ld	s0,32(sp)
 2ce:	64e2                	ld	s1,24(sp)
 2d0:	6942                	ld	s2,16(sp)
 2d2:	6145                	addi	sp,sp,48
 2d4:	8082                	ret
      printf("pipe() failed\n");
 2d6:	00001517          	auipc	a0,0x1
 2da:	9d250513          	addi	a0,a0,-1582 # ca8 <malloc+0x19a>
 2de:	77c000ef          	jal	a5a <printf>
      exit(-1);
 2e2:	557d                	li	a0,-1
 2e4:	33e000ef          	jal	622 <exit>
      printf("fork failed\n");
 2e8:	00001517          	auipc	a0,0x1
 2ec:	98850513          	addi	a0,a0,-1656 # c70 <malloc+0x162>
 2f0:	76a000ef          	jal	a5a <printf>
      exit(-1);
 2f4:	557d                	li	a0,-1
 2f6:	32c000ef          	jal	622 <exit>
      sleep(1);
 2fa:	4505                	li	a0,1
 2fc:	3b6000ef          	jal	6b2 <sleep>
      if(read(fds[0], buf, sizeof(i)) != sizeof(i)){
 300:	4611                	li	a2,4
 302:	00003597          	auipc	a1,0x3
 306:	d0e58593          	addi	a1,a1,-754 # 3010 <buf>
 30a:	00002517          	auipc	a0,0x2
 30e:	cf652503          	lw	a0,-778(a0) # 2000 <fds>
 312:	328000ef          	jal	63a <read>
 316:	4791                	li	a5,4
 318:	02f51663          	bne	a0,a5,344 <filetest+0x118>
      sleep(1);
 31c:	4505                	li	a0,1
 31e:	394000ef          	jal	6b2 <sleep>
      if(j != i){
 322:	fd842703          	lw	a4,-40(s0)
 326:	00003797          	auipc	a5,0x3
 32a:	cea7a783          	lw	a5,-790(a5) # 3010 <buf>
 32e:	02f70463          	beq	a4,a5,356 <filetest+0x12a>
        printf("error: read the wrong value\n");
 332:	00001517          	auipc	a0,0x1
 336:	99e50513          	addi	a0,a0,-1634 # cd0 <malloc+0x1c2>
 33a:	720000ef          	jal	a5a <printf>
        exit(1);
 33e:	4505                	li	a0,1
 340:	2e2000ef          	jal	622 <exit>
        printf("error: read failed\n");
 344:	00001517          	auipc	a0,0x1
 348:	97450513          	addi	a0,a0,-1676 # cb8 <malloc+0x1aa>
 34c:	70e000ef          	jal	a5a <printf>
        exit(1);
 350:	4505                	li	a0,1
 352:	2d0000ef          	jal	622 <exit>
      exit(0);
 356:	4501                	li	a0,0
 358:	2ca000ef          	jal	622 <exit>
      printf("error: write failed\n");
 35c:	00001517          	auipc	a0,0x1
 360:	99450513          	addi	a0,a0,-1644 # cf0 <malloc+0x1e2>
 364:	6f6000ef          	jal	a5a <printf>
      exit(-1);
 368:	557d                	li	a0,-1
 36a:	2b8000ef          	jal	622 <exit>
      exit(1);
 36e:	4505                	li	a0,1
 370:	2b2000ef          	jal	622 <exit>
    printf("error: child overwrote parent\n");
 374:	00001517          	auipc	a0,0x1
 378:	99450513          	addi	a0,a0,-1644 # d08 <malloc+0x1fa>
 37c:	6de000ef          	jal	a5a <printf>
    exit(1);
 380:	4505                	li	a0,1
 382:	2a0000ef          	jal	622 <exit>

0000000000000386 <main>:

int
main(int argc, char *argv[])
{
 386:	1141                	addi	sp,sp,-16
 388:	e406                	sd	ra,8(sp)
 38a:	e022                	sd	s0,0(sp)
 38c:	0800                	addi	s0,sp,16
  simpletest();
 38e:	c73ff0ef          	jal	0 <simpletest>

  /* check that the first simpletest() freed the physical memory. */
  simpletest();
 392:	c6fff0ef          	jal	0 <simpletest>

  threetest();
 396:	d33ff0ef          	jal	c8 <threetest>
  threetest();
 39a:	d2fff0ef          	jal	c8 <threetest>
  threetest();
 39e:	d2bff0ef          	jal	c8 <threetest>

  filetest();
 3a2:	e8bff0ef          	jal	22c <filetest>

  printf("ALL COW TESTS PASSED\n");
 3a6:	00001517          	auipc	a0,0x1
 3aa:	98250513          	addi	a0,a0,-1662 # d28 <malloc+0x21a>
 3ae:	6ac000ef          	jal	a5a <printf>

  exit(0);
 3b2:	4501                	li	a0,0
 3b4:	26e000ef          	jal	622 <exit>

00000000000003b8 <start>:
/* */
/* wrapper so that it's OK if main() does not call exit(). */
/* */
void
start()
{
 3b8:	1141                	addi	sp,sp,-16
 3ba:	e406                	sd	ra,8(sp)
 3bc:	e022                	sd	s0,0(sp)
 3be:	0800                	addi	s0,sp,16
  extern int main();
  main();
 3c0:	fc7ff0ef          	jal	386 <main>
  exit(0);
 3c4:	4501                	li	a0,0
 3c6:	25c000ef          	jal	622 <exit>

00000000000003ca <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 3ca:	1141                	addi	sp,sp,-16
 3cc:	e422                	sd	s0,8(sp)
 3ce:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 3d0:	87aa                	mv	a5,a0
 3d2:	0585                	addi	a1,a1,1
 3d4:	0785                	addi	a5,a5,1
 3d6:	fff5c703          	lbu	a4,-1(a1)
 3da:	fee78fa3          	sb	a4,-1(a5)
 3de:	fb75                	bnez	a4,3d2 <strcpy+0x8>
    ;
  return os;
}
 3e0:	6422                	ld	s0,8(sp)
 3e2:	0141                	addi	sp,sp,16
 3e4:	8082                	ret

00000000000003e6 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 3e6:	1141                	addi	sp,sp,-16
 3e8:	e422                	sd	s0,8(sp)
 3ea:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 3ec:	00054783          	lbu	a5,0(a0)
 3f0:	cb91                	beqz	a5,404 <strcmp+0x1e>
 3f2:	0005c703          	lbu	a4,0(a1)
 3f6:	00f71763          	bne	a4,a5,404 <strcmp+0x1e>
    p++, q++;
 3fa:	0505                	addi	a0,a0,1
 3fc:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 3fe:	00054783          	lbu	a5,0(a0)
 402:	fbe5                	bnez	a5,3f2 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 404:	0005c503          	lbu	a0,0(a1)
}
 408:	40a7853b          	subw	a0,a5,a0
 40c:	6422                	ld	s0,8(sp)
 40e:	0141                	addi	sp,sp,16
 410:	8082                	ret

0000000000000412 <strlen>:

uint
strlen(const char *s)
{
 412:	1141                	addi	sp,sp,-16
 414:	e422                	sd	s0,8(sp)
 416:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 418:	00054783          	lbu	a5,0(a0)
 41c:	cf91                	beqz	a5,438 <strlen+0x26>
 41e:	0505                	addi	a0,a0,1
 420:	87aa                	mv	a5,a0
 422:	86be                	mv	a3,a5
 424:	0785                	addi	a5,a5,1
 426:	fff7c703          	lbu	a4,-1(a5)
 42a:	ff65                	bnez	a4,422 <strlen+0x10>
 42c:	40a6853b          	subw	a0,a3,a0
 430:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 432:	6422                	ld	s0,8(sp)
 434:	0141                	addi	sp,sp,16
 436:	8082                	ret
  for(n = 0; s[n]; n++)
 438:	4501                	li	a0,0
 43a:	bfe5                	j	432 <strlen+0x20>

000000000000043c <memset>:

void*
memset(void *dst, int c, uint n)
{
 43c:	1141                	addi	sp,sp,-16
 43e:	e422                	sd	s0,8(sp)
 440:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 442:	ca19                	beqz	a2,458 <memset+0x1c>
 444:	87aa                	mv	a5,a0
 446:	1602                	slli	a2,a2,0x20
 448:	9201                	srli	a2,a2,0x20
 44a:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 44e:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 452:	0785                	addi	a5,a5,1
 454:	fee79de3          	bne	a5,a4,44e <memset+0x12>
  }
  return dst;
}
 458:	6422                	ld	s0,8(sp)
 45a:	0141                	addi	sp,sp,16
 45c:	8082                	ret

000000000000045e <strchr>:

char*
strchr(const char *s, char c)
{
 45e:	1141                	addi	sp,sp,-16
 460:	e422                	sd	s0,8(sp)
 462:	0800                	addi	s0,sp,16
  for(; *s; s++)
 464:	00054783          	lbu	a5,0(a0)
 468:	cb99                	beqz	a5,47e <strchr+0x20>
    if(*s == c)
 46a:	00f58763          	beq	a1,a5,478 <strchr+0x1a>
  for(; *s; s++)
 46e:	0505                	addi	a0,a0,1
 470:	00054783          	lbu	a5,0(a0)
 474:	fbfd                	bnez	a5,46a <strchr+0xc>
      return (char*)s;
  return 0;
 476:	4501                	li	a0,0
}
 478:	6422                	ld	s0,8(sp)
 47a:	0141                	addi	sp,sp,16
 47c:	8082                	ret
  return 0;
 47e:	4501                	li	a0,0
 480:	bfe5                	j	478 <strchr+0x1a>

0000000000000482 <gets>:

char*
gets(char *buf, int max)
{
 482:	711d                	addi	sp,sp,-96
 484:	ec86                	sd	ra,88(sp)
 486:	e8a2                	sd	s0,80(sp)
 488:	e4a6                	sd	s1,72(sp)
 48a:	e0ca                	sd	s2,64(sp)
 48c:	fc4e                	sd	s3,56(sp)
 48e:	f852                	sd	s4,48(sp)
 490:	f456                	sd	s5,40(sp)
 492:	f05a                	sd	s6,32(sp)
 494:	ec5e                	sd	s7,24(sp)
 496:	1080                	addi	s0,sp,96
 498:	8baa                	mv	s7,a0
 49a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 49c:	892a                	mv	s2,a0
 49e:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 4a0:	4aa9                	li	s5,10
 4a2:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 4a4:	89a6                	mv	s3,s1
 4a6:	2485                	addiw	s1,s1,1
 4a8:	0344d663          	bge	s1,s4,4d4 <gets+0x52>
    cc = read(0, &c, 1);
 4ac:	4605                	li	a2,1
 4ae:	faf40593          	addi	a1,s0,-81
 4b2:	4501                	li	a0,0
 4b4:	186000ef          	jal	63a <read>
    if(cc < 1)
 4b8:	00a05e63          	blez	a0,4d4 <gets+0x52>
    buf[i++] = c;
 4bc:	faf44783          	lbu	a5,-81(s0)
 4c0:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 4c4:	01578763          	beq	a5,s5,4d2 <gets+0x50>
 4c8:	0905                	addi	s2,s2,1
 4ca:	fd679de3          	bne	a5,s6,4a4 <gets+0x22>
    buf[i++] = c;
 4ce:	89a6                	mv	s3,s1
 4d0:	a011                	j	4d4 <gets+0x52>
 4d2:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 4d4:	99de                	add	s3,s3,s7
 4d6:	00098023          	sb	zero,0(s3) # 199a000 <base+0x1993ff0>
  return buf;
}
 4da:	855e                	mv	a0,s7
 4dc:	60e6                	ld	ra,88(sp)
 4de:	6446                	ld	s0,80(sp)
 4e0:	64a6                	ld	s1,72(sp)
 4e2:	6906                	ld	s2,64(sp)
 4e4:	79e2                	ld	s3,56(sp)
 4e6:	7a42                	ld	s4,48(sp)
 4e8:	7aa2                	ld	s5,40(sp)
 4ea:	7b02                	ld	s6,32(sp)
 4ec:	6be2                	ld	s7,24(sp)
 4ee:	6125                	addi	sp,sp,96
 4f0:	8082                	ret

00000000000004f2 <stat>:

int
stat(const char *n, struct stat *st)
{
 4f2:	1101                	addi	sp,sp,-32
 4f4:	ec06                	sd	ra,24(sp)
 4f6:	e822                	sd	s0,16(sp)
 4f8:	e04a                	sd	s2,0(sp)
 4fa:	1000                	addi	s0,sp,32
 4fc:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 4fe:	4581                	li	a1,0
 500:	162000ef          	jal	662 <open>
  if(fd < 0)
 504:	02054263          	bltz	a0,528 <stat+0x36>
 508:	e426                	sd	s1,8(sp)
 50a:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 50c:	85ca                	mv	a1,s2
 50e:	16c000ef          	jal	67a <fstat>
 512:	892a                	mv	s2,a0
  close(fd);
 514:	8526                	mv	a0,s1
 516:	134000ef          	jal	64a <close>
  return r;
 51a:	64a2                	ld	s1,8(sp)
}
 51c:	854a                	mv	a0,s2
 51e:	60e2                	ld	ra,24(sp)
 520:	6442                	ld	s0,16(sp)
 522:	6902                	ld	s2,0(sp)
 524:	6105                	addi	sp,sp,32
 526:	8082                	ret
    return -1;
 528:	597d                	li	s2,-1
 52a:	bfcd                	j	51c <stat+0x2a>

000000000000052c <atoi>:

int
atoi(const char *s)
{
 52c:	1141                	addi	sp,sp,-16
 52e:	e422                	sd	s0,8(sp)
 530:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 532:	00054683          	lbu	a3,0(a0)
 536:	fd06879b          	addiw	a5,a3,-48 # fd0 <digits+0x288>
 53a:	0ff7f793          	zext.b	a5,a5
 53e:	4625                	li	a2,9
 540:	02f66863          	bltu	a2,a5,570 <atoi+0x44>
 544:	872a                	mv	a4,a0
  n = 0;
 546:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 548:	0705                	addi	a4,a4,1
 54a:	0025179b          	slliw	a5,a0,0x2
 54e:	9fa9                	addw	a5,a5,a0
 550:	0017979b          	slliw	a5,a5,0x1
 554:	9fb5                	addw	a5,a5,a3
 556:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 55a:	00074683          	lbu	a3,0(a4)
 55e:	fd06879b          	addiw	a5,a3,-48
 562:	0ff7f793          	zext.b	a5,a5
 566:	fef671e3          	bgeu	a2,a5,548 <atoi+0x1c>
  return n;
}
 56a:	6422                	ld	s0,8(sp)
 56c:	0141                	addi	sp,sp,16
 56e:	8082                	ret
  n = 0;
 570:	4501                	li	a0,0
 572:	bfe5                	j	56a <atoi+0x3e>

0000000000000574 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 574:	1141                	addi	sp,sp,-16
 576:	e422                	sd	s0,8(sp)
 578:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 57a:	02b57463          	bgeu	a0,a1,5a2 <memmove+0x2e>
    while(n-- > 0)
 57e:	00c05f63          	blez	a2,59c <memmove+0x28>
 582:	1602                	slli	a2,a2,0x20
 584:	9201                	srli	a2,a2,0x20
 586:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 58a:	872a                	mv	a4,a0
      *dst++ = *src++;
 58c:	0585                	addi	a1,a1,1
 58e:	0705                	addi	a4,a4,1
 590:	fff5c683          	lbu	a3,-1(a1)
 594:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 598:	fef71ae3          	bne	a4,a5,58c <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 59c:	6422                	ld	s0,8(sp)
 59e:	0141                	addi	sp,sp,16
 5a0:	8082                	ret
    dst += n;
 5a2:	00c50733          	add	a4,a0,a2
    src += n;
 5a6:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 5a8:	fec05ae3          	blez	a2,59c <memmove+0x28>
 5ac:	fff6079b          	addiw	a5,a2,-1
 5b0:	1782                	slli	a5,a5,0x20
 5b2:	9381                	srli	a5,a5,0x20
 5b4:	fff7c793          	not	a5,a5
 5b8:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 5ba:	15fd                	addi	a1,a1,-1
 5bc:	177d                	addi	a4,a4,-1
 5be:	0005c683          	lbu	a3,0(a1)
 5c2:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 5c6:	fee79ae3          	bne	a5,a4,5ba <memmove+0x46>
 5ca:	bfc9                	j	59c <memmove+0x28>

00000000000005cc <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 5cc:	1141                	addi	sp,sp,-16
 5ce:	e422                	sd	s0,8(sp)
 5d0:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 5d2:	ca05                	beqz	a2,602 <memcmp+0x36>
 5d4:	fff6069b          	addiw	a3,a2,-1
 5d8:	1682                	slli	a3,a3,0x20
 5da:	9281                	srli	a3,a3,0x20
 5dc:	0685                	addi	a3,a3,1
 5de:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 5e0:	00054783          	lbu	a5,0(a0)
 5e4:	0005c703          	lbu	a4,0(a1)
 5e8:	00e79863          	bne	a5,a4,5f8 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 5ec:	0505                	addi	a0,a0,1
    p2++;
 5ee:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 5f0:	fed518e3          	bne	a0,a3,5e0 <memcmp+0x14>
  }
  return 0;
 5f4:	4501                	li	a0,0
 5f6:	a019                	j	5fc <memcmp+0x30>
      return *p1 - *p2;
 5f8:	40e7853b          	subw	a0,a5,a4
}
 5fc:	6422                	ld	s0,8(sp)
 5fe:	0141                	addi	sp,sp,16
 600:	8082                	ret
  return 0;
 602:	4501                	li	a0,0
 604:	bfe5                	j	5fc <memcmp+0x30>

0000000000000606 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 606:	1141                	addi	sp,sp,-16
 608:	e406                	sd	ra,8(sp)
 60a:	e022                	sd	s0,0(sp)
 60c:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 60e:	f67ff0ef          	jal	574 <memmove>
}
 612:	60a2                	ld	ra,8(sp)
 614:	6402                	ld	s0,0(sp)
 616:	0141                	addi	sp,sp,16
 618:	8082                	ret

000000000000061a <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 61a:	4885                	li	a7,1
 ecall
 61c:	00000073          	ecall
 ret
 620:	8082                	ret

0000000000000622 <exit>:
.global exit
exit:
 li a7, SYS_exit
 622:	4889                	li	a7,2
 ecall
 624:	00000073          	ecall
 ret
 628:	8082                	ret

000000000000062a <wait>:
.global wait
wait:
 li a7, SYS_wait
 62a:	488d                	li	a7,3
 ecall
 62c:	00000073          	ecall
 ret
 630:	8082                	ret

0000000000000632 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 632:	4891                	li	a7,4
 ecall
 634:	00000073          	ecall
 ret
 638:	8082                	ret

000000000000063a <read>:
.global read
read:
 li a7, SYS_read
 63a:	4895                	li	a7,5
 ecall
 63c:	00000073          	ecall
 ret
 640:	8082                	ret

0000000000000642 <write>:
.global write
write:
 li a7, SYS_write
 642:	48c1                	li	a7,16
 ecall
 644:	00000073          	ecall
 ret
 648:	8082                	ret

000000000000064a <close>:
.global close
close:
 li a7, SYS_close
 64a:	48d5                	li	a7,21
 ecall
 64c:	00000073          	ecall
 ret
 650:	8082                	ret

0000000000000652 <kill>:
.global kill
kill:
 li a7, SYS_kill
 652:	4899                	li	a7,6
 ecall
 654:	00000073          	ecall
 ret
 658:	8082                	ret

000000000000065a <exec>:
.global exec
exec:
 li a7, SYS_exec
 65a:	489d                	li	a7,7
 ecall
 65c:	00000073          	ecall
 ret
 660:	8082                	ret

0000000000000662 <open>:
.global open
open:
 li a7, SYS_open
 662:	48bd                	li	a7,15
 ecall
 664:	00000073          	ecall
 ret
 668:	8082                	ret

000000000000066a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 66a:	48c5                	li	a7,17
 ecall
 66c:	00000073          	ecall
 ret
 670:	8082                	ret

0000000000000672 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 672:	48c9                	li	a7,18
 ecall
 674:	00000073          	ecall
 ret
 678:	8082                	ret

000000000000067a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 67a:	48a1                	li	a7,8
 ecall
 67c:	00000073          	ecall
 ret
 680:	8082                	ret

0000000000000682 <link>:
.global link
link:
 li a7, SYS_link
 682:	48cd                	li	a7,19
 ecall
 684:	00000073          	ecall
 ret
 688:	8082                	ret

000000000000068a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 68a:	48d1                	li	a7,20
 ecall
 68c:	00000073          	ecall
 ret
 690:	8082                	ret

0000000000000692 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 692:	48a5                	li	a7,9
 ecall
 694:	00000073          	ecall
 ret
 698:	8082                	ret

000000000000069a <dup>:
.global dup
dup:
 li a7, SYS_dup
 69a:	48a9                	li	a7,10
 ecall
 69c:	00000073          	ecall
 ret
 6a0:	8082                	ret

00000000000006a2 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 6a2:	48ad                	li	a7,11
 ecall
 6a4:	00000073          	ecall
 ret
 6a8:	8082                	ret

00000000000006aa <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 6aa:	48b1                	li	a7,12
 ecall
 6ac:	00000073          	ecall
 ret
 6b0:	8082                	ret

00000000000006b2 <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 6b2:	48b5                	li	a7,13
 ecall
 6b4:	00000073          	ecall
 ret
 6b8:	8082                	ret

00000000000006ba <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 6ba:	48b9                	li	a7,14
 ecall
 6bc:	00000073          	ecall
 ret
 6c0:	8082                	ret

00000000000006c2 <trace>:
.global trace
trace:
 li a7, SYS_trace
 6c2:	48d9                	li	a7,22
 ecall
 6c4:	00000073          	ecall
 ret
 6c8:	8082                	ret

00000000000006ca <acquire_lock>:
.global acquire_lock
acquire_lock:
 li a7, SYS_acquire_lock
 6ca:	48e1                	li	a7,24
 ecall
 6cc:	00000073          	ecall
 ret
 6d0:	8082                	ret

00000000000006d2 <release_lock>:
.global release_lock
release_lock:
 li a7, SYS_release_lock
 6d2:	48e5                	li	a7,25
 ecall
 6d4:	00000073          	ecall
 ret
 6d8:	8082                	ret

00000000000006da <cleanup_run_queue>:
.global cleanup_run_queue
cleanup_run_queue:
 li a7, SYS_cleanup_run_queue
 6da:	48e9                	li	a7,26
 ecall
 6dc:	00000073          	ecall
 ret
 6e0:	8082                	ret

00000000000006e2 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 6e2:	1101                	addi	sp,sp,-32
 6e4:	ec06                	sd	ra,24(sp)
 6e6:	e822                	sd	s0,16(sp)
 6e8:	1000                	addi	s0,sp,32
 6ea:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 6ee:	4605                	li	a2,1
 6f0:	fef40593          	addi	a1,s0,-17
 6f4:	f4fff0ef          	jal	642 <write>
}
 6f8:	60e2                	ld	ra,24(sp)
 6fa:	6442                	ld	s0,16(sp)
 6fc:	6105                	addi	sp,sp,32
 6fe:	8082                	ret

0000000000000700 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 700:	7139                	addi	sp,sp,-64
 702:	fc06                	sd	ra,56(sp)
 704:	f822                	sd	s0,48(sp)
 706:	f426                	sd	s1,40(sp)
 708:	0080                	addi	s0,sp,64
 70a:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 70c:	c299                	beqz	a3,712 <printint+0x12>
 70e:	0805c963          	bltz	a1,7a0 <printint+0xa0>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 712:	2581                	sext.w	a1,a1
  neg = 0;
 714:	4881                	li	a7,0
 716:	fc040693          	addi	a3,s0,-64
  }

  i = 0;
 71a:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 71c:	2601                	sext.w	a2,a2
 71e:	00000517          	auipc	a0,0x0
 722:	62a50513          	addi	a0,a0,1578 # d48 <digits>
 726:	883a                	mv	a6,a4
 728:	2705                	addiw	a4,a4,1
 72a:	02c5f7bb          	remuw	a5,a1,a2
 72e:	1782                	slli	a5,a5,0x20
 730:	9381                	srli	a5,a5,0x20
 732:	97aa                	add	a5,a5,a0
 734:	0007c783          	lbu	a5,0(a5)
 738:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 73c:	0005879b          	sext.w	a5,a1
 740:	02c5d5bb          	divuw	a1,a1,a2
 744:	0685                	addi	a3,a3,1
 746:	fec7f0e3          	bgeu	a5,a2,726 <printint+0x26>
  if(neg)
 74a:	00088c63          	beqz	a7,762 <printint+0x62>
    buf[i++] = '-';
 74e:	fd070793          	addi	a5,a4,-48
 752:	00878733          	add	a4,a5,s0
 756:	02d00793          	li	a5,45
 75a:	fef70823          	sb	a5,-16(a4)
 75e:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
 762:	02e05a63          	blez	a4,796 <printint+0x96>
 766:	f04a                	sd	s2,32(sp)
 768:	ec4e                	sd	s3,24(sp)
 76a:	fc040793          	addi	a5,s0,-64
 76e:	00e78933          	add	s2,a5,a4
 772:	fff78993          	addi	s3,a5,-1
 776:	99ba                	add	s3,s3,a4
 778:	377d                	addiw	a4,a4,-1
 77a:	1702                	slli	a4,a4,0x20
 77c:	9301                	srli	a4,a4,0x20
 77e:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 782:	fff94583          	lbu	a1,-1(s2)
 786:	8526                	mv	a0,s1
 788:	f5bff0ef          	jal	6e2 <putc>
  while(--i >= 0)
 78c:	197d                	addi	s2,s2,-1
 78e:	ff391ae3          	bne	s2,s3,782 <printint+0x82>
 792:	7902                	ld	s2,32(sp)
 794:	69e2                	ld	s3,24(sp)
}
 796:	70e2                	ld	ra,56(sp)
 798:	7442                	ld	s0,48(sp)
 79a:	74a2                	ld	s1,40(sp)
 79c:	6121                	addi	sp,sp,64
 79e:	8082                	ret
    x = -xx;
 7a0:	40b005bb          	negw	a1,a1
    neg = 1;
 7a4:	4885                	li	a7,1
    x = -xx;
 7a6:	bf85                	j	716 <printint+0x16>

00000000000007a8 <vprintf>:
}

/* Print to the given fd. Only understands %d, %x, %p, %s. */
void
vprintf(int fd, const char *fmt, va_list ap)
{
 7a8:	711d                	addi	sp,sp,-96
 7aa:	ec86                	sd	ra,88(sp)
 7ac:	e8a2                	sd	s0,80(sp)
 7ae:	e0ca                	sd	s2,64(sp)
 7b0:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 7b2:	0005c903          	lbu	s2,0(a1)
 7b6:	26090863          	beqz	s2,a26 <vprintf+0x27e>
 7ba:	e4a6                	sd	s1,72(sp)
 7bc:	fc4e                	sd	s3,56(sp)
 7be:	f852                	sd	s4,48(sp)
 7c0:	f456                	sd	s5,40(sp)
 7c2:	f05a                	sd	s6,32(sp)
 7c4:	ec5e                	sd	s7,24(sp)
 7c6:	e862                	sd	s8,16(sp)
 7c8:	e466                	sd	s9,8(sp)
 7ca:	8b2a                	mv	s6,a0
 7cc:	8a2e                	mv	s4,a1
 7ce:	8bb2                	mv	s7,a2
  state = 0;
 7d0:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 7d2:	4481                	li	s1,0
 7d4:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 7d6:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 7da:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 7de:	06c00c93          	li	s9,108
 7e2:	a005                	j	802 <vprintf+0x5a>
        putc(fd, c0);
 7e4:	85ca                	mv	a1,s2
 7e6:	855a                	mv	a0,s6
 7e8:	efbff0ef          	jal	6e2 <putc>
 7ec:	a019                	j	7f2 <vprintf+0x4a>
    } else if(state == '%'){
 7ee:	03598263          	beq	s3,s5,812 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 7f2:	2485                	addiw	s1,s1,1
 7f4:	8726                	mv	a4,s1
 7f6:	009a07b3          	add	a5,s4,s1
 7fa:	0007c903          	lbu	s2,0(a5)
 7fe:	20090c63          	beqz	s2,a16 <vprintf+0x26e>
    c0 = fmt[i] & 0xff;
 802:	0009079b          	sext.w	a5,s2
    if(state == 0){
 806:	fe0994e3          	bnez	s3,7ee <vprintf+0x46>
      if(c0 == '%'){
 80a:	fd579de3          	bne	a5,s5,7e4 <vprintf+0x3c>
        state = '%';
 80e:	89be                	mv	s3,a5
 810:	b7cd                	j	7f2 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 812:	00ea06b3          	add	a3,s4,a4
 816:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 81a:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 81c:	c681                	beqz	a3,824 <vprintf+0x7c>
 81e:	9752                	add	a4,a4,s4
 820:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 824:	03878f63          	beq	a5,s8,862 <vprintf+0xba>
      } else if(c0 == 'l' && c1 == 'd'){
 828:	05978963          	beq	a5,s9,87a <vprintf+0xd2>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 82c:	07500713          	li	a4,117
 830:	0ee78363          	beq	a5,a4,916 <vprintf+0x16e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 834:	07800713          	li	a4,120
 838:	12e78563          	beq	a5,a4,962 <vprintf+0x1ba>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 83c:	07000713          	li	a4,112
 840:	14e78a63          	beq	a5,a4,994 <vprintf+0x1ec>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 's'){
 844:	07300713          	li	a4,115
 848:	18e78a63          	beq	a5,a4,9dc <vprintf+0x234>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 84c:	02500713          	li	a4,37
 850:	04e79563          	bne	a5,a4,89a <vprintf+0xf2>
        putc(fd, '%');
 854:	02500593          	li	a1,37
 858:	855a                	mv	a0,s6
 85a:	e89ff0ef          	jal	6e2 <putc>
        /* Unknown % sequence.  Print it to draw attention. */
        putc(fd, '%');
        putc(fd, c);
      }
#endif
      state = 0;
 85e:	4981                	li	s3,0
 860:	bf49                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 862:	008b8913          	addi	s2,s7,8
 866:	4685                	li	a3,1
 868:	4629                	li	a2,10
 86a:	000ba583          	lw	a1,0(s7)
 86e:	855a                	mv	a0,s6
 870:	e91ff0ef          	jal	700 <printint>
 874:	8bca                	mv	s7,s2
      state = 0;
 876:	4981                	li	s3,0
 878:	bfad                	j	7f2 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 87a:	06400793          	li	a5,100
 87e:	02f68963          	beq	a3,a5,8b0 <vprintf+0x108>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 882:	06c00793          	li	a5,108
 886:	04f68263          	beq	a3,a5,8ca <vprintf+0x122>
      } else if(c0 == 'l' && c1 == 'u'){
 88a:	07500793          	li	a5,117
 88e:	0af68063          	beq	a3,a5,92e <vprintf+0x186>
      } else if(c0 == 'l' && c1 == 'x'){
 892:	07800793          	li	a5,120
 896:	0ef68263          	beq	a3,a5,97a <vprintf+0x1d2>
        putc(fd, '%');
 89a:	02500593          	li	a1,37
 89e:	855a                	mv	a0,s6
 8a0:	e43ff0ef          	jal	6e2 <putc>
        putc(fd, c0);
 8a4:	85ca                	mv	a1,s2
 8a6:	855a                	mv	a0,s6
 8a8:	e3bff0ef          	jal	6e2 <putc>
      state = 0;
 8ac:	4981                	li	s3,0
 8ae:	b791                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 8b0:	008b8913          	addi	s2,s7,8
 8b4:	4685                	li	a3,1
 8b6:	4629                	li	a2,10
 8b8:	000ba583          	lw	a1,0(s7)
 8bc:	855a                	mv	a0,s6
 8be:	e43ff0ef          	jal	700 <printint>
        i += 1;
 8c2:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 8c4:	8bca                	mv	s7,s2
      state = 0;
 8c6:	4981                	li	s3,0
        i += 1;
 8c8:	b72d                	j	7f2 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 8ca:	06400793          	li	a5,100
 8ce:	02f60763          	beq	a2,a5,8fc <vprintf+0x154>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 8d2:	07500793          	li	a5,117
 8d6:	06f60963          	beq	a2,a5,948 <vprintf+0x1a0>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 8da:	07800793          	li	a5,120
 8de:	faf61ee3          	bne	a2,a5,89a <vprintf+0xf2>
        printint(fd, va_arg(ap, uint64), 16, 0);
 8e2:	008b8913          	addi	s2,s7,8
 8e6:	4681                	li	a3,0
 8e8:	4641                	li	a2,16
 8ea:	000ba583          	lw	a1,0(s7)
 8ee:	855a                	mv	a0,s6
 8f0:	e11ff0ef          	jal	700 <printint>
        i += 2;
 8f4:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 8f6:	8bca                	mv	s7,s2
      state = 0;
 8f8:	4981                	li	s3,0
        i += 2;
 8fa:	bde5                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 8fc:	008b8913          	addi	s2,s7,8
 900:	4685                	li	a3,1
 902:	4629                	li	a2,10
 904:	000ba583          	lw	a1,0(s7)
 908:	855a                	mv	a0,s6
 90a:	df7ff0ef          	jal	700 <printint>
        i += 2;
 90e:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 910:	8bca                	mv	s7,s2
      state = 0;
 912:	4981                	li	s3,0
        i += 2;
 914:	bdf9                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 0);
 916:	008b8913          	addi	s2,s7,8
 91a:	4681                	li	a3,0
 91c:	4629                	li	a2,10
 91e:	000ba583          	lw	a1,0(s7)
 922:	855a                	mv	a0,s6
 924:	dddff0ef          	jal	700 <printint>
 928:	8bca                	mv	s7,s2
      state = 0;
 92a:	4981                	li	s3,0
 92c:	b5d9                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 92e:	008b8913          	addi	s2,s7,8
 932:	4681                	li	a3,0
 934:	4629                	li	a2,10
 936:	000ba583          	lw	a1,0(s7)
 93a:	855a                	mv	a0,s6
 93c:	dc5ff0ef          	jal	700 <printint>
        i += 1;
 940:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 942:	8bca                	mv	s7,s2
      state = 0;
 944:	4981                	li	s3,0
        i += 1;
 946:	b575                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 948:	008b8913          	addi	s2,s7,8
 94c:	4681                	li	a3,0
 94e:	4629                	li	a2,10
 950:	000ba583          	lw	a1,0(s7)
 954:	855a                	mv	a0,s6
 956:	dabff0ef          	jal	700 <printint>
        i += 2;
 95a:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 95c:	8bca                	mv	s7,s2
      state = 0;
 95e:	4981                	li	s3,0
        i += 2;
 960:	bd49                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 16, 0);
 962:	008b8913          	addi	s2,s7,8
 966:	4681                	li	a3,0
 968:	4641                	li	a2,16
 96a:	000ba583          	lw	a1,0(s7)
 96e:	855a                	mv	a0,s6
 970:	d91ff0ef          	jal	700 <printint>
 974:	8bca                	mv	s7,s2
      state = 0;
 976:	4981                	li	s3,0
 978:	bdad                	j	7f2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 97a:	008b8913          	addi	s2,s7,8
 97e:	4681                	li	a3,0
 980:	4641                	li	a2,16
 982:	000ba583          	lw	a1,0(s7)
 986:	855a                	mv	a0,s6
 988:	d79ff0ef          	jal	700 <printint>
        i += 1;
 98c:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 98e:	8bca                	mv	s7,s2
      state = 0;
 990:	4981                	li	s3,0
        i += 1;
 992:	b585                	j	7f2 <vprintf+0x4a>
 994:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 996:	008b8d13          	addi	s10,s7,8
 99a:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 99e:	03000593          	li	a1,48
 9a2:	855a                	mv	a0,s6
 9a4:	d3fff0ef          	jal	6e2 <putc>
  putc(fd, 'x');
 9a8:	07800593          	li	a1,120
 9ac:	855a                	mv	a0,s6
 9ae:	d35ff0ef          	jal	6e2 <putc>
 9b2:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 9b4:	00000b97          	auipc	s7,0x0
 9b8:	394b8b93          	addi	s7,s7,916 # d48 <digits>
 9bc:	03c9d793          	srli	a5,s3,0x3c
 9c0:	97de                	add	a5,a5,s7
 9c2:	0007c583          	lbu	a1,0(a5)
 9c6:	855a                	mv	a0,s6
 9c8:	d1bff0ef          	jal	6e2 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 9cc:	0992                	slli	s3,s3,0x4
 9ce:	397d                	addiw	s2,s2,-1
 9d0:	fe0916e3          	bnez	s2,9bc <vprintf+0x214>
        printptr(fd, va_arg(ap, uint64));
 9d4:	8bea                	mv	s7,s10
      state = 0;
 9d6:	4981                	li	s3,0
 9d8:	6d02                	ld	s10,0(sp)
 9da:	bd21                	j	7f2 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 9dc:	008b8993          	addi	s3,s7,8
 9e0:	000bb903          	ld	s2,0(s7)
 9e4:	00090f63          	beqz	s2,a02 <vprintf+0x25a>
        for(; *s; s++)
 9e8:	00094583          	lbu	a1,0(s2)
 9ec:	c195                	beqz	a1,a10 <vprintf+0x268>
          putc(fd, *s);
 9ee:	855a                	mv	a0,s6
 9f0:	cf3ff0ef          	jal	6e2 <putc>
        for(; *s; s++)
 9f4:	0905                	addi	s2,s2,1
 9f6:	00094583          	lbu	a1,0(s2)
 9fa:	f9f5                	bnez	a1,9ee <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 9fc:	8bce                	mv	s7,s3
      state = 0;
 9fe:	4981                	li	s3,0
 a00:	bbcd                	j	7f2 <vprintf+0x4a>
          s = "(null)";
 a02:	00000917          	auipc	s2,0x0
 a06:	33e90913          	addi	s2,s2,830 # d40 <malloc+0x232>
        for(; *s; s++)
 a0a:	02800593          	li	a1,40
 a0e:	b7c5                	j	9ee <vprintf+0x246>
        if((s = va_arg(ap, char*)) == 0)
 a10:	8bce                	mv	s7,s3
      state = 0;
 a12:	4981                	li	s3,0
 a14:	bbf9                	j	7f2 <vprintf+0x4a>
 a16:	64a6                	ld	s1,72(sp)
 a18:	79e2                	ld	s3,56(sp)
 a1a:	7a42                	ld	s4,48(sp)
 a1c:	7aa2                	ld	s5,40(sp)
 a1e:	7b02                	ld	s6,32(sp)
 a20:	6be2                	ld	s7,24(sp)
 a22:	6c42                	ld	s8,16(sp)
 a24:	6ca2                	ld	s9,8(sp)
    }
  }
}
 a26:	60e6                	ld	ra,88(sp)
 a28:	6446                	ld	s0,80(sp)
 a2a:	6906                	ld	s2,64(sp)
 a2c:	6125                	addi	sp,sp,96
 a2e:	8082                	ret

0000000000000a30 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 a30:	715d                	addi	sp,sp,-80
 a32:	ec06                	sd	ra,24(sp)
 a34:	e822                	sd	s0,16(sp)
 a36:	1000                	addi	s0,sp,32
 a38:	e010                	sd	a2,0(s0)
 a3a:	e414                	sd	a3,8(s0)
 a3c:	e818                	sd	a4,16(s0)
 a3e:	ec1c                	sd	a5,24(s0)
 a40:	03043023          	sd	a6,32(s0)
 a44:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 a48:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 a4c:	8622                	mv	a2,s0
 a4e:	d5bff0ef          	jal	7a8 <vprintf>
}
 a52:	60e2                	ld	ra,24(sp)
 a54:	6442                	ld	s0,16(sp)
 a56:	6161                	addi	sp,sp,80
 a58:	8082                	ret

0000000000000a5a <printf>:

void
printf(const char *fmt, ...)
{
 a5a:	711d                	addi	sp,sp,-96
 a5c:	ec06                	sd	ra,24(sp)
 a5e:	e822                	sd	s0,16(sp)
 a60:	1000                	addi	s0,sp,32
 a62:	e40c                	sd	a1,8(s0)
 a64:	e810                	sd	a2,16(s0)
 a66:	ec14                	sd	a3,24(s0)
 a68:	f018                	sd	a4,32(s0)
 a6a:	f41c                	sd	a5,40(s0)
 a6c:	03043823          	sd	a6,48(s0)
 a70:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 a74:	00840613          	addi	a2,s0,8
 a78:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 a7c:	85aa                	mv	a1,a0
 a7e:	4505                	li	a0,1
 a80:	d29ff0ef          	jal	7a8 <vprintf>
}
 a84:	60e2                	ld	ra,24(sp)
 a86:	6442                	ld	s0,16(sp)
 a88:	6125                	addi	sp,sp,96
 a8a:	8082                	ret

0000000000000a8c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 a8c:	1141                	addi	sp,sp,-16
 a8e:	e422                	sd	s0,8(sp)
 a90:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 a92:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a96:	00001797          	auipc	a5,0x1
 a9a:	5727b783          	ld	a5,1394(a5) # 2008 <freep>
 a9e:	a02d                	j	ac8 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 aa0:	4618                	lw	a4,8(a2)
 aa2:	9f2d                	addw	a4,a4,a1
 aa4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 aa8:	6398                	ld	a4,0(a5)
 aaa:	6310                	ld	a2,0(a4)
 aac:	a83d                	j	aea <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 aae:	ff852703          	lw	a4,-8(a0)
 ab2:	9f31                	addw	a4,a4,a2
 ab4:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 ab6:	ff053683          	ld	a3,-16(a0)
 aba:	a091                	j	afe <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 abc:	6398                	ld	a4,0(a5)
 abe:	00e7e463          	bltu	a5,a4,ac6 <free+0x3a>
 ac2:	00e6ea63          	bltu	a3,a4,ad6 <free+0x4a>
{
 ac6:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 ac8:	fed7fae3          	bgeu	a5,a3,abc <free+0x30>
 acc:	6398                	ld	a4,0(a5)
 ace:	00e6e463          	bltu	a3,a4,ad6 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 ad2:	fee7eae3          	bltu	a5,a4,ac6 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 ad6:	ff852583          	lw	a1,-8(a0)
 ada:	6390                	ld	a2,0(a5)
 adc:	02059813          	slli	a6,a1,0x20
 ae0:	01c85713          	srli	a4,a6,0x1c
 ae4:	9736                	add	a4,a4,a3
 ae6:	fae60de3          	beq	a2,a4,aa0 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 aea:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 aee:	4790                	lw	a2,8(a5)
 af0:	02061593          	slli	a1,a2,0x20
 af4:	01c5d713          	srli	a4,a1,0x1c
 af8:	973e                	add	a4,a4,a5
 afa:	fae68ae3          	beq	a3,a4,aae <free+0x22>
    p->s.ptr = bp->s.ptr;
 afe:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 b00:	00001717          	auipc	a4,0x1
 b04:	50f73423          	sd	a5,1288(a4) # 2008 <freep>
}
 b08:	6422                	ld	s0,8(sp)
 b0a:	0141                	addi	sp,sp,16
 b0c:	8082                	ret

0000000000000b0e <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 b0e:	7139                	addi	sp,sp,-64
 b10:	fc06                	sd	ra,56(sp)
 b12:	f822                	sd	s0,48(sp)
 b14:	f426                	sd	s1,40(sp)
 b16:	ec4e                	sd	s3,24(sp)
 b18:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 b1a:	02051493          	slli	s1,a0,0x20
 b1e:	9081                	srli	s1,s1,0x20
 b20:	04bd                	addi	s1,s1,15
 b22:	8091                	srli	s1,s1,0x4
 b24:	0014899b          	addiw	s3,s1,1
 b28:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 b2a:	00001517          	auipc	a0,0x1
 b2e:	4de53503          	ld	a0,1246(a0) # 2008 <freep>
 b32:	c915                	beqz	a0,b66 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 b34:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 b36:	4798                	lw	a4,8(a5)
 b38:	08977a63          	bgeu	a4,s1,bcc <malloc+0xbe>
 b3c:	f04a                	sd	s2,32(sp)
 b3e:	e852                	sd	s4,16(sp)
 b40:	e456                	sd	s5,8(sp)
 b42:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 b44:	8a4e                	mv	s4,s3
 b46:	0009871b          	sext.w	a4,s3
 b4a:	6685                	lui	a3,0x1
 b4c:	00d77363          	bgeu	a4,a3,b52 <malloc+0x44>
 b50:	6a05                	lui	s4,0x1
 b52:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 b56:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 b5a:	00001917          	auipc	s2,0x1
 b5e:	4ae90913          	addi	s2,s2,1198 # 2008 <freep>
  if(p == (char*)-1)
 b62:	5afd                	li	s5,-1
 b64:	a081                	j	ba4 <malloc+0x96>
 b66:	f04a                	sd	s2,32(sp)
 b68:	e852                	sd	s4,16(sp)
 b6a:	e456                	sd	s5,8(sp)
 b6c:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 b6e:	00005797          	auipc	a5,0x5
 b72:	4a278793          	addi	a5,a5,1186 # 6010 <base>
 b76:	00001717          	auipc	a4,0x1
 b7a:	48f73923          	sd	a5,1170(a4) # 2008 <freep>
 b7e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 b80:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 b84:	b7c1                	j	b44 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 b86:	6398                	ld	a4,0(a5)
 b88:	e118                	sd	a4,0(a0)
 b8a:	a8a9                	j	be4 <malloc+0xd6>
  hp->s.size = nu;
 b8c:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 b90:	0541                	addi	a0,a0,16
 b92:	efbff0ef          	jal	a8c <free>
  return freep;
 b96:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 b9a:	c12d                	beqz	a0,bfc <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 b9c:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 b9e:	4798                	lw	a4,8(a5)
 ba0:	02977263          	bgeu	a4,s1,bc4 <malloc+0xb6>
    if(p == freep)
 ba4:	00093703          	ld	a4,0(s2)
 ba8:	853e                	mv	a0,a5
 baa:	fef719e3          	bne	a4,a5,b9c <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 bae:	8552                	mv	a0,s4
 bb0:	afbff0ef          	jal	6aa <sbrk>
  if(p == (char*)-1)
 bb4:	fd551ce3          	bne	a0,s5,b8c <malloc+0x7e>
        return 0;
 bb8:	4501                	li	a0,0
 bba:	7902                	ld	s2,32(sp)
 bbc:	6a42                	ld	s4,16(sp)
 bbe:	6aa2                	ld	s5,8(sp)
 bc0:	6b02                	ld	s6,0(sp)
 bc2:	a03d                	j	bf0 <malloc+0xe2>
 bc4:	7902                	ld	s2,32(sp)
 bc6:	6a42                	ld	s4,16(sp)
 bc8:	6aa2                	ld	s5,8(sp)
 bca:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 bcc:	fae48de3          	beq	s1,a4,b86 <malloc+0x78>
        p->s.size -= nunits;
 bd0:	4137073b          	subw	a4,a4,s3
 bd4:	c798                	sw	a4,8(a5)
        p += p->s.size;
 bd6:	02071693          	slli	a3,a4,0x20
 bda:	01c6d713          	srli	a4,a3,0x1c
 bde:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 be0:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 be4:	00001717          	auipc	a4,0x1
 be8:	42a73223          	sd	a0,1060(a4) # 2008 <freep>
      return (void*)(p + 1);
 bec:	01078513          	addi	a0,a5,16
  }
}
 bf0:	70e2                	ld	ra,56(sp)
 bf2:	7442                	ld	s0,48(sp)
 bf4:	74a2                	ld	s1,40(sp)
 bf6:	69e2                	ld	s3,24(sp)
 bf8:	6121                	addi	sp,sp,64
 bfa:	8082                	ret
 bfc:	7902                	ld	s2,32(sp)
 bfe:	6a42                	ld	s4,16(sp)
 c00:	6aa2                	ld	s5,8(sp)
 c02:	6b02                	ld	s6,0(sp)
 c04:	b7f5                	j	bf0 <malloc+0xe2>
