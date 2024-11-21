
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	0000c117          	auipc	sp,0xc
    80000004:	0e010113          	addi	sp,sp,224 # 8000c0e0 <stack0>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	addi	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	04a000ef          	jal	80000060 <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

/* ask each hart to generate timer interrupts. */
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  /* supervisor timer */
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000022:	304027f3          	csrr	a5,mie
  /* enable supervisor-mode timer interrupts. */
  w_mie(r_mie() | MIE_STIE);
    80000026:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002a:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  /* asm volatile("csrr %0, menvcfg" : "=r" (x) ); */
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    8000002e:	30a027f3          	csrr	a5,0x30a
  
  /* enable the sstc extension (i.e. stimecmp). */
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000032:	577d                	li	a4,-1
    80000034:	177e                	slli	a4,a4,0x3f
    80000036:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  /* asm volatile("csrw menvcfg, %0" : : "r" (x)); */
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    80000038:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003c:	306027f3          	csrr	a5,mcounteren
  
  /* allow supervisor to use stimecmp and time. */
  w_mcounteren(r_mcounteren() | 2);
    80000040:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000044:	30679073          	csrw	mcounteren,a5
/* machine-mode cycle counter */
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    80000048:	c01027f3          	rdtime	a5
  
  /* ask for the very first timer interrupt. */
  w_stimecmp(r_time() + 1000000);
    8000004c:	000f4737          	lui	a4,0xf4
    80000050:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000054:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000056:	14d79073          	csrw	stimecmp,a5
}
    8000005a:	6422                	ld	s0,8(sp)
    8000005c:	0141                	addi	sp,sp,16
    8000005e:	8082                	ret

0000000080000060 <start>:
{
    80000060:	1141                	addi	sp,sp,-16
    80000062:	e406                	sd	ra,8(sp)
    80000064:	e022                	sd	s0,0(sp)
    80000066:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000006c:	7779                	lui	a4,0xffffe
    8000006e:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ff61067>
    80000072:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000074:	6705                	lui	a4,0x1
    80000076:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000007c:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000080:	00001797          	auipc	a5,0x1
    80000084:	fbe78793          	addi	a5,a5,-66 # 8000103e <main>
    80000088:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000008c:	4781                	li	a5,0
    8000008e:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000092:	67c1                	lui	a5,0x10
    80000094:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80000096:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009a:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000009e:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000a2:	2227e793          	ori	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000a6:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000aa:	57fd                	li	a5,-1
    800000ac:	83a9                	srli	a5,a5,0xa
    800000ae:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b2:	47bd                	li	a5,15
    800000b4:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000b8:	f65ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000bc:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c4:	30200073          	mret
}
    800000c8:	60a2                	ld	ra,8(sp)
    800000ca:	6402                	ld	s0,0(sp)
    800000cc:	0141                	addi	sp,sp,16
    800000ce:	8082                	ret

00000000800000d0 <consolewrite>:
/* */
/* user write()s to the console go here. */
/* */
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d0:	715d                	addi	sp,sp,-80
    800000d2:	e486                	sd	ra,72(sp)
    800000d4:	e0a2                	sd	s0,64(sp)
    800000d6:	f84a                	sd	s2,48(sp)
    800000d8:	0880                	addi	s0,sp,80
  int i;

  for(i = 0; i < n; i++){
    800000da:	04c05263          	blez	a2,8000011e <consolewrite+0x4e>
    800000de:	fc26                	sd	s1,56(sp)
    800000e0:	f44e                	sd	s3,40(sp)
    800000e2:	f052                	sd	s4,32(sp)
    800000e4:	ec56                	sd	s5,24(sp)
    800000e6:	8a2a                	mv	s4,a0
    800000e8:	84ae                	mv	s1,a1
    800000ea:	89b2                	mv	s3,a2
    800000ec:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    800000ee:	5afd                	li	s5,-1
    800000f0:	4685                	li	a3,1
    800000f2:	8626                	mv	a2,s1
    800000f4:	85d2                	mv	a1,s4
    800000f6:	fbf40513          	addi	a0,s0,-65
    800000fa:	430020ef          	jal	8000252a <either_copyin>
    800000fe:	03550263          	beq	a0,s5,80000122 <consolewrite+0x52>
      break;
    uartputc(c);
    80000102:	fbf44503          	lbu	a0,-65(s0)
    80000106:	035000ef          	jal	8000093a <uartputc>
  for(i = 0; i < n; i++){
    8000010a:	2905                	addiw	s2,s2,1
    8000010c:	0485                	addi	s1,s1,1
    8000010e:	ff2991e3          	bne	s3,s2,800000f0 <consolewrite+0x20>
    80000112:	894e                	mv	s2,s3
    80000114:	74e2                	ld	s1,56(sp)
    80000116:	79a2                	ld	s3,40(sp)
    80000118:	7a02                	ld	s4,32(sp)
    8000011a:	6ae2                	ld	s5,24(sp)
    8000011c:	a039                	j	8000012a <consolewrite+0x5a>
    8000011e:	4901                	li	s2,0
    80000120:	a029                	j	8000012a <consolewrite+0x5a>
    80000122:	74e2                	ld	s1,56(sp)
    80000124:	79a2                	ld	s3,40(sp)
    80000126:	7a02                	ld	s4,32(sp)
    80000128:	6ae2                	ld	s5,24(sp)
  }

  return i;
}
    8000012a:	854a                	mv	a0,s2
    8000012c:	60a6                	ld	ra,72(sp)
    8000012e:	6406                	ld	s0,64(sp)
    80000130:	7942                	ld	s2,48(sp)
    80000132:	6161                	addi	sp,sp,80
    80000134:	8082                	ret

0000000080000136 <consoleread>:
/* user_dist indicates whether dst is a user */
/* or kernel address. */
/* */
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000136:	711d                	addi	sp,sp,-96
    80000138:	ec86                	sd	ra,88(sp)
    8000013a:	e8a2                	sd	s0,80(sp)
    8000013c:	e4a6                	sd	s1,72(sp)
    8000013e:	e0ca                	sd	s2,64(sp)
    80000140:	fc4e                	sd	s3,56(sp)
    80000142:	f852                	sd	s4,48(sp)
    80000144:	f456                	sd	s5,40(sp)
    80000146:	f05a                	sd	s6,32(sp)
    80000148:	1080                	addi	s0,sp,96
    8000014a:	8aaa                	mv	s5,a0
    8000014c:	8a2e                	mv	s4,a1
    8000014e:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000150:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    80000154:	00014517          	auipc	a0,0x14
    80000158:	f8c50513          	addi	a0,a0,-116 # 800140e0 <cons>
    8000015c:	475000ef          	jal	80000dd0 <acquire>
  while(n > 0){
    /* wait until interrupt handler has put some */
    /* input into cons.buffer. */
    while(cons.r == cons.w){
    80000160:	00014497          	auipc	s1,0x14
    80000164:	f8048493          	addi	s1,s1,-128 # 800140e0 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    80000168:	00014917          	auipc	s2,0x14
    8000016c:	01090913          	addi	s2,s2,16 # 80014178 <cons+0x98>
  while(n > 0){
    80000170:	0b305d63          	blez	s3,8000022a <consoleread+0xf4>
    while(cons.r == cons.w){
    80000174:	0984a783          	lw	a5,152(s1)
    80000178:	09c4a703          	lw	a4,156(s1)
    8000017c:	0af71263          	bne	a4,a5,80000220 <consoleread+0xea>
      if(killed(myproc())){
    80000180:	20d010ef          	jal	80001b8c <myproc>
    80000184:	238020ef          	jal	800023bc <killed>
    80000188:	e12d                	bnez	a0,800001ea <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    8000018a:	85a6                	mv	a1,s1
    8000018c:	854a                	mv	a0,s2
    8000018e:	7f1010ef          	jal	8000217e <sleep>
    while(cons.r == cons.w){
    80000192:	0984a783          	lw	a5,152(s1)
    80000196:	09c4a703          	lw	a4,156(s1)
    8000019a:	fef703e3          	beq	a4,a5,80000180 <consoleread+0x4a>
    8000019e:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001a0:	00014717          	auipc	a4,0x14
    800001a4:	f4070713          	addi	a4,a4,-192 # 800140e0 <cons>
    800001a8:	0017869b          	addiw	a3,a5,1
    800001ac:	08d72c23          	sw	a3,152(a4)
    800001b0:	07f7f693          	andi	a3,a5,127
    800001b4:	9736                	add	a4,a4,a3
    800001b6:	01874703          	lbu	a4,24(a4)
    800001ba:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  /* end-of-file */
    800001be:	4691                	li	a3,4
    800001c0:	04db8663          	beq	s7,a3,8000020c <consoleread+0xd6>
      }
      break;
    }

    /* copy the input byte to the user-space buffer. */
    cbuf = c;
    800001c4:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    800001c8:	4685                	li	a3,1
    800001ca:	faf40613          	addi	a2,s0,-81
    800001ce:	85d2                	mv	a1,s4
    800001d0:	8556                	mv	a0,s5
    800001d2:	30e020ef          	jal	800024e0 <either_copyout>
    800001d6:	57fd                	li	a5,-1
    800001d8:	04f50863          	beq	a0,a5,80000228 <consoleread+0xf2>
      break;

    dst++;
    800001dc:	0a05                	addi	s4,s4,1
    --n;
    800001de:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    800001e0:	47a9                	li	a5,10
    800001e2:	04fb8d63          	beq	s7,a5,8000023c <consoleread+0x106>
    800001e6:	6be2                	ld	s7,24(sp)
    800001e8:	b761                	j	80000170 <consoleread+0x3a>
        release(&cons.lock);
    800001ea:	00014517          	auipc	a0,0x14
    800001ee:	ef650513          	addi	a0,a0,-266 # 800140e0 <cons>
    800001f2:	477000ef          	jal	80000e68 <release>
        return -1;
    800001f6:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    800001f8:	60e6                	ld	ra,88(sp)
    800001fa:	6446                	ld	s0,80(sp)
    800001fc:	64a6                	ld	s1,72(sp)
    800001fe:	6906                	ld	s2,64(sp)
    80000200:	79e2                	ld	s3,56(sp)
    80000202:	7a42                	ld	s4,48(sp)
    80000204:	7aa2                	ld	s5,40(sp)
    80000206:	7b02                	ld	s6,32(sp)
    80000208:	6125                	addi	sp,sp,96
    8000020a:	8082                	ret
      if(n < target){
    8000020c:	0009871b          	sext.w	a4,s3
    80000210:	01677a63          	bgeu	a4,s6,80000224 <consoleread+0xee>
        cons.r--;
    80000214:	00014717          	auipc	a4,0x14
    80000218:	f6f72223          	sw	a5,-156(a4) # 80014178 <cons+0x98>
    8000021c:	6be2                	ld	s7,24(sp)
    8000021e:	a031                	j	8000022a <consoleread+0xf4>
    80000220:	ec5e                	sd	s7,24(sp)
    80000222:	bfbd                	j	800001a0 <consoleread+0x6a>
    80000224:	6be2                	ld	s7,24(sp)
    80000226:	a011                	j	8000022a <consoleread+0xf4>
    80000228:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    8000022a:	00014517          	auipc	a0,0x14
    8000022e:	eb650513          	addi	a0,a0,-330 # 800140e0 <cons>
    80000232:	437000ef          	jal	80000e68 <release>
  return target - n;
    80000236:	413b053b          	subw	a0,s6,s3
    8000023a:	bf7d                	j	800001f8 <consoleread+0xc2>
    8000023c:	6be2                	ld	s7,24(sp)
    8000023e:	b7f5                	j	8000022a <consoleread+0xf4>

0000000080000240 <consputc>:
{
    80000240:	1141                	addi	sp,sp,-16
    80000242:	e406                	sd	ra,8(sp)
    80000244:	e022                	sd	s0,0(sp)
    80000246:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000248:	10000793          	li	a5,256
    8000024c:	00f50863          	beq	a0,a5,8000025c <consputc+0x1c>
    uartputc_sync(c);
    80000250:	604000ef          	jal	80000854 <uartputc_sync>
}
    80000254:	60a2                	ld	ra,8(sp)
    80000256:	6402                	ld	s0,0(sp)
    80000258:	0141                	addi	sp,sp,16
    8000025a:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    8000025c:	4521                	li	a0,8
    8000025e:	5f6000ef          	jal	80000854 <uartputc_sync>
    80000262:	02000513          	li	a0,32
    80000266:	5ee000ef          	jal	80000854 <uartputc_sync>
    8000026a:	4521                	li	a0,8
    8000026c:	5e8000ef          	jal	80000854 <uartputc_sync>
    80000270:	b7d5                	j	80000254 <consputc+0x14>

0000000080000272 <consoleintr>:
/* do erase/kill processing, append to cons.buf, */
/* wake up consoleread() if a whole line has arrived. */
/* */
void
consoleintr(int c)
{
    80000272:	1101                	addi	sp,sp,-32
    80000274:	ec06                	sd	ra,24(sp)
    80000276:	e822                	sd	s0,16(sp)
    80000278:	e426                	sd	s1,8(sp)
    8000027a:	1000                	addi	s0,sp,32
    8000027c:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    8000027e:	00014517          	auipc	a0,0x14
    80000282:	e6250513          	addi	a0,a0,-414 # 800140e0 <cons>
    80000286:	34b000ef          	jal	80000dd0 <acquire>

  switch(c){
    8000028a:	47d5                	li	a5,21
    8000028c:	08f48f63          	beq	s1,a5,8000032a <consoleintr+0xb8>
    80000290:	0297c563          	blt	a5,s1,800002ba <consoleintr+0x48>
    80000294:	47a1                	li	a5,8
    80000296:	0ef48463          	beq	s1,a5,8000037e <consoleintr+0x10c>
    8000029a:	47c1                	li	a5,16
    8000029c:	10f49563          	bne	s1,a5,800003a6 <consoleintr+0x134>
  case C('P'):  /* Print process list. */
    procdump();
    800002a0:	2d4020ef          	jal	80002574 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002a4:	00014517          	auipc	a0,0x14
    800002a8:	e3c50513          	addi	a0,a0,-452 # 800140e0 <cons>
    800002ac:	3bd000ef          	jal	80000e68 <release>
}
    800002b0:	60e2                	ld	ra,24(sp)
    800002b2:	6442                	ld	s0,16(sp)
    800002b4:	64a2                	ld	s1,8(sp)
    800002b6:	6105                	addi	sp,sp,32
    800002b8:	8082                	ret
  switch(c){
    800002ba:	07f00793          	li	a5,127
    800002be:	0cf48063          	beq	s1,a5,8000037e <consoleintr+0x10c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002c2:	00014717          	auipc	a4,0x14
    800002c6:	e1e70713          	addi	a4,a4,-482 # 800140e0 <cons>
    800002ca:	0a072783          	lw	a5,160(a4)
    800002ce:	09872703          	lw	a4,152(a4)
    800002d2:	9f99                	subw	a5,a5,a4
    800002d4:	07f00713          	li	a4,127
    800002d8:	fcf766e3          	bltu	a4,a5,800002a4 <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    800002dc:	47b5                	li	a5,13
    800002de:	0cf48763          	beq	s1,a5,800003ac <consoleintr+0x13a>
      consputc(c);
    800002e2:	8526                	mv	a0,s1
    800002e4:	f5dff0ef          	jal	80000240 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800002e8:	00014797          	auipc	a5,0x14
    800002ec:	df878793          	addi	a5,a5,-520 # 800140e0 <cons>
    800002f0:	0a07a683          	lw	a3,160(a5)
    800002f4:	0016871b          	addiw	a4,a3,1
    800002f8:	0007061b          	sext.w	a2,a4
    800002fc:	0ae7a023          	sw	a4,160(a5)
    80000300:	07f6f693          	andi	a3,a3,127
    80000304:	97b6                	add	a5,a5,a3
    80000306:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    8000030a:	47a9                	li	a5,10
    8000030c:	0cf48563          	beq	s1,a5,800003d6 <consoleintr+0x164>
    80000310:	4791                	li	a5,4
    80000312:	0cf48263          	beq	s1,a5,800003d6 <consoleintr+0x164>
    80000316:	00014797          	auipc	a5,0x14
    8000031a:	e627a783          	lw	a5,-414(a5) # 80014178 <cons+0x98>
    8000031e:	9f1d                	subw	a4,a4,a5
    80000320:	08000793          	li	a5,128
    80000324:	f8f710e3          	bne	a4,a5,800002a4 <consoleintr+0x32>
    80000328:	a07d                	j	800003d6 <consoleintr+0x164>
    8000032a:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    8000032c:	00014717          	auipc	a4,0x14
    80000330:	db470713          	addi	a4,a4,-588 # 800140e0 <cons>
    80000334:	0a072783          	lw	a5,160(a4)
    80000338:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    8000033c:	00014497          	auipc	s1,0x14
    80000340:	da448493          	addi	s1,s1,-604 # 800140e0 <cons>
    while(cons.e != cons.w &&
    80000344:	4929                	li	s2,10
    80000346:	02f70863          	beq	a4,a5,80000376 <consoleintr+0x104>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    8000034a:	37fd                	addiw	a5,a5,-1
    8000034c:	07f7f713          	andi	a4,a5,127
    80000350:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    80000352:	01874703          	lbu	a4,24(a4)
    80000356:	03270263          	beq	a4,s2,8000037a <consoleintr+0x108>
      cons.e--;
    8000035a:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    8000035e:	10000513          	li	a0,256
    80000362:	edfff0ef          	jal	80000240 <consputc>
    while(cons.e != cons.w &&
    80000366:	0a04a783          	lw	a5,160(s1)
    8000036a:	09c4a703          	lw	a4,156(s1)
    8000036e:	fcf71ee3          	bne	a4,a5,8000034a <consoleintr+0xd8>
    80000372:	6902                	ld	s2,0(sp)
    80000374:	bf05                	j	800002a4 <consoleintr+0x32>
    80000376:	6902                	ld	s2,0(sp)
    80000378:	b735                	j	800002a4 <consoleintr+0x32>
    8000037a:	6902                	ld	s2,0(sp)
    8000037c:	b725                	j	800002a4 <consoleintr+0x32>
    if(cons.e != cons.w){
    8000037e:	00014717          	auipc	a4,0x14
    80000382:	d6270713          	addi	a4,a4,-670 # 800140e0 <cons>
    80000386:	0a072783          	lw	a5,160(a4)
    8000038a:	09c72703          	lw	a4,156(a4)
    8000038e:	f0f70be3          	beq	a4,a5,800002a4 <consoleintr+0x32>
      cons.e--;
    80000392:	37fd                	addiw	a5,a5,-1
    80000394:	00014717          	auipc	a4,0x14
    80000398:	def72623          	sw	a5,-532(a4) # 80014180 <cons+0xa0>
      consputc(BACKSPACE);
    8000039c:	10000513          	li	a0,256
    800003a0:	ea1ff0ef          	jal	80000240 <consputc>
    800003a4:	b701                	j	800002a4 <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003a6:	ee048fe3          	beqz	s1,800002a4 <consoleintr+0x32>
    800003aa:	bf21                	j	800002c2 <consoleintr+0x50>
      consputc(c);
    800003ac:	4529                	li	a0,10
    800003ae:	e93ff0ef          	jal	80000240 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003b2:	00014797          	auipc	a5,0x14
    800003b6:	d2e78793          	addi	a5,a5,-722 # 800140e0 <cons>
    800003ba:	0a07a703          	lw	a4,160(a5)
    800003be:	0017069b          	addiw	a3,a4,1
    800003c2:	0006861b          	sext.w	a2,a3
    800003c6:	0ad7a023          	sw	a3,160(a5)
    800003ca:	07f77713          	andi	a4,a4,127
    800003ce:	97ba                	add	a5,a5,a4
    800003d0:	4729                	li	a4,10
    800003d2:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    800003d6:	00014797          	auipc	a5,0x14
    800003da:	dac7a323          	sw	a2,-602(a5) # 8001417c <cons+0x9c>
        wakeup(&cons.r);
    800003de:	00014517          	auipc	a0,0x14
    800003e2:	d9a50513          	addi	a0,a0,-614 # 80014178 <cons+0x98>
    800003e6:	5e5010ef          	jal	800021ca <wakeup>
    800003ea:	bd6d                	j	800002a4 <consoleintr+0x32>

00000000800003ec <consoleinit>:

void
consoleinit(void)
{
    800003ec:	1141                	addi	sp,sp,-16
    800003ee:	e406                	sd	ra,8(sp)
    800003f0:	e022                	sd	s0,0(sp)
    800003f2:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    800003f4:	00008597          	auipc	a1,0x8
    800003f8:	c0c58593          	addi	a1,a1,-1012 # 80008000 <etext>
    800003fc:	00014517          	auipc	a0,0x14
    80000400:	ce450513          	addi	a0,a0,-796 # 800140e0 <cons>
    80000404:	14d000ef          	jal	80000d50 <initlock>

  uartinit();
    80000408:	3f4000ef          	jal	800007fc <uartinit>

  /* connect read and write system calls */
  /* to consoleread and consolewrite. */
  devsw[CONSOLE].read = consoleread;
    8000040c:	00044797          	auipc	a5,0x44
    80000410:	27478793          	addi	a5,a5,628 # 80044680 <devsw>
    80000414:	00000717          	auipc	a4,0x0
    80000418:	d2270713          	addi	a4,a4,-734 # 80000136 <consoleread>
    8000041c:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    8000041e:	00000717          	auipc	a4,0x0
    80000422:	cb270713          	addi	a4,a4,-846 # 800000d0 <consolewrite>
    80000426:	ef98                	sd	a4,24(a5)
}
    80000428:	60a2                	ld	ra,8(sp)
    8000042a:	6402                	ld	s0,0(sp)
    8000042c:	0141                	addi	sp,sp,16
    8000042e:	8082                	ret

0000000080000430 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000430:	7179                	addi	sp,sp,-48
    80000432:	f406                	sd	ra,40(sp)
    80000434:	f022                	sd	s0,32(sp)
    80000436:	1800                	addi	s0,sp,48
  char buf[16];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000438:	c219                	beqz	a2,8000043e <printint+0xe>
    8000043a:	08054063          	bltz	a0,800004ba <printint+0x8a>
    x = -xx;
  else
    x = xx;
    8000043e:	4881                	li	a7,0
    80000440:	fd040693          	addi	a3,s0,-48

  i = 0;
    80000444:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    80000446:	00009617          	auipc	a2,0x9
    8000044a:	aea60613          	addi	a2,a2,-1302 # 80008f30 <digits>
    8000044e:	883e                	mv	a6,a5
    80000450:	2785                	addiw	a5,a5,1
    80000452:	02b57733          	remu	a4,a0,a1
    80000456:	9732                	add	a4,a4,a2
    80000458:	00074703          	lbu	a4,0(a4)
    8000045c:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80000460:	872a                	mv	a4,a0
    80000462:	02b55533          	divu	a0,a0,a1
    80000466:	0685                	addi	a3,a3,1
    80000468:	feb773e3          	bgeu	a4,a1,8000044e <printint+0x1e>

  if(sign)
    8000046c:	00088a63          	beqz	a7,80000480 <printint+0x50>
    buf[i++] = '-';
    80000470:	1781                	addi	a5,a5,-32
    80000472:	97a2                	add	a5,a5,s0
    80000474:	02d00713          	li	a4,45
    80000478:	fee78823          	sb	a4,-16(a5)
    8000047c:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
    80000480:	02f05963          	blez	a5,800004b2 <printint+0x82>
    80000484:	ec26                	sd	s1,24(sp)
    80000486:	e84a                	sd	s2,16(sp)
    80000488:	fd040713          	addi	a4,s0,-48
    8000048c:	00f704b3          	add	s1,a4,a5
    80000490:	fff70913          	addi	s2,a4,-1
    80000494:	993e                	add	s2,s2,a5
    80000496:	37fd                	addiw	a5,a5,-1
    80000498:	1782                	slli	a5,a5,0x20
    8000049a:	9381                	srli	a5,a5,0x20
    8000049c:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004a0:	fff4c503          	lbu	a0,-1(s1)
    800004a4:	d9dff0ef          	jal	80000240 <consputc>
  while(--i >= 0)
    800004a8:	14fd                	addi	s1,s1,-1
    800004aa:	ff249be3          	bne	s1,s2,800004a0 <printint+0x70>
    800004ae:	64e2                	ld	s1,24(sp)
    800004b0:	6942                	ld	s2,16(sp)
}
    800004b2:	70a2                	ld	ra,40(sp)
    800004b4:	7402                	ld	s0,32(sp)
    800004b6:	6145                	addi	sp,sp,48
    800004b8:	8082                	ret
    x = -xx;
    800004ba:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004be:	4885                	li	a7,1
    x = -xx;
    800004c0:	b741                	j	80000440 <printint+0x10>

00000000800004c2 <printf>:
}

/* Print to the console. */
int
printf(char *fmt, ...)
{
    800004c2:	7155                	addi	sp,sp,-208
    800004c4:	e506                	sd	ra,136(sp)
    800004c6:	e122                	sd	s0,128(sp)
    800004c8:	f0d2                	sd	s4,96(sp)
    800004ca:	0900                	addi	s0,sp,144
    800004cc:	8a2a                	mv	s4,a0
    800004ce:	e40c                	sd	a1,8(s0)
    800004d0:	e810                	sd	a2,16(s0)
    800004d2:	ec14                	sd	a3,24(s0)
    800004d4:	f018                	sd	a4,32(s0)
    800004d6:	f41c                	sd	a5,40(s0)
    800004d8:	03043823          	sd	a6,48(s0)
    800004dc:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2, locking;
  char *s;

  locking = pr.locking;
    800004e0:	00014797          	auipc	a5,0x14
    800004e4:	cc07a783          	lw	a5,-832(a5) # 800141a0 <pr+0x18>
    800004e8:	f6f43c23          	sd	a5,-136(s0)
  if(locking)
    800004ec:	e3a1                	bnez	a5,8000052c <printf+0x6a>
    acquire(&pr.lock);

  va_start(ap, fmt);
    800004ee:	00840793          	addi	a5,s0,8
    800004f2:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    800004f6:	00054503          	lbu	a0,0(a0)
    800004fa:	26050763          	beqz	a0,80000768 <printf+0x2a6>
    800004fe:	fca6                	sd	s1,120(sp)
    80000500:	f8ca                	sd	s2,112(sp)
    80000502:	f4ce                	sd	s3,104(sp)
    80000504:	ecd6                	sd	s5,88(sp)
    80000506:	e8da                	sd	s6,80(sp)
    80000508:	e0e2                	sd	s8,64(sp)
    8000050a:	fc66                	sd	s9,56(sp)
    8000050c:	f86a                	sd	s10,48(sp)
    8000050e:	f46e                	sd	s11,40(sp)
    80000510:	4981                	li	s3,0
    if(cx != '%'){
    80000512:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    80000516:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    8000051a:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    8000051e:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000522:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    80000526:	07000d93          	li	s11,112
    8000052a:	a815                	j	8000055e <printf+0x9c>
    acquire(&pr.lock);
    8000052c:	00014517          	auipc	a0,0x14
    80000530:	c5c50513          	addi	a0,a0,-932 # 80014188 <pr>
    80000534:	09d000ef          	jal	80000dd0 <acquire>
  va_start(ap, fmt);
    80000538:	00840793          	addi	a5,s0,8
    8000053c:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000540:	000a4503          	lbu	a0,0(s4)
    80000544:	fd4d                	bnez	a0,800004fe <printf+0x3c>
    80000546:	a481                	j	80000786 <printf+0x2c4>
      consputc(cx);
    80000548:	cf9ff0ef          	jal	80000240 <consputc>
      continue;
    8000054c:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000054e:	0014899b          	addiw	s3,s1,1
    80000552:	013a07b3          	add	a5,s4,s3
    80000556:	0007c503          	lbu	a0,0(a5)
    8000055a:	1e050b63          	beqz	a0,80000750 <printf+0x28e>
    if(cx != '%'){
    8000055e:	ff5515e3          	bne	a0,s5,80000548 <printf+0x86>
    i++;
    80000562:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    80000566:	009a07b3          	add	a5,s4,s1
    8000056a:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    8000056e:	1e090163          	beqz	s2,80000750 <printf+0x28e>
    80000572:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    80000576:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    80000578:	c789                	beqz	a5,80000582 <printf+0xc0>
    8000057a:	009a0733          	add	a4,s4,s1
    8000057e:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    80000582:	03690763          	beq	s2,s6,800005b0 <printf+0xee>
    } else if(c0 == 'l' && c1 == 'd'){
    80000586:	05890163          	beq	s2,s8,800005c8 <printf+0x106>
    } else if(c0 == 'u'){
    8000058a:	0d990b63          	beq	s2,s9,80000660 <printf+0x19e>
    } else if(c0 == 'x'){
    8000058e:	13a90163          	beq	s2,s10,800006b0 <printf+0x1ee>
    } else if(c0 == 'p'){
    80000592:	13b90b63          	beq	s2,s11,800006c8 <printf+0x206>
      printptr(va_arg(ap, uint64));
    } else if(c0 == 's'){
    80000596:	07300793          	li	a5,115
    8000059a:	16f90a63          	beq	s2,a5,8000070e <printf+0x24c>
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s; s++)
        consputc(*s);
    } else if(c0 == '%'){
    8000059e:	1b590463          	beq	s2,s5,80000746 <printf+0x284>
      consputc('%');
    } else if(c0 == 0){
      break;
    } else {
      /* Print unknown % sequence to draw attention. */
      consputc('%');
    800005a2:	8556                	mv	a0,s5
    800005a4:	c9dff0ef          	jal	80000240 <consputc>
      consputc(c0);
    800005a8:	854a                	mv	a0,s2
    800005aa:	c97ff0ef          	jal	80000240 <consputc>
    800005ae:	b745                	j	8000054e <printf+0x8c>
      printint(va_arg(ap, int), 10, 1);
    800005b0:	f8843783          	ld	a5,-120(s0)
    800005b4:	00878713          	addi	a4,a5,8
    800005b8:	f8e43423          	sd	a4,-120(s0)
    800005bc:	4605                	li	a2,1
    800005be:	45a9                	li	a1,10
    800005c0:	4388                	lw	a0,0(a5)
    800005c2:	e6fff0ef          	jal	80000430 <printint>
    800005c6:	b761                	j	8000054e <printf+0x8c>
    } else if(c0 == 'l' && c1 == 'd'){
    800005c8:	03678663          	beq	a5,s6,800005f4 <printf+0x132>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005cc:	05878263          	beq	a5,s8,80000610 <printf+0x14e>
    } else if(c0 == 'l' && c1 == 'u'){
    800005d0:	0b978463          	beq	a5,s9,80000678 <printf+0x1b6>
    } else if(c0 == 'l' && c1 == 'x'){
    800005d4:	fda797e3          	bne	a5,s10,800005a2 <printf+0xe0>
      printint(va_arg(ap, uint64), 16, 0);
    800005d8:	f8843783          	ld	a5,-120(s0)
    800005dc:	00878713          	addi	a4,a5,8
    800005e0:	f8e43423          	sd	a4,-120(s0)
    800005e4:	4601                	li	a2,0
    800005e6:	45c1                	li	a1,16
    800005e8:	6388                	ld	a0,0(a5)
    800005ea:	e47ff0ef          	jal	80000430 <printint>
      i += 1;
    800005ee:	0029849b          	addiw	s1,s3,2
    800005f2:	bfb1                	j	8000054e <printf+0x8c>
      printint(va_arg(ap, uint64), 10, 1);
    800005f4:	f8843783          	ld	a5,-120(s0)
    800005f8:	00878713          	addi	a4,a5,8
    800005fc:	f8e43423          	sd	a4,-120(s0)
    80000600:	4605                	li	a2,1
    80000602:	45a9                	li	a1,10
    80000604:	6388                	ld	a0,0(a5)
    80000606:	e2bff0ef          	jal	80000430 <printint>
      i += 1;
    8000060a:	0029849b          	addiw	s1,s3,2
    8000060e:	b781                	j	8000054e <printf+0x8c>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    80000610:	06400793          	li	a5,100
    80000614:	02f68863          	beq	a3,a5,80000644 <printf+0x182>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    80000618:	07500793          	li	a5,117
    8000061c:	06f68c63          	beq	a3,a5,80000694 <printf+0x1d2>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    80000620:	07800793          	li	a5,120
    80000624:	f6f69fe3          	bne	a3,a5,800005a2 <printf+0xe0>
      printint(va_arg(ap, uint64), 16, 0);
    80000628:	f8843783          	ld	a5,-120(s0)
    8000062c:	00878713          	addi	a4,a5,8
    80000630:	f8e43423          	sd	a4,-120(s0)
    80000634:	4601                	li	a2,0
    80000636:	45c1                	li	a1,16
    80000638:	6388                	ld	a0,0(a5)
    8000063a:	df7ff0ef          	jal	80000430 <printint>
      i += 2;
    8000063e:	0039849b          	addiw	s1,s3,3
    80000642:	b731                	j	8000054e <printf+0x8c>
      printint(va_arg(ap, uint64), 10, 1);
    80000644:	f8843783          	ld	a5,-120(s0)
    80000648:	00878713          	addi	a4,a5,8
    8000064c:	f8e43423          	sd	a4,-120(s0)
    80000650:	4605                	li	a2,1
    80000652:	45a9                	li	a1,10
    80000654:	6388                	ld	a0,0(a5)
    80000656:	ddbff0ef          	jal	80000430 <printint>
      i += 2;
    8000065a:	0039849b          	addiw	s1,s3,3
    8000065e:	bdc5                	j	8000054e <printf+0x8c>
      printint(va_arg(ap, int), 10, 0);
    80000660:	f8843783          	ld	a5,-120(s0)
    80000664:	00878713          	addi	a4,a5,8
    80000668:	f8e43423          	sd	a4,-120(s0)
    8000066c:	4601                	li	a2,0
    8000066e:	45a9                	li	a1,10
    80000670:	4388                	lw	a0,0(a5)
    80000672:	dbfff0ef          	jal	80000430 <printint>
    80000676:	bde1                	j	8000054e <printf+0x8c>
      printint(va_arg(ap, uint64), 10, 0);
    80000678:	f8843783          	ld	a5,-120(s0)
    8000067c:	00878713          	addi	a4,a5,8
    80000680:	f8e43423          	sd	a4,-120(s0)
    80000684:	4601                	li	a2,0
    80000686:	45a9                	li	a1,10
    80000688:	6388                	ld	a0,0(a5)
    8000068a:	da7ff0ef          	jal	80000430 <printint>
      i += 1;
    8000068e:	0029849b          	addiw	s1,s3,2
    80000692:	bd75                	j	8000054e <printf+0x8c>
      printint(va_arg(ap, uint64), 10, 0);
    80000694:	f8843783          	ld	a5,-120(s0)
    80000698:	00878713          	addi	a4,a5,8
    8000069c:	f8e43423          	sd	a4,-120(s0)
    800006a0:	4601                	li	a2,0
    800006a2:	45a9                	li	a1,10
    800006a4:	6388                	ld	a0,0(a5)
    800006a6:	d8bff0ef          	jal	80000430 <printint>
      i += 2;
    800006aa:	0039849b          	addiw	s1,s3,3
    800006ae:	b545                	j	8000054e <printf+0x8c>
      printint(va_arg(ap, int), 16, 0);
    800006b0:	f8843783          	ld	a5,-120(s0)
    800006b4:	00878713          	addi	a4,a5,8
    800006b8:	f8e43423          	sd	a4,-120(s0)
    800006bc:	4601                	li	a2,0
    800006be:	45c1                	li	a1,16
    800006c0:	4388                	lw	a0,0(a5)
    800006c2:	d6fff0ef          	jal	80000430 <printint>
    800006c6:	b561                	j	8000054e <printf+0x8c>
    800006c8:	e4de                	sd	s7,72(sp)
      printptr(va_arg(ap, uint64));
    800006ca:	f8843783          	ld	a5,-120(s0)
    800006ce:	00878713          	addi	a4,a5,8
    800006d2:	f8e43423          	sd	a4,-120(s0)
    800006d6:	0007b983          	ld	s3,0(a5)
  consputc('0');
    800006da:	03000513          	li	a0,48
    800006de:	b63ff0ef          	jal	80000240 <consputc>
  consputc('x');
    800006e2:	07800513          	li	a0,120
    800006e6:	b5bff0ef          	jal	80000240 <consputc>
    800006ea:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006ec:	00009b97          	auipc	s7,0x9
    800006f0:	844b8b93          	addi	s7,s7,-1980 # 80008f30 <digits>
    800006f4:	03c9d793          	srli	a5,s3,0x3c
    800006f8:	97de                	add	a5,a5,s7
    800006fa:	0007c503          	lbu	a0,0(a5)
    800006fe:	b43ff0ef          	jal	80000240 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    80000702:	0992                	slli	s3,s3,0x4
    80000704:	397d                	addiw	s2,s2,-1
    80000706:	fe0917e3          	bnez	s2,800006f4 <printf+0x232>
    8000070a:	6ba6                	ld	s7,72(sp)
    8000070c:	b589                	j	8000054e <printf+0x8c>
      if((s = va_arg(ap, char*)) == 0)
    8000070e:	f8843783          	ld	a5,-120(s0)
    80000712:	00878713          	addi	a4,a5,8
    80000716:	f8e43423          	sd	a4,-120(s0)
    8000071a:	0007b903          	ld	s2,0(a5)
    8000071e:	00090d63          	beqz	s2,80000738 <printf+0x276>
      for(; *s; s++)
    80000722:	00094503          	lbu	a0,0(s2)
    80000726:	e20504e3          	beqz	a0,8000054e <printf+0x8c>
        consputc(*s);
    8000072a:	b17ff0ef          	jal	80000240 <consputc>
      for(; *s; s++)
    8000072e:	0905                	addi	s2,s2,1
    80000730:	00094503          	lbu	a0,0(s2)
    80000734:	f97d                	bnez	a0,8000072a <printf+0x268>
    80000736:	bd21                	j	8000054e <printf+0x8c>
        s = "(null)";
    80000738:	00008917          	auipc	s2,0x8
    8000073c:	8d090913          	addi	s2,s2,-1840 # 80008008 <etext+0x8>
      for(; *s; s++)
    80000740:	02800513          	li	a0,40
    80000744:	b7dd                	j	8000072a <printf+0x268>
      consputc('%');
    80000746:	02500513          	li	a0,37
    8000074a:	af7ff0ef          	jal	80000240 <consputc>
    8000074e:	b501                	j	8000054e <printf+0x8c>
    }
#endif
  }
  va_end(ap);

  if(locking)
    80000750:	f7843783          	ld	a5,-136(s0)
    80000754:	e385                	bnez	a5,80000774 <printf+0x2b2>
    80000756:	74e6                	ld	s1,120(sp)
    80000758:	7946                	ld	s2,112(sp)
    8000075a:	79a6                	ld	s3,104(sp)
    8000075c:	6ae6                	ld	s5,88(sp)
    8000075e:	6b46                	ld	s6,80(sp)
    80000760:	6c06                	ld	s8,64(sp)
    80000762:	7ce2                	ld	s9,56(sp)
    80000764:	7d42                	ld	s10,48(sp)
    80000766:	7da2                	ld	s11,40(sp)
    release(&pr.lock);

  return 0;
}
    80000768:	4501                	li	a0,0
    8000076a:	60aa                	ld	ra,136(sp)
    8000076c:	640a                	ld	s0,128(sp)
    8000076e:	7a06                	ld	s4,96(sp)
    80000770:	6169                	addi	sp,sp,208
    80000772:	8082                	ret
    80000774:	74e6                	ld	s1,120(sp)
    80000776:	7946                	ld	s2,112(sp)
    80000778:	79a6                	ld	s3,104(sp)
    8000077a:	6ae6                	ld	s5,88(sp)
    8000077c:	6b46                	ld	s6,80(sp)
    8000077e:	6c06                	ld	s8,64(sp)
    80000780:	7ce2                	ld	s9,56(sp)
    80000782:	7d42                	ld	s10,48(sp)
    80000784:	7da2                	ld	s11,40(sp)
    release(&pr.lock);
    80000786:	00014517          	auipc	a0,0x14
    8000078a:	a0250513          	addi	a0,a0,-1534 # 80014188 <pr>
    8000078e:	6da000ef          	jal	80000e68 <release>
    80000792:	bfd9                	j	80000768 <printf+0x2a6>

0000000080000794 <panic>:

void
panic(char *s)
{
    80000794:	1101                	addi	sp,sp,-32
    80000796:	ec06                	sd	ra,24(sp)
    80000798:	e822                	sd	s0,16(sp)
    8000079a:	e426                	sd	s1,8(sp)
    8000079c:	1000                	addi	s0,sp,32
    8000079e:	84aa                	mv	s1,a0
  pr.locking = 0;
    800007a0:	00014797          	auipc	a5,0x14
    800007a4:	a007a023          	sw	zero,-1536(a5) # 800141a0 <pr+0x18>
  printf("panic: ");
    800007a8:	00008517          	auipc	a0,0x8
    800007ac:	87050513          	addi	a0,a0,-1936 # 80008018 <etext+0x18>
    800007b0:	d13ff0ef          	jal	800004c2 <printf>
  printf("%s\n", s);
    800007b4:	85a6                	mv	a1,s1
    800007b6:	00008517          	auipc	a0,0x8
    800007ba:	86a50513          	addi	a0,a0,-1942 # 80008020 <etext+0x20>
    800007be:	d05ff0ef          	jal	800004c2 <printf>
  panicked = 1; /* freeze uart output from other CPUs */
    800007c2:	4785                	li	a5,1
    800007c4:	0000c717          	auipc	a4,0xc
    800007c8:	8cf72623          	sw	a5,-1844(a4) # 8000c090 <panicked>
  for(;;)
    800007cc:	a001                	j	800007cc <panic+0x38>

00000000800007ce <printfinit>:
    ;
}

void
printfinit(void)
{
    800007ce:	1101                	addi	sp,sp,-32
    800007d0:	ec06                	sd	ra,24(sp)
    800007d2:	e822                	sd	s0,16(sp)
    800007d4:	e426                	sd	s1,8(sp)
    800007d6:	1000                	addi	s0,sp,32
  initlock(&pr.lock, "pr");
    800007d8:	00014497          	auipc	s1,0x14
    800007dc:	9b048493          	addi	s1,s1,-1616 # 80014188 <pr>
    800007e0:	00008597          	auipc	a1,0x8
    800007e4:	84858593          	addi	a1,a1,-1976 # 80008028 <etext+0x28>
    800007e8:	8526                	mv	a0,s1
    800007ea:	566000ef          	jal	80000d50 <initlock>
  pr.locking = 1;
    800007ee:	4785                	li	a5,1
    800007f0:	cc9c                	sw	a5,24(s1)
}
    800007f2:	60e2                	ld	ra,24(sp)
    800007f4:	6442                	ld	s0,16(sp)
    800007f6:	64a2                	ld	s1,8(sp)
    800007f8:	6105                	addi	sp,sp,32
    800007fa:	8082                	ret

00000000800007fc <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007fc:	1141                	addi	sp,sp,-16
    800007fe:	e406                	sd	ra,8(sp)
    80000800:	e022                	sd	s0,0(sp)
    80000802:	0800                	addi	s0,sp,16
  /* disable interrupts. */
  WriteReg(IER, 0x00);
    80000804:	100007b7          	lui	a5,0x10000
    80000808:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  /* special mode to set baud rate. */
  WriteReg(LCR, LCR_BAUD_LATCH);
    8000080c:	10000737          	lui	a4,0x10000
    80000810:	f8000693          	li	a3,-128
    80000814:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  /* LSB for baud rate of 38.4K. */
  WriteReg(0, 0x03);
    80000818:	468d                	li	a3,3
    8000081a:	10000637          	lui	a2,0x10000
    8000081e:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  /* MSB for baud rate of 38.4K. */
  WriteReg(1, 0x00);
    80000822:	000780a3          	sb	zero,1(a5)

  /* leave set-baud mode, */
  /* and set word length to 8 bits, no parity. */
  WriteReg(LCR, LCR_EIGHT_BITS);
    80000826:	00d701a3          	sb	a3,3(a4)

  /* reset and enable FIFOs. */
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000082a:	10000737          	lui	a4,0x10000
    8000082e:	461d                	li	a2,7
    80000830:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  /* enable transmit and receive interrupts. */
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000834:	00d780a3          	sb	a3,1(a5)

  initlock(&uart_tx_lock, "uart");
    80000838:	00007597          	auipc	a1,0x7
    8000083c:	7f858593          	addi	a1,a1,2040 # 80008030 <etext+0x30>
    80000840:	00014517          	auipc	a0,0x14
    80000844:	96850513          	addi	a0,a0,-1688 # 800141a8 <uart_tx_lock>
    80000848:	508000ef          	jal	80000d50 <initlock>
}
    8000084c:	60a2                	ld	ra,8(sp)
    8000084e:	6402                	ld	s0,0(sp)
    80000850:	0141                	addi	sp,sp,16
    80000852:	8082                	ret

0000000080000854 <uartputc_sync>:
/* use interrupts, for use by kernel printf() and */
/* to echo characters. it spins waiting for the uart's */
/* output register to be empty. */
void
uartputc_sync(int c)
{
    80000854:	1101                	addi	sp,sp,-32
    80000856:	ec06                	sd	ra,24(sp)
    80000858:	e822                	sd	s0,16(sp)
    8000085a:	e426                	sd	s1,8(sp)
    8000085c:	1000                	addi	s0,sp,32
    8000085e:	84aa                	mv	s1,a0
  push_off();
    80000860:	530000ef          	jal	80000d90 <push_off>

  if(panicked){
    80000864:	0000c797          	auipc	a5,0xc
    80000868:	82c7a783          	lw	a5,-2004(a5) # 8000c090 <panicked>
    8000086c:	e795                	bnez	a5,80000898 <uartputc_sync+0x44>
    for(;;)
      ;
  }

  /* wait for Transmit Holding Empty to be set in LSR. */
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000086e:	10000737          	lui	a4,0x10000
    80000872:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000874:	00074783          	lbu	a5,0(a4)
    80000878:	0207f793          	andi	a5,a5,32
    8000087c:	dfe5                	beqz	a5,80000874 <uartputc_sync+0x20>
    ;
  WriteReg(THR, c);
    8000087e:	0ff4f513          	zext.b	a0,s1
    80000882:	100007b7          	lui	a5,0x10000
    80000886:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    8000088a:	58a000ef          	jal	80000e14 <pop_off>
}
    8000088e:	60e2                	ld	ra,24(sp)
    80000890:	6442                	ld	s0,16(sp)
    80000892:	64a2                	ld	s1,8(sp)
    80000894:	6105                	addi	sp,sp,32
    80000896:	8082                	ret
    for(;;)
    80000898:	a001                	j	80000898 <uartputc_sync+0x44>

000000008000089a <uartstart>:
/* called from both the top- and bottom-half. */
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    8000089a:	0000b797          	auipc	a5,0xb
    8000089e:	7fe7b783          	ld	a5,2046(a5) # 8000c098 <uart_tx_r>
    800008a2:	0000b717          	auipc	a4,0xb
    800008a6:	7fe73703          	ld	a4,2046(a4) # 8000c0a0 <uart_tx_w>
    800008aa:	08f70263          	beq	a4,a5,8000092e <uartstart+0x94>
{
    800008ae:	7139                	addi	sp,sp,-64
    800008b0:	fc06                	sd	ra,56(sp)
    800008b2:	f822                	sd	s0,48(sp)
    800008b4:	f426                	sd	s1,40(sp)
    800008b6:	f04a                	sd	s2,32(sp)
    800008b8:	ec4e                	sd	s3,24(sp)
    800008ba:	e852                	sd	s4,16(sp)
    800008bc:	e456                	sd	s5,8(sp)
    800008be:	e05a                	sd	s6,0(sp)
    800008c0:	0080                	addi	s0,sp,64
      /* transmit buffer is empty. */
      ReadReg(ISR);
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008c2:	10000937          	lui	s2,0x10000
    800008c6:	0915                	addi	s2,s2,5 # 10000005 <_entry-0x6ffffffb>
      /* so we cannot give it another byte. */
      /* it will interrupt when it's ready for a new byte. */
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008c8:	00014a97          	auipc	s5,0x14
    800008cc:	8e0a8a93          	addi	s5,s5,-1824 # 800141a8 <uart_tx_lock>
    uart_tx_r += 1;
    800008d0:	0000b497          	auipc	s1,0xb
    800008d4:	7c848493          	addi	s1,s1,1992 # 8000c098 <uart_tx_r>
    
    /* maybe uartputc() is waiting for space in the buffer. */
    wakeup(&uart_tx_r);
    
    WriteReg(THR, c);
    800008d8:	10000a37          	lui	s4,0x10000
    if(uart_tx_w == uart_tx_r){
    800008dc:	0000b997          	auipc	s3,0xb
    800008e0:	7c498993          	addi	s3,s3,1988 # 8000c0a0 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008e4:	00094703          	lbu	a4,0(s2)
    800008e8:	02077713          	andi	a4,a4,32
    800008ec:	c71d                	beqz	a4,8000091a <uartstart+0x80>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008ee:	01f7f713          	andi	a4,a5,31
    800008f2:	9756                	add	a4,a4,s5
    800008f4:	01874b03          	lbu	s6,24(a4)
    uart_tx_r += 1;
    800008f8:	0785                	addi	a5,a5,1
    800008fa:	e09c                	sd	a5,0(s1)
    wakeup(&uart_tx_r);
    800008fc:	8526                	mv	a0,s1
    800008fe:	0cd010ef          	jal	800021ca <wakeup>
    WriteReg(THR, c);
    80000902:	016a0023          	sb	s6,0(s4) # 10000000 <_entry-0x70000000>
    if(uart_tx_w == uart_tx_r){
    80000906:	609c                	ld	a5,0(s1)
    80000908:	0009b703          	ld	a4,0(s3)
    8000090c:	fcf71ce3          	bne	a4,a5,800008e4 <uartstart+0x4a>
      ReadReg(ISR);
    80000910:	100007b7          	lui	a5,0x10000
    80000914:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    80000916:	0007c783          	lbu	a5,0(a5)
  }
}
    8000091a:	70e2                	ld	ra,56(sp)
    8000091c:	7442                	ld	s0,48(sp)
    8000091e:	74a2                	ld	s1,40(sp)
    80000920:	7902                	ld	s2,32(sp)
    80000922:	69e2                	ld	s3,24(sp)
    80000924:	6a42                	ld	s4,16(sp)
    80000926:	6aa2                	ld	s5,8(sp)
    80000928:	6b02                	ld	s6,0(sp)
    8000092a:	6121                	addi	sp,sp,64
    8000092c:	8082                	ret
      ReadReg(ISR);
    8000092e:	100007b7          	lui	a5,0x10000
    80000932:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    80000934:	0007c783          	lbu	a5,0(a5)
      return;
    80000938:	8082                	ret

000000008000093a <uartputc>:
{
    8000093a:	7179                	addi	sp,sp,-48
    8000093c:	f406                	sd	ra,40(sp)
    8000093e:	f022                	sd	s0,32(sp)
    80000940:	ec26                	sd	s1,24(sp)
    80000942:	e84a                	sd	s2,16(sp)
    80000944:	e44e                	sd	s3,8(sp)
    80000946:	e052                	sd	s4,0(sp)
    80000948:	1800                	addi	s0,sp,48
    8000094a:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    8000094c:	00014517          	auipc	a0,0x14
    80000950:	85c50513          	addi	a0,a0,-1956 # 800141a8 <uart_tx_lock>
    80000954:	47c000ef          	jal	80000dd0 <acquire>
  if(panicked){
    80000958:	0000b797          	auipc	a5,0xb
    8000095c:	7387a783          	lw	a5,1848(a5) # 8000c090 <panicked>
    80000960:	efbd                	bnez	a5,800009de <uartputc+0xa4>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000962:	0000b717          	auipc	a4,0xb
    80000966:	73e73703          	ld	a4,1854(a4) # 8000c0a0 <uart_tx_w>
    8000096a:	0000b797          	auipc	a5,0xb
    8000096e:	72e7b783          	ld	a5,1838(a5) # 8000c098 <uart_tx_r>
    80000972:	02078793          	addi	a5,a5,32
    sleep(&uart_tx_r, &uart_tx_lock);
    80000976:	00014997          	auipc	s3,0x14
    8000097a:	83298993          	addi	s3,s3,-1998 # 800141a8 <uart_tx_lock>
    8000097e:	0000b497          	auipc	s1,0xb
    80000982:	71a48493          	addi	s1,s1,1818 # 8000c098 <uart_tx_r>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000986:	0000b917          	auipc	s2,0xb
    8000098a:	71a90913          	addi	s2,s2,1818 # 8000c0a0 <uart_tx_w>
    8000098e:	00e79d63          	bne	a5,a4,800009a8 <uartputc+0x6e>
    sleep(&uart_tx_r, &uart_tx_lock);
    80000992:	85ce                	mv	a1,s3
    80000994:	8526                	mv	a0,s1
    80000996:	7e8010ef          	jal	8000217e <sleep>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000099a:	00093703          	ld	a4,0(s2)
    8000099e:	609c                	ld	a5,0(s1)
    800009a0:	02078793          	addi	a5,a5,32
    800009a4:	fee787e3          	beq	a5,a4,80000992 <uartputc+0x58>
  uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    800009a8:	00014497          	auipc	s1,0x14
    800009ac:	80048493          	addi	s1,s1,-2048 # 800141a8 <uart_tx_lock>
    800009b0:	01f77793          	andi	a5,a4,31
    800009b4:	97a6                	add	a5,a5,s1
    800009b6:	01478c23          	sb	s4,24(a5)
  uart_tx_w += 1;
    800009ba:	0705                	addi	a4,a4,1
    800009bc:	0000b797          	auipc	a5,0xb
    800009c0:	6ee7b223          	sd	a4,1764(a5) # 8000c0a0 <uart_tx_w>
  uartstart();
    800009c4:	ed7ff0ef          	jal	8000089a <uartstart>
  release(&uart_tx_lock);
    800009c8:	8526                	mv	a0,s1
    800009ca:	49e000ef          	jal	80000e68 <release>
}
    800009ce:	70a2                	ld	ra,40(sp)
    800009d0:	7402                	ld	s0,32(sp)
    800009d2:	64e2                	ld	s1,24(sp)
    800009d4:	6942                	ld	s2,16(sp)
    800009d6:	69a2                	ld	s3,8(sp)
    800009d8:	6a02                	ld	s4,0(sp)
    800009da:	6145                	addi	sp,sp,48
    800009dc:	8082                	ret
    for(;;)
    800009de:	a001                	j	800009de <uartputc+0xa4>

00000000800009e0 <uartgetc>:

/* read one input character from the UART. */
/* return -1 if none is waiting. */
int
uartgetc(void)
{
    800009e0:	1141                	addi	sp,sp,-16
    800009e2:	e422                	sd	s0,8(sp)
    800009e4:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    800009e6:	100007b7          	lui	a5,0x10000
    800009ea:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009ec:	0007c783          	lbu	a5,0(a5)
    800009f0:	8b85                	andi	a5,a5,1
    800009f2:	cb81                	beqz	a5,80000a02 <uartgetc+0x22>
    /* input data is ready. */
    return ReadReg(RHR);
    800009f4:	100007b7          	lui	a5,0x10000
    800009f8:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009fc:	6422                	ld	s0,8(sp)
    800009fe:	0141                	addi	sp,sp,16
    80000a00:	8082                	ret
    return -1;
    80000a02:	557d                	li	a0,-1
    80000a04:	bfe5                	j	800009fc <uartgetc+0x1c>

0000000080000a06 <uartintr>:
/* handle a uart interrupt, raised because input has */
/* arrived, or the uart is ready for more output, or */
/* both. called from devintr(). */
void
uartintr(void)
{
    80000a06:	1101                	addi	sp,sp,-32
    80000a08:	ec06                	sd	ra,24(sp)
    80000a0a:	e822                	sd	s0,16(sp)
    80000a0c:	e426                	sd	s1,8(sp)
    80000a0e:	1000                	addi	s0,sp,32
  /* read and process incoming characters. */
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a10:	54fd                	li	s1,-1
    80000a12:	a019                	j	80000a18 <uartintr+0x12>
      break;
    consoleintr(c);
    80000a14:	85fff0ef          	jal	80000272 <consoleintr>
    int c = uartgetc();
    80000a18:	fc9ff0ef          	jal	800009e0 <uartgetc>
    if(c == -1)
    80000a1c:	fe951ce3          	bne	a0,s1,80000a14 <uartintr+0xe>
  }

  /* send buffered characters. */
  acquire(&uart_tx_lock);
    80000a20:	00013497          	auipc	s1,0x13
    80000a24:	78848493          	addi	s1,s1,1928 # 800141a8 <uart_tx_lock>
    80000a28:	8526                	mv	a0,s1
    80000a2a:	3a6000ef          	jal	80000dd0 <acquire>
  uartstart();
    80000a2e:	e6dff0ef          	jal	8000089a <uartstart>
  release(&uart_tx_lock);
    80000a32:	8526                	mv	a0,s1
    80000a34:	434000ef          	jal	80000e68 <release>
}
    80000a38:	60e2                	ld	ra,24(sp)
    80000a3a:	6442                	ld	s0,16(sp)
    80000a3c:	64a2                	ld	s1,8(sp)
    80000a3e:	6105                	addi	sp,sp,32
    80000a40:	8082                	ret

0000000080000a42 <increment_page_ref_count>:
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    kfree(p);
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void increment_page_ref_count(void *pa) {
    80000a42:	1101                	addi	sp,sp,-32
    80000a44:	ec06                	sd	ra,24(sp)
    80000a46:	e822                	sd	s0,16(sp)
    80000a48:	e426                	sd	s1,8(sp)
    80000a4a:	e04a                	sd	s2,0(sp)
    80000a4c:	1000                	addi	s0,sp,32
    80000a4e:	84aa                	mv	s1,a0
  acquire(&kmem.lock);
    80000a50:	00013917          	auipc	s2,0x13
    80000a54:	79090913          	addi	s2,s2,1936 # 800141e0 <kmem>
    80000a58:	854a                	mv	a0,s2
    80000a5a:	376000ef          	jal	80000dd0 <acquire>
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
    80000a5e:	800007b7          	lui	a5,0x80000
    80000a62:	94be                	add	s1,s1,a5
    80000a64:	80b1                	srli	s1,s1,0xc
    80000a66:	2481                	sext.w	s1,s1
  kern.page_ref_count[index]++;
    80000a68:	048a                	slli	s1,s1,0x2
    80000a6a:	00013797          	auipc	a5,0x13
    80000a6e:	79678793          	addi	a5,a5,1942 # 80014200 <kern>
    80000a72:	97a6                	add	a5,a5,s1
    80000a74:	4398                	lw	a4,0(a5)
    80000a76:	2705                	addiw	a4,a4,1
    80000a78:	c398                	sw	a4,0(a5)
  release(&kmem.lock);
    80000a7a:	854a                	mv	a0,s2
    80000a7c:	3ec000ef          	jal	80000e68 <release>
}
    80000a80:	60e2                	ld	ra,24(sp)
    80000a82:	6442                	ld	s0,16(sp)
    80000a84:	64a2                	ld	s1,8(sp)
    80000a86:	6902                	ld	s2,0(sp)
    80000a88:	6105                	addi	sp,sp,32
    80000a8a:	8082                	ret

0000000080000a8c <get_page_ref_count>:
  }
  release(&kmem.lock);
}

int get_page_ref_count(void *pa) {
  if((uint64)pa < KERNBASE || (uint64)pa >= PHYSTOP)
    80000a8c:	800007b7          	lui	a5,0x80000
    80000a90:	953e                	add	a0,a0,a5
    80000a92:	080007b7          	lui	a5,0x8000
    80000a96:	00f57c63          	bgeu	a0,a5,80000aae <get_page_ref_count+0x22>
    panic("get_page_ref_count: invalid address");
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
    80000a9a:	8131                	srli	a0,a0,0xc
  return kern.page_ref_count[index];
    80000a9c:	2501                	sext.w	a0,a0
    80000a9e:	050a                	slli	a0,a0,0x2
    80000aa0:	00013797          	auipc	a5,0x13
    80000aa4:	76078793          	addi	a5,a5,1888 # 80014200 <kern>
    80000aa8:	97aa                	add	a5,a5,a0
}
    80000aaa:	4388                	lw	a0,0(a5)
    80000aac:	8082                	ret
int get_page_ref_count(void *pa) {
    80000aae:	1141                	addi	sp,sp,-16
    80000ab0:	e406                	sd	ra,8(sp)
    80000ab2:	e022                	sd	s0,0(sp)
    80000ab4:	0800                	addi	s0,sp,16
    panic("get_page_ref_count: invalid address");
    80000ab6:	00007517          	auipc	a0,0x7
    80000aba:	58250513          	addi	a0,a0,1410 # 80008038 <etext+0x38>
    80000abe:	cd7ff0ef          	jal	80000794 <panic>

0000000080000ac2 <kfree>:
/* Free the page of physical memory pointed at by pa, */
/* which normally should have been returned by a */
/* call to kalloc().  (The exception is when */
/* initializing the allocator; see kinit above.) */
void
kfree(void *pa) {
    80000ac2:	1101                	addi	sp,sp,-32
    80000ac4:	ec06                	sd	ra,24(sp)
    80000ac6:	e822                	sd	s0,16(sp)
    80000ac8:	e426                	sd	s1,8(sp)
    80000aca:	1000                	addi	s0,sp,32
  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000acc:	03451793          	slli	a5,a0,0x34
    80000ad0:	efa5                	bnez	a5,80000b48 <kfree+0x86>
    80000ad2:	84aa                	mv	s1,a0
    80000ad4:	0009d797          	auipc	a5,0x9d
    80000ad8:	cc478793          	addi	a5,a5,-828 # 8009d798 <end>
    80000adc:	06f56663          	bltu	a0,a5,80000b48 <kfree+0x86>
    80000ae0:	47c5                	li	a5,17
    80000ae2:	07ee                	slli	a5,a5,0x1b
    80000ae4:	06f57263          	bgeu	a0,a5,80000b48 <kfree+0x86>
    panic("kfree");

  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  acquire(&kmem.lock);
    80000ae8:	00013517          	auipc	a0,0x13
    80000aec:	6f850513          	addi	a0,a0,1784 # 800141e0 <kmem>
    80000af0:	2e0000ef          	jal	80000dd0 <acquire>
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
    80000af4:	800007b7          	lui	a5,0x80000
    80000af8:	97a6                	add	a5,a5,s1
    80000afa:	83b1                	srli	a5,a5,0xc
    80000afc:	2781                	sext.w	a5,a5

  /* Only free if reference count is zero */
  if (kern.page_ref_count[index] > 0) {
    80000afe:	00279693          	slli	a3,a5,0x2
    80000b02:	00013717          	auipc	a4,0x13
    80000b06:	6fe70713          	addi	a4,a4,1790 # 80014200 <kern>
    80000b0a:	9736                	add	a4,a4,a3
    80000b0c:	4318                	lw	a4,0(a4)
    80000b0e:	00e05a63          	blez	a4,80000b22 <kfree+0x60>
    kern.page_ref_count[index]--;
    80000b12:	8636                	mv	a2,a3
    80000b14:	00013697          	auipc	a3,0x13
    80000b18:	6ec68693          	addi	a3,a3,1772 # 80014200 <kern>
    80000b1c:	96b2                	add	a3,a3,a2
    80000b1e:	377d                	addiw	a4,a4,-1
    80000b20:	c298                	sw	a4,0(a3)
  }

  /* else will free the page */
  if (kern.page_ref_count[index] == 0) {
    80000b22:	078a                	slli	a5,a5,0x2
    80000b24:	00013717          	auipc	a4,0x13
    80000b28:	6dc70713          	addi	a4,a4,1756 # 80014200 <kern>
    80000b2c:	97ba                	add	a5,a5,a4
    80000b2e:	439c                	lw	a5,0(a5)
    80000b30:	c395                	beqz	a5,80000b54 <kfree+0x92>
    r->next = kmem.freelist;
    kmem.freelist = r;
    kern.numFreePages++;
  }

  release(&kmem.lock);
    80000b32:	00013517          	auipc	a0,0x13
    80000b36:	6ae50513          	addi	a0,a0,1710 # 800141e0 <kmem>
    80000b3a:	32e000ef          	jal	80000e68 <release>
}
    80000b3e:	60e2                	ld	ra,24(sp)
    80000b40:	6442                	ld	s0,16(sp)
    80000b42:	64a2                	ld	s1,8(sp)
    80000b44:	6105                	addi	sp,sp,32
    80000b46:	8082                	ret
    panic("kfree");
    80000b48:	00007517          	auipc	a0,0x7
    80000b4c:	51850513          	addi	a0,a0,1304 # 80008060 <etext+0x60>
    80000b50:	c45ff0ef          	jal	80000794 <panic>
    memset(pa, 1, PGSIZE);
    80000b54:	6605                	lui	a2,0x1
    80000b56:	4585                	li	a1,1
    80000b58:	8526                	mv	a0,s1
    80000b5a:	34a000ef          	jal	80000ea4 <memset>
    r->next = kmem.freelist;
    80000b5e:	00013797          	auipc	a5,0x13
    80000b62:	68278793          	addi	a5,a5,1666 # 800141e0 <kmem>
    80000b66:	6f98                	ld	a4,24(a5)
    80000b68:	e098                	sd	a4,0(s1)
    kmem.freelist = r;
    80000b6a:	ef84                	sd	s1,24(a5)
    kern.numFreePages++;
    80000b6c:	00033717          	auipc	a4,0x33
    80000b70:	69470713          	addi	a4,a4,1684 # 80034200 <kern+0x20000>
    80000b74:	431c                	lw	a5,0(a4)
    80000b76:	2785                	addiw	a5,a5,1
    80000b78:	c31c                	sw	a5,0(a4)
    80000b7a:	bf65                	j	80000b32 <kfree+0x70>

0000000080000b7c <freerange>:
{
    80000b7c:	7179                	addi	sp,sp,-48
    80000b7e:	f406                	sd	ra,40(sp)
    80000b80:	f022                	sd	s0,32(sp)
    80000b82:	ec26                	sd	s1,24(sp)
    80000b84:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000b86:	6785                	lui	a5,0x1
    80000b88:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000b8c:	00e504b3          	add	s1,a0,a4
    80000b90:	777d                	lui	a4,0xfffff
    80000b92:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000b94:	94be                	add	s1,s1,a5
    80000b96:	0295e263          	bltu	a1,s1,80000bba <freerange+0x3e>
    80000b9a:	e84a                	sd	s2,16(sp)
    80000b9c:	e44e                	sd	s3,8(sp)
    80000b9e:	e052                	sd	s4,0(sp)
    80000ba0:	892e                	mv	s2,a1
    kfree(p);
    80000ba2:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ba4:	6985                	lui	s3,0x1
    kfree(p);
    80000ba6:	01448533          	add	a0,s1,s4
    80000baa:	f19ff0ef          	jal	80000ac2 <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000bae:	94ce                	add	s1,s1,s3
    80000bb0:	fe997be3          	bgeu	s2,s1,80000ba6 <freerange+0x2a>
    80000bb4:	6942                	ld	s2,16(sp)
    80000bb6:	69a2                	ld	s3,8(sp)
    80000bb8:	6a02                	ld	s4,0(sp)
}
    80000bba:	70a2                	ld	ra,40(sp)
    80000bbc:	7402                	ld	s0,32(sp)
    80000bbe:	64e2                	ld	s1,24(sp)
    80000bc0:	6145                	addi	sp,sp,48
    80000bc2:	8082                	ret

0000000080000bc4 <kinit>:
{
    80000bc4:	1101                	addi	sp,sp,-32
    80000bc6:	ec06                	sd	ra,24(sp)
    80000bc8:	e822                	sd	s0,16(sp)
    80000bca:	e426                	sd	s1,8(sp)
    80000bcc:	1000                	addi	s0,sp,32
  initlock(&kmem.lock, "kmem");
    80000bce:	00013497          	auipc	s1,0x13
    80000bd2:	61248493          	addi	s1,s1,1554 # 800141e0 <kmem>
    80000bd6:	00007597          	auipc	a1,0x7
    80000bda:	49258593          	addi	a1,a1,1170 # 80008068 <etext+0x68>
    80000bde:	8526                	mv	a0,s1
    80000be0:	170000ef          	jal	80000d50 <initlock>
  kmem.freelist = 0;
    80000be4:	0004bc23          	sd	zero,24(s1)
  kern.numFreePages = 0;
    80000be8:	00033497          	auipc	s1,0x33
    80000bec:	61848493          	addi	s1,s1,1560 # 80034200 <kern+0x20000>
    80000bf0:	0004a023          	sw	zero,0(s1)
  freerange(end, (void*)PHYSTOP);
    80000bf4:	45c5                	li	a1,17
    80000bf6:	05ee                	slli	a1,a1,0x1b
    80000bf8:	0009d517          	auipc	a0,0x9d
    80000bfc:	ba050513          	addi	a0,a0,-1120 # 8009d798 <end>
    80000c00:	f7dff0ef          	jal	80000b7c <freerange>
  for (int i = 0; i < MAX_PAGES; i++) {
    80000c04:	00013797          	auipc	a5,0x13
    80000c08:	5fc78793          	addi	a5,a5,1532 # 80014200 <kern>
    80000c0c:	8726                	mv	a4,s1
    kern.page_ref_count[i] = 0;
    80000c0e:	0007a023          	sw	zero,0(a5)
  for (int i = 0; i < MAX_PAGES; i++) {
    80000c12:	0791                	addi	a5,a5,4
    80000c14:	fee79de3          	bne	a5,a4,80000c0e <kinit+0x4a>
}
    80000c18:	60e2                	ld	ra,24(sp)
    80000c1a:	6442                	ld	s0,16(sp)
    80000c1c:	64a2                	ld	s1,8(sp)
    80000c1e:	6105                	addi	sp,sp,32
    80000c20:	8082                	ret

0000000080000c22 <decrement_page_ref_count>:
void decrement_page_ref_count(void *pa) {
    80000c22:	1101                	addi	sp,sp,-32
    80000c24:	ec06                	sd	ra,24(sp)
    80000c26:	e822                	sd	s0,16(sp)
    80000c28:	e426                	sd	s1,8(sp)
    80000c2a:	1000                	addi	s0,sp,32
    80000c2c:	84aa                	mv	s1,a0
  acquire(&kmem.lock);
    80000c2e:	00013517          	auipc	a0,0x13
    80000c32:	5b250513          	addi	a0,a0,1458 # 800141e0 <kmem>
    80000c36:	19a000ef          	jal	80000dd0 <acquire>
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
    80000c3a:	800007b7          	lui	a5,0x80000
    80000c3e:	97a6                	add	a5,a5,s1
    80000c40:	83b1                	srli	a5,a5,0xc
    80000c42:	2781                	sext.w	a5,a5
  if (kern.page_ref_count[index] > 0) {
    80000c44:	00279693          	slli	a3,a5,0x2
    80000c48:	00013717          	auipc	a4,0x13
    80000c4c:	5b870713          	addi	a4,a4,1464 # 80014200 <kern>
    80000c50:	9736                	add	a4,a4,a3
    80000c52:	4318                	lw	a4,0(a4)
    80000c54:	00e04d63          	bgtz	a4,80000c6e <decrement_page_ref_count+0x4c>
  release(&kmem.lock);
    80000c58:	00013517          	auipc	a0,0x13
    80000c5c:	58850513          	addi	a0,a0,1416 # 800141e0 <kmem>
    80000c60:	208000ef          	jal	80000e68 <release>
}
    80000c64:	60e2                	ld	ra,24(sp)
    80000c66:	6442                	ld	s0,16(sp)
    80000c68:	64a2                	ld	s1,8(sp)
    80000c6a:	6105                	addi	sp,sp,32
    80000c6c:	8082                	ret
    80000c6e:	e04a                	sd	s2,0(sp)
    kern.page_ref_count[index]--;
    80000c70:	377d                	addiw	a4,a4,-1
    80000c72:	0007091b          	sext.w	s2,a4
    80000c76:	87b6                	mv	a5,a3
    80000c78:	00013697          	auipc	a3,0x13
    80000c7c:	58868693          	addi	a3,a3,1416 # 80014200 <kern>
    80000c80:	97b6                	add	a5,a5,a3
    80000c82:	c398                	sw	a4,0(a5)
    release(&kmem.lock);
    80000c84:	00013517          	auipc	a0,0x13
    80000c88:	55c50513          	addi	a0,a0,1372 # 800141e0 <kmem>
    80000c8c:	1dc000ef          	jal	80000e68 <release>
    if (should_free) {
    80000c90:	00090463          	beqz	s2,80000c98 <decrement_page_ref_count+0x76>
    80000c94:	6902                	ld	s2,0(sp)
    80000c96:	b7f9                	j	80000c64 <decrement_page_ref_count+0x42>
      kfree(pa);
    80000c98:	8526                	mv	a0,s1
    80000c9a:	e29ff0ef          	jal	80000ac2 <kfree>
    80000c9e:	6902                	ld	s2,0(sp)
    80000ca0:	b7d1                	j	80000c64 <decrement_page_ref_count+0x42>

0000000080000ca2 <kalloc>:
/* Allocate one 4096-byte page of physical memory. */
/* Returns a pointer that the kernel can use. */
/* Returns 0 if the memory cannot be allocated. */
void *
kalloc(void)
{
    80000ca2:	1101                	addi	sp,sp,-32
    80000ca4:	ec06                	sd	ra,24(sp)
    80000ca6:	e822                	sd	s0,16(sp)
    80000ca8:	e426                	sd	s1,8(sp)
    80000caa:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000cac:	00013497          	auipc	s1,0x13
    80000cb0:	53448493          	addi	s1,s1,1332 # 800141e0 <kmem>
    80000cb4:	8526                	mv	a0,s1
    80000cb6:	11a000ef          	jal	80000dd0 <acquire>
  r = kmem.freelist;
    80000cba:	6c84                	ld	s1,24(s1)
  if(r)
    80000cbc:	c8a1                	beqz	s1,80000d0c <kalloc+0x6a>
    80000cbe:	e04a                	sd	s2,0(sp)
    kmem.freelist = r->next;
    80000cc0:	609c                	ld	a5,0(s1)
    80000cc2:	00013917          	auipc	s2,0x13
    80000cc6:	51e90913          	addi	s2,s2,1310 # 800141e0 <kmem>
    80000cca:	00f93c23          	sd	a5,24(s2)
  release(&kmem.lock);
    80000cce:	854a                	mv	a0,s2
    80000cd0:	198000ef          	jal	80000e68 <release>

  if(r) {
    memset((char*)r, 5, PGSIZE); /* fill with junk */
    80000cd4:	6605                	lui	a2,0x1
    80000cd6:	4595                	li	a1,5
    80000cd8:	8526                	mv	a0,s1
    80000cda:	1ca000ef          	jal	80000ea4 <memset>
    /* CMPT 332 GROUP 70 Change, Fall 2024 */
    increment_page_ref_count((void*)r);
    80000cde:	8526                	mv	a0,s1
    80000ce0:	d63ff0ef          	jal	80000a42 <increment_page_ref_count>
    acquire(&kmem.lock);
    80000ce4:	854a                	mv	a0,s2
    80000ce6:	0ea000ef          	jal	80000dd0 <acquire>
    kern.numFreePages--;
    80000cea:	00033717          	auipc	a4,0x33
    80000cee:	51670713          	addi	a4,a4,1302 # 80034200 <kern+0x20000>
    80000cf2:	431c                	lw	a5,0(a4)
    80000cf4:	37fd                	addiw	a5,a5,-1 # 7fffffff <_entry-0x1>
    80000cf6:	c31c                	sw	a5,0(a4)
    release(&kmem.lock);
    80000cf8:	854a                	mv	a0,s2
    80000cfa:	16e000ef          	jal	80000e68 <release>
  }
  return (void*)r;
    80000cfe:	6902                	ld	s2,0(sp)
}
    80000d00:	8526                	mv	a0,s1
    80000d02:	60e2                	ld	ra,24(sp)
    80000d04:	6442                	ld	s0,16(sp)
    80000d06:	64a2                	ld	s1,8(sp)
    80000d08:	6105                	addi	sp,sp,32
    80000d0a:	8082                	ret
  release(&kmem.lock);
    80000d0c:	00013517          	auipc	a0,0x13
    80000d10:	4d450513          	addi	a0,a0,1236 # 800141e0 <kmem>
    80000d14:	154000ef          	jal	80000e68 <release>
  if(r) {
    80000d18:	b7e5                	j	80000d00 <kalloc+0x5e>

0000000080000d1a <getNumFreePages>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64
getNumFreePages(void)
{
    80000d1a:	1101                	addi	sp,sp,-32
    80000d1c:	ec06                	sd	ra,24(sp)
    80000d1e:	e822                	sd	s0,16(sp)
    80000d20:	e426                	sd	s1,8(sp)
    80000d22:	e04a                	sd	s2,0(sp)
    80000d24:	1000                	addi	s0,sp,32
  acquire(&kmem.lock);
    80000d26:	00013497          	auipc	s1,0x13
    80000d2a:	4ba48493          	addi	s1,s1,1210 # 800141e0 <kmem>
    80000d2e:	8526                	mv	a0,s1
    80000d30:	0a0000ef          	jal	80000dd0 <acquire>
  uint64 free_pages = kern.numFreePages;
    80000d34:	00033917          	auipc	s2,0x33
    80000d38:	4cc92903          	lw	s2,1228(s2) # 80034200 <kern+0x20000>
  release(&kmem.lock);
    80000d3c:	8526                	mv	a0,s1
    80000d3e:	12a000ef          	jal	80000e68 <release>
  return free_pages;
}
    80000d42:	854a                	mv	a0,s2
    80000d44:	60e2                	ld	ra,24(sp)
    80000d46:	6442                	ld	s0,16(sp)
    80000d48:	64a2                	ld	s1,8(sp)
    80000d4a:	6902                	ld	s2,0(sp)
    80000d4c:	6105                	addi	sp,sp,32
    80000d4e:	8082                	ret

0000000080000d50 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000d50:	1141                	addi	sp,sp,-16
    80000d52:	e422                	sd	s0,8(sp)
    80000d54:	0800                	addi	s0,sp,16
  lk->name = name;
    80000d56:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000d58:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000d5c:	00053823          	sd	zero,16(a0)
}
    80000d60:	6422                	ld	s0,8(sp)
    80000d62:	0141                	addi	sp,sp,16
    80000d64:	8082                	ret

0000000080000d66 <holding>:
/* Interrupts must be off. */
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000d66:	411c                	lw	a5,0(a0)
    80000d68:	e399                	bnez	a5,80000d6e <holding+0x8>
    80000d6a:	4501                	li	a0,0
  return r;
}
    80000d6c:	8082                	ret
{
    80000d6e:	1101                	addi	sp,sp,-32
    80000d70:	ec06                	sd	ra,24(sp)
    80000d72:	e822                	sd	s0,16(sp)
    80000d74:	e426                	sd	s1,8(sp)
    80000d76:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000d78:	6904                	ld	s1,16(a0)
    80000d7a:	5f7000ef          	jal	80001b70 <mycpu>
    80000d7e:	40a48533          	sub	a0,s1,a0
    80000d82:	00153513          	seqz	a0,a0
}
    80000d86:	60e2                	ld	ra,24(sp)
    80000d88:	6442                	ld	s0,16(sp)
    80000d8a:	64a2                	ld	s1,8(sp)
    80000d8c:	6105                	addi	sp,sp,32
    80000d8e:	8082                	ret

0000000080000d90 <push_off>:
/* it takes two pop_off()s to undo two push_off()s.  Also, if interrupts */
/* are initially off, then push_off, pop_off leaves them off. */

void
push_off(void)
{
    80000d90:	1101                	addi	sp,sp,-32
    80000d92:	ec06                	sd	ra,24(sp)
    80000d94:	e822                	sd	s0,16(sp)
    80000d96:	e426                	sd	s1,8(sp)
    80000d98:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000d9a:	100024f3          	csrr	s1,sstatus
    80000d9e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000da2:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000da4:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000da8:	5c9000ef          	jal	80001b70 <mycpu>
    80000dac:	5d3c                	lw	a5,120(a0)
    80000dae:	cb99                	beqz	a5,80000dc4 <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000db0:	5c1000ef          	jal	80001b70 <mycpu>
    80000db4:	5d3c                	lw	a5,120(a0)
    80000db6:	2785                	addiw	a5,a5,1
    80000db8:	dd3c                	sw	a5,120(a0)
}
    80000dba:	60e2                	ld	ra,24(sp)
    80000dbc:	6442                	ld	s0,16(sp)
    80000dbe:	64a2                	ld	s1,8(sp)
    80000dc0:	6105                	addi	sp,sp,32
    80000dc2:	8082                	ret
    mycpu()->intena = old;
    80000dc4:	5ad000ef          	jal	80001b70 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000dc8:	8085                	srli	s1,s1,0x1
    80000dca:	8885                	andi	s1,s1,1
    80000dcc:	dd64                	sw	s1,124(a0)
    80000dce:	b7cd                	j	80000db0 <push_off+0x20>

0000000080000dd0 <acquire>:
{
    80000dd0:	1101                	addi	sp,sp,-32
    80000dd2:	ec06                	sd	ra,24(sp)
    80000dd4:	e822                	sd	s0,16(sp)
    80000dd6:	e426                	sd	s1,8(sp)
    80000dd8:	1000                	addi	s0,sp,32
    80000dda:	84aa                	mv	s1,a0
  push_off(); /* disable interrupts to avoid deadlock. */
    80000ddc:	fb5ff0ef          	jal	80000d90 <push_off>
  if(holding(lk))
    80000de0:	8526                	mv	a0,s1
    80000de2:	f85ff0ef          	jal	80000d66 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000de6:	4705                	li	a4,1
  if(holding(lk))
    80000de8:	e105                	bnez	a0,80000e08 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000dea:	87ba                	mv	a5,a4
    80000dec:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000df0:	2781                	sext.w	a5,a5
    80000df2:	ffe5                	bnez	a5,80000dea <acquire+0x1a>
  __sync_synchronize();
    80000df4:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000df8:	579000ef          	jal	80001b70 <mycpu>
    80000dfc:	e888                	sd	a0,16(s1)
}
    80000dfe:	60e2                	ld	ra,24(sp)
    80000e00:	6442                	ld	s0,16(sp)
    80000e02:	64a2                	ld	s1,8(sp)
    80000e04:	6105                	addi	sp,sp,32
    80000e06:	8082                	ret
    panic("acquire");
    80000e08:	00007517          	auipc	a0,0x7
    80000e0c:	26850513          	addi	a0,a0,616 # 80008070 <etext+0x70>
    80000e10:	985ff0ef          	jal	80000794 <panic>

0000000080000e14 <pop_off>:

void
pop_off(void)
{
    80000e14:	1141                	addi	sp,sp,-16
    80000e16:	e406                	sd	ra,8(sp)
    80000e18:	e022                	sd	s0,0(sp)
    80000e1a:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000e1c:	555000ef          	jal	80001b70 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000e20:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000e24:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000e26:	e78d                	bnez	a5,80000e50 <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000e28:	5d3c                	lw	a5,120(a0)
    80000e2a:	02f05963          	blez	a5,80000e5c <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80000e2e:	37fd                	addiw	a5,a5,-1
    80000e30:	0007871b          	sext.w	a4,a5
    80000e34:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000e36:	eb09                	bnez	a4,80000e48 <pop_off+0x34>
    80000e38:	5d7c                	lw	a5,124(a0)
    80000e3a:	c799                	beqz	a5,80000e48 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000e3c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000e40:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000e44:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000e48:	60a2                	ld	ra,8(sp)
    80000e4a:	6402                	ld	s0,0(sp)
    80000e4c:	0141                	addi	sp,sp,16
    80000e4e:	8082                	ret
    panic("pop_off - interruptible");
    80000e50:	00007517          	auipc	a0,0x7
    80000e54:	22850513          	addi	a0,a0,552 # 80008078 <etext+0x78>
    80000e58:	93dff0ef          	jal	80000794 <panic>
    panic("pop_off");
    80000e5c:	00007517          	auipc	a0,0x7
    80000e60:	23450513          	addi	a0,a0,564 # 80008090 <etext+0x90>
    80000e64:	931ff0ef          	jal	80000794 <panic>

0000000080000e68 <release>:
{
    80000e68:	1101                	addi	sp,sp,-32
    80000e6a:	ec06                	sd	ra,24(sp)
    80000e6c:	e822                	sd	s0,16(sp)
    80000e6e:	e426                	sd	s1,8(sp)
    80000e70:	1000                	addi	s0,sp,32
    80000e72:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000e74:	ef3ff0ef          	jal	80000d66 <holding>
    80000e78:	c105                	beqz	a0,80000e98 <release+0x30>
  lk->cpu = 0;
    80000e7a:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000e7e:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000e82:	0f50000f          	fence	iorw,ow
    80000e86:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000e8a:	f8bff0ef          	jal	80000e14 <pop_off>
}
    80000e8e:	60e2                	ld	ra,24(sp)
    80000e90:	6442                	ld	s0,16(sp)
    80000e92:	64a2                	ld	s1,8(sp)
    80000e94:	6105                	addi	sp,sp,32
    80000e96:	8082                	ret
    panic("release");
    80000e98:	00007517          	auipc	a0,0x7
    80000e9c:	20050513          	addi	a0,a0,512 # 80008098 <etext+0x98>
    80000ea0:	8f5ff0ef          	jal	80000794 <panic>

0000000080000ea4 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000ea4:	1141                	addi	sp,sp,-16
    80000ea6:	e422                	sd	s0,8(sp)
    80000ea8:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000eaa:	ca19                	beqz	a2,80000ec0 <memset+0x1c>
    80000eac:	87aa                	mv	a5,a0
    80000eae:	1602                	slli	a2,a2,0x20
    80000eb0:	9201                	srli	a2,a2,0x20
    80000eb2:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000eb6:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000eba:	0785                	addi	a5,a5,1
    80000ebc:	fee79de3          	bne	a5,a4,80000eb6 <memset+0x12>
  }
  return dst;
}
    80000ec0:	6422                	ld	s0,8(sp)
    80000ec2:	0141                	addi	sp,sp,16
    80000ec4:	8082                	ret

0000000080000ec6 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000ec6:	1141                	addi	sp,sp,-16
    80000ec8:	e422                	sd	s0,8(sp)
    80000eca:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000ecc:	ca05                	beqz	a2,80000efc <memcmp+0x36>
    80000ece:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000ed2:	1682                	slli	a3,a3,0x20
    80000ed4:	9281                	srli	a3,a3,0x20
    80000ed6:	0685                	addi	a3,a3,1
    80000ed8:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000eda:	00054783          	lbu	a5,0(a0)
    80000ede:	0005c703          	lbu	a4,0(a1)
    80000ee2:	00e79863          	bne	a5,a4,80000ef2 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000ee6:	0505                	addi	a0,a0,1
    80000ee8:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000eea:	fed518e3          	bne	a0,a3,80000eda <memcmp+0x14>
  }

  return 0;
    80000eee:	4501                	li	a0,0
    80000ef0:	a019                	j	80000ef6 <memcmp+0x30>
      return *s1 - *s2;
    80000ef2:	40e7853b          	subw	a0,a5,a4
}
    80000ef6:	6422                	ld	s0,8(sp)
    80000ef8:	0141                	addi	sp,sp,16
    80000efa:	8082                	ret
  return 0;
    80000efc:	4501                	li	a0,0
    80000efe:	bfe5                	j	80000ef6 <memcmp+0x30>

0000000080000f00 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000f00:	1141                	addi	sp,sp,-16
    80000f02:	e422                	sd	s0,8(sp)
    80000f04:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000f06:	c205                	beqz	a2,80000f26 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000f08:	02a5e263          	bltu	a1,a0,80000f2c <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000f0c:	1602                	slli	a2,a2,0x20
    80000f0e:	9201                	srli	a2,a2,0x20
    80000f10:	00c587b3          	add	a5,a1,a2
{
    80000f14:	872a                	mv	a4,a0
      *d++ = *s++;
    80000f16:	0585                	addi	a1,a1,1
    80000f18:	0705                	addi	a4,a4,1
    80000f1a:	fff5c683          	lbu	a3,-1(a1)
    80000f1e:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000f22:	feb79ae3          	bne	a5,a1,80000f16 <memmove+0x16>

  return dst;
}
    80000f26:	6422                	ld	s0,8(sp)
    80000f28:	0141                	addi	sp,sp,16
    80000f2a:	8082                	ret
  if(s < d && s + n > d){
    80000f2c:	02061693          	slli	a3,a2,0x20
    80000f30:	9281                	srli	a3,a3,0x20
    80000f32:	00d58733          	add	a4,a1,a3
    80000f36:	fce57be3          	bgeu	a0,a4,80000f0c <memmove+0xc>
    d += n;
    80000f3a:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000f3c:	fff6079b          	addiw	a5,a2,-1
    80000f40:	1782                	slli	a5,a5,0x20
    80000f42:	9381                	srli	a5,a5,0x20
    80000f44:	fff7c793          	not	a5,a5
    80000f48:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000f4a:	177d                	addi	a4,a4,-1
    80000f4c:	16fd                	addi	a3,a3,-1
    80000f4e:	00074603          	lbu	a2,0(a4)
    80000f52:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000f56:	fef71ae3          	bne	a4,a5,80000f4a <memmove+0x4a>
    80000f5a:	b7f1                	j	80000f26 <memmove+0x26>

0000000080000f5c <memcpy>:

/* memcpy exists to placate GCC.  Use memmove. */
void*
memcpy(void *dst, const void *src, uint n)
{
    80000f5c:	1141                	addi	sp,sp,-16
    80000f5e:	e406                	sd	ra,8(sp)
    80000f60:	e022                	sd	s0,0(sp)
    80000f62:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000f64:	f9dff0ef          	jal	80000f00 <memmove>
}
    80000f68:	60a2                	ld	ra,8(sp)
    80000f6a:	6402                	ld	s0,0(sp)
    80000f6c:	0141                	addi	sp,sp,16
    80000f6e:	8082                	ret

0000000080000f70 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000f70:	1141                	addi	sp,sp,-16
    80000f72:	e422                	sd	s0,8(sp)
    80000f74:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000f76:	ce11                	beqz	a2,80000f92 <strncmp+0x22>
    80000f78:	00054783          	lbu	a5,0(a0)
    80000f7c:	cf89                	beqz	a5,80000f96 <strncmp+0x26>
    80000f7e:	0005c703          	lbu	a4,0(a1)
    80000f82:	00f71a63          	bne	a4,a5,80000f96 <strncmp+0x26>
    n--, p++, q++;
    80000f86:	367d                	addiw	a2,a2,-1
    80000f88:	0505                	addi	a0,a0,1
    80000f8a:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000f8c:	f675                	bnez	a2,80000f78 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000f8e:	4501                	li	a0,0
    80000f90:	a801                	j	80000fa0 <strncmp+0x30>
    80000f92:	4501                	li	a0,0
    80000f94:	a031                	j	80000fa0 <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000f96:	00054503          	lbu	a0,0(a0)
    80000f9a:	0005c783          	lbu	a5,0(a1)
    80000f9e:	9d1d                	subw	a0,a0,a5
}
    80000fa0:	6422                	ld	s0,8(sp)
    80000fa2:	0141                	addi	sp,sp,16
    80000fa4:	8082                	ret

0000000080000fa6 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000fa6:	1141                	addi	sp,sp,-16
    80000fa8:	e422                	sd	s0,8(sp)
    80000faa:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000fac:	87aa                	mv	a5,a0
    80000fae:	86b2                	mv	a3,a2
    80000fb0:	367d                	addiw	a2,a2,-1
    80000fb2:	02d05563          	blez	a3,80000fdc <strncpy+0x36>
    80000fb6:	0785                	addi	a5,a5,1
    80000fb8:	0005c703          	lbu	a4,0(a1)
    80000fbc:	fee78fa3          	sb	a4,-1(a5)
    80000fc0:	0585                	addi	a1,a1,1
    80000fc2:	f775                	bnez	a4,80000fae <strncpy+0x8>
    ;
  while(n-- > 0)
    80000fc4:	873e                	mv	a4,a5
    80000fc6:	9fb5                	addw	a5,a5,a3
    80000fc8:	37fd                	addiw	a5,a5,-1
    80000fca:	00c05963          	blez	a2,80000fdc <strncpy+0x36>
    *s++ = 0;
    80000fce:	0705                	addi	a4,a4,1
    80000fd0:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000fd4:	40e786bb          	subw	a3,a5,a4
    80000fd8:	fed04be3          	bgtz	a3,80000fce <strncpy+0x28>
  return os;
}
    80000fdc:	6422                	ld	s0,8(sp)
    80000fde:	0141                	addi	sp,sp,16
    80000fe0:	8082                	ret

0000000080000fe2 <safestrcpy>:

/* Like strncpy but guaranteed to NUL-terminate. */
char*
safestrcpy(char *s, const char *t, int n)
{
    80000fe2:	1141                	addi	sp,sp,-16
    80000fe4:	e422                	sd	s0,8(sp)
    80000fe6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000fe8:	02c05363          	blez	a2,8000100e <safestrcpy+0x2c>
    80000fec:	fff6069b          	addiw	a3,a2,-1
    80000ff0:	1682                	slli	a3,a3,0x20
    80000ff2:	9281                	srli	a3,a3,0x20
    80000ff4:	96ae                	add	a3,a3,a1
    80000ff6:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000ff8:	00d58963          	beq	a1,a3,8000100a <safestrcpy+0x28>
    80000ffc:	0585                	addi	a1,a1,1
    80000ffe:	0785                	addi	a5,a5,1
    80001000:	fff5c703          	lbu	a4,-1(a1)
    80001004:	fee78fa3          	sb	a4,-1(a5)
    80001008:	fb65                	bnez	a4,80000ff8 <safestrcpy+0x16>
    ;
  *s = 0;
    8000100a:	00078023          	sb	zero,0(a5)
  return os;
}
    8000100e:	6422                	ld	s0,8(sp)
    80001010:	0141                	addi	sp,sp,16
    80001012:	8082                	ret

0000000080001014 <strlen>:

int
strlen(const char *s)
{
    80001014:	1141                	addi	sp,sp,-16
    80001016:	e422                	sd	s0,8(sp)
    80001018:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    8000101a:	00054783          	lbu	a5,0(a0)
    8000101e:	cf91                	beqz	a5,8000103a <strlen+0x26>
    80001020:	0505                	addi	a0,a0,1
    80001022:	87aa                	mv	a5,a0
    80001024:	86be                	mv	a3,a5
    80001026:	0785                	addi	a5,a5,1
    80001028:	fff7c703          	lbu	a4,-1(a5)
    8000102c:	ff65                	bnez	a4,80001024 <strlen+0x10>
    8000102e:	40a6853b          	subw	a0,a3,a0
    80001032:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80001034:	6422                	ld	s0,8(sp)
    80001036:	0141                	addi	sp,sp,16
    80001038:	8082                	ret
  for(n = 0; s[n]; n++)
    8000103a:	4501                	li	a0,0
    8000103c:	bfe5                	j	80001034 <strlen+0x20>

000000008000103e <main>:
volatile static int started = 0;

/* start() jumps here in supervisor mode on all CPUs. */
void
main()
{
    8000103e:	1141                	addi	sp,sp,-16
    80001040:	e406                	sd	ra,8(sp)
    80001042:	e022                	sd	s0,0(sp)
    80001044:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80001046:	31b000ef          	jal	80001b60 <cpuid>
    virtio_disk_init(); /* emulated hard disk */
    userinit();      /* first user process */
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    8000104a:	0000b717          	auipc	a4,0xb
    8000104e:	05e70713          	addi	a4,a4,94 # 8000c0a8 <started>
  if(cpuid() == 0){
    80001052:	c51d                	beqz	a0,80001080 <main+0x42>
    while(started == 0)
    80001054:	431c                	lw	a5,0(a4)
    80001056:	2781                	sext.w	a5,a5
    80001058:	dff5                	beqz	a5,80001054 <main+0x16>
      ;
    __sync_synchronize();
    8000105a:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    8000105e:	303000ef          	jal	80001b60 <cpuid>
    80001062:	85aa                	mv	a1,a0
    80001064:	00007517          	auipc	a0,0x7
    80001068:	05c50513          	addi	a0,a0,92 # 800080c0 <etext+0xc0>
    8000106c:	c56ff0ef          	jal	800004c2 <printf>
    kvminithart();    /* turn on paging */
    80001070:	080000ef          	jal	800010f0 <kvminithart>
    trapinithart();   /* install kernel trap vector */
    80001074:	632010ef          	jal	800026a6 <trapinithart>
    plicinithart();   /* ask PLIC for device interrupts */
    80001078:	640040ef          	jal	800056b8 <plicinithart>
  }

  scheduler();        
    8000107c:	761000ef          	jal	80001fdc <scheduler>
    consoleinit();
    80001080:	b6cff0ef          	jal	800003ec <consoleinit>
    printfinit();
    80001084:	f4aff0ef          	jal	800007ce <printfinit>
    printf("\n");
    80001088:	00007517          	auipc	a0,0x7
    8000108c:	01850513          	addi	a0,a0,24 # 800080a0 <etext+0xa0>
    80001090:	c32ff0ef          	jal	800004c2 <printf>
    printf("xv6 kernel is booting\n");
    80001094:	00007517          	auipc	a0,0x7
    80001098:	01450513          	addi	a0,a0,20 # 800080a8 <etext+0xa8>
    8000109c:	c26ff0ef          	jal	800004c2 <printf>
    printf("\n");
    800010a0:	00007517          	auipc	a0,0x7
    800010a4:	00050513          	mv	a0,a0
    800010a8:	c1aff0ef          	jal	800004c2 <printf>
    kinit();         /* physical page allocator */
    800010ac:	b19ff0ef          	jal	80000bc4 <kinit>
    kvminit();       /* create kernel page table */
    800010b0:	2ca000ef          	jal	8000137a <kvminit>
    kvminithart();   /* turn on paging */
    800010b4:	03c000ef          	jal	800010f0 <kvminithart>
    procinit();      /* process table */
    800010b8:	11d000ef          	jal	800019d4 <procinit>
    trapinit();      /* trap vectors */
    800010bc:	5c6010ef          	jal	80002682 <trapinit>
    trapinithart();  /* install kernel trap vector */
    800010c0:	5e6010ef          	jal	800026a6 <trapinithart>
    plicinit();      /* set up interrupt controller */
    800010c4:	5da040ef          	jal	8000569e <plicinit>
    plicinithart();  /* ask PLIC for device interrupts */
    800010c8:	5f0040ef          	jal	800056b8 <plicinithart>
    binit();         /* buffer cache */
    800010cc:	595010ef          	jal	80002e60 <binit>
    iinit();         /* inode table */
    800010d0:	386020ef          	jal	80003456 <iinit>
    fileinit();      /* file table */
    800010d4:	132030ef          	jal	80004206 <fileinit>
    virtio_disk_init(); /* emulated hard disk */
    800010d8:	6d0040ef          	jal	800057a8 <virtio_disk_init>
    userinit();      /* first user process */
    800010dc:	521000ef          	jal	80001dfc <userinit>
    __sync_synchronize();
    800010e0:	0ff0000f          	fence
    started = 1;
    800010e4:	4785                	li	a5,1
    800010e6:	0000b717          	auipc	a4,0xb
    800010ea:	fcf72123          	sw	a5,-62(a4) # 8000c0a8 <started>
    800010ee:	b779                	j	8000107c <main+0x3e>

00000000800010f0 <kvminithart>:

/* Switch h/w page table register to the kernel's page table, */
/* and enable paging. */
void
kvminithart()
{
    800010f0:	1141                	addi	sp,sp,-16
    800010f2:	e422                	sd	s0,8(sp)
    800010f4:	0800                	addi	s0,sp,16
/* flush the TLB. */
static inline void
sfence_vma()
{
  /* the zero, zero means flush all TLB entries. */
  asm volatile("sfence.vma zero, zero");
    800010f6:	12000073          	sfence.vma
  /* wait for any previous writes to the page table memory to finish. */
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    800010fa:	0000b797          	auipc	a5,0xb
    800010fe:	fb67b783          	ld	a5,-74(a5) # 8000c0b0 <kernel_pagetable>
    80001102:	83b1                	srli	a5,a5,0xc
    80001104:	577d                	li	a4,-1
    80001106:	177e                	slli	a4,a4,0x3f
    80001108:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    8000110a:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    8000110e:	12000073          	sfence.vma

  /* flush stale entries from the TLB. */
  sfence_vma();
}
    80001112:	6422                	ld	s0,8(sp)
    80001114:	0141                	addi	sp,sp,16
    80001116:	8082                	ret

0000000080001118 <walk>:
/*   21..29 -- 9 bits of level-1 index. */
/*   12..20 -- 9 bits of level-0 index. */
/*    0..11 -- 12 bits of byte offset within the page. */
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001118:	7139                	addi	sp,sp,-64
    8000111a:	fc06                	sd	ra,56(sp)
    8000111c:	f822                	sd	s0,48(sp)
    8000111e:	f426                	sd	s1,40(sp)
    80001120:	f04a                	sd	s2,32(sp)
    80001122:	ec4e                	sd	s3,24(sp)
    80001124:	e852                	sd	s4,16(sp)
    80001126:	e456                	sd	s5,8(sp)
    80001128:	e05a                	sd	s6,0(sp)
    8000112a:	0080                	addi	s0,sp,64
    8000112c:	84aa                	mv	s1,a0
    8000112e:	89ae                	mv	s3,a1
    80001130:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80001132:	57fd                	li	a5,-1
    80001134:	83e9                	srli	a5,a5,0x1a
    80001136:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80001138:	4b31                	li	s6,12
  if(va >= MAXVA)
    8000113a:	02b7fc63          	bgeu	a5,a1,80001172 <walk+0x5a>
    panic("walk");
    8000113e:	00007517          	auipc	a0,0x7
    80001142:	f9a50513          	addi	a0,a0,-102 # 800080d8 <etext+0xd8>
    80001146:	e4eff0ef          	jal	80000794 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    8000114a:	060a8263          	beqz	s5,800011ae <walk+0x96>
    8000114e:	b55ff0ef          	jal	80000ca2 <kalloc>
    80001152:	84aa                	mv	s1,a0
    80001154:	c139                	beqz	a0,8000119a <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80001156:	6605                	lui	a2,0x1
    80001158:	4581                	li	a1,0
    8000115a:	d4bff0ef          	jal	80000ea4 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000115e:	00c4d793          	srli	a5,s1,0xc
    80001162:	07aa                	slli	a5,a5,0xa
    80001164:	0017e793          	ori	a5,a5,1
    80001168:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    8000116c:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ff6185f>
    8000116e:	036a0063          	beq	s4,s6,8000118e <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80001172:	0149d933          	srl	s2,s3,s4
    80001176:	1ff97913          	andi	s2,s2,511
    8000117a:	090e                	slli	s2,s2,0x3
    8000117c:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    8000117e:	00093483          	ld	s1,0(s2)
    80001182:	0014f793          	andi	a5,s1,1
    80001186:	d3f1                	beqz	a5,8000114a <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80001188:	80a9                	srli	s1,s1,0xa
    8000118a:	04b2                	slli	s1,s1,0xc
    8000118c:	b7c5                	j	8000116c <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    8000118e:	00c9d513          	srli	a0,s3,0xc
    80001192:	1ff57513          	andi	a0,a0,511
    80001196:	050e                	slli	a0,a0,0x3
    80001198:	9526                	add	a0,a0,s1
}
    8000119a:	70e2                	ld	ra,56(sp)
    8000119c:	7442                	ld	s0,48(sp)
    8000119e:	74a2                	ld	s1,40(sp)
    800011a0:	7902                	ld	s2,32(sp)
    800011a2:	69e2                	ld	s3,24(sp)
    800011a4:	6a42                	ld	s4,16(sp)
    800011a6:	6aa2                	ld	s5,8(sp)
    800011a8:	6b02                	ld	s6,0(sp)
    800011aa:	6121                	addi	sp,sp,64
    800011ac:	8082                	ret
        return 0;
    800011ae:	4501                	li	a0,0
    800011b0:	b7ed                	j	8000119a <walk+0x82>

00000000800011b2 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    800011b2:	57fd                	li	a5,-1
    800011b4:	83e9                	srli	a5,a5,0x1a
    800011b6:	00b7f463          	bgeu	a5,a1,800011be <walkaddr+0xc>
    return 0;
    800011ba:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    800011bc:	8082                	ret
{
    800011be:	1141                	addi	sp,sp,-16
    800011c0:	e406                	sd	ra,8(sp)
    800011c2:	e022                	sd	s0,0(sp)
    800011c4:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800011c6:	4601                	li	a2,0
    800011c8:	f51ff0ef          	jal	80001118 <walk>
  if(pte == 0)
    800011cc:	c105                	beqz	a0,800011ec <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    800011ce:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    800011d0:	0117f693          	andi	a3,a5,17
    800011d4:	4745                	li	a4,17
    return 0;
    800011d6:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    800011d8:	00e68663          	beq	a3,a4,800011e4 <walkaddr+0x32>
}
    800011dc:	60a2                	ld	ra,8(sp)
    800011de:	6402                	ld	s0,0(sp)
    800011e0:	0141                	addi	sp,sp,16
    800011e2:	8082                	ret
  pa = PTE2PA(*pte);
    800011e4:	83a9                	srli	a5,a5,0xa
    800011e6:	00c79513          	slli	a0,a5,0xc
  return pa;
    800011ea:	bfcd                	j	800011dc <walkaddr+0x2a>
    return 0;
    800011ec:	4501                	li	a0,0
    800011ee:	b7fd                	j	800011dc <walkaddr+0x2a>

00000000800011f0 <mappages>:
/* va and size MUST be page-aligned. */
/* Returns 0 on success, -1 if walk() couldn't */
/* allocate a needed page-table page. */
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800011f0:	715d                	addi	sp,sp,-80
    800011f2:	e486                	sd	ra,72(sp)
    800011f4:	e0a2                	sd	s0,64(sp)
    800011f6:	fc26                	sd	s1,56(sp)
    800011f8:	f84a                	sd	s2,48(sp)
    800011fa:	f44e                	sd	s3,40(sp)
    800011fc:	f052                	sd	s4,32(sp)
    800011fe:	ec56                	sd	s5,24(sp)
    80001200:	e85a                	sd	s6,16(sp)
    80001202:	e45e                	sd	s7,8(sp)
    80001204:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001206:	03459793          	slli	a5,a1,0x34
    8000120a:	e7a9                	bnez	a5,80001254 <mappages+0x64>
    8000120c:	8aaa                	mv	s5,a0
    8000120e:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    80001210:	03461793          	slli	a5,a2,0x34
    80001214:	e7b1                	bnez	a5,80001260 <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    80001216:	ca39                	beqz	a2,8000126c <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80001218:	77fd                	lui	a5,0xfffff
    8000121a:	963e                	add	a2,a2,a5
    8000121c:	00b609b3          	add	s3,a2,a1
  a = va;
    80001220:	892e                	mv	s2,a1
    80001222:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80001226:	6b85                	lui	s7,0x1
    80001228:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    8000122c:	4605                	li	a2,1
    8000122e:	85ca                	mv	a1,s2
    80001230:	8556                	mv	a0,s5
    80001232:	ee7ff0ef          	jal	80001118 <walk>
    80001236:	c539                	beqz	a0,80001284 <mappages+0x94>
    if(*pte & PTE_V)
    80001238:	611c                	ld	a5,0(a0)
    8000123a:	8b85                	andi	a5,a5,1
    8000123c:	ef95                	bnez	a5,80001278 <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    8000123e:	80b1                	srli	s1,s1,0xc
    80001240:	04aa                	slli	s1,s1,0xa
    80001242:	0164e4b3          	or	s1,s1,s6
    80001246:	0014e493          	ori	s1,s1,1
    8000124a:	e104                	sd	s1,0(a0)
    if(a == last)
    8000124c:	05390863          	beq	s2,s3,8000129c <mappages+0xac>
    a += PGSIZE;
    80001250:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80001252:	bfd9                	j	80001228 <mappages+0x38>
    panic("mappages: va not aligned");
    80001254:	00007517          	auipc	a0,0x7
    80001258:	e8c50513          	addi	a0,a0,-372 # 800080e0 <etext+0xe0>
    8000125c:	d38ff0ef          	jal	80000794 <panic>
    panic("mappages: size not aligned");
    80001260:	00007517          	auipc	a0,0x7
    80001264:	ea050513          	addi	a0,a0,-352 # 80008100 <etext+0x100>
    80001268:	d2cff0ef          	jal	80000794 <panic>
    panic("mappages: size");
    8000126c:	00007517          	auipc	a0,0x7
    80001270:	eb450513          	addi	a0,a0,-332 # 80008120 <etext+0x120>
    80001274:	d20ff0ef          	jal	80000794 <panic>
      panic("mappages: remap");
    80001278:	00007517          	auipc	a0,0x7
    8000127c:	eb850513          	addi	a0,a0,-328 # 80008130 <etext+0x130>
    80001280:	d14ff0ef          	jal	80000794 <panic>
      return -1;
    80001284:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001286:	60a6                	ld	ra,72(sp)
    80001288:	6406                	ld	s0,64(sp)
    8000128a:	74e2                	ld	s1,56(sp)
    8000128c:	7942                	ld	s2,48(sp)
    8000128e:	79a2                	ld	s3,40(sp)
    80001290:	7a02                	ld	s4,32(sp)
    80001292:	6ae2                	ld	s5,24(sp)
    80001294:	6b42                	ld	s6,16(sp)
    80001296:	6ba2                	ld	s7,8(sp)
    80001298:	6161                	addi	sp,sp,80
    8000129a:	8082                	ret
  return 0;
    8000129c:	4501                	li	a0,0
    8000129e:	b7e5                	j	80001286 <mappages+0x96>

00000000800012a0 <kvmmap>:
{
    800012a0:	1141                	addi	sp,sp,-16
    800012a2:	e406                	sd	ra,8(sp)
    800012a4:	e022                	sd	s0,0(sp)
    800012a6:	0800                	addi	s0,sp,16
    800012a8:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800012aa:	86b2                	mv	a3,a2
    800012ac:	863e                	mv	a2,a5
    800012ae:	f43ff0ef          	jal	800011f0 <mappages>
    800012b2:	e509                	bnez	a0,800012bc <kvmmap+0x1c>
}
    800012b4:	60a2                	ld	ra,8(sp)
    800012b6:	6402                	ld	s0,0(sp)
    800012b8:	0141                	addi	sp,sp,16
    800012ba:	8082                	ret
    panic("kvmmap");
    800012bc:	00007517          	auipc	a0,0x7
    800012c0:	e8450513          	addi	a0,a0,-380 # 80008140 <etext+0x140>
    800012c4:	cd0ff0ef          	jal	80000794 <panic>

00000000800012c8 <kvmmake>:
{
    800012c8:	1101                	addi	sp,sp,-32
    800012ca:	ec06                	sd	ra,24(sp)
    800012cc:	e822                	sd	s0,16(sp)
    800012ce:	e426                	sd	s1,8(sp)
    800012d0:	e04a                	sd	s2,0(sp)
    800012d2:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800012d4:	9cfff0ef          	jal	80000ca2 <kalloc>
    800012d8:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800012da:	6605                	lui	a2,0x1
    800012dc:	4581                	li	a1,0
    800012de:	bc7ff0ef          	jal	80000ea4 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800012e2:	4719                	li	a4,6
    800012e4:	6685                	lui	a3,0x1
    800012e6:	10000637          	lui	a2,0x10000
    800012ea:	100005b7          	lui	a1,0x10000
    800012ee:	8526                	mv	a0,s1
    800012f0:	fb1ff0ef          	jal	800012a0 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800012f4:	4719                	li	a4,6
    800012f6:	6685                	lui	a3,0x1
    800012f8:	10001637          	lui	a2,0x10001
    800012fc:	100015b7          	lui	a1,0x10001
    80001300:	8526                	mv	a0,s1
    80001302:	f9fff0ef          	jal	800012a0 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001306:	4719                	li	a4,6
    80001308:	040006b7          	lui	a3,0x4000
    8000130c:	0c000637          	lui	a2,0xc000
    80001310:	0c0005b7          	lui	a1,0xc000
    80001314:	8526                	mv	a0,s1
    80001316:	f8bff0ef          	jal	800012a0 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    8000131a:	00007917          	auipc	s2,0x7
    8000131e:	ce690913          	addi	s2,s2,-794 # 80008000 <etext>
    80001322:	4729                	li	a4,10
    80001324:	80007697          	auipc	a3,0x80007
    80001328:	cdc68693          	addi	a3,a3,-804 # 8000 <_entry-0x7fff8000>
    8000132c:	4605                	li	a2,1
    8000132e:	067e                	slli	a2,a2,0x1f
    80001330:	85b2                	mv	a1,a2
    80001332:	8526                	mv	a0,s1
    80001334:	f6dff0ef          	jal	800012a0 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    80001338:	46c5                	li	a3,17
    8000133a:	06ee                	slli	a3,a3,0x1b
    8000133c:	4719                	li	a4,6
    8000133e:	412686b3          	sub	a3,a3,s2
    80001342:	864a                	mv	a2,s2
    80001344:	85ca                	mv	a1,s2
    80001346:	8526                	mv	a0,s1
    80001348:	f59ff0ef          	jal	800012a0 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000134c:	4729                	li	a4,10
    8000134e:	6685                	lui	a3,0x1
    80001350:	00006617          	auipc	a2,0x6
    80001354:	cb060613          	addi	a2,a2,-848 # 80007000 <_trampoline>
    80001358:	040005b7          	lui	a1,0x4000
    8000135c:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000135e:	05b2                	slli	a1,a1,0xc
    80001360:	8526                	mv	a0,s1
    80001362:	f3fff0ef          	jal	800012a0 <kvmmap>
  proc_mapstacks(kpgtbl);
    80001366:	8526                	mv	a0,s1
    80001368:	5d4000ef          	jal	8000193c <proc_mapstacks>
}
    8000136c:	8526                	mv	a0,s1
    8000136e:	60e2                	ld	ra,24(sp)
    80001370:	6442                	ld	s0,16(sp)
    80001372:	64a2                	ld	s1,8(sp)
    80001374:	6902                	ld	s2,0(sp)
    80001376:	6105                	addi	sp,sp,32
    80001378:	8082                	ret

000000008000137a <kvminit>:
{
    8000137a:	1141                	addi	sp,sp,-16
    8000137c:	e406                	sd	ra,8(sp)
    8000137e:	e022                	sd	s0,0(sp)
    80001380:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001382:	f47ff0ef          	jal	800012c8 <kvmmake>
    80001386:	0000b797          	auipc	a5,0xb
    8000138a:	d2a7b523          	sd	a0,-726(a5) # 8000c0b0 <kernel_pagetable>
}
    8000138e:	60a2                	ld	ra,8(sp)
    80001390:	6402                	ld	s0,0(sp)
    80001392:	0141                	addi	sp,sp,16
    80001394:	8082                	ret

0000000080001396 <uvmunmap>:
/* Remove npages of mappings starting from va. va must be */
/* page-aligned. The mappings must exist. */
/* Optionally free the physical memory. */
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001396:	715d                	addi	sp,sp,-80
    80001398:	e486                	sd	ra,72(sp)
    8000139a:	e0a2                	sd	s0,64(sp)
    8000139c:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    8000139e:	03459793          	slli	a5,a1,0x34
    800013a2:	e39d                	bnez	a5,800013c8 <uvmunmap+0x32>
    800013a4:	f84a                	sd	s2,48(sp)
    800013a6:	f44e                	sd	s3,40(sp)
    800013a8:	f052                	sd	s4,32(sp)
    800013aa:	ec56                	sd	s5,24(sp)
    800013ac:	e85a                	sd	s6,16(sp)
    800013ae:	e45e                	sd	s7,8(sp)
    800013b0:	8a2a                	mv	s4,a0
    800013b2:	892e                	mv	s2,a1
    800013b4:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800013b6:	0632                	slli	a2,a2,0xc
    800013b8:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    800013bc:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800013be:	6b05                	lui	s6,0x1
    800013c0:	0735ff63          	bgeu	a1,s3,8000143e <uvmunmap+0xa8>
    800013c4:	fc26                	sd	s1,56(sp)
    800013c6:	a0a9                	j	80001410 <uvmunmap+0x7a>
    800013c8:	fc26                	sd	s1,56(sp)
    800013ca:	f84a                	sd	s2,48(sp)
    800013cc:	f44e                	sd	s3,40(sp)
    800013ce:	f052                	sd	s4,32(sp)
    800013d0:	ec56                	sd	s5,24(sp)
    800013d2:	e85a                	sd	s6,16(sp)
    800013d4:	e45e                	sd	s7,8(sp)
    panic("uvmunmap: not aligned");
    800013d6:	00007517          	auipc	a0,0x7
    800013da:	d7250513          	addi	a0,a0,-654 # 80008148 <etext+0x148>
    800013de:	bb6ff0ef          	jal	80000794 <panic>
      panic("uvmunmap: walk");
    800013e2:	00007517          	auipc	a0,0x7
    800013e6:	d7e50513          	addi	a0,a0,-642 # 80008160 <etext+0x160>
    800013ea:	baaff0ef          	jal	80000794 <panic>
      panic("uvmunmap: not mapped");
    800013ee:	00007517          	auipc	a0,0x7
    800013f2:	d8250513          	addi	a0,a0,-638 # 80008170 <etext+0x170>
    800013f6:	b9eff0ef          	jal	80000794 <panic>
      panic("uvmunmap: not a leaf");
    800013fa:	00007517          	auipc	a0,0x7
    800013fe:	d8e50513          	addi	a0,a0,-626 # 80008188 <etext+0x188>
    80001402:	b92ff0ef          	jal	80000794 <panic>
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    80001406:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000140a:	995a                	add	s2,s2,s6
    8000140c:	03397863          	bgeu	s2,s3,8000143c <uvmunmap+0xa6>
    if((pte = walk(pagetable, a, 0)) == 0)
    80001410:	4601                	li	a2,0
    80001412:	85ca                	mv	a1,s2
    80001414:	8552                	mv	a0,s4
    80001416:	d03ff0ef          	jal	80001118 <walk>
    8000141a:	84aa                	mv	s1,a0
    8000141c:	d179                	beqz	a0,800013e2 <uvmunmap+0x4c>
    if((*pte & PTE_V) == 0)
    8000141e:	6108                	ld	a0,0(a0)
    80001420:	00157793          	andi	a5,a0,1
    80001424:	d7e9                	beqz	a5,800013ee <uvmunmap+0x58>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001426:	3ff57793          	andi	a5,a0,1023
    8000142a:	fd7788e3          	beq	a5,s7,800013fa <uvmunmap+0x64>
    if(do_free){
    8000142e:	fc0a8ce3          	beqz	s5,80001406 <uvmunmap+0x70>
      uint64 pa = PTE2PA(*pte);
    80001432:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    80001434:	0532                	slli	a0,a0,0xc
    80001436:	e8cff0ef          	jal	80000ac2 <kfree>
    8000143a:	b7f1                	j	80001406 <uvmunmap+0x70>
    8000143c:	74e2                	ld	s1,56(sp)
    8000143e:	7942                	ld	s2,48(sp)
    80001440:	79a2                	ld	s3,40(sp)
    80001442:	7a02                	ld	s4,32(sp)
    80001444:	6ae2                	ld	s5,24(sp)
    80001446:	6b42                	ld	s6,16(sp)
    80001448:	6ba2                	ld	s7,8(sp)
  }
}
    8000144a:	60a6                	ld	ra,72(sp)
    8000144c:	6406                	ld	s0,64(sp)
    8000144e:	6161                	addi	sp,sp,80
    80001450:	8082                	ret

0000000080001452 <uvmcreate>:

/* create an empty user page table. */
/* returns 0 if out of memory. */
pagetable_t
uvmcreate()
{
    80001452:	1101                	addi	sp,sp,-32
    80001454:	ec06                	sd	ra,24(sp)
    80001456:	e822                	sd	s0,16(sp)
    80001458:	e426                	sd	s1,8(sp)
    8000145a:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    8000145c:	847ff0ef          	jal	80000ca2 <kalloc>
    80001460:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001462:	c509                	beqz	a0,8000146c <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80001464:	6605                	lui	a2,0x1
    80001466:	4581                	li	a1,0
    80001468:	a3dff0ef          	jal	80000ea4 <memset>
  return pagetable;
}
    8000146c:	8526                	mv	a0,s1
    8000146e:	60e2                	ld	ra,24(sp)
    80001470:	6442                	ld	s0,16(sp)
    80001472:	64a2                	ld	s1,8(sp)
    80001474:	6105                	addi	sp,sp,32
    80001476:	8082                	ret

0000000080001478 <uvmfirst>:
/* Load the user initcode into address 0 of pagetable, */
/* for the very first process. */
/* sz must be less than a page. */
void
uvmfirst(pagetable_t pagetable, uchar *src, uint sz)
{
    80001478:	7179                	addi	sp,sp,-48
    8000147a:	f406                	sd	ra,40(sp)
    8000147c:	f022                	sd	s0,32(sp)
    8000147e:	ec26                	sd	s1,24(sp)
    80001480:	e84a                	sd	s2,16(sp)
    80001482:	e44e                	sd	s3,8(sp)
    80001484:	e052                	sd	s4,0(sp)
    80001486:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    80001488:	6785                	lui	a5,0x1
    8000148a:	04f67063          	bgeu	a2,a5,800014ca <uvmfirst+0x52>
    8000148e:	8a2a                	mv	s4,a0
    80001490:	89ae                	mv	s3,a1
    80001492:	84b2                	mv	s1,a2
    panic("uvmfirst: more than a page");
  mem = kalloc();
    80001494:	80fff0ef          	jal	80000ca2 <kalloc>
    80001498:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    8000149a:	6605                	lui	a2,0x1
    8000149c:	4581                	li	a1,0
    8000149e:	a07ff0ef          	jal	80000ea4 <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    800014a2:	4779                	li	a4,30
    800014a4:	86ca                	mv	a3,s2
    800014a6:	6605                	lui	a2,0x1
    800014a8:	4581                	li	a1,0
    800014aa:	8552                	mv	a0,s4
    800014ac:	d45ff0ef          	jal	800011f0 <mappages>
  memmove(mem, src, sz);
    800014b0:	8626                	mv	a2,s1
    800014b2:	85ce                	mv	a1,s3
    800014b4:	854a                	mv	a0,s2
    800014b6:	a4bff0ef          	jal	80000f00 <memmove>
}
    800014ba:	70a2                	ld	ra,40(sp)
    800014bc:	7402                	ld	s0,32(sp)
    800014be:	64e2                	ld	s1,24(sp)
    800014c0:	6942                	ld	s2,16(sp)
    800014c2:	69a2                	ld	s3,8(sp)
    800014c4:	6a02                	ld	s4,0(sp)
    800014c6:	6145                	addi	sp,sp,48
    800014c8:	8082                	ret
    panic("uvmfirst: more than a page");
    800014ca:	00007517          	auipc	a0,0x7
    800014ce:	cd650513          	addi	a0,a0,-810 # 800081a0 <etext+0x1a0>
    800014d2:	ac2ff0ef          	jal	80000794 <panic>

00000000800014d6 <uvmdealloc>:
/* newsz.  oldsz and newsz need not be page-aligned, nor does newsz */
/* need to be less than oldsz.  oldsz can be larger than the actual */
/* process size.  Returns the new process size. */
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800014d6:	1101                	addi	sp,sp,-32
    800014d8:	ec06                	sd	ra,24(sp)
    800014da:	e822                	sd	s0,16(sp)
    800014dc:	e426                	sd	s1,8(sp)
    800014de:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800014e0:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800014e2:	00b67d63          	bgeu	a2,a1,800014fc <uvmdealloc+0x26>
    800014e6:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800014e8:	6785                	lui	a5,0x1
    800014ea:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800014ec:	00f60733          	add	a4,a2,a5
    800014f0:	76fd                	lui	a3,0xfffff
    800014f2:	8f75                	and	a4,a4,a3
    800014f4:	97ae                	add	a5,a5,a1
    800014f6:	8ff5                	and	a5,a5,a3
    800014f8:	00f76863          	bltu	a4,a5,80001508 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800014fc:	8526                	mv	a0,s1
    800014fe:	60e2                	ld	ra,24(sp)
    80001500:	6442                	ld	s0,16(sp)
    80001502:	64a2                	ld	s1,8(sp)
    80001504:	6105                	addi	sp,sp,32
    80001506:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001508:	8f99                	sub	a5,a5,a4
    8000150a:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000150c:	4685                	li	a3,1
    8000150e:	0007861b          	sext.w	a2,a5
    80001512:	85ba                	mv	a1,a4
    80001514:	e83ff0ef          	jal	80001396 <uvmunmap>
    80001518:	b7d5                	j	800014fc <uvmdealloc+0x26>

000000008000151a <uvmalloc>:
  if(newsz < oldsz)
    8000151a:	08b66f63          	bltu	a2,a1,800015b8 <uvmalloc+0x9e>
{
    8000151e:	7139                	addi	sp,sp,-64
    80001520:	fc06                	sd	ra,56(sp)
    80001522:	f822                	sd	s0,48(sp)
    80001524:	ec4e                	sd	s3,24(sp)
    80001526:	e852                	sd	s4,16(sp)
    80001528:	e456                	sd	s5,8(sp)
    8000152a:	0080                	addi	s0,sp,64
    8000152c:	8aaa                	mv	s5,a0
    8000152e:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001530:	6785                	lui	a5,0x1
    80001532:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001534:	95be                	add	a1,a1,a5
    80001536:	77fd                	lui	a5,0xfffff
    80001538:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000153c:	08c9f063          	bgeu	s3,a2,800015bc <uvmalloc+0xa2>
    80001540:	f426                	sd	s1,40(sp)
    80001542:	f04a                	sd	s2,32(sp)
    80001544:	e05a                	sd	s6,0(sp)
    80001546:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001548:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    8000154c:	f56ff0ef          	jal	80000ca2 <kalloc>
    80001550:	84aa                	mv	s1,a0
    if(mem == 0){
    80001552:	c515                	beqz	a0,8000157e <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    80001554:	6605                	lui	a2,0x1
    80001556:	4581                	li	a1,0
    80001558:	94dff0ef          	jal	80000ea4 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    8000155c:	875a                	mv	a4,s6
    8000155e:	86a6                	mv	a3,s1
    80001560:	6605                	lui	a2,0x1
    80001562:	85ca                	mv	a1,s2
    80001564:	8556                	mv	a0,s5
    80001566:	c8bff0ef          	jal	800011f0 <mappages>
    8000156a:	e915                	bnez	a0,8000159e <uvmalloc+0x84>
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000156c:	6785                	lui	a5,0x1
    8000156e:	993e                	add	s2,s2,a5
    80001570:	fd496ee3          	bltu	s2,s4,8000154c <uvmalloc+0x32>
  return newsz;
    80001574:	8552                	mv	a0,s4
    80001576:	74a2                	ld	s1,40(sp)
    80001578:	7902                	ld	s2,32(sp)
    8000157a:	6b02                	ld	s6,0(sp)
    8000157c:	a811                	j	80001590 <uvmalloc+0x76>
      uvmdealloc(pagetable, a, oldsz);
    8000157e:	864e                	mv	a2,s3
    80001580:	85ca                	mv	a1,s2
    80001582:	8556                	mv	a0,s5
    80001584:	f53ff0ef          	jal	800014d6 <uvmdealloc>
      return 0;
    80001588:	4501                	li	a0,0
    8000158a:	74a2                	ld	s1,40(sp)
    8000158c:	7902                	ld	s2,32(sp)
    8000158e:	6b02                	ld	s6,0(sp)
}
    80001590:	70e2                	ld	ra,56(sp)
    80001592:	7442                	ld	s0,48(sp)
    80001594:	69e2                	ld	s3,24(sp)
    80001596:	6a42                	ld	s4,16(sp)
    80001598:	6aa2                	ld	s5,8(sp)
    8000159a:	6121                	addi	sp,sp,64
    8000159c:	8082                	ret
      kfree(mem);
    8000159e:	8526                	mv	a0,s1
    800015a0:	d22ff0ef          	jal	80000ac2 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800015a4:	864e                	mv	a2,s3
    800015a6:	85ca                	mv	a1,s2
    800015a8:	8556                	mv	a0,s5
    800015aa:	f2dff0ef          	jal	800014d6 <uvmdealloc>
      return 0;
    800015ae:	4501                	li	a0,0
    800015b0:	74a2                	ld	s1,40(sp)
    800015b2:	7902                	ld	s2,32(sp)
    800015b4:	6b02                	ld	s6,0(sp)
    800015b6:	bfe9                	j	80001590 <uvmalloc+0x76>
    return oldsz;
    800015b8:	852e                	mv	a0,a1
}
    800015ba:	8082                	ret
  return newsz;
    800015bc:	8532                	mv	a0,a2
    800015be:	bfc9                	j	80001590 <uvmalloc+0x76>

00000000800015c0 <freewalk>:

/* Recursively free page-table pages. */
/* All leaf mappings must already have been removed. */
void
freewalk(pagetable_t pagetable)
{
    800015c0:	7179                	addi	sp,sp,-48
    800015c2:	f406                	sd	ra,40(sp)
    800015c4:	f022                	sd	s0,32(sp)
    800015c6:	ec26                	sd	s1,24(sp)
    800015c8:	e84a                	sd	s2,16(sp)
    800015ca:	e44e                	sd	s3,8(sp)
    800015cc:	e052                	sd	s4,0(sp)
    800015ce:	1800                	addi	s0,sp,48
    800015d0:	8a2a                	mv	s4,a0
  /* there are 2^9 = 512 PTEs in a page table. */
  for(int i = 0; i < 512; i++){
    800015d2:	84aa                	mv	s1,a0
    800015d4:	6905                	lui	s2,0x1
    800015d6:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800015d8:	4985                	li	s3,1
    800015da:	a819                	j	800015f0 <freewalk+0x30>
      /* this PTE points to a lower-level page table. */
      uint64 child = PTE2PA(pte);
    800015dc:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800015de:	00c79513          	slli	a0,a5,0xc
    800015e2:	fdfff0ef          	jal	800015c0 <freewalk>
      pagetable[i] = 0;
    800015e6:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800015ea:	04a1                	addi	s1,s1,8
    800015ec:	01248f63          	beq	s1,s2,8000160a <freewalk+0x4a>
    pte_t pte = pagetable[i];
    800015f0:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800015f2:	00f7f713          	andi	a4,a5,15
    800015f6:	ff3703e3          	beq	a4,s3,800015dc <freewalk+0x1c>
    } else if(pte & PTE_V){
    800015fa:	8b85                	andi	a5,a5,1
    800015fc:	d7fd                	beqz	a5,800015ea <freewalk+0x2a>
      panic("freewalk: leaf");
    800015fe:	00007517          	auipc	a0,0x7
    80001602:	bc250513          	addi	a0,a0,-1086 # 800081c0 <etext+0x1c0>
    80001606:	98eff0ef          	jal	80000794 <panic>
    }
  }
  kfree((void*)pagetable);
    8000160a:	8552                	mv	a0,s4
    8000160c:	cb6ff0ef          	jal	80000ac2 <kfree>
}
    80001610:	70a2                	ld	ra,40(sp)
    80001612:	7402                	ld	s0,32(sp)
    80001614:	64e2                	ld	s1,24(sp)
    80001616:	6942                	ld	s2,16(sp)
    80001618:	69a2                	ld	s3,8(sp)
    8000161a:	6a02                	ld	s4,0(sp)
    8000161c:	6145                	addi	sp,sp,48
    8000161e:	8082                	ret

0000000080001620 <uvmfree>:

/* Free user memory pages, */
/* then free page-table pages. */
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001620:	1101                	addi	sp,sp,-32
    80001622:	ec06                	sd	ra,24(sp)
    80001624:	e822                	sd	s0,16(sp)
    80001626:	e426                	sd	s1,8(sp)
    80001628:	1000                	addi	s0,sp,32
    8000162a:	84aa                	mv	s1,a0
  if(sz > 0)
    8000162c:	e989                	bnez	a1,8000163e <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    8000162e:	8526                	mv	a0,s1
    80001630:	f91ff0ef          	jal	800015c0 <freewalk>
}
    80001634:	60e2                	ld	ra,24(sp)
    80001636:	6442                	ld	s0,16(sp)
    80001638:	64a2                	ld	s1,8(sp)
    8000163a:	6105                	addi	sp,sp,32
    8000163c:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    8000163e:	6785                	lui	a5,0x1
    80001640:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001642:	95be                	add	a1,a1,a5
    80001644:	4685                	li	a3,1
    80001646:	00c5d613          	srli	a2,a1,0xc
    8000164a:	4581                	li	a1,0
    8000164c:	d4bff0ef          	jal	80001396 <uvmunmap>
    80001650:	bff9                	j	8000162e <uvmfree+0xe>

0000000080001652 <uvmcopy>:
/* physical memory. */
/* returns 0 on success, -1 on failure. */
/* frees any allocated pages on failure. */
int
uvmcopy(pagetable_t old, pagetable_t new, uint64 sz)
{
    80001652:	7139                	addi	sp,sp,-64
    80001654:	fc06                	sd	ra,56(sp)
    80001656:	f822                	sd	s0,48(sp)
    80001658:	ec4e                	sd	s3,24(sp)
    8000165a:	0080                	addi	s0,sp,64
  uint64 pa, i;
  uint flags;

  /* CMPT 332 GROUP 70 Change, Fall 2024 */

  for(i = 0; i < sz; i += PGSIZE){
    8000165c:	ce59                	beqz	a2,800016fa <uvmcopy+0xa8>
    8000165e:	f426                	sd	s1,40(sp)
    80001660:	f04a                	sd	s2,32(sp)
    80001662:	e852                	sd	s4,16(sp)
    80001664:	e456                	sd	s5,8(sp)
    80001666:	e05a                	sd	s6,0(sp)
    80001668:	8b2a                	mv	s6,a0
    8000166a:	8aae                	mv	s5,a1
    8000166c:	8a32                	mv	s4,a2
    8000166e:	4481                	li	s1,0
    if((pte = walk(old, i, 0)) == 0)
    80001670:	4601                	li	a2,0
    80001672:	85a6                	mv	a1,s1
    80001674:	855a                	mv	a0,s6
    80001676:	aa3ff0ef          	jal	80001118 <walk>
    8000167a:	c129                	beqz	a0,800016bc <uvmcopy+0x6a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    8000167c:	6118                	ld	a4,0(a0)
    8000167e:	00177793          	andi	a5,a4,1
    80001682:	c3b9                	beqz	a5,800016c8 <uvmcopy+0x76>
      panic("uvmcopy: page not present");

    pa = PTE2PA(*pte);
    80001684:	00a75913          	srli	s2,a4,0xa
    80001688:	0932                	slli	s2,s2,0xc
    flags = PTE_FLAGS(*pte);

    flags = (flags & ~PTE_W) | PTE_COW;

    if(mappages(new, i, PGSIZE, pa, flags) != 0)
    8000168a:	3db77713          	andi	a4,a4,987
    8000168e:	02076713          	ori	a4,a4,32
    80001692:	86ca                	mv	a3,s2
    80001694:	6605                	lui	a2,0x1
    80001696:	85a6                	mv	a1,s1
    80001698:	8556                	mv	a0,s5
    8000169a:	b57ff0ef          	jal	800011f0 <mappages>
    8000169e:	89aa                	mv	s3,a0
    800016a0:	e915                	bnez	a0,800016d4 <uvmcopy+0x82>
      goto err;

    increment_page_ref_count((void*)pa);
    800016a2:	854a                	mv	a0,s2
    800016a4:	b9eff0ef          	jal	80000a42 <increment_page_ref_count>
  for(i = 0; i < sz; i += PGSIZE){
    800016a8:	6785                	lui	a5,0x1
    800016aa:	94be                	add	s1,s1,a5
    800016ac:	fd44e2e3          	bltu	s1,s4,80001670 <uvmcopy+0x1e>
    800016b0:	74a2                	ld	s1,40(sp)
    800016b2:	7902                	ld	s2,32(sp)
    800016b4:	6a42                	ld	s4,16(sp)
    800016b6:	6aa2                	ld	s5,8(sp)
    800016b8:	6b02                	ld	s6,0(sp)
    800016ba:	a815                	j	800016ee <uvmcopy+0x9c>
      panic("uvmcopy: pte should exist");
    800016bc:	00007517          	auipc	a0,0x7
    800016c0:	b1450513          	addi	a0,a0,-1260 # 800081d0 <etext+0x1d0>
    800016c4:	8d0ff0ef          	jal	80000794 <panic>
      panic("uvmcopy: page not present");
    800016c8:	00007517          	auipc	a0,0x7
    800016cc:	b2850513          	addi	a0,a0,-1240 # 800081f0 <etext+0x1f0>
    800016d0:	8c4ff0ef          	jal	80000794 <panic>
  }
  return 0;

  err:
   uvmunmap(new, 0, i / PGSIZE, 1);
    800016d4:	4685                	li	a3,1
    800016d6:	00c4d613          	srli	a2,s1,0xc
    800016da:	4581                	li	a1,0
    800016dc:	8556                	mv	a0,s5
    800016de:	cb9ff0ef          	jal	80001396 <uvmunmap>
  return -1;
    800016e2:	59fd                	li	s3,-1
    800016e4:	74a2                	ld	s1,40(sp)
    800016e6:	7902                	ld	s2,32(sp)
    800016e8:	6a42                	ld	s4,16(sp)
    800016ea:	6aa2                	ld	s5,8(sp)
    800016ec:	6b02                	ld	s6,0(sp)
}
    800016ee:	854e                	mv	a0,s3
    800016f0:	70e2                	ld	ra,56(sp)
    800016f2:	7442                	ld	s0,48(sp)
    800016f4:	69e2                	ld	s3,24(sp)
    800016f6:	6121                	addi	sp,sp,64
    800016f8:	8082                	ret
  return 0;
    800016fa:	4981                	li	s3,0
    800016fc:	bfcd                	j	800016ee <uvmcopy+0x9c>

00000000800016fe <uvmclear>:

/* mark a PTE invalid for user access. */
/* used by exec for the user stack guard page. */
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800016fe:	1141                	addi	sp,sp,-16
    80001700:	e406                	sd	ra,8(sp)
    80001702:	e022                	sd	s0,0(sp)
    80001704:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001706:	4601                	li	a2,0
    80001708:	a11ff0ef          	jal	80001118 <walk>
  if(pte == 0)
    8000170c:	c901                	beqz	a0,8000171c <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    8000170e:	611c                	ld	a5,0(a0)
    80001710:	9bbd                	andi	a5,a5,-17
    80001712:	e11c                	sd	a5,0(a0)
}
    80001714:	60a2                	ld	ra,8(sp)
    80001716:	6402                	ld	s0,0(sp)
    80001718:	0141                	addi	sp,sp,16
    8000171a:	8082                	ret
    panic("uvmclear");
    8000171c:	00007517          	auipc	a0,0x7
    80001720:	af450513          	addi	a0,a0,-1292 # 80008210 <etext+0x210>
    80001724:	870ff0ef          	jal	80000794 <panic>

0000000080001728 <copyout>:
/* Return 0 on success, -1 on error. */
int copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len) {
  uint64 n, va0, pa0;
  pte_t *pte;

  while(len > 0) {
    80001728:	cad1                	beqz	a3,800017bc <copyout+0x94>
int copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len) {
    8000172a:	711d                	addi	sp,sp,-96
    8000172c:	ec86                	sd	ra,88(sp)
    8000172e:	e8a2                	sd	s0,80(sp)
    80001730:	e4a6                	sd	s1,72(sp)
    80001732:	fc4e                	sd	s3,56(sp)
    80001734:	f456                	sd	s5,40(sp)
    80001736:	f05a                	sd	s6,32(sp)
    80001738:	ec5e                	sd	s7,24(sp)
    8000173a:	1080                	addi	s0,sp,96
    8000173c:	8baa                	mv	s7,a0
    8000173e:	8aae                	mv	s5,a1
    80001740:	8b32                	mv	s6,a2
    80001742:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001744:	74fd                	lui	s1,0xfffff
    80001746:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    80001748:	57fd                	li	a5,-1
    8000174a:	83e9                	srli	a5,a5,0x1a
    8000174c:	0697ea63          	bltu	a5,s1,800017c0 <copyout+0x98>
    80001750:	e0ca                	sd	s2,64(sp)
    80001752:	f852                	sd	s4,48(sp)
    80001754:	e862                	sd	s8,16(sp)
    80001756:	e466                	sd	s9,8(sp)
    80001758:	e06a                	sd	s10,0(sp)
      return -1;

    pte = walk(pagetable, va0, 0);
    if(pte == 0 || (*pte & PTE_V) == 0 || (*pte & PTE_U) == 0)
    8000175a:	4cc5                	li	s9,17
    8000175c:	6d05                	lui	s10,0x1
    if(va0 >= MAXVA)
    8000175e:	8c3e                	mv	s8,a5
    80001760:	a025                	j	80001788 <copyout+0x60>
      return -1;

    pa0 = PTE2PA(*pte);
    80001762:	83a9                	srli	a5,a5,0xa
    80001764:	07b2                	slli	a5,a5,0xc
    n = PGSIZE - (dstva - va0);
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001766:	409a8533          	sub	a0,s5,s1
    8000176a:	0009061b          	sext.w	a2,s2
    8000176e:	85da                	mv	a1,s6
    80001770:	953e                	add	a0,a0,a5
    80001772:	f8eff0ef          	jal	80000f00 <memmove>

    len -= n;
    80001776:	412989b3          	sub	s3,s3,s2
    src += n;
    8000177a:	9b4a                	add	s6,s6,s2
  while(len > 0) {
    8000177c:	02098963          	beqz	s3,800017ae <copyout+0x86>
    if(va0 >= MAXVA)
    80001780:	054c6263          	bltu	s8,s4,800017c4 <copyout+0x9c>
    80001784:	84d2                	mv	s1,s4
    80001786:	8ad2                	mv	s5,s4
    pte = walk(pagetable, va0, 0);
    80001788:	4601                	li	a2,0
    8000178a:	85a6                	mv	a1,s1
    8000178c:	855e                	mv	a0,s7
    8000178e:	98bff0ef          	jal	80001118 <walk>
    if(pte == 0 || (*pte & PTE_V) == 0 || (*pte & PTE_U) == 0)
    80001792:	c121                	beqz	a0,800017d2 <copyout+0xaa>
    80001794:	611c                	ld	a5,0(a0)
    80001796:	0117f713          	andi	a4,a5,17
    8000179a:	05971b63          	bne	a4,s9,800017f0 <copyout+0xc8>
    n = PGSIZE - (dstva - va0);
    8000179e:	01a48a33          	add	s4,s1,s10
    800017a2:	415a0933          	sub	s2,s4,s5
    if(n > len)
    800017a6:	fb29fee3          	bgeu	s3,s2,80001762 <copyout+0x3a>
    800017aa:	894e                	mv	s2,s3
    800017ac:	bf5d                	j	80001762 <copyout+0x3a>
    dstva = va0 + PGSIZE;
  }
  return 0;
    800017ae:	4501                	li	a0,0
    800017b0:	6906                	ld	s2,64(sp)
    800017b2:	7a42                	ld	s4,48(sp)
    800017b4:	6c42                	ld	s8,16(sp)
    800017b6:	6ca2                	ld	s9,8(sp)
    800017b8:	6d02                	ld	s10,0(sp)
    800017ba:	a015                	j	800017de <copyout+0xb6>
    800017bc:	4501                	li	a0,0
}
    800017be:	8082                	ret
      return -1;
    800017c0:	557d                	li	a0,-1
    800017c2:	a831                	j	800017de <copyout+0xb6>
    800017c4:	557d                	li	a0,-1
    800017c6:	6906                	ld	s2,64(sp)
    800017c8:	7a42                	ld	s4,48(sp)
    800017ca:	6c42                	ld	s8,16(sp)
    800017cc:	6ca2                	ld	s9,8(sp)
    800017ce:	6d02                	ld	s10,0(sp)
    800017d0:	a039                	j	800017de <copyout+0xb6>
      return -1;
    800017d2:	557d                	li	a0,-1
    800017d4:	6906                	ld	s2,64(sp)
    800017d6:	7a42                	ld	s4,48(sp)
    800017d8:	6c42                	ld	s8,16(sp)
    800017da:	6ca2                	ld	s9,8(sp)
    800017dc:	6d02                	ld	s10,0(sp)
}
    800017de:	60e6                	ld	ra,88(sp)
    800017e0:	6446                	ld	s0,80(sp)
    800017e2:	64a6                	ld	s1,72(sp)
    800017e4:	79e2                	ld	s3,56(sp)
    800017e6:	7aa2                	ld	s5,40(sp)
    800017e8:	7b02                	ld	s6,32(sp)
    800017ea:	6be2                	ld	s7,24(sp)
    800017ec:	6125                	addi	sp,sp,96
    800017ee:	8082                	ret
      return -1;
    800017f0:	557d                	li	a0,-1
    800017f2:	6906                	ld	s2,64(sp)
    800017f4:	7a42                	ld	s4,48(sp)
    800017f6:	6c42                	ld	s8,16(sp)
    800017f8:	6ca2                	ld	s9,8(sp)
    800017fa:	6d02                	ld	s10,0(sp)
    800017fc:	b7cd                	j	800017de <copyout+0xb6>

00000000800017fe <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800017fe:	c6a5                	beqz	a3,80001866 <copyin+0x68>
{
    80001800:	715d                	addi	sp,sp,-80
    80001802:	e486                	sd	ra,72(sp)
    80001804:	e0a2                	sd	s0,64(sp)
    80001806:	fc26                	sd	s1,56(sp)
    80001808:	f84a                	sd	s2,48(sp)
    8000180a:	f44e                	sd	s3,40(sp)
    8000180c:	f052                	sd	s4,32(sp)
    8000180e:	ec56                	sd	s5,24(sp)
    80001810:	e85a                	sd	s6,16(sp)
    80001812:	e45e                	sd	s7,8(sp)
    80001814:	e062                	sd	s8,0(sp)
    80001816:	0880                	addi	s0,sp,80
    80001818:	8b2a                	mv	s6,a0
    8000181a:	8a2e                	mv	s4,a1
    8000181c:	8c32                	mv	s8,a2
    8000181e:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80001820:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001822:	6a85                	lui	s5,0x1
    80001824:	a00d                	j	80001846 <copyin+0x48>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001826:	018505b3          	add	a1,a0,s8
    8000182a:	0004861b          	sext.w	a2,s1
    8000182e:	412585b3          	sub	a1,a1,s2
    80001832:	8552                	mv	a0,s4
    80001834:	eccff0ef          	jal	80000f00 <memmove>

    len -= n;
    80001838:	409989b3          	sub	s3,s3,s1
    dst += n;
    8000183c:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    8000183e:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001842:	02098063          	beqz	s3,80001862 <copyin+0x64>
    va0 = PGROUNDDOWN(srcva);
    80001846:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    8000184a:	85ca                	mv	a1,s2
    8000184c:	855a                	mv	a0,s6
    8000184e:	965ff0ef          	jal	800011b2 <walkaddr>
    if(pa0 == 0)
    80001852:	cd01                	beqz	a0,8000186a <copyin+0x6c>
    n = PGSIZE - (srcva - va0);
    80001854:	418904b3          	sub	s1,s2,s8
    80001858:	94d6                	add	s1,s1,s5
    if(n > len)
    8000185a:	fc99f6e3          	bgeu	s3,s1,80001826 <copyin+0x28>
    8000185e:	84ce                	mv	s1,s3
    80001860:	b7d9                	j	80001826 <copyin+0x28>
  }
  return 0;
    80001862:	4501                	li	a0,0
    80001864:	a021                	j	8000186c <copyin+0x6e>
    80001866:	4501                	li	a0,0
}
    80001868:	8082                	ret
      return -1;
    8000186a:	557d                	li	a0,-1
}
    8000186c:	60a6                	ld	ra,72(sp)
    8000186e:	6406                	ld	s0,64(sp)
    80001870:	74e2                	ld	s1,56(sp)
    80001872:	7942                	ld	s2,48(sp)
    80001874:	79a2                	ld	s3,40(sp)
    80001876:	7a02                	ld	s4,32(sp)
    80001878:	6ae2                	ld	s5,24(sp)
    8000187a:	6b42                	ld	s6,16(sp)
    8000187c:	6ba2                	ld	s7,8(sp)
    8000187e:	6c02                	ld	s8,0(sp)
    80001880:	6161                	addi	sp,sp,80
    80001882:	8082                	ret

0000000080001884 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001884:	c6dd                	beqz	a3,80001932 <copyinstr+0xae>
{
    80001886:	715d                	addi	sp,sp,-80
    80001888:	e486                	sd	ra,72(sp)
    8000188a:	e0a2                	sd	s0,64(sp)
    8000188c:	fc26                	sd	s1,56(sp)
    8000188e:	f84a                	sd	s2,48(sp)
    80001890:	f44e                	sd	s3,40(sp)
    80001892:	f052                	sd	s4,32(sp)
    80001894:	ec56                	sd	s5,24(sp)
    80001896:	e85a                	sd	s6,16(sp)
    80001898:	e45e                	sd	s7,8(sp)
    8000189a:	0880                	addi	s0,sp,80
    8000189c:	8a2a                	mv	s4,a0
    8000189e:	8b2e                	mv	s6,a1
    800018a0:	8bb2                	mv	s7,a2
    800018a2:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    800018a4:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800018a6:	6985                	lui	s3,0x1
    800018a8:	a825                	j	800018e0 <copyinstr+0x5c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    800018aa:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    800018ae:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    800018b0:	37fd                	addiw	a5,a5,-1
    800018b2:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    800018b6:	60a6                	ld	ra,72(sp)
    800018b8:	6406                	ld	s0,64(sp)
    800018ba:	74e2                	ld	s1,56(sp)
    800018bc:	7942                	ld	s2,48(sp)
    800018be:	79a2                	ld	s3,40(sp)
    800018c0:	7a02                	ld	s4,32(sp)
    800018c2:	6ae2                	ld	s5,24(sp)
    800018c4:	6b42                	ld	s6,16(sp)
    800018c6:	6ba2                	ld	s7,8(sp)
    800018c8:	6161                	addi	sp,sp,80
    800018ca:	8082                	ret
    800018cc:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    800018d0:	9742                	add	a4,a4,a6
      --max;
    800018d2:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    800018d6:	01348bb3          	add	s7,s1,s3
  while(got_null == 0 && max > 0){
    800018da:	04e58463          	beq	a1,a4,80001922 <copyinstr+0x9e>
{
    800018de:	8b3e                	mv	s6,a5
    va0 = PGROUNDDOWN(srcva);
    800018e0:	015bf4b3          	and	s1,s7,s5
    pa0 = walkaddr(pagetable, va0);
    800018e4:	85a6                	mv	a1,s1
    800018e6:	8552                	mv	a0,s4
    800018e8:	8cbff0ef          	jal	800011b2 <walkaddr>
    if(pa0 == 0)
    800018ec:	cd0d                	beqz	a0,80001926 <copyinstr+0xa2>
    n = PGSIZE - (srcva - va0);
    800018ee:	417486b3          	sub	a3,s1,s7
    800018f2:	96ce                	add	a3,a3,s3
    if(n > max)
    800018f4:	00d97363          	bgeu	s2,a3,800018fa <copyinstr+0x76>
    800018f8:	86ca                	mv	a3,s2
    char *p = (char *) (pa0 + (srcva - va0));
    800018fa:	955e                	add	a0,a0,s7
    800018fc:	8d05                	sub	a0,a0,s1
    while(n > 0){
    800018fe:	c695                	beqz	a3,8000192a <copyinstr+0xa6>
    80001900:	87da                	mv	a5,s6
    80001902:	885a                	mv	a6,s6
      if(*p == '\0'){
    80001904:	41650633          	sub	a2,a0,s6
    while(n > 0){
    80001908:	96da                	add	a3,a3,s6
    8000190a:	85be                	mv	a1,a5
      if(*p == '\0'){
    8000190c:	00f60733          	add	a4,a2,a5
    80001910:	00074703          	lbu	a4,0(a4)
    80001914:	db59                	beqz	a4,800018aa <copyinstr+0x26>
        *dst = *p;
    80001916:	00e78023          	sb	a4,0(a5)
      dst++;
    8000191a:	0785                	addi	a5,a5,1
    while(n > 0){
    8000191c:	fed797e3          	bne	a5,a3,8000190a <copyinstr+0x86>
    80001920:	b775                	j	800018cc <copyinstr+0x48>
    80001922:	4781                	li	a5,0
    80001924:	b771                	j	800018b0 <copyinstr+0x2c>
      return -1;
    80001926:	557d                	li	a0,-1
    80001928:	b779                	j	800018b6 <copyinstr+0x32>
    srcva = va0 + PGSIZE;
    8000192a:	6b85                	lui	s7,0x1
    8000192c:	9ba6                	add	s7,s7,s1
    8000192e:	87da                	mv	a5,s6
    80001930:	b77d                	j	800018de <copyinstr+0x5a>
  int got_null = 0;
    80001932:	4781                	li	a5,0
  if(got_null){
    80001934:	37fd                	addiw	a5,a5,-1
    80001936:	0007851b          	sext.w	a0,a5
}
    8000193a:	8082                	ret

000000008000193c <proc_mapstacks>:
/* Allocate a page for each process's kernel stack. */
/* Map it high in memory, followed by an invalid */
/* guard page. */
void
proc_mapstacks(pagetable_t kpgtbl)
{
    8000193c:	7139                	addi	sp,sp,-64
    8000193e:	fc06                	sd	ra,56(sp)
    80001940:	f822                	sd	s0,48(sp)
    80001942:	f426                	sd	s1,40(sp)
    80001944:	f04a                	sd	s2,32(sp)
    80001946:	ec4e                	sd	s3,24(sp)
    80001948:	e852                	sd	s4,16(sp)
    8000194a:	e456                	sd	s5,8(sp)
    8000194c:	e05a                	sd	s6,0(sp)
    8000194e:	0080                	addi	s0,sp,64
    80001950:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    80001952:	00033497          	auipc	s1,0x33
    80001956:	ce648493          	addi	s1,s1,-794 # 80034638 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    8000195a:	8b26                	mv	s6,s1
    8000195c:	00a36937          	lui	s2,0xa36
    80001960:	77d90913          	addi	s2,s2,1917 # a3677d <_entry-0x7f5c9883>
    80001964:	0932                	slli	s2,s2,0xc
    80001966:	46d90913          	addi	s2,s2,1133
    8000196a:	0936                	slli	s2,s2,0xd
    8000196c:	df590913          	addi	s2,s2,-523
    80001970:	093a                	slli	s2,s2,0xe
    80001972:	6cf90913          	addi	s2,s2,1743
    80001976:	040009b7          	lui	s3,0x4000
    8000197a:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    8000197c:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    8000197e:	00039a97          	auipc	s5,0x39
    80001982:	abaa8a93          	addi	s5,s5,-1350 # 8003a438 <tickslock>
    char *pa = kalloc();
    80001986:	b1cff0ef          	jal	80000ca2 <kalloc>
    8000198a:	862a                	mv	a2,a0
    if(pa == 0)
    8000198c:	cd15                	beqz	a0,800019c8 <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int) (p - proc));
    8000198e:	416485b3          	sub	a1,s1,s6
    80001992:	858d                	srai	a1,a1,0x3
    80001994:	032585b3          	mul	a1,a1,s2
    80001998:	2585                	addiw	a1,a1,1
    8000199a:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000199e:	4719                	li	a4,6
    800019a0:	6685                	lui	a3,0x1
    800019a2:	40b985b3          	sub	a1,s3,a1
    800019a6:	8552                	mv	a0,s4
    800019a8:	8f9ff0ef          	jal	800012a0 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    800019ac:	17848493          	addi	s1,s1,376
    800019b0:	fd549be3          	bne	s1,s5,80001986 <proc_mapstacks+0x4a>
  }
}
    800019b4:	70e2                	ld	ra,56(sp)
    800019b6:	7442                	ld	s0,48(sp)
    800019b8:	74a2                	ld	s1,40(sp)
    800019ba:	7902                	ld	s2,32(sp)
    800019bc:	69e2                	ld	s3,24(sp)
    800019be:	6a42                	ld	s4,16(sp)
    800019c0:	6aa2                	ld	s5,8(sp)
    800019c2:	6b02                	ld	s6,0(sp)
    800019c4:	6121                	addi	sp,sp,64
    800019c6:	8082                	ret
      panic("kalloc");
    800019c8:	00007517          	auipc	a0,0x7
    800019cc:	85850513          	addi	a0,a0,-1960 # 80008220 <etext+0x220>
    800019d0:	dc5fe0ef          	jal	80000794 <panic>

00000000800019d4 <procinit>:

/* initialize the proc table. */
void
procinit(void)
{
    800019d4:	7139                	addi	sp,sp,-64
    800019d6:	fc06                	sd	ra,56(sp)
    800019d8:	f822                	sd	s0,48(sp)
    800019da:	f426                	sd	s1,40(sp)
    800019dc:	f04a                	sd	s2,32(sp)
    800019de:	ec4e                	sd	s3,24(sp)
    800019e0:	e852                	sd	s4,16(sp)
    800019e2:	e456                	sd	s5,8(sp)
    800019e4:	e05a                	sd	s6,0(sp)
    800019e6:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    800019e8:	00007597          	auipc	a1,0x7
    800019ec:	84058593          	addi	a1,a1,-1984 # 80008228 <etext+0x228>
    800019f0:	00033517          	auipc	a0,0x33
    800019f4:	81850513          	addi	a0,a0,-2024 # 80034208 <pid_lock>
    800019f8:	b58ff0ef          	jal	80000d50 <initlock>
  initlock(&wait_lock, "wait_lock");
    800019fc:	00007597          	auipc	a1,0x7
    80001a00:	83458593          	addi	a1,a1,-1996 # 80008230 <etext+0x230>
    80001a04:	00033517          	auipc	a0,0x33
    80001a08:	81c50513          	addi	a0,a0,-2020 # 80034220 <wait_lock>
    80001a0c:	b44ff0ef          	jal	80000d50 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a10:	00033497          	auipc	s1,0x33
    80001a14:	c2848493          	addi	s1,s1,-984 # 80034638 <proc>
      initlock(&p->lock, "proc");
    80001a18:	00007b17          	auipc	s6,0x7
    80001a1c:	828b0b13          	addi	s6,s6,-2008 # 80008240 <etext+0x240>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80001a20:	8aa6                	mv	s5,s1
    80001a22:	00a36937          	lui	s2,0xa36
    80001a26:	77d90913          	addi	s2,s2,1917 # a3677d <_entry-0x7f5c9883>
    80001a2a:	0932                	slli	s2,s2,0xc
    80001a2c:	46d90913          	addi	s2,s2,1133
    80001a30:	0936                	slli	s2,s2,0xd
    80001a32:	df590913          	addi	s2,s2,-523
    80001a36:	093a                	slli	s2,s2,0xe
    80001a38:	6cf90913          	addi	s2,s2,1743
    80001a3c:	040009b7          	lui	s3,0x4000
    80001a40:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001a42:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a44:	00039a17          	auipc	s4,0x39
    80001a48:	9f4a0a13          	addi	s4,s4,-1548 # 8003a438 <tickslock>
      initlock(&p->lock, "proc");
    80001a4c:	85da                	mv	a1,s6
    80001a4e:	8526                	mv	a0,s1
    80001a50:	b00ff0ef          	jal	80000d50 <initlock>
      p->state = UNUSED;
    80001a54:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80001a58:	415487b3          	sub	a5,s1,s5
    80001a5c:	878d                	srai	a5,a5,0x3
    80001a5e:	032787b3          	mul	a5,a5,s2
    80001a62:	2785                	addiw	a5,a5,1
    80001a64:	00d7979b          	slliw	a5,a5,0xd
    80001a68:	40f987b3          	sub	a5,s3,a5
    80001a6c:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a6e:	17848493          	addi	s1,s1,376
    80001a72:	fd449de3          	bne	s1,s4,80001a4c <procinit+0x78>
  }

  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  runQueue = ListCreate();
    80001a76:	5d0040ef          	jal	80006046 <ListCreate>
    80001a7a:	0000a797          	auipc	a5,0xa
    80001a7e:	64a7b323          	sd	a0,1606(a5) # 8000c0c0 <runQueue>
  if (!runQueue) {
    80001a82:	c919                	beqz	a0,80001a98 <procinit+0xc4>
    panic("Failed to create run queue");
  }
}
    80001a84:	70e2                	ld	ra,56(sp)
    80001a86:	7442                	ld	s0,48(sp)
    80001a88:	74a2                	ld	s1,40(sp)
    80001a8a:	7902                	ld	s2,32(sp)
    80001a8c:	69e2                	ld	s3,24(sp)
    80001a8e:	6a42                	ld	s4,16(sp)
    80001a90:	6aa2                	ld	s5,8(sp)
    80001a92:	6b02                	ld	s6,0(sp)
    80001a94:	6121                	addi	sp,sp,64
    80001a96:	8082                	ret
    panic("Failed to create run queue");
    80001a98:	00006517          	auipc	a0,0x6
    80001a9c:	7b050513          	addi	a0,a0,1968 # 80008248 <etext+0x248>
    80001aa0:	cf5fe0ef          	jal	80000794 <panic>

0000000080001aa4 <add_to_run_queue>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void
add_to_run_queue(struct proc *p)
{
    80001aa4:	1141                	addi	sp,sp,-16
    80001aa6:	e406                	sd	ra,8(sp)
    80001aa8:	e022                	sd	s0,0(sp)
    80001aaa:	0800                	addi	s0,sp,16
    80001aac:	85aa                	mv	a1,a0
    if (runQueue == NULL) {
    80001aae:	0000a517          	auipc	a0,0xa
    80001ab2:	61253503          	ld	a0,1554(a0) # 8000c0c0 <runQueue>
    80001ab6:	c911                	beqz	a0,80001aca <add_to_run_queue+0x26>
        panic("Run queue is not initialized");
  }

  if (ListAppend(runQueue, p) == -1) {
    80001ab8:	7e2040ef          	jal	8000629a <ListAppend>
    80001abc:	57fd                	li	a5,-1
    80001abe:	00f50c63          	beq	a0,a5,80001ad6 <add_to_run_queue+0x32>
        panic("Failed to add process to run queue");
  }
}
    80001ac2:	60a2                	ld	ra,8(sp)
    80001ac4:	6402                	ld	s0,0(sp)
    80001ac6:	0141                	addi	sp,sp,16
    80001ac8:	8082                	ret
        panic("Run queue is not initialized");
    80001aca:	00006517          	auipc	a0,0x6
    80001ace:	79e50513          	addi	a0,a0,1950 # 80008268 <etext+0x268>
    80001ad2:	cc3fe0ef          	jal	80000794 <panic>
        panic("Failed to add process to run queue");
    80001ad6:	00006517          	auipc	a0,0x6
    80001ada:	7b250513          	addi	a0,a0,1970 # 80008288 <etext+0x288>
    80001ade:	cb7fe0ef          	jal	80000794 <panic>

0000000080001ae2 <remove_from_run_queue>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
struct proc *
remove_from_run_queue(void)
{
    80001ae2:	1141                	addi	sp,sp,-16
    80001ae4:	e406                	sd	ra,8(sp)
    80001ae6:	e022                	sd	s0,0(sp)
    80001ae8:	0800                	addi	s0,sp,16
  struct proc *p = (struct proc *)ListRemove(runQueue);
    80001aea:	0000a517          	auipc	a0,0xa
    80001aee:	5d653503          	ld	a0,1494(a0) # 8000c0c0 <runQueue>
    80001af2:	3ce040ef          	jal	80005ec0 <ListRemove>
  return p;
}
    80001af6:	60a2                	ld	ra,8(sp)
    80001af8:	6402                	ld	s0,0(sp)
    80001afa:	0141                	addi	sp,sp,16
    80001afc:	8082                	ret

0000000080001afe <calculate_priority>:


/* CMPT 332 GROUP 70 Change, Fall 2024 */
int
calculate_priority(struct proc *p)
{
    80001afe:	1141                	addi	sp,sp,-16
    80001b00:	e422                	sd	s0,8(sp)
    80001b02:	0800                	addi	s0,sp,16
  /* Avoid division by zero */
  if (p->cpu_share == 0) {
    80001b04:	16852703          	lw	a4,360(a0)
    80001b08:	cf09                	beqz	a4,80001b22 <calculate_priority+0x24>
    return -1;
  }

  /* Calculate a priority value that gives higher priority to a process
  that has used less of their fair share of CPU */
  int priority = (p->cpu_share * 100) / (p->cpu_time_used + 1);
    80001b0a:	06400793          	li	a5,100
    80001b0e:	02e787bb          	mulw	a5,a5,a4
    80001b12:	16c52703          	lw	a4,364(a0)
    80001b16:	2705                	addiw	a4,a4,1
    80001b18:	02e7c53b          	divw	a0,a5,a4

  return priority;
}
    80001b1c:	6422                	ld	s0,8(sp)
    80001b1e:	0141                	addi	sp,sp,16
    80001b20:	8082                	ret
    return -1;
    80001b22:	557d                	li	a0,-1
    80001b24:	bfe5                	j	80001b1c <calculate_priority+0x1e>

0000000080001b26 <cleanup_run_queue>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void cleanup_run_queue() {
    80001b26:	1141                	addi	sp,sp,-16
    80001b28:	e406                	sd	ra,8(sp)
    80001b2a:	e022                	sd	s0,0(sp)
    80001b2c:	0800                	addi	s0,sp,16
    if (runQueue) {
    80001b2e:	0000a517          	auipc	a0,0xa
    80001b32:	59253503          	ld	a0,1426(a0) # 8000c0c0 <runQueue>
    80001b36:	c501                	beqz	a0,80001b3e <cleanup_run_queue+0x18>
        ListFree(runQueue, NULL);  
    80001b38:	4581                	li	a1,0
    80001b3a:	41e040ef          	jal	80005f58 <ListFree>
    } 

    runQueue = ListCreate();
    80001b3e:	508040ef          	jal	80006046 <ListCreate>
    80001b42:	0000a797          	auipc	a5,0xa
    80001b46:	56a7bf23          	sd	a0,1406(a5) # 8000c0c0 <runQueue>
    if (!runQueue) {
    80001b4a:	c509                	beqz	a0,80001b54 <cleanup_run_queue+0x2e>
        panic("Failed to reinitialize run queue");
    }
}
    80001b4c:	60a2                	ld	ra,8(sp)
    80001b4e:	6402                	ld	s0,0(sp)
    80001b50:	0141                	addi	sp,sp,16
    80001b52:	8082                	ret
        panic("Failed to reinitialize run queue");
    80001b54:	00006517          	auipc	a0,0x6
    80001b58:	75c50513          	addi	a0,a0,1884 # 800082b0 <etext+0x2b0>
    80001b5c:	c39fe0ef          	jal	80000794 <panic>

0000000080001b60 <cpuid>:
/* Must be called with interrupts disabled, */
/* to prevent race with process being moved */
/* to a different CPU. */
int
cpuid()
{
    80001b60:	1141                	addi	sp,sp,-16
    80001b62:	e422                	sd	s0,8(sp)
    80001b64:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001b66:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001b68:	2501                	sext.w	a0,a0
    80001b6a:	6422                	ld	s0,8(sp)
    80001b6c:	0141                	addi	sp,sp,16
    80001b6e:	8082                	ret

0000000080001b70 <mycpu>:

/* Return this CPU's cpu struct. */
/* Interrupts must be disabled. */
struct cpu*
mycpu(void)
{
    80001b70:	1141                	addi	sp,sp,-16
    80001b72:	e422                	sd	s0,8(sp)
    80001b74:	0800                	addi	s0,sp,16
    80001b76:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001b78:	2781                	sext.w	a5,a5
    80001b7a:	079e                	slli	a5,a5,0x7
  return c;
}
    80001b7c:	00032517          	auipc	a0,0x32
    80001b80:	6bc50513          	addi	a0,a0,1724 # 80034238 <cpus>
    80001b84:	953e                	add	a0,a0,a5
    80001b86:	6422                	ld	s0,8(sp)
    80001b88:	0141                	addi	sp,sp,16
    80001b8a:	8082                	ret

0000000080001b8c <myproc>:

/* Return the current struct proc *, or zero if none. */
struct proc*
myproc(void)
{
    80001b8c:	1101                	addi	sp,sp,-32
    80001b8e:	ec06                	sd	ra,24(sp)
    80001b90:	e822                	sd	s0,16(sp)
    80001b92:	e426                	sd	s1,8(sp)
    80001b94:	1000                	addi	s0,sp,32
  push_off();
    80001b96:	9faff0ef          	jal	80000d90 <push_off>
    80001b9a:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001b9c:	2781                	sext.w	a5,a5
    80001b9e:	079e                	slli	a5,a5,0x7
    80001ba0:	00032717          	auipc	a4,0x32
    80001ba4:	66870713          	addi	a4,a4,1640 # 80034208 <pid_lock>
    80001ba8:	97ba                	add	a5,a5,a4
    80001baa:	7b84                	ld	s1,48(a5)
  pop_off();
    80001bac:	a68ff0ef          	jal	80000e14 <pop_off>
  return p;
}
    80001bb0:	8526                	mv	a0,s1
    80001bb2:	60e2                	ld	ra,24(sp)
    80001bb4:	6442                	ld	s0,16(sp)
    80001bb6:	64a2                	ld	s1,8(sp)
    80001bb8:	6105                	addi	sp,sp,32
    80001bba:	8082                	ret

0000000080001bbc <forkret>:

/* A fork child's very first scheduling by scheduler() */
/* will swtch to forkret. */
void
forkret(void)
{
    80001bbc:	1141                	addi	sp,sp,-16
    80001bbe:	e406                	sd	ra,8(sp)
    80001bc0:	e022                	sd	s0,0(sp)
    80001bc2:	0800                	addi	s0,sp,16
  static int first = 1;

  /* Still holding p->lock from scheduler. */
  release(&myproc()->lock);
    80001bc4:	fc9ff0ef          	jal	80001b8c <myproc>
    80001bc8:	aa0ff0ef          	jal	80000e68 <release>

  if (first) {
    80001bcc:	0000a797          	auipc	a5,0xa
    80001bd0:	4747a783          	lw	a5,1140(a5) # 8000c040 <first.1>
    80001bd4:	e799                	bnez	a5,80001be2 <forkret+0x26>
    first = 0;
    /* ensure other cores see first=0. */
    __sync_synchronize();
  }

  usertrapret();
    80001bd6:	393000ef          	jal	80002768 <usertrapret>
}
    80001bda:	60a2                	ld	ra,8(sp)
    80001bdc:	6402                	ld	s0,0(sp)
    80001bde:	0141                	addi	sp,sp,16
    80001be0:	8082                	ret
    fsinit(ROOTDEV);
    80001be2:	4505                	li	a0,1
    80001be4:	007010ef          	jal	800033ea <fsinit>
    first = 0;
    80001be8:	0000a797          	auipc	a5,0xa
    80001bec:	4407ac23          	sw	zero,1112(a5) # 8000c040 <first.1>
    __sync_synchronize();
    80001bf0:	0ff0000f          	fence
    80001bf4:	b7cd                	j	80001bd6 <forkret+0x1a>

0000000080001bf6 <allocpid>:
{
    80001bf6:	1101                	addi	sp,sp,-32
    80001bf8:	ec06                	sd	ra,24(sp)
    80001bfa:	e822                	sd	s0,16(sp)
    80001bfc:	e426                	sd	s1,8(sp)
    80001bfe:	e04a                	sd	s2,0(sp)
    80001c00:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001c02:	00032917          	auipc	s2,0x32
    80001c06:	60690913          	addi	s2,s2,1542 # 80034208 <pid_lock>
    80001c0a:	854a                	mv	a0,s2
    80001c0c:	9c4ff0ef          	jal	80000dd0 <acquire>
  pid = nextpid;
    80001c10:	0000a797          	auipc	a5,0xa
    80001c14:	43478793          	addi	a5,a5,1076 # 8000c044 <nextpid>
    80001c18:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001c1a:	0014871b          	addiw	a4,s1,1
    80001c1e:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001c20:	854a                	mv	a0,s2
    80001c22:	a46ff0ef          	jal	80000e68 <release>
}
    80001c26:	8526                	mv	a0,s1
    80001c28:	60e2                	ld	ra,24(sp)
    80001c2a:	6442                	ld	s0,16(sp)
    80001c2c:	64a2                	ld	s1,8(sp)
    80001c2e:	6902                	ld	s2,0(sp)
    80001c30:	6105                	addi	sp,sp,32
    80001c32:	8082                	ret

0000000080001c34 <proc_pagetable>:
{
    80001c34:	1101                	addi	sp,sp,-32
    80001c36:	ec06                	sd	ra,24(sp)
    80001c38:	e822                	sd	s0,16(sp)
    80001c3a:	e426                	sd	s1,8(sp)
    80001c3c:	e04a                	sd	s2,0(sp)
    80001c3e:	1000                	addi	s0,sp,32
    80001c40:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001c42:	811ff0ef          	jal	80001452 <uvmcreate>
    80001c46:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001c48:	cd05                	beqz	a0,80001c80 <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001c4a:	4729                	li	a4,10
    80001c4c:	00005697          	auipc	a3,0x5
    80001c50:	3b468693          	addi	a3,a3,948 # 80007000 <_trampoline>
    80001c54:	6605                	lui	a2,0x1
    80001c56:	040005b7          	lui	a1,0x4000
    80001c5a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001c5c:	05b2                	slli	a1,a1,0xc
    80001c5e:	d92ff0ef          	jal	800011f0 <mappages>
    80001c62:	02054663          	bltz	a0,80001c8e <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001c66:	4719                	li	a4,6
    80001c68:	05893683          	ld	a3,88(s2)
    80001c6c:	6605                	lui	a2,0x1
    80001c6e:	020005b7          	lui	a1,0x2000
    80001c72:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001c74:	05b6                	slli	a1,a1,0xd
    80001c76:	8526                	mv	a0,s1
    80001c78:	d78ff0ef          	jal	800011f0 <mappages>
    80001c7c:	00054f63          	bltz	a0,80001c9a <proc_pagetable+0x66>
}
    80001c80:	8526                	mv	a0,s1
    80001c82:	60e2                	ld	ra,24(sp)
    80001c84:	6442                	ld	s0,16(sp)
    80001c86:	64a2                	ld	s1,8(sp)
    80001c88:	6902                	ld	s2,0(sp)
    80001c8a:	6105                	addi	sp,sp,32
    80001c8c:	8082                	ret
    uvmfree(pagetable, 0);
    80001c8e:	4581                	li	a1,0
    80001c90:	8526                	mv	a0,s1
    80001c92:	98fff0ef          	jal	80001620 <uvmfree>
    return 0;
    80001c96:	4481                	li	s1,0
    80001c98:	b7e5                	j	80001c80 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001c9a:	4681                	li	a3,0
    80001c9c:	4605                	li	a2,1
    80001c9e:	040005b7          	lui	a1,0x4000
    80001ca2:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ca4:	05b2                	slli	a1,a1,0xc
    80001ca6:	8526                	mv	a0,s1
    80001ca8:	eeeff0ef          	jal	80001396 <uvmunmap>
    uvmfree(pagetable, 0);
    80001cac:	4581                	li	a1,0
    80001cae:	8526                	mv	a0,s1
    80001cb0:	971ff0ef          	jal	80001620 <uvmfree>
    return 0;
    80001cb4:	4481                	li	s1,0
    80001cb6:	b7e9                	j	80001c80 <proc_pagetable+0x4c>

0000000080001cb8 <proc_freepagetable>:
{
    80001cb8:	1101                	addi	sp,sp,-32
    80001cba:	ec06                	sd	ra,24(sp)
    80001cbc:	e822                	sd	s0,16(sp)
    80001cbe:	e426                	sd	s1,8(sp)
    80001cc0:	e04a                	sd	s2,0(sp)
    80001cc2:	1000                	addi	s0,sp,32
    80001cc4:	84aa                	mv	s1,a0
    80001cc6:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001cc8:	4681                	li	a3,0
    80001cca:	4605                	li	a2,1
    80001ccc:	040005b7          	lui	a1,0x4000
    80001cd0:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001cd2:	05b2                	slli	a1,a1,0xc
    80001cd4:	ec2ff0ef          	jal	80001396 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001cd8:	4681                	li	a3,0
    80001cda:	4605                	li	a2,1
    80001cdc:	020005b7          	lui	a1,0x2000
    80001ce0:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001ce2:	05b6                	slli	a1,a1,0xd
    80001ce4:	8526                	mv	a0,s1
    80001ce6:	eb0ff0ef          	jal	80001396 <uvmunmap>
  uvmfree(pagetable, sz);
    80001cea:	85ca                	mv	a1,s2
    80001cec:	8526                	mv	a0,s1
    80001cee:	933ff0ef          	jal	80001620 <uvmfree>
}
    80001cf2:	60e2                	ld	ra,24(sp)
    80001cf4:	6442                	ld	s0,16(sp)
    80001cf6:	64a2                	ld	s1,8(sp)
    80001cf8:	6902                	ld	s2,0(sp)
    80001cfa:	6105                	addi	sp,sp,32
    80001cfc:	8082                	ret

0000000080001cfe <freeproc>:
{
    80001cfe:	1101                	addi	sp,sp,-32
    80001d00:	ec06                	sd	ra,24(sp)
    80001d02:	e822                	sd	s0,16(sp)
    80001d04:	e426                	sd	s1,8(sp)
    80001d06:	1000                	addi	s0,sp,32
    80001d08:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001d0a:	6d28                	ld	a0,88(a0)
    80001d0c:	c119                	beqz	a0,80001d12 <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001d0e:	db5fe0ef          	jal	80000ac2 <kfree>
  p->trapframe = 0;
    80001d12:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001d16:	68a8                	ld	a0,80(s1)
    80001d18:	c501                	beqz	a0,80001d20 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001d1a:	64ac                	ld	a1,72(s1)
    80001d1c:	f9dff0ef          	jal	80001cb8 <proc_freepagetable>
  p->pagetable = 0;
    80001d20:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001d24:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001d28:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001d2c:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001d30:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001d34:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001d38:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001d3c:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001d40:	0004ac23          	sw	zero,24(s1)
}
    80001d44:	60e2                	ld	ra,24(sp)
    80001d46:	6442                	ld	s0,16(sp)
    80001d48:	64a2                	ld	s1,8(sp)
    80001d4a:	6105                	addi	sp,sp,32
    80001d4c:	8082                	ret

0000000080001d4e <allocproc>:
{
    80001d4e:	1101                	addi	sp,sp,-32
    80001d50:	ec06                	sd	ra,24(sp)
    80001d52:	e822                	sd	s0,16(sp)
    80001d54:	e426                	sd	s1,8(sp)
    80001d56:	e04a                	sd	s2,0(sp)
    80001d58:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001d5a:	00033497          	auipc	s1,0x33
    80001d5e:	8de48493          	addi	s1,s1,-1826 # 80034638 <proc>
    80001d62:	00038917          	auipc	s2,0x38
    80001d66:	6d690913          	addi	s2,s2,1750 # 8003a438 <tickslock>
    acquire(&p->lock);
    80001d6a:	8526                	mv	a0,s1
    80001d6c:	864ff0ef          	jal	80000dd0 <acquire>
    if(p->state == UNUSED) {
    80001d70:	4c9c                	lw	a5,24(s1)
    80001d72:	cb91                	beqz	a5,80001d86 <allocproc+0x38>
      release(&p->lock);
    80001d74:	8526                	mv	a0,s1
    80001d76:	8f2ff0ef          	jal	80000e68 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001d7a:	17848493          	addi	s1,s1,376
    80001d7e:	ff2496e3          	bne	s1,s2,80001d6a <allocproc+0x1c>
  return 0;
    80001d82:	4481                	li	s1,0
    80001d84:	a0a9                	j	80001dce <allocproc+0x80>
  p->pid = allocpid();
    80001d86:	e71ff0ef          	jal	80001bf6 <allocpid>
    80001d8a:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001d8c:	4785                	li	a5,1
    80001d8e:	cc9c                	sw	a5,24(s1)
  p->cpu_share = 1;
    80001d90:	16f4a423          	sw	a5,360(s1)
  p->cpu_time_used = 0;
    80001d94:	1604a623          	sw	zero,364(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001d98:	f0bfe0ef          	jal	80000ca2 <kalloc>
    80001d9c:	892a                	mv	s2,a0
    80001d9e:	eca8                	sd	a0,88(s1)
    80001da0:	cd15                	beqz	a0,80001ddc <allocproc+0x8e>
  p->pagetable = proc_pagetable(p);
    80001da2:	8526                	mv	a0,s1
    80001da4:	e91ff0ef          	jal	80001c34 <proc_pagetable>
    80001da8:	892a                	mv	s2,a0
    80001daa:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001dac:	c121                	beqz	a0,80001dec <allocproc+0x9e>
  memset(&p->context, 0, sizeof(p->context));
    80001dae:	07000613          	li	a2,112
    80001db2:	4581                	li	a1,0
    80001db4:	06048513          	addi	a0,s1,96
    80001db8:	8ecff0ef          	jal	80000ea4 <memset>
  p->context.ra = (uint64)forkret;
    80001dbc:	00000797          	auipc	a5,0x0
    80001dc0:	e0078793          	addi	a5,a5,-512 # 80001bbc <forkret>
    80001dc4:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001dc6:	60bc                	ld	a5,64(s1)
    80001dc8:	6705                	lui	a4,0x1
    80001dca:	97ba                	add	a5,a5,a4
    80001dcc:	f4bc                	sd	a5,104(s1)
}
    80001dce:	8526                	mv	a0,s1
    80001dd0:	60e2                	ld	ra,24(sp)
    80001dd2:	6442                	ld	s0,16(sp)
    80001dd4:	64a2                	ld	s1,8(sp)
    80001dd6:	6902                	ld	s2,0(sp)
    80001dd8:	6105                	addi	sp,sp,32
    80001dda:	8082                	ret
    freeproc(p);
    80001ddc:	8526                	mv	a0,s1
    80001dde:	f21ff0ef          	jal	80001cfe <freeproc>
    release(&p->lock);
    80001de2:	8526                	mv	a0,s1
    80001de4:	884ff0ef          	jal	80000e68 <release>
    return 0;
    80001de8:	84ca                	mv	s1,s2
    80001dea:	b7d5                	j	80001dce <allocproc+0x80>
    freeproc(p);
    80001dec:	8526                	mv	a0,s1
    80001dee:	f11ff0ef          	jal	80001cfe <freeproc>
    release(&p->lock);
    80001df2:	8526                	mv	a0,s1
    80001df4:	874ff0ef          	jal	80000e68 <release>
    return 0;
    80001df8:	84ca                	mv	s1,s2
    80001dfa:	bfd1                	j	80001dce <allocproc+0x80>

0000000080001dfc <userinit>:
{
    80001dfc:	1101                	addi	sp,sp,-32
    80001dfe:	ec06                	sd	ra,24(sp)
    80001e00:	e822                	sd	s0,16(sp)
    80001e02:	e426                	sd	s1,8(sp)
    80001e04:	1000                	addi	s0,sp,32
  p = allocproc();
    80001e06:	f49ff0ef          	jal	80001d4e <allocproc>
    80001e0a:	84aa                	mv	s1,a0
  initproc = p;
    80001e0c:	0000a797          	auipc	a5,0xa
    80001e10:	2aa7b623          	sd	a0,684(a5) # 8000c0b8 <initproc>
  uvmfirst(p->pagetable, initcode, sizeof(initcode));
    80001e14:	03400613          	li	a2,52
    80001e18:	0000a597          	auipc	a1,0xa
    80001e1c:	23858593          	addi	a1,a1,568 # 8000c050 <initcode>
    80001e20:	6928                	ld	a0,80(a0)
    80001e22:	e56ff0ef          	jal	80001478 <uvmfirst>
  p->sz = PGSIZE;
    80001e26:	6785                	lui	a5,0x1
    80001e28:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      /* user program counter */
    80001e2a:	6cb8                	ld	a4,88(s1)
    80001e2c:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  /* user stack pointer */
    80001e30:	6cb8                	ld	a4,88(s1)
    80001e32:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001e34:	4641                	li	a2,16
    80001e36:	00006597          	auipc	a1,0x6
    80001e3a:	4a258593          	addi	a1,a1,1186 # 800082d8 <etext+0x2d8>
    80001e3e:	15848513          	addi	a0,s1,344
    80001e42:	9a0ff0ef          	jal	80000fe2 <safestrcpy>
  p->cwd = namei("/");
    80001e46:	00006517          	auipc	a0,0x6
    80001e4a:	4a250513          	addi	a0,a0,1186 # 800082e8 <etext+0x2e8>
    80001e4e:	6ab010ef          	jal	80003cf8 <namei>
    80001e52:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001e56:	478d                	li	a5,3
    80001e58:	cc9c                	sw	a5,24(s1)
  add_to_run_queue(p);
    80001e5a:	8526                	mv	a0,s1
    80001e5c:	c49ff0ef          	jal	80001aa4 <add_to_run_queue>
  release(&p->lock);
    80001e60:	8526                	mv	a0,s1
    80001e62:	806ff0ef          	jal	80000e68 <release>
}
    80001e66:	60e2                	ld	ra,24(sp)
    80001e68:	6442                	ld	s0,16(sp)
    80001e6a:	64a2                	ld	s1,8(sp)
    80001e6c:	6105                	addi	sp,sp,32
    80001e6e:	8082                	ret

0000000080001e70 <growproc>:
{
    80001e70:	1101                	addi	sp,sp,-32
    80001e72:	ec06                	sd	ra,24(sp)
    80001e74:	e822                	sd	s0,16(sp)
    80001e76:	e426                	sd	s1,8(sp)
    80001e78:	e04a                	sd	s2,0(sp)
    80001e7a:	1000                	addi	s0,sp,32
    80001e7c:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001e7e:	d0fff0ef          	jal	80001b8c <myproc>
    80001e82:	84aa                	mv	s1,a0
  sz = p->sz;
    80001e84:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001e86:	01204c63          	bgtz	s2,80001e9e <growproc+0x2e>
  } else if(n < 0){
    80001e8a:	02094463          	bltz	s2,80001eb2 <growproc+0x42>
  p->sz = sz;
    80001e8e:	e4ac                	sd	a1,72(s1)
  return 0;
    80001e90:	4501                	li	a0,0
}
    80001e92:	60e2                	ld	ra,24(sp)
    80001e94:	6442                	ld	s0,16(sp)
    80001e96:	64a2                	ld	s1,8(sp)
    80001e98:	6902                	ld	s2,0(sp)
    80001e9a:	6105                	addi	sp,sp,32
    80001e9c:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001e9e:	4691                	li	a3,4
    80001ea0:	00b90633          	add	a2,s2,a1
    80001ea4:	6928                	ld	a0,80(a0)
    80001ea6:	e74ff0ef          	jal	8000151a <uvmalloc>
    80001eaa:	85aa                	mv	a1,a0
    80001eac:	f16d                	bnez	a0,80001e8e <growproc+0x1e>
      return -1;
    80001eae:	557d                	li	a0,-1
    80001eb0:	b7cd                	j	80001e92 <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001eb2:	00b90633          	add	a2,s2,a1
    80001eb6:	6928                	ld	a0,80(a0)
    80001eb8:	e1eff0ef          	jal	800014d6 <uvmdealloc>
    80001ebc:	85aa                	mv	a1,a0
    80001ebe:	bfc1                	j	80001e8e <growproc+0x1e>

0000000080001ec0 <fork>:
{
    80001ec0:	7139                	addi	sp,sp,-64
    80001ec2:	fc06                	sd	ra,56(sp)
    80001ec4:	f822                	sd	s0,48(sp)
    80001ec6:	f04a                	sd	s2,32(sp)
    80001ec8:	e456                	sd	s5,8(sp)
    80001eca:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001ecc:	cc1ff0ef          	jal	80001b8c <myproc>
    80001ed0:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001ed2:	e7dff0ef          	jal	80001d4e <allocproc>
    80001ed6:	10050163          	beqz	a0,80001fd8 <fork+0x118>
    80001eda:	ec4e                	sd	s3,24(sp)
    80001edc:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001ede:	048ab603          	ld	a2,72(s5)
    80001ee2:	692c                	ld	a1,80(a0)
    80001ee4:	050ab503          	ld	a0,80(s5)
    80001ee8:	f6aff0ef          	jal	80001652 <uvmcopy>
    80001eec:	04054a63          	bltz	a0,80001f40 <fork+0x80>
    80001ef0:	f426                	sd	s1,40(sp)
    80001ef2:	e852                	sd	s4,16(sp)
  np->sz = p->sz;
    80001ef4:	048ab783          	ld	a5,72(s5)
    80001ef8:	04f9b423          	sd	a5,72(s3)
  *(np->trapframe) = *(p->trapframe);
    80001efc:	058ab683          	ld	a3,88(s5)
    80001f00:	87b6                	mv	a5,a3
    80001f02:	0589b703          	ld	a4,88(s3)
    80001f06:	12068693          	addi	a3,a3,288
    80001f0a:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001f0e:	6788                	ld	a0,8(a5)
    80001f10:	6b8c                	ld	a1,16(a5)
    80001f12:	6f90                	ld	a2,24(a5)
    80001f14:	01073023          	sd	a6,0(a4)
    80001f18:	e708                	sd	a0,8(a4)
    80001f1a:	eb0c                	sd	a1,16(a4)
    80001f1c:	ef10                	sd	a2,24(a4)
    80001f1e:	02078793          	addi	a5,a5,32
    80001f22:	02070713          	addi	a4,a4,32
    80001f26:	fed792e3          	bne	a5,a3,80001f0a <fork+0x4a>
  np->trapframe->a0 = 0;
    80001f2a:	0589b783          	ld	a5,88(s3)
    80001f2e:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001f32:	0d0a8493          	addi	s1,s5,208
    80001f36:	0d098913          	addi	s2,s3,208
    80001f3a:	150a8a13          	addi	s4,s5,336
    80001f3e:	a831                	j	80001f5a <fork+0x9a>
    freeproc(np);
    80001f40:	854e                	mv	a0,s3
    80001f42:	dbdff0ef          	jal	80001cfe <freeproc>
    release(&np->lock);
    80001f46:	854e                	mv	a0,s3
    80001f48:	f21fe0ef          	jal	80000e68 <release>
    return -1;
    80001f4c:	597d                	li	s2,-1
    80001f4e:	69e2                	ld	s3,24(sp)
    80001f50:	a8ad                	j	80001fca <fork+0x10a>
  for(i = 0; i < NOFILE; i++)
    80001f52:	04a1                	addi	s1,s1,8
    80001f54:	0921                	addi	s2,s2,8
    80001f56:	01448963          	beq	s1,s4,80001f68 <fork+0xa8>
    if(p->ofile[i])
    80001f5a:	6088                	ld	a0,0(s1)
    80001f5c:	d97d                	beqz	a0,80001f52 <fork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80001f5e:	32a020ef          	jal	80004288 <filedup>
    80001f62:	00a93023          	sd	a0,0(s2)
    80001f66:	b7f5                	j	80001f52 <fork+0x92>
  np->cwd = idup(p->cwd);
    80001f68:	150ab503          	ld	a0,336(s5)
    80001f6c:	67c010ef          	jal	800035e8 <idup>
    80001f70:	14a9b823          	sd	a0,336(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001f74:	4641                	li	a2,16
    80001f76:	158a8593          	addi	a1,s5,344
    80001f7a:	15898513          	addi	a0,s3,344
    80001f7e:	864ff0ef          	jal	80000fe2 <safestrcpy>
  np->trace_mask = p->trace_mask;
    80001f82:	034aa783          	lw	a5,52(s5)
    80001f86:	02f9aa23          	sw	a5,52(s3)
  pid = np->pid;
    80001f8a:	0309a903          	lw	s2,48(s3)
  release(&np->lock);
    80001f8e:	854e                	mv	a0,s3
    80001f90:	ed9fe0ef          	jal	80000e68 <release>
  acquire(&wait_lock);
    80001f94:	00032497          	auipc	s1,0x32
    80001f98:	28c48493          	addi	s1,s1,652 # 80034220 <wait_lock>
    80001f9c:	8526                	mv	a0,s1
    80001f9e:	e33fe0ef          	jal	80000dd0 <acquire>
  np->parent = p;
    80001fa2:	0359bc23          	sd	s5,56(s3)
  release(&wait_lock);
    80001fa6:	8526                	mv	a0,s1
    80001fa8:	ec1fe0ef          	jal	80000e68 <release>
  acquire(&np->lock);
    80001fac:	854e                	mv	a0,s3
    80001fae:	e23fe0ef          	jal	80000dd0 <acquire>
  np->state = RUNNABLE;
    80001fb2:	478d                	li	a5,3
    80001fb4:	00f9ac23          	sw	a5,24(s3)
  add_to_run_queue(np);
    80001fb8:	854e                	mv	a0,s3
    80001fba:	aebff0ef          	jal	80001aa4 <add_to_run_queue>
  release(&np->lock);
    80001fbe:	854e                	mv	a0,s3
    80001fc0:	ea9fe0ef          	jal	80000e68 <release>
  return pid;
    80001fc4:	74a2                	ld	s1,40(sp)
    80001fc6:	69e2                	ld	s3,24(sp)
    80001fc8:	6a42                	ld	s4,16(sp)
}
    80001fca:	854a                	mv	a0,s2
    80001fcc:	70e2                	ld	ra,56(sp)
    80001fce:	7442                	ld	s0,48(sp)
    80001fd0:	7902                	ld	s2,32(sp)
    80001fd2:	6aa2                	ld	s5,8(sp)
    80001fd4:	6121                	addi	sp,sp,64
    80001fd6:	8082                	ret
    return -1;
    80001fd8:	597d                	li	s2,-1
    80001fda:	bfc5                	j	80001fca <fork+0x10a>

0000000080001fdc <scheduler>:
{
    80001fdc:	7139                	addi	sp,sp,-64
    80001fde:	fc06                	sd	ra,56(sp)
    80001fe0:	f822                	sd	s0,48(sp)
    80001fe2:	f426                	sd	s1,40(sp)
    80001fe4:	f04a                	sd	s2,32(sp)
    80001fe6:	ec4e                	sd	s3,24(sp)
    80001fe8:	e852                	sd	s4,16(sp)
    80001fea:	e456                	sd	s5,8(sp)
    80001fec:	e05a                	sd	s6,0(sp)
    80001fee:	0080                	addi	s0,sp,64
    80001ff0:	8792                	mv	a5,tp
  int id = r_tp();
    80001ff2:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001ff4:	00779a13          	slli	s4,a5,0x7
    80001ff8:	00032717          	auipc	a4,0x32
    80001ffc:	21070713          	addi	a4,a4,528 # 80034208 <pid_lock>
    80002000:	9752                	add	a4,a4,s4
    80002002:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80002006:	00032717          	auipc	a4,0x32
    8000200a:	23a70713          	addi	a4,a4,570 # 80034240 <cpus+0x8>
    8000200e:	9a3a                	add	s4,s4,a4
    if (ListCount(runQueue) == 0) {
    80002010:	0000a917          	auipc	s2,0xa
    80002014:	0b090913          	addi	s2,s2,176 # 8000c0c0 <runQueue>
        p->state = RUNNING;
    80002018:	4a91                	li	s5,4
        c->proc = p;
    8000201a:	079e                	slli	a5,a5,0x7
    8000201c:	00032997          	auipc	s3,0x32
    80002020:	1ec98993          	addi	s3,s3,492 # 80034208 <pid_lock>
    80002024:	99be                	add	s3,s3,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002026:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000202a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000202e:	10079073          	csrw	sstatus,a5
    if (ListCount(runQueue) == 0) {
    80002032:	00093503          	ld	a0,0(s2)
    80002036:	425030ef          	jal	80005c5a <ListCount>
    8000203a:	e501                	bnez	a0,80002042 <scheduler+0x66>
      asm volatile("wfi");
    8000203c:	10500073          	wfi
      continue;
    80002040:	b7dd                	j	80002026 <scheduler+0x4a>
    struct proc *p = (struct proc *)ListFirst(runQueue);
    80002042:	00093503          	ld	a0,0(s2)
    80002046:	43f030ef          	jal	80005c84 <ListFirst>
    8000204a:	84aa                	mv	s1,a0
    while (p) {
    8000204c:	dd69                	beqz	a0,80002026 <scheduler+0x4a>
      if (p->state == RUNNABLE) {
    8000204e:	4b0d                	li	s6,3
    80002050:	a811                	j	80002064 <scheduler+0x88>
        release(&p->lock);
    80002052:	8526                	mv	a0,s1
    80002054:	e15fe0ef          	jal	80000e68 <release>
        p = (struct proc *)ListNext(runQueue);
    80002058:	00093503          	ld	a0,0(s2)
    8000205c:	4cd030ef          	jal	80005d28 <ListNext>
    80002060:	84aa                	mv	s1,a0
    while (p) {
    80002062:	d0f1                	beqz	s1,80002026 <scheduler+0x4a>
      acquire(&p->lock);
    80002064:	8526                	mv	a0,s1
    80002066:	d6bfe0ef          	jal	80000dd0 <acquire>
      if (p->state == RUNNABLE) {
    8000206a:	4c9c                	lw	a5,24(s1)
    8000206c:	ff6793e3          	bne	a5,s6,80002052 <scheduler+0x76>
        p->state = RUNNING;
    80002070:	0154ac23          	sw	s5,24(s1)
        c->proc = p;
    80002074:	0299b823          	sd	s1,48(s3)
        swtch(&c->context, &p->context);
    80002078:	06048593          	addi	a1,s1,96
    8000207c:	8552                	mv	a0,s4
    8000207e:	59a000ef          	jal	80002618 <swtch>
        c->proc = 0;
    80002082:	0209b823          	sd	zero,48(s3)
        release(&p->lock);
    80002086:	8526                	mv	a0,s1
    80002088:	de1fe0ef          	jal	80000e68 <release>
        p = (struct proc *)ListNext(runQueue);
    8000208c:	00093503          	ld	a0,0(s2)
    80002090:	499030ef          	jal	80005d28 <ListNext>
    80002094:	84aa                	mv	s1,a0
    80002096:	b7f1                	j	80002062 <scheduler+0x86>

0000000080002098 <sched>:
{
    80002098:	7179                	addi	sp,sp,-48
    8000209a:	f406                	sd	ra,40(sp)
    8000209c:	f022                	sd	s0,32(sp)
    8000209e:	ec26                	sd	s1,24(sp)
    800020a0:	e84a                	sd	s2,16(sp)
    800020a2:	e44e                	sd	s3,8(sp)
    800020a4:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800020a6:	ae7ff0ef          	jal	80001b8c <myproc>
    800020aa:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    800020ac:	cbbfe0ef          	jal	80000d66 <holding>
    800020b0:	c92d                	beqz	a0,80002122 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    800020b2:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    800020b4:	2781                	sext.w	a5,a5
    800020b6:	079e                	slli	a5,a5,0x7
    800020b8:	00032717          	auipc	a4,0x32
    800020bc:	15070713          	addi	a4,a4,336 # 80034208 <pid_lock>
    800020c0:	97ba                	add	a5,a5,a4
    800020c2:	0a87a703          	lw	a4,168(a5)
    800020c6:	4785                	li	a5,1
    800020c8:	06f71363          	bne	a4,a5,8000212e <sched+0x96>
  if(p->state == RUNNING)
    800020cc:	4c98                	lw	a4,24(s1)
    800020ce:	4791                	li	a5,4
    800020d0:	06f70563          	beq	a4,a5,8000213a <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800020d4:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800020d8:	8b89                	andi	a5,a5,2
  if(intr_get())
    800020da:	e7b5                	bnez	a5,80002146 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    800020dc:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    800020de:	00032917          	auipc	s2,0x32
    800020e2:	12a90913          	addi	s2,s2,298 # 80034208 <pid_lock>
    800020e6:	2781                	sext.w	a5,a5
    800020e8:	079e                	slli	a5,a5,0x7
    800020ea:	97ca                	add	a5,a5,s2
    800020ec:	0ac7a983          	lw	s3,172(a5)
    800020f0:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    800020f2:	2781                	sext.w	a5,a5
    800020f4:	079e                	slli	a5,a5,0x7
    800020f6:	00032597          	auipc	a1,0x32
    800020fa:	14a58593          	addi	a1,a1,330 # 80034240 <cpus+0x8>
    800020fe:	95be                	add	a1,a1,a5
    80002100:	06048513          	addi	a0,s1,96
    80002104:	514000ef          	jal	80002618 <swtch>
    80002108:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    8000210a:	2781                	sext.w	a5,a5
    8000210c:	079e                	slli	a5,a5,0x7
    8000210e:	993e                	add	s2,s2,a5
    80002110:	0b392623          	sw	s3,172(s2)
}
    80002114:	70a2                	ld	ra,40(sp)
    80002116:	7402                	ld	s0,32(sp)
    80002118:	64e2                	ld	s1,24(sp)
    8000211a:	6942                	ld	s2,16(sp)
    8000211c:	69a2                	ld	s3,8(sp)
    8000211e:	6145                	addi	sp,sp,48
    80002120:	8082                	ret
    panic("sched p->lock");
    80002122:	00006517          	auipc	a0,0x6
    80002126:	1ce50513          	addi	a0,a0,462 # 800082f0 <etext+0x2f0>
    8000212a:	e6afe0ef          	jal	80000794 <panic>
    panic("sched locks");
    8000212e:	00006517          	auipc	a0,0x6
    80002132:	1d250513          	addi	a0,a0,466 # 80008300 <etext+0x300>
    80002136:	e5efe0ef          	jal	80000794 <panic>
    panic("sched running");
    8000213a:	00006517          	auipc	a0,0x6
    8000213e:	1d650513          	addi	a0,a0,470 # 80008310 <etext+0x310>
    80002142:	e52fe0ef          	jal	80000794 <panic>
    panic("sched interruptible");
    80002146:	00006517          	auipc	a0,0x6
    8000214a:	1da50513          	addi	a0,a0,474 # 80008320 <etext+0x320>
    8000214e:	e46fe0ef          	jal	80000794 <panic>

0000000080002152 <yield>:
{
    80002152:	1101                	addi	sp,sp,-32
    80002154:	ec06                	sd	ra,24(sp)
    80002156:	e822                	sd	s0,16(sp)
    80002158:	e426                	sd	s1,8(sp)
    8000215a:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    8000215c:	a31ff0ef          	jal	80001b8c <myproc>
    80002160:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002162:	c6ffe0ef          	jal	80000dd0 <acquire>
  p->state = RUNNABLE;
    80002166:	478d                	li	a5,3
    80002168:	cc9c                	sw	a5,24(s1)
  sched();
    8000216a:	f2fff0ef          	jal	80002098 <sched>
  release(&p->lock);
    8000216e:	8526                	mv	a0,s1
    80002170:	cf9fe0ef          	jal	80000e68 <release>
}
    80002174:	60e2                	ld	ra,24(sp)
    80002176:	6442                	ld	s0,16(sp)
    80002178:	64a2                	ld	s1,8(sp)
    8000217a:	6105                	addi	sp,sp,32
    8000217c:	8082                	ret

000000008000217e <sleep>:

/* Atomically release lock and sleep on chan. */
/* Reacquires lock when awakened. */
void
sleep(void *chan, struct spinlock *lk)
{
    8000217e:	7179                	addi	sp,sp,-48
    80002180:	f406                	sd	ra,40(sp)
    80002182:	f022                	sd	s0,32(sp)
    80002184:	ec26                	sd	s1,24(sp)
    80002186:	e84a                	sd	s2,16(sp)
    80002188:	e44e                	sd	s3,8(sp)
    8000218a:	1800                	addi	s0,sp,48
    8000218c:	89aa                	mv	s3,a0
    8000218e:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002190:	9fdff0ef          	jal	80001b8c <myproc>
    80002194:	84aa                	mv	s1,a0
  /* Once we hold p->lock, we can be */
  /* guaranteed that we won't miss any wakeup */
  /* (wakeup locks p->lock), */
  /* so it's okay to release lk. */

  acquire(&p->lock);  /*DOC: sleeplock1 */
    80002196:	c3bfe0ef          	jal	80000dd0 <acquire>
  release(lk);
    8000219a:	854a                	mv	a0,s2
    8000219c:	ccdfe0ef          	jal	80000e68 <release>

  /* Go to sleep. */
  p->chan = chan;
    800021a0:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    800021a4:	4789                	li	a5,2
    800021a6:	cc9c                	sw	a5,24(s1)
  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  /* ListRemove(runQueue); */

  sched();
    800021a8:	ef1ff0ef          	jal	80002098 <sched>

  /* Tidy up. */
  p->chan = 0;
    800021ac:	0204b023          	sd	zero,32(s1)

  /* Reacquire original lock. */
  release(&p->lock);
    800021b0:	8526                	mv	a0,s1
    800021b2:	cb7fe0ef          	jal	80000e68 <release>
  acquire(lk);
    800021b6:	854a                	mv	a0,s2
    800021b8:	c19fe0ef          	jal	80000dd0 <acquire>
}
    800021bc:	70a2                	ld	ra,40(sp)
    800021be:	7402                	ld	s0,32(sp)
    800021c0:	64e2                	ld	s1,24(sp)
    800021c2:	6942                	ld	s2,16(sp)
    800021c4:	69a2                	ld	s3,8(sp)
    800021c6:	6145                	addi	sp,sp,48
    800021c8:	8082                	ret

00000000800021ca <wakeup>:

/* Wake up all processes sleeping on chan. */
/* Must be called without any p->lock. */
void
wakeup(void *chan)
{
    800021ca:	7139                	addi	sp,sp,-64
    800021cc:	fc06                	sd	ra,56(sp)
    800021ce:	f822                	sd	s0,48(sp)
    800021d0:	f426                	sd	s1,40(sp)
    800021d2:	f04a                	sd	s2,32(sp)
    800021d4:	ec4e                	sd	s3,24(sp)
    800021d6:	e852                	sd	s4,16(sp)
    800021d8:	e456                	sd	s5,8(sp)
    800021da:	0080                	addi	s0,sp,64
    800021dc:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    800021de:	00032497          	auipc	s1,0x32
    800021e2:	45a48493          	addi	s1,s1,1114 # 80034638 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    800021e6:	4989                	li	s3,2
        p->state = RUNNABLE;
    800021e8:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    800021ea:	00038917          	auipc	s2,0x38
    800021ee:	24e90913          	addi	s2,s2,590 # 8003a438 <tickslock>
    800021f2:	a801                	j	80002202 <wakeup+0x38>
	/* CMPT 332 GROUP 70 Change, Fall 2024 */
	add_to_run_queue(p);
	/*ListAppend(runQueue, p); */
      }
      release(&p->lock);
    800021f4:	8526                	mv	a0,s1
    800021f6:	c73fe0ef          	jal	80000e68 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800021fa:	17848493          	addi	s1,s1,376
    800021fe:	03248563          	beq	s1,s2,80002228 <wakeup+0x5e>
    if(p != myproc()){
    80002202:	98bff0ef          	jal	80001b8c <myproc>
    80002206:	fea48ae3          	beq	s1,a0,800021fa <wakeup+0x30>
      acquire(&p->lock);
    8000220a:	8526                	mv	a0,s1
    8000220c:	bc5fe0ef          	jal	80000dd0 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80002210:	4c9c                	lw	a5,24(s1)
    80002212:	ff3791e3          	bne	a5,s3,800021f4 <wakeup+0x2a>
    80002216:	709c                	ld	a5,32(s1)
    80002218:	fd479ee3          	bne	a5,s4,800021f4 <wakeup+0x2a>
        p->state = RUNNABLE;
    8000221c:	0154ac23          	sw	s5,24(s1)
	add_to_run_queue(p);
    80002220:	8526                	mv	a0,s1
    80002222:	883ff0ef          	jal	80001aa4 <add_to_run_queue>
    80002226:	b7f9                	j	800021f4 <wakeup+0x2a>
    }
  }
}
    80002228:	70e2                	ld	ra,56(sp)
    8000222a:	7442                	ld	s0,48(sp)
    8000222c:	74a2                	ld	s1,40(sp)
    8000222e:	7902                	ld	s2,32(sp)
    80002230:	69e2                	ld	s3,24(sp)
    80002232:	6a42                	ld	s4,16(sp)
    80002234:	6aa2                	ld	s5,8(sp)
    80002236:	6121                	addi	sp,sp,64
    80002238:	8082                	ret

000000008000223a <reparent>:
{
    8000223a:	7179                	addi	sp,sp,-48
    8000223c:	f406                	sd	ra,40(sp)
    8000223e:	f022                	sd	s0,32(sp)
    80002240:	ec26                	sd	s1,24(sp)
    80002242:	e84a                	sd	s2,16(sp)
    80002244:	e44e                	sd	s3,8(sp)
    80002246:	e052                	sd	s4,0(sp)
    80002248:	1800                	addi	s0,sp,48
    8000224a:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    8000224c:	00032497          	auipc	s1,0x32
    80002250:	3ec48493          	addi	s1,s1,1004 # 80034638 <proc>
      pp->parent = initproc;
    80002254:	0000aa17          	auipc	s4,0xa
    80002258:	e64a0a13          	addi	s4,s4,-412 # 8000c0b8 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    8000225c:	00038997          	auipc	s3,0x38
    80002260:	1dc98993          	addi	s3,s3,476 # 8003a438 <tickslock>
    80002264:	a029                	j	8000226e <reparent+0x34>
    80002266:	17848493          	addi	s1,s1,376
    8000226a:	01348b63          	beq	s1,s3,80002280 <reparent+0x46>
    if(pp->parent == p){
    8000226e:	7c9c                	ld	a5,56(s1)
    80002270:	ff279be3          	bne	a5,s2,80002266 <reparent+0x2c>
      pp->parent = initproc;
    80002274:	000a3503          	ld	a0,0(s4)
    80002278:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    8000227a:	f51ff0ef          	jal	800021ca <wakeup>
    8000227e:	b7e5                	j	80002266 <reparent+0x2c>
}
    80002280:	70a2                	ld	ra,40(sp)
    80002282:	7402                	ld	s0,32(sp)
    80002284:	64e2                	ld	s1,24(sp)
    80002286:	6942                	ld	s2,16(sp)
    80002288:	69a2                	ld	s3,8(sp)
    8000228a:	6a02                	ld	s4,0(sp)
    8000228c:	6145                	addi	sp,sp,48
    8000228e:	8082                	ret

0000000080002290 <exit>:
{
    80002290:	7179                	addi	sp,sp,-48
    80002292:	f406                	sd	ra,40(sp)
    80002294:	f022                	sd	s0,32(sp)
    80002296:	ec26                	sd	s1,24(sp)
    80002298:	e84a                	sd	s2,16(sp)
    8000229a:	e44e                	sd	s3,8(sp)
    8000229c:	e052                	sd	s4,0(sp)
    8000229e:	1800                	addi	s0,sp,48
    800022a0:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800022a2:	8ebff0ef          	jal	80001b8c <myproc>
    800022a6:	89aa                	mv	s3,a0
  if(p == initproc)
    800022a8:	0000a797          	auipc	a5,0xa
    800022ac:	e107b783          	ld	a5,-496(a5) # 8000c0b8 <initproc>
    800022b0:	0d050493          	addi	s1,a0,208
    800022b4:	15050913          	addi	s2,a0,336
    800022b8:	00a79f63          	bne	a5,a0,800022d6 <exit+0x46>
    panic("init exiting");
    800022bc:	00006517          	auipc	a0,0x6
    800022c0:	07c50513          	addi	a0,a0,124 # 80008338 <etext+0x338>
    800022c4:	cd0fe0ef          	jal	80000794 <panic>
      fileclose(f);
    800022c8:	006020ef          	jal	800042ce <fileclose>
      p->ofile[fd] = 0;
    800022cc:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    800022d0:	04a1                	addi	s1,s1,8
    800022d2:	01248563          	beq	s1,s2,800022dc <exit+0x4c>
    if(p->ofile[fd]){
    800022d6:	6088                	ld	a0,0(s1)
    800022d8:	f965                	bnez	a0,800022c8 <exit+0x38>
    800022da:	bfdd                	j	800022d0 <exit+0x40>
  begin_op();
    800022dc:	3d9010ef          	jal	80003eb4 <begin_op>
  iput(p->cwd);
    800022e0:	1509b503          	ld	a0,336(s3)
    800022e4:	4bc010ef          	jal	800037a0 <iput>
  end_op();
    800022e8:	437010ef          	jal	80003f1e <end_op>
  p->cwd = 0;
    800022ec:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    800022f0:	00032497          	auipc	s1,0x32
    800022f4:	f3048493          	addi	s1,s1,-208 # 80034220 <wait_lock>
    800022f8:	8526                	mv	a0,s1
    800022fa:	ad7fe0ef          	jal	80000dd0 <acquire>
  reparent(p);
    800022fe:	854e                	mv	a0,s3
    80002300:	f3bff0ef          	jal	8000223a <reparent>
  wakeup(p->parent);
    80002304:	0389b503          	ld	a0,56(s3)
    80002308:	ec3ff0ef          	jal	800021ca <wakeup>
  acquire(&p->lock);
    8000230c:	854e                	mv	a0,s3
    8000230e:	ac3fe0ef          	jal	80000dd0 <acquire>
  p->xstate = status;
    80002312:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80002316:	4795                	li	a5,5
    80002318:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    8000231c:	8526                	mv	a0,s1
    8000231e:	b4bfe0ef          	jal	80000e68 <release>
  sched();
    80002322:	d77ff0ef          	jal	80002098 <sched>
  panic("zombie exit");
    80002326:	00006517          	auipc	a0,0x6
    8000232a:	02250513          	addi	a0,a0,34 # 80008348 <etext+0x348>
    8000232e:	c66fe0ef          	jal	80000794 <panic>

0000000080002332 <kill>:
/* Kill the process with the given pid. */
/* The victim won't exit until it tries to return */
/* to user space (see usertrap() in trap.c). */
int
kill(int pid)
{
    80002332:	7179                	addi	sp,sp,-48
    80002334:	f406                	sd	ra,40(sp)
    80002336:	f022                	sd	s0,32(sp)
    80002338:	ec26                	sd	s1,24(sp)
    8000233a:	e84a                	sd	s2,16(sp)
    8000233c:	e44e                	sd	s3,8(sp)
    8000233e:	1800                	addi	s0,sp,48
    80002340:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80002342:	00032497          	auipc	s1,0x32
    80002346:	2f648493          	addi	s1,s1,758 # 80034638 <proc>
    8000234a:	00038997          	auipc	s3,0x38
    8000234e:	0ee98993          	addi	s3,s3,238 # 8003a438 <tickslock>
    acquire(&p->lock);
    80002352:	8526                	mv	a0,s1
    80002354:	a7dfe0ef          	jal	80000dd0 <acquire>
    if(p->pid == pid){
    80002358:	589c                	lw	a5,48(s1)
    8000235a:	01278b63          	beq	a5,s2,80002370 <kill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    8000235e:	8526                	mv	a0,s1
    80002360:	b09fe0ef          	jal	80000e68 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002364:	17848493          	addi	s1,s1,376
    80002368:	ff3495e3          	bne	s1,s3,80002352 <kill+0x20>
  }
  return -1;
    8000236c:	557d                	li	a0,-1
    8000236e:	a819                	j	80002384 <kill+0x52>
      p->killed = 1;
    80002370:	4785                	li	a5,1
    80002372:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80002374:	4c98                	lw	a4,24(s1)
    80002376:	4789                	li	a5,2
    80002378:	00f70d63          	beq	a4,a5,80002392 <kill+0x60>
      release(&p->lock);
    8000237c:	8526                	mv	a0,s1
    8000237e:	aebfe0ef          	jal	80000e68 <release>
      return 0;
    80002382:	4501                	li	a0,0
}
    80002384:	70a2                	ld	ra,40(sp)
    80002386:	7402                	ld	s0,32(sp)
    80002388:	64e2                	ld	s1,24(sp)
    8000238a:	6942                	ld	s2,16(sp)
    8000238c:	69a2                	ld	s3,8(sp)
    8000238e:	6145                	addi	sp,sp,48
    80002390:	8082                	ret
        p->state = RUNNABLE;
    80002392:	478d                	li	a5,3
    80002394:	cc9c                	sw	a5,24(s1)
    80002396:	b7dd                	j	8000237c <kill+0x4a>

0000000080002398 <setkilled>:

void
setkilled(struct proc *p)
{
    80002398:	1101                	addi	sp,sp,-32
    8000239a:	ec06                	sd	ra,24(sp)
    8000239c:	e822                	sd	s0,16(sp)
    8000239e:	e426                	sd	s1,8(sp)
    800023a0:	1000                	addi	s0,sp,32
    800023a2:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800023a4:	a2dfe0ef          	jal	80000dd0 <acquire>
  p->killed = 1;
    800023a8:	4785                	li	a5,1
    800023aa:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800023ac:	8526                	mv	a0,s1
    800023ae:	abbfe0ef          	jal	80000e68 <release>
}
    800023b2:	60e2                	ld	ra,24(sp)
    800023b4:	6442                	ld	s0,16(sp)
    800023b6:	64a2                	ld	s1,8(sp)
    800023b8:	6105                	addi	sp,sp,32
    800023ba:	8082                	ret

00000000800023bc <killed>:

int
killed(struct proc *p)
{
    800023bc:	1101                	addi	sp,sp,-32
    800023be:	ec06                	sd	ra,24(sp)
    800023c0:	e822                	sd	s0,16(sp)
    800023c2:	e426                	sd	s1,8(sp)
    800023c4:	e04a                	sd	s2,0(sp)
    800023c6:	1000                	addi	s0,sp,32
    800023c8:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800023ca:	a07fe0ef          	jal	80000dd0 <acquire>
  k = p->killed;
    800023ce:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    800023d2:	8526                	mv	a0,s1
    800023d4:	a95fe0ef          	jal	80000e68 <release>
  return k;
}
    800023d8:	854a                	mv	a0,s2
    800023da:	60e2                	ld	ra,24(sp)
    800023dc:	6442                	ld	s0,16(sp)
    800023de:	64a2                	ld	s1,8(sp)
    800023e0:	6902                	ld	s2,0(sp)
    800023e2:	6105                	addi	sp,sp,32
    800023e4:	8082                	ret

00000000800023e6 <wait>:
{
    800023e6:	715d                	addi	sp,sp,-80
    800023e8:	e486                	sd	ra,72(sp)
    800023ea:	e0a2                	sd	s0,64(sp)
    800023ec:	fc26                	sd	s1,56(sp)
    800023ee:	f84a                	sd	s2,48(sp)
    800023f0:	f44e                	sd	s3,40(sp)
    800023f2:	f052                	sd	s4,32(sp)
    800023f4:	ec56                	sd	s5,24(sp)
    800023f6:	e85a                	sd	s6,16(sp)
    800023f8:	e45e                	sd	s7,8(sp)
    800023fa:	e062                	sd	s8,0(sp)
    800023fc:	0880                	addi	s0,sp,80
    800023fe:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80002400:	f8cff0ef          	jal	80001b8c <myproc>
    80002404:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80002406:	00032517          	auipc	a0,0x32
    8000240a:	e1a50513          	addi	a0,a0,-486 # 80034220 <wait_lock>
    8000240e:	9c3fe0ef          	jal	80000dd0 <acquire>
    havekids = 0;
    80002412:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    80002414:	4a15                	li	s4,5
        havekids = 1;
    80002416:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002418:	00038997          	auipc	s3,0x38
    8000241c:	02098993          	addi	s3,s3,32 # 8003a438 <tickslock>
    sleep(p, &wait_lock);  /*DOC: wait-sleep */
    80002420:	00032c17          	auipc	s8,0x32
    80002424:	e00c0c13          	addi	s8,s8,-512 # 80034220 <wait_lock>
    80002428:	a871                	j	800024c4 <wait+0xde>
          pid = pp->pid;
    8000242a:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    8000242e:	000b0c63          	beqz	s6,80002446 <wait+0x60>
    80002432:	4691                	li	a3,4
    80002434:	02c48613          	addi	a2,s1,44
    80002438:	85da                	mv	a1,s6
    8000243a:	05093503          	ld	a0,80(s2)
    8000243e:	aeaff0ef          	jal	80001728 <copyout>
    80002442:	02054b63          	bltz	a0,80002478 <wait+0x92>
          freeproc(pp);
    80002446:	8526                	mv	a0,s1
    80002448:	8b7ff0ef          	jal	80001cfe <freeproc>
          release(&pp->lock);
    8000244c:	8526                	mv	a0,s1
    8000244e:	a1bfe0ef          	jal	80000e68 <release>
          release(&wait_lock);
    80002452:	00032517          	auipc	a0,0x32
    80002456:	dce50513          	addi	a0,a0,-562 # 80034220 <wait_lock>
    8000245a:	a0ffe0ef          	jal	80000e68 <release>
}
    8000245e:	854e                	mv	a0,s3
    80002460:	60a6                	ld	ra,72(sp)
    80002462:	6406                	ld	s0,64(sp)
    80002464:	74e2                	ld	s1,56(sp)
    80002466:	7942                	ld	s2,48(sp)
    80002468:	79a2                	ld	s3,40(sp)
    8000246a:	7a02                	ld	s4,32(sp)
    8000246c:	6ae2                	ld	s5,24(sp)
    8000246e:	6b42                	ld	s6,16(sp)
    80002470:	6ba2                	ld	s7,8(sp)
    80002472:	6c02                	ld	s8,0(sp)
    80002474:	6161                	addi	sp,sp,80
    80002476:	8082                	ret
            release(&pp->lock);
    80002478:	8526                	mv	a0,s1
    8000247a:	9effe0ef          	jal	80000e68 <release>
            release(&wait_lock);
    8000247e:	00032517          	auipc	a0,0x32
    80002482:	da250513          	addi	a0,a0,-606 # 80034220 <wait_lock>
    80002486:	9e3fe0ef          	jal	80000e68 <release>
            return -1;
    8000248a:	59fd                	li	s3,-1
    8000248c:	bfc9                	j	8000245e <wait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000248e:	17848493          	addi	s1,s1,376
    80002492:	03348063          	beq	s1,s3,800024b2 <wait+0xcc>
      if(pp->parent == p){
    80002496:	7c9c                	ld	a5,56(s1)
    80002498:	ff279be3          	bne	a5,s2,8000248e <wait+0xa8>
        acquire(&pp->lock);
    8000249c:	8526                	mv	a0,s1
    8000249e:	933fe0ef          	jal	80000dd0 <acquire>
        if(pp->state == ZOMBIE){
    800024a2:	4c9c                	lw	a5,24(s1)
    800024a4:	f94783e3          	beq	a5,s4,8000242a <wait+0x44>
        release(&pp->lock);
    800024a8:	8526                	mv	a0,s1
    800024aa:	9bffe0ef          	jal	80000e68 <release>
        havekids = 1;
    800024ae:	8756                	mv	a4,s5
    800024b0:	bff9                	j	8000248e <wait+0xa8>
    if(!havekids || killed(p)){
    800024b2:	cf19                	beqz	a4,800024d0 <wait+0xea>
    800024b4:	854a                	mv	a0,s2
    800024b6:	f07ff0ef          	jal	800023bc <killed>
    800024ba:	e919                	bnez	a0,800024d0 <wait+0xea>
    sleep(p, &wait_lock);  /*DOC: wait-sleep */
    800024bc:	85e2                	mv	a1,s8
    800024be:	854a                	mv	a0,s2
    800024c0:	cbfff0ef          	jal	8000217e <sleep>
    havekids = 0;
    800024c4:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800024c6:	00032497          	auipc	s1,0x32
    800024ca:	17248493          	addi	s1,s1,370 # 80034638 <proc>
    800024ce:	b7e1                	j	80002496 <wait+0xb0>
      release(&wait_lock);
    800024d0:	00032517          	auipc	a0,0x32
    800024d4:	d5050513          	addi	a0,a0,-688 # 80034220 <wait_lock>
    800024d8:	991fe0ef          	jal	80000e68 <release>
      return -1;
    800024dc:	59fd                	li	s3,-1
    800024de:	b741                	j	8000245e <wait+0x78>

00000000800024e0 <either_copyout>:
/* Copy to either a user address, or kernel address, */
/* depending on usr_dst. */
/* Returns 0 on success, -1 on error. */
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800024e0:	7179                	addi	sp,sp,-48
    800024e2:	f406                	sd	ra,40(sp)
    800024e4:	f022                	sd	s0,32(sp)
    800024e6:	ec26                	sd	s1,24(sp)
    800024e8:	e84a                	sd	s2,16(sp)
    800024ea:	e44e                	sd	s3,8(sp)
    800024ec:	e052                	sd	s4,0(sp)
    800024ee:	1800                	addi	s0,sp,48
    800024f0:	84aa                	mv	s1,a0
    800024f2:	892e                	mv	s2,a1
    800024f4:	89b2                	mv	s3,a2
    800024f6:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800024f8:	e94ff0ef          	jal	80001b8c <myproc>
  if(user_dst){
    800024fc:	cc99                	beqz	s1,8000251a <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    800024fe:	86d2                	mv	a3,s4
    80002500:	864e                	mv	a2,s3
    80002502:	85ca                	mv	a1,s2
    80002504:	6928                	ld	a0,80(a0)
    80002506:	a22ff0ef          	jal	80001728 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    8000250a:	70a2                	ld	ra,40(sp)
    8000250c:	7402                	ld	s0,32(sp)
    8000250e:	64e2                	ld	s1,24(sp)
    80002510:	6942                	ld	s2,16(sp)
    80002512:	69a2                	ld	s3,8(sp)
    80002514:	6a02                	ld	s4,0(sp)
    80002516:	6145                	addi	sp,sp,48
    80002518:	8082                	ret
    memmove((char *)dst, src, len);
    8000251a:	000a061b          	sext.w	a2,s4
    8000251e:	85ce                	mv	a1,s3
    80002520:	854a                	mv	a0,s2
    80002522:	9dffe0ef          	jal	80000f00 <memmove>
    return 0;
    80002526:	8526                	mv	a0,s1
    80002528:	b7cd                	j	8000250a <either_copyout+0x2a>

000000008000252a <either_copyin>:
/* Copy from either a user address, or kernel address, */
/* depending on usr_src. */
/* Returns 0 on success, -1 on error. */
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    8000252a:	7179                	addi	sp,sp,-48
    8000252c:	f406                	sd	ra,40(sp)
    8000252e:	f022                	sd	s0,32(sp)
    80002530:	ec26                	sd	s1,24(sp)
    80002532:	e84a                	sd	s2,16(sp)
    80002534:	e44e                	sd	s3,8(sp)
    80002536:	e052                	sd	s4,0(sp)
    80002538:	1800                	addi	s0,sp,48
    8000253a:	892a                	mv	s2,a0
    8000253c:	84ae                	mv	s1,a1
    8000253e:	89b2                	mv	s3,a2
    80002540:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002542:	e4aff0ef          	jal	80001b8c <myproc>
  if(user_src){
    80002546:	cc99                	beqz	s1,80002564 <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    80002548:	86d2                	mv	a3,s4
    8000254a:	864e                	mv	a2,s3
    8000254c:	85ca                	mv	a1,s2
    8000254e:	6928                	ld	a0,80(a0)
    80002550:	aaeff0ef          	jal	800017fe <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002554:	70a2                	ld	ra,40(sp)
    80002556:	7402                	ld	s0,32(sp)
    80002558:	64e2                	ld	s1,24(sp)
    8000255a:	6942                	ld	s2,16(sp)
    8000255c:	69a2                	ld	s3,8(sp)
    8000255e:	6a02                	ld	s4,0(sp)
    80002560:	6145                	addi	sp,sp,48
    80002562:	8082                	ret
    memmove(dst, (char*)src, len);
    80002564:	000a061b          	sext.w	a2,s4
    80002568:	85ce                	mv	a1,s3
    8000256a:	854a                	mv	a0,s2
    8000256c:	995fe0ef          	jal	80000f00 <memmove>
    return 0;
    80002570:	8526                	mv	a0,s1
    80002572:	b7cd                	j	80002554 <either_copyin+0x2a>

0000000080002574 <procdump>:
/* Print a process listing to console.  For debugging. */
/* Runs when user types ^P on console. */
/* No lock to avoid wedging a stuck machine further. */
void
procdump(void)
{
    80002574:	715d                	addi	sp,sp,-80
    80002576:	e486                	sd	ra,72(sp)
    80002578:	e0a2                	sd	s0,64(sp)
    8000257a:	fc26                	sd	s1,56(sp)
    8000257c:	f84a                	sd	s2,48(sp)
    8000257e:	f44e                	sd	s3,40(sp)
    80002580:	f052                	sd	s4,32(sp)
    80002582:	ec56                	sd	s5,24(sp)
    80002584:	e85a                	sd	s6,16(sp)
    80002586:	e45e                	sd	s7,8(sp)
    80002588:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    8000258a:	00006517          	auipc	a0,0x6
    8000258e:	b1650513          	addi	a0,a0,-1258 # 800080a0 <etext+0xa0>
    80002592:	f31fd0ef          	jal	800004c2 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002596:	00032497          	auipc	s1,0x32
    8000259a:	1fa48493          	addi	s1,s1,506 # 80034790 <proc+0x158>
    8000259e:	00038917          	auipc	s2,0x38
    800025a2:	ff290913          	addi	s2,s2,-14 # 8003a590 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025a6:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    800025a8:	00006997          	auipc	s3,0x6
    800025ac:	db098993          	addi	s3,s3,-592 # 80008358 <etext+0x358>
    printf("%d %s %s", p->pid, state, p->name);
    800025b0:	00006a97          	auipc	s5,0x6
    800025b4:	db0a8a93          	addi	s5,s5,-592 # 80008360 <etext+0x360>
    printf("\n");
    800025b8:	00006a17          	auipc	s4,0x6
    800025bc:	ae8a0a13          	addi	s4,s4,-1304 # 800080a0 <etext+0xa0>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025c0:	00007b97          	auipc	s7,0x7
    800025c4:	988b8b93          	addi	s7,s7,-1656 # 80008f48 <states.0>
    800025c8:	a829                	j	800025e2 <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    800025ca:	ed86a583          	lw	a1,-296(a3)
    800025ce:	8556                	mv	a0,s5
    800025d0:	ef3fd0ef          	jal	800004c2 <printf>
    printf("\n");
    800025d4:	8552                	mv	a0,s4
    800025d6:	eedfd0ef          	jal	800004c2 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800025da:	17848493          	addi	s1,s1,376
    800025de:	03248263          	beq	s1,s2,80002602 <procdump+0x8e>
    if(p->state == UNUSED)
    800025e2:	86a6                	mv	a3,s1
    800025e4:	ec04a783          	lw	a5,-320(s1)
    800025e8:	dbed                	beqz	a5,800025da <procdump+0x66>
      state = "???";
    800025ea:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025ec:	fcfb6fe3          	bltu	s6,a5,800025ca <procdump+0x56>
    800025f0:	02079713          	slli	a4,a5,0x20
    800025f4:	01d75793          	srli	a5,a4,0x1d
    800025f8:	97de                	add	a5,a5,s7
    800025fa:	6390                	ld	a2,0(a5)
    800025fc:	f679                	bnez	a2,800025ca <procdump+0x56>
      state = "???";
    800025fe:	864e                	mv	a2,s3
    80002600:	b7e9                	j	800025ca <procdump+0x56>
  }
}
    80002602:	60a6                	ld	ra,72(sp)
    80002604:	6406                	ld	s0,64(sp)
    80002606:	74e2                	ld	s1,56(sp)
    80002608:	7942                	ld	s2,48(sp)
    8000260a:	79a2                	ld	s3,40(sp)
    8000260c:	7a02                	ld	s4,32(sp)
    8000260e:	6ae2                	ld	s5,24(sp)
    80002610:	6b42                	ld	s6,16(sp)
    80002612:	6ba2                	ld	s7,8(sp)
    80002614:	6161                	addi	sp,sp,80
    80002616:	8082                	ret

0000000080002618 <swtch>:
    80002618:	00153023          	sd	ra,0(a0)
    8000261c:	00253423          	sd	sp,8(a0)
    80002620:	e900                	sd	s0,16(a0)
    80002622:	ed04                	sd	s1,24(a0)
    80002624:	03253023          	sd	s2,32(a0)
    80002628:	03353423          	sd	s3,40(a0)
    8000262c:	03453823          	sd	s4,48(a0)
    80002630:	03553c23          	sd	s5,56(a0)
    80002634:	05653023          	sd	s6,64(a0)
    80002638:	05753423          	sd	s7,72(a0)
    8000263c:	05853823          	sd	s8,80(a0)
    80002640:	05953c23          	sd	s9,88(a0)
    80002644:	07a53023          	sd	s10,96(a0)
    80002648:	07b53423          	sd	s11,104(a0)
    8000264c:	0005b083          	ld	ra,0(a1)
    80002650:	0085b103          	ld	sp,8(a1)
    80002654:	6980                	ld	s0,16(a1)
    80002656:	6d84                	ld	s1,24(a1)
    80002658:	0205b903          	ld	s2,32(a1)
    8000265c:	0285b983          	ld	s3,40(a1)
    80002660:	0305ba03          	ld	s4,48(a1)
    80002664:	0385ba83          	ld	s5,56(a1)
    80002668:	0405bb03          	ld	s6,64(a1)
    8000266c:	0485bb83          	ld	s7,72(a1)
    80002670:	0505bc03          	ld	s8,80(a1)
    80002674:	0585bc83          	ld	s9,88(a1)
    80002678:	0605bd03          	ld	s10,96(a1)
    8000267c:	0685bd83          	ld	s11,104(a1)
    80002680:	8082                	ret

0000000080002682 <trapinit>:
extern void decrement_page_ref_count(void *pa); /* kalloc.c */
extern int get_page_ref_count(void *pa); /* kalloc.c */

void
trapinit(void)
{
    80002682:	1141                	addi	sp,sp,-16
    80002684:	e406                	sd	ra,8(sp)
    80002686:	e022                	sd	s0,0(sp)
    80002688:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000268a:	00006597          	auipc	a1,0x6
    8000268e:	d1658593          	addi	a1,a1,-746 # 800083a0 <etext+0x3a0>
    80002692:	00038517          	auipc	a0,0x38
    80002696:	da650513          	addi	a0,a0,-602 # 8003a438 <tickslock>
    8000269a:	eb6fe0ef          	jal	80000d50 <initlock>
}
    8000269e:	60a2                	ld	ra,8(sp)
    800026a0:	6402                	ld	s0,0(sp)
    800026a2:	0141                	addi	sp,sp,16
    800026a4:	8082                	ret

00000000800026a6 <trapinithart>:

/* set up to take exceptions and traps while in the kernel. */
void
trapinithart(void)
{
    800026a6:	1141                	addi	sp,sp,-16
    800026a8:	e422                	sd	s0,8(sp)
    800026aa:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    800026ac:	00003797          	auipc	a5,0x3
    800026b0:	f9478793          	addi	a5,a5,-108 # 80005640 <kernelvec>
    800026b4:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800026b8:	6422                	ld	s0,8(sp)
    800026ba:	0141                	addi	sp,sp,16
    800026bc:	8082                	ret

00000000800026be <pagefaulttrap>:
int pagefaulttrap(struct proc *p, uint64 va) {
  pte_t *pte;
  uint64 pa;
  char *mem;

  if(va >= p->sz)
    800026be:	653c                	ld	a5,72(a0)
    800026c0:	08f5fa63          	bgeu	a1,a5,80002754 <pagefaulttrap+0x96>
int pagefaulttrap(struct proc *p, uint64 va) {
    800026c4:	7179                	addi	sp,sp,-48
    800026c6:	f406                	sd	ra,40(sp)
    800026c8:	f022                	sd	s0,32(sp)
    800026ca:	e84a                	sd	s2,16(sp)
    800026cc:	1800                	addi	s0,sp,48
    return -1;

  pte = walk(p->pagetable, va, 0);
    800026ce:	4601                	li	a2,0
    800026d0:	6928                	ld	a0,80(a0)
    800026d2:	a47fe0ef          	jal	80001118 <walk>
    800026d6:	892a                	mv	s2,a0
  if(pte == 0 || !(*pte & PTE_V))
    800026d8:	c141                	beqz	a0,80002758 <pagefaulttrap+0x9a>
    800026da:	610c                	ld	a1,0(a0)
    return -1;

  if(!(*pte & PTE_COW))
    800026dc:	0215f713          	andi	a4,a1,33
    800026e0:	02100793          	li	a5,33
    800026e4:	06f71c63          	bne	a4,a5,8000275c <pagefaulttrap+0x9e>
    800026e8:	ec26                	sd	s1,24(sp)
    return -1;

  pa = PTE2PA(*pte);
    800026ea:	81a9                	srli	a1,a1,0xa
    800026ec:	00c59493          	slli	s1,a1,0xc

  if(get_page_ref_count((void*)pa) > 1) {
    800026f0:	8526                	mv	a0,s1
    800026f2:	b9afe0ef          	jal	80000a8c <get_page_ref_count>
    800026f6:	4785                	li	a5,1
    800026f8:	02a7c363          	blt	a5,a0,8000271e <pagefaulttrap+0x60>
    *pte = PA2PTE((uint64)mem) | flags;

    decrement_page_ref_count((void*)pa);
  } else {
    *pte |= PTE_W;
    *pte &= ~PTE_COW;
    800026fc:	00093783          	ld	a5,0(s2)
    80002700:	fdf7f793          	andi	a5,a5,-33
    80002704:	0047e793          	ori	a5,a5,4
    80002708:	00f93023          	sd	a5,0(s2)
  asm volatile("sfence.vma zero, zero");
    8000270c:	12000073          	sfence.vma
  }

  sfence_vma();
  return 0;
    80002710:	4501                	li	a0,0
    80002712:	64e2                	ld	s1,24(sp)
}
    80002714:	70a2                	ld	ra,40(sp)
    80002716:	7402                	ld	s0,32(sp)
    80002718:	6942                	ld	s2,16(sp)
    8000271a:	6145                	addi	sp,sp,48
    8000271c:	8082                	ret
    8000271e:	e44e                	sd	s3,8(sp)
    if((mem = kalloc()) == 0)
    80002720:	d82fe0ef          	jal	80000ca2 <kalloc>
    80002724:	89aa                	mv	s3,a0
    80002726:	cd0d                	beqz	a0,80002760 <pagefaulttrap+0xa2>
    memmove(mem, (void*)pa, PGSIZE);
    80002728:	6605                	lui	a2,0x1
    8000272a:	85a6                	mv	a1,s1
    8000272c:	fd4fe0ef          	jal	80000f00 <memmove>
    uint flags = (PTE_FLAGS(*pte) | PTE_W) & ~PTE_COW;
    80002730:	00093783          	ld	a5,0(s2)
    80002734:	3db7f793          	andi	a5,a5,987
    *pte = PA2PTE((uint64)mem) | flags;
    80002738:	0047e793          	ori	a5,a5,4
    8000273c:	00c9d993          	srli	s3,s3,0xc
    80002740:	09aa                	slli	s3,s3,0xa
    80002742:	0137e7b3          	or	a5,a5,s3
    80002746:	00f93023          	sd	a5,0(s2)
    decrement_page_ref_count((void*)pa);
    8000274a:	8526                	mv	a0,s1
    8000274c:	cd6fe0ef          	jal	80000c22 <decrement_page_ref_count>
    80002750:	69a2                	ld	s3,8(sp)
    80002752:	bf6d                	j	8000270c <pagefaulttrap+0x4e>
    return -1;
    80002754:	557d                	li	a0,-1
}
    80002756:	8082                	ret
    return -1;
    80002758:	557d                	li	a0,-1
    8000275a:	bf6d                	j	80002714 <pagefaulttrap+0x56>
    return -1;
    8000275c:	557d                	li	a0,-1
    8000275e:	bf5d                	j	80002714 <pagefaulttrap+0x56>
      return -1;
    80002760:	557d                	li	a0,-1
    80002762:	64e2                	ld	s1,24(sp)
    80002764:	69a2                	ld	s3,8(sp)
    80002766:	b77d                	j	80002714 <pagefaulttrap+0x56>

0000000080002768 <usertrapret>:
/* */
/* return to user space */
/* */
void
usertrapret(void)
{
    80002768:	1141                	addi	sp,sp,-16
    8000276a:	e406                	sd	ra,8(sp)
    8000276c:	e022                	sd	s0,0(sp)
    8000276e:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002770:	c1cff0ef          	jal	80001b8c <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002774:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002778:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000277a:	10079073          	csrw	sstatus,a5
  /* kerneltrap() to usertrap(), so turn off interrupts until */
  /* we're back in user space, where usertrap() is correct. */
  intr_off();

  /* send syscalls, interrupts, and exceptions to uservec in trampoline.S */
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000277e:	00005697          	auipc	a3,0x5
    80002782:	88268693          	addi	a3,a3,-1918 # 80007000 <_trampoline>
    80002786:	00005717          	auipc	a4,0x5
    8000278a:	87a70713          	addi	a4,a4,-1926 # 80007000 <_trampoline>
    8000278e:	8f15                	sub	a4,a4,a3
    80002790:	040007b7          	lui	a5,0x4000
    80002794:	17fd                	addi	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    80002796:	07b2                	slli	a5,a5,0xc
    80002798:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000279a:	10571073          	csrw	stvec,a4
  w_stvec(trampoline_uservec);

  /* set up trapframe values that uservec will need when */
  /* the process next traps into the kernel. */
  p->trapframe->kernel_satp = r_satp();         /* kernel page table */
    8000279e:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800027a0:	18002673          	csrr	a2,satp
    800027a4:	e310                	sd	a2,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; /* process's kernel stack */
    800027a6:	6d30                	ld	a2,88(a0)
    800027a8:	6138                	ld	a4,64(a0)
    800027aa:	6585                	lui	a1,0x1
    800027ac:	972e                	add	a4,a4,a1
    800027ae:	e618                	sd	a4,8(a2)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800027b0:	6d38                	ld	a4,88(a0)
    800027b2:	00000617          	auipc	a2,0x0
    800027b6:	11060613          	addi	a2,a2,272 # 800028c2 <usertrap>
    800027ba:	eb10                	sd	a2,16(a4)
  p->trapframe->kernel_hartid = r_tp();         /* hartid for cpuid() */
    800027bc:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    800027be:	8612                	mv	a2,tp
    800027c0:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800027c2:	10002773          	csrr	a4,sstatus
  /* set up the registers that trampoline.S's sret will use */
  /* to get to user space. */
  
  /* set S Previous Privilege mode to User. */
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; /* clear SPP to 0 for user mode */
    800027c6:	eff77713          	andi	a4,a4,-257
  x |= SSTATUS_SPIE; /* enable interrupts in user mode */
    800027ca:	02076713          	ori	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800027ce:	10071073          	csrw	sstatus,a4
  w_sstatus(x);

  /* set S Exception Program Counter to the saved user pc. */
  w_sepc(p->trapframe->epc);
    800027d2:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    800027d4:	6f18                	ld	a4,24(a4)
    800027d6:	14171073          	csrw	sepc,a4

  /* tell trampoline.S the user page table to switch to. */
  uint64 satp = MAKE_SATP(p->pagetable);
    800027da:	6928                	ld	a0,80(a0)
    800027dc:	8131                	srli	a0,a0,0xc

  /* jump to userret in trampoline.S at the top of memory, which  */
  /* switches to the user page table, restores user registers, */
  /* and switches to user mode with sret. */
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    800027de:	00005717          	auipc	a4,0x5
    800027e2:	8be70713          	addi	a4,a4,-1858 # 8000709c <userret>
    800027e6:	8f15                	sub	a4,a4,a3
    800027e8:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800027ea:	577d                	li	a4,-1
    800027ec:	177e                	slli	a4,a4,0x3f
    800027ee:	8d59                	or	a0,a0,a4
    800027f0:	9782                	jalr	a5
}
    800027f2:	60a2                	ld	ra,8(sp)
    800027f4:	6402                	ld	s0,0(sp)
    800027f6:	0141                	addi	sp,sp,16
    800027f8:	8082                	ret

00000000800027fa <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800027fa:	1101                	addi	sp,sp,-32
    800027fc:	ec06                	sd	ra,24(sp)
    800027fe:	e822                	sd	s0,16(sp)
    80002800:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    80002802:	b5eff0ef          	jal	80001b60 <cpuid>
    80002806:	cd11                	beqz	a0,80002822 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    80002808:	c01027f3          	rdtime	a5
  }

  /* ask for the next timer interrupt. this also clears */
  /* the interrupt request. 1000000 is about a tenth */
  /* of a second. */
  w_stimecmp(r_time() + 1000000);
    8000280c:	000f4737          	lui	a4,0xf4
    80002810:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002814:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80002816:	14d79073          	csrw	stimecmp,a5
}
    8000281a:	60e2                	ld	ra,24(sp)
    8000281c:	6442                	ld	s0,16(sp)
    8000281e:	6105                	addi	sp,sp,32
    80002820:	8082                	ret
    80002822:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80002824:	00038497          	auipc	s1,0x38
    80002828:	c1448493          	addi	s1,s1,-1004 # 8003a438 <tickslock>
    8000282c:	8526                	mv	a0,s1
    8000282e:	da2fe0ef          	jal	80000dd0 <acquire>
    ticks++;
    80002832:	0000a517          	auipc	a0,0xa
    80002836:	89650513          	addi	a0,a0,-1898 # 8000c0c8 <ticks>
    8000283a:	411c                	lw	a5,0(a0)
    8000283c:	2785                	addiw	a5,a5,1
    8000283e:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80002840:	98bff0ef          	jal	800021ca <wakeup>
    release(&tickslock);
    80002844:	8526                	mv	a0,s1
    80002846:	e22fe0ef          	jal	80000e68 <release>
    8000284a:	64a2                	ld	s1,8(sp)
    8000284c:	bf75                	j	80002808 <clockintr+0xe>

000000008000284e <devintr>:
/* returns 2 if timer interrupt, */
/* 1 if other device, */
/* 0 if not recognized. */
int
devintr()
{
    8000284e:	1101                	addi	sp,sp,-32
    80002850:	ec06                	sd	ra,24(sp)
    80002852:	e822                	sd	s0,16(sp)
    80002854:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002856:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    8000285a:	57fd                	li	a5,-1
    8000285c:	17fe                	slli	a5,a5,0x3f
    8000285e:	07a5                	addi	a5,a5,9
    80002860:	00f70c63          	beq	a4,a5,80002878 <devintr+0x2a>
    /* now allowed to interrupt again. */
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80002864:	57fd                	li	a5,-1
    80002866:	17fe                	slli	a5,a5,0x3f
    80002868:	0795                	addi	a5,a5,5
    /* timer interrupt. */
    clockintr();
    return 2;
  } else {
    return 0;
    8000286a:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    8000286c:	04f70763          	beq	a4,a5,800028ba <devintr+0x6c>
  }
}
    80002870:	60e2                	ld	ra,24(sp)
    80002872:	6442                	ld	s0,16(sp)
    80002874:	6105                	addi	sp,sp,32
    80002876:	8082                	ret
    80002878:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000287a:	673020ef          	jal	800056ec <plic_claim>
    8000287e:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002880:	47a9                	li	a5,10
    80002882:	00f50963          	beq	a0,a5,80002894 <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    80002886:	4785                	li	a5,1
    80002888:	00f50963          	beq	a0,a5,8000289a <devintr+0x4c>
    return 1;
    8000288c:	4505                	li	a0,1
    } else if(irq){
    8000288e:	e889                	bnez	s1,800028a0 <devintr+0x52>
    80002890:	64a2                	ld	s1,8(sp)
    80002892:	bff9                	j	80002870 <devintr+0x22>
      uartintr();
    80002894:	972fe0ef          	jal	80000a06 <uartintr>
    if(irq)
    80002898:	a819                	j	800028ae <devintr+0x60>
      virtio_disk_intr();
    8000289a:	318030ef          	jal	80005bb2 <virtio_disk_intr>
    if(irq)
    8000289e:	a801                	j	800028ae <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    800028a0:	85a6                	mv	a1,s1
    800028a2:	00006517          	auipc	a0,0x6
    800028a6:	b0650513          	addi	a0,a0,-1274 # 800083a8 <etext+0x3a8>
    800028aa:	c19fd0ef          	jal	800004c2 <printf>
      plic_complete(irq);
    800028ae:	8526                	mv	a0,s1
    800028b0:	65d020ef          	jal	8000570c <plic_complete>
    return 1;
    800028b4:	4505                	li	a0,1
    800028b6:	64a2                	ld	s1,8(sp)
    800028b8:	bf65                	j	80002870 <devintr+0x22>
    clockintr();
    800028ba:	f41ff0ef          	jal	800027fa <clockintr>
    return 2;
    800028be:	4509                	li	a0,2
    800028c0:	bf45                	j	80002870 <devintr+0x22>

00000000800028c2 <usertrap>:
{
    800028c2:	1101                	addi	sp,sp,-32
    800028c4:	ec06                	sd	ra,24(sp)
    800028c6:	e822                	sd	s0,16(sp)
    800028c8:	e426                	sd	s1,8(sp)
    800028ca:	e04a                	sd	s2,0(sp)
    800028cc:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028ce:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    800028d2:	1007f793          	andi	a5,a5,256
    800028d6:	ebb9                	bnez	a5,8000292c <usertrap+0x6a>
  asm volatile("csrw stvec, %0" : : "r" (x));
    800028d8:	00003797          	auipc	a5,0x3
    800028dc:	d6878793          	addi	a5,a5,-664 # 80005640 <kernelvec>
    800028e0:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800028e4:	aa8ff0ef          	jal	80001b8c <myproc>
    800028e8:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800028ea:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800028ec:	14102773          	csrr	a4,sepc
    800028f0:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800028f2:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800028f6:	47a1                	li	a5,8
    800028f8:	04f70063          	beq	a4,a5,80002938 <usertrap+0x76>
  } else if((which_dev = devintr()) != 0){
    800028fc:	f53ff0ef          	jal	8000284e <devintr>
    80002900:	892a                	mv	s2,a0
    80002902:	e14d                	bnez	a0,800029a4 <usertrap+0xe2>
    80002904:	14202773          	csrr	a4,scause
  } else if (r_scause() == 13 || r_scause() == 15){
    80002908:	47b5                	li	a5,13
    8000290a:	00f70763          	beq	a4,a5,80002918 <usertrap+0x56>
    8000290e:	14202773          	csrr	a4,scause
    80002912:	47bd                	li	a5,15
    80002914:	06f71163          	bne	a4,a5,80002976 <usertrap+0xb4>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002918:	143025f3          	csrr	a1,stval
    if(pagefaulttrap(p, va) < 0) {
    8000291c:	8526                	mv	a0,s1
    8000291e:	da1ff0ef          	jal	800026be <pagefaulttrap>
    80002922:	02055a63          	bgez	a0,80002956 <usertrap+0x94>
      p->killed = 1;
    80002926:	4785                	li	a5,1
    80002928:	d49c                	sw	a5,40(s1)
    8000292a:	a035                	j	80002956 <usertrap+0x94>
    panic("usertrap: not from user mode");
    8000292c:	00006517          	auipc	a0,0x6
    80002930:	a9c50513          	addi	a0,a0,-1380 # 800083c8 <etext+0x3c8>
    80002934:	e61fd0ef          	jal	80000794 <panic>
    if(killed(p))
    80002938:	a85ff0ef          	jal	800023bc <killed>
    8000293c:	e90d                	bnez	a0,8000296e <usertrap+0xac>
    p->trapframe->epc += 4;
    8000293e:	6cb8                	ld	a4,88(s1)
    80002940:	6f1c                	ld	a5,24(a4)
    80002942:	0791                	addi	a5,a5,4
    80002944:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002946:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000294a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000294e:	10079073          	csrw	sstatus,a5
    syscall();
    80002952:	254000ef          	jal	80002ba6 <syscall>
  if(killed(p))
    80002956:	8526                	mv	a0,s1
    80002958:	a65ff0ef          	jal	800023bc <killed>
    8000295c:	e929                	bnez	a0,800029ae <usertrap+0xec>
  usertrapret();
    8000295e:	e0bff0ef          	jal	80002768 <usertrapret>
}
    80002962:	60e2                	ld	ra,24(sp)
    80002964:	6442                	ld	s0,16(sp)
    80002966:	64a2                	ld	s1,8(sp)
    80002968:	6902                	ld	s2,0(sp)
    8000296a:	6105                	addi	sp,sp,32
    8000296c:	8082                	ret
      exit(-1);
    8000296e:	557d                	li	a0,-1
    80002970:	921ff0ef          	jal	80002290 <exit>
    80002974:	b7e9                	j	8000293e <usertrap+0x7c>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002976:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    8000297a:	5890                	lw	a2,48(s1)
    8000297c:	00006517          	auipc	a0,0x6
    80002980:	a6c50513          	addi	a0,a0,-1428 # 800083e8 <etext+0x3e8>
    80002984:	b3ffd0ef          	jal	800004c2 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002988:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000298c:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002990:	00006517          	auipc	a0,0x6
    80002994:	a8850513          	addi	a0,a0,-1400 # 80008418 <etext+0x418>
    80002998:	b2bfd0ef          	jal	800004c2 <printf>
    setkilled(p);
    8000299c:	8526                	mv	a0,s1
    8000299e:	9fbff0ef          	jal	80002398 <setkilled>
    800029a2:	bf55                	j	80002956 <usertrap+0x94>
  if(killed(p))
    800029a4:	8526                	mv	a0,s1
    800029a6:	a17ff0ef          	jal	800023bc <killed>
    800029aa:	c511                	beqz	a0,800029b6 <usertrap+0xf4>
    800029ac:	a011                	j	800029b0 <usertrap+0xee>
    800029ae:	4901                	li	s2,0
    exit(-1);
    800029b0:	557d                	li	a0,-1
    800029b2:	8dfff0ef          	jal	80002290 <exit>
  if(which_dev == 2)
    800029b6:	4789                	li	a5,2
    800029b8:	faf913e3          	bne	s2,a5,8000295e <usertrap+0x9c>
    yield();
    800029bc:	f96ff0ef          	jal	80002152 <yield>
    800029c0:	bf79                	j	8000295e <usertrap+0x9c>

00000000800029c2 <kerneltrap>:
{
    800029c2:	7179                	addi	sp,sp,-48
    800029c4:	f406                	sd	ra,40(sp)
    800029c6:	f022                	sd	s0,32(sp)
    800029c8:	ec26                	sd	s1,24(sp)
    800029ca:	e84a                	sd	s2,16(sp)
    800029cc:	e44e                	sd	s3,8(sp)
    800029ce:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800029d0:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029d4:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    800029d8:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    800029dc:	1004f793          	andi	a5,s1,256
    800029e0:	c795                	beqz	a5,80002a0c <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029e2:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029e6:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    800029e8:	eb85                	bnez	a5,80002a18 <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    800029ea:	e65ff0ef          	jal	8000284e <devintr>
    800029ee:	c91d                	beqz	a0,80002a24 <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0)
    800029f0:	4789                	li	a5,2
    800029f2:	04f50a63          	beq	a0,a5,80002a46 <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    800029f6:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800029fa:	10049073          	csrw	sstatus,s1
}
    800029fe:	70a2                	ld	ra,40(sp)
    80002a00:	7402                	ld	s0,32(sp)
    80002a02:	64e2                	ld	s1,24(sp)
    80002a04:	6942                	ld	s2,16(sp)
    80002a06:	69a2                	ld	s3,8(sp)
    80002a08:	6145                	addi	sp,sp,48
    80002a0a:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002a0c:	00006517          	auipc	a0,0x6
    80002a10:	a3450513          	addi	a0,a0,-1484 # 80008440 <etext+0x440>
    80002a14:	d81fd0ef          	jal	80000794 <panic>
    panic("kerneltrap: interrupts enabled");
    80002a18:	00006517          	auipc	a0,0x6
    80002a1c:	a5050513          	addi	a0,a0,-1456 # 80008468 <etext+0x468>
    80002a20:	d75fd0ef          	jal	80000794 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002a24:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002a28:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    80002a2c:	85ce                	mv	a1,s3
    80002a2e:	00006517          	auipc	a0,0x6
    80002a32:	a5a50513          	addi	a0,a0,-1446 # 80008488 <etext+0x488>
    80002a36:	a8dfd0ef          	jal	800004c2 <printf>
    panic("kerneltrap");
    80002a3a:	00006517          	auipc	a0,0x6
    80002a3e:	a7650513          	addi	a0,a0,-1418 # 800084b0 <etext+0x4b0>
    80002a42:	d53fd0ef          	jal	80000794 <panic>
  if(which_dev == 2 && myproc() != 0)
    80002a46:	946ff0ef          	jal	80001b8c <myproc>
    80002a4a:	d555                	beqz	a0,800029f6 <kerneltrap+0x34>
    yield();
    80002a4c:	f06ff0ef          	jal	80002152 <yield>
    80002a50:	b75d                	j	800029f6 <kerneltrap+0x34>

0000000080002a52 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a52:	1101                	addi	sp,sp,-32
    80002a54:	ec06                	sd	ra,24(sp)
    80002a56:	e822                	sd	s0,16(sp)
    80002a58:	e426                	sd	s1,8(sp)
    80002a5a:	1000                	addi	s0,sp,32
    80002a5c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a5e:	92eff0ef          	jal	80001b8c <myproc>
  switch (n) {
    80002a62:	4795                	li	a5,5
    80002a64:	0497e163          	bltu	a5,s1,80002aa6 <argraw+0x54>
    80002a68:	048a                	slli	s1,s1,0x2
    80002a6a:	00006717          	auipc	a4,0x6
    80002a6e:	50e70713          	addi	a4,a4,1294 # 80008f78 <states.0+0x30>
    80002a72:	94ba                	add	s1,s1,a4
    80002a74:	409c                	lw	a5,0(s1)
    80002a76:	97ba                	add	a5,a5,a4
    80002a78:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a7a:	6d3c                	ld	a5,88(a0)
    80002a7c:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a7e:	60e2                	ld	ra,24(sp)
    80002a80:	6442                	ld	s0,16(sp)
    80002a82:	64a2                	ld	s1,8(sp)
    80002a84:	6105                	addi	sp,sp,32
    80002a86:	8082                	ret
    return p->trapframe->a1;
    80002a88:	6d3c                	ld	a5,88(a0)
    80002a8a:	7fa8                	ld	a0,120(a5)
    80002a8c:	bfcd                	j	80002a7e <argraw+0x2c>
    return p->trapframe->a2;
    80002a8e:	6d3c                	ld	a5,88(a0)
    80002a90:	63c8                	ld	a0,128(a5)
    80002a92:	b7f5                	j	80002a7e <argraw+0x2c>
    return p->trapframe->a3;
    80002a94:	6d3c                	ld	a5,88(a0)
    80002a96:	67c8                	ld	a0,136(a5)
    80002a98:	b7dd                	j	80002a7e <argraw+0x2c>
    return p->trapframe->a4;
    80002a9a:	6d3c                	ld	a5,88(a0)
    80002a9c:	6bc8                	ld	a0,144(a5)
    80002a9e:	b7c5                	j	80002a7e <argraw+0x2c>
    return p->trapframe->a5;
    80002aa0:	6d3c                	ld	a5,88(a0)
    80002aa2:	6fc8                	ld	a0,152(a5)
    80002aa4:	bfe9                	j	80002a7e <argraw+0x2c>
  panic("argraw");
    80002aa6:	00006517          	auipc	a0,0x6
    80002aaa:	a1a50513          	addi	a0,a0,-1510 # 800084c0 <etext+0x4c0>
    80002aae:	ce7fd0ef          	jal	80000794 <panic>

0000000080002ab2 <fetchaddr>:
{
    80002ab2:	1101                	addi	sp,sp,-32
    80002ab4:	ec06                	sd	ra,24(sp)
    80002ab6:	e822                	sd	s0,16(sp)
    80002ab8:	e426                	sd	s1,8(sp)
    80002aba:	e04a                	sd	s2,0(sp)
    80002abc:	1000                	addi	s0,sp,32
    80002abe:	84aa                	mv	s1,a0
    80002ac0:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002ac2:	8caff0ef          	jal	80001b8c <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) /* both tests needed, in case of overflow */
    80002ac6:	653c                	ld	a5,72(a0)
    80002ac8:	02f4f663          	bgeu	s1,a5,80002af4 <fetchaddr+0x42>
    80002acc:	00848713          	addi	a4,s1,8
    80002ad0:	02e7e463          	bltu	a5,a4,80002af8 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002ad4:	46a1                	li	a3,8
    80002ad6:	8626                	mv	a2,s1
    80002ad8:	85ca                	mv	a1,s2
    80002ada:	6928                	ld	a0,80(a0)
    80002adc:	d23fe0ef          	jal	800017fe <copyin>
    80002ae0:	00a03533          	snez	a0,a0
    80002ae4:	40a00533          	neg	a0,a0
}
    80002ae8:	60e2                	ld	ra,24(sp)
    80002aea:	6442                	ld	s0,16(sp)
    80002aec:	64a2                	ld	s1,8(sp)
    80002aee:	6902                	ld	s2,0(sp)
    80002af0:	6105                	addi	sp,sp,32
    80002af2:	8082                	ret
    return -1;
    80002af4:	557d                	li	a0,-1
    80002af6:	bfcd                	j	80002ae8 <fetchaddr+0x36>
    80002af8:	557d                	li	a0,-1
    80002afa:	b7fd                	j	80002ae8 <fetchaddr+0x36>

0000000080002afc <fetchstr>:
{
    80002afc:	7179                	addi	sp,sp,-48
    80002afe:	f406                	sd	ra,40(sp)
    80002b00:	f022                	sd	s0,32(sp)
    80002b02:	ec26                	sd	s1,24(sp)
    80002b04:	e84a                	sd	s2,16(sp)
    80002b06:	e44e                	sd	s3,8(sp)
    80002b08:	1800                	addi	s0,sp,48
    80002b0a:	892a                	mv	s2,a0
    80002b0c:	84ae                	mv	s1,a1
    80002b0e:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002b10:	87cff0ef          	jal	80001b8c <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002b14:	86ce                	mv	a3,s3
    80002b16:	864a                	mv	a2,s2
    80002b18:	85a6                	mv	a1,s1
    80002b1a:	6928                	ld	a0,80(a0)
    80002b1c:	d69fe0ef          	jal	80001884 <copyinstr>
    80002b20:	00054c63          	bltz	a0,80002b38 <fetchstr+0x3c>
  return strlen(buf);
    80002b24:	8526                	mv	a0,s1
    80002b26:	ceefe0ef          	jal	80001014 <strlen>
}
    80002b2a:	70a2                	ld	ra,40(sp)
    80002b2c:	7402                	ld	s0,32(sp)
    80002b2e:	64e2                	ld	s1,24(sp)
    80002b30:	6942                	ld	s2,16(sp)
    80002b32:	69a2                	ld	s3,8(sp)
    80002b34:	6145                	addi	sp,sp,48
    80002b36:	8082                	ret
    return -1;
    80002b38:	557d                	li	a0,-1
    80002b3a:	bfc5                	j	80002b2a <fetchstr+0x2e>

0000000080002b3c <argint>:

/* Fetch the nth 32-bit system call argument. */
int argint(int n, int *ip)
{
    80002b3c:	1101                	addi	sp,sp,-32
    80002b3e:	ec06                	sd	ra,24(sp)
    80002b40:	e822                	sd	s0,16(sp)
    80002b42:	e426                	sd	s1,8(sp)
    80002b44:	1000                	addi	s0,sp,32
    80002b46:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b48:	f0bff0ef          	jal	80002a52 <argraw>
    80002b4c:	c088                	sw	a0,0(s1)
  return 0;
}
    80002b4e:	4501                	li	a0,0
    80002b50:	60e2                	ld	ra,24(sp)
    80002b52:	6442                	ld	s0,16(sp)
    80002b54:	64a2                	ld	s1,8(sp)
    80002b56:	6105                	addi	sp,sp,32
    80002b58:	8082                	ret

0000000080002b5a <argaddr>:
/* Retrieve an argument as a pointer. */
/* Doesn't check for legality, since */
/* copyin/copyout will do that. */
void
argaddr(int n, uint64 *ip)
{
    80002b5a:	1101                	addi	sp,sp,-32
    80002b5c:	ec06                	sd	ra,24(sp)
    80002b5e:	e822                	sd	s0,16(sp)
    80002b60:	e426                	sd	s1,8(sp)
    80002b62:	1000                	addi	s0,sp,32
    80002b64:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b66:	eedff0ef          	jal	80002a52 <argraw>
    80002b6a:	e088                	sd	a0,0(s1)
}
    80002b6c:	60e2                	ld	ra,24(sp)
    80002b6e:	6442                	ld	s0,16(sp)
    80002b70:	64a2                	ld	s1,8(sp)
    80002b72:	6105                	addi	sp,sp,32
    80002b74:	8082                	ret

0000000080002b76 <argstr>:
/* Fetch the nth word-sized system call argument as a null-terminated string. */
/* Copies into buf, at most max. */
/* Returns string length if OK (including nul), -1 if error. */
int
argstr(int n, char *buf, int max)
{
    80002b76:	7179                	addi	sp,sp,-48
    80002b78:	f406                	sd	ra,40(sp)
    80002b7a:	f022                	sd	s0,32(sp)
    80002b7c:	ec26                	sd	s1,24(sp)
    80002b7e:	e84a                	sd	s2,16(sp)
    80002b80:	1800                	addi	s0,sp,48
    80002b82:	84ae                	mv	s1,a1
    80002b84:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002b86:	fd840593          	addi	a1,s0,-40
    80002b8a:	fd1ff0ef          	jal	80002b5a <argaddr>
  return fetchstr(addr, buf, max);
    80002b8e:	864a                	mv	a2,s2
    80002b90:	85a6                	mv	a1,s1
    80002b92:	fd843503          	ld	a0,-40(s0)
    80002b96:	f67ff0ef          	jal	80002afc <fetchstr>
}
    80002b9a:	70a2                	ld	ra,40(sp)
    80002b9c:	7402                	ld	s0,32(sp)
    80002b9e:	64e2                	ld	s1,24(sp)
    80002ba0:	6942                	ld	s2,16(sp)
    80002ba2:	6145                	addi	sp,sp,48
    80002ba4:	8082                	ret

0000000080002ba6 <syscall>:
};


void
syscall(void)
{
    80002ba6:	7179                	addi	sp,sp,-48
    80002ba8:	f406                	sd	ra,40(sp)
    80002baa:	f022                	sd	s0,32(sp)
    80002bac:	ec26                	sd	s1,24(sp)
    80002bae:	e84a                	sd	s2,16(sp)
    80002bb0:	e44e                	sd	s3,8(sp)
    80002bb2:	1800                	addi	s0,sp,48
  int num;
  struct proc *p = myproc();
    80002bb4:	fd9fe0ef          	jal	80001b8c <myproc>
    80002bb8:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002bba:	05853903          	ld	s2,88(a0)
    80002bbe:	0a893783          	ld	a5,168(s2)
    80002bc2:	0007899b          	sext.w	s3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002bc6:	37fd                	addiw	a5,a5,-1
    80002bc8:	4765                	li	a4,25
    80002bca:	04f76463          	bltu	a4,a5,80002c12 <syscall+0x6c>
    80002bce:	00399713          	slli	a4,s3,0x3
    80002bd2:	00006797          	auipc	a5,0x6
    80002bd6:	3be78793          	addi	a5,a5,958 # 80008f90 <syscalls>
    80002bda:	97ba                	add	a5,a5,a4
    80002bdc:	639c                	ld	a5,0(a5)
    80002bde:	cb95                	beqz	a5,80002c12 <syscall+0x6c>
    /* Use num to lookup the system call function for num, call it, */
    /* and store its return value in p->trapframe->a0 */
    p->trapframe->a0 = syscalls[num]();
    80002be0:	9782                	jalr	a5
    80002be2:	06a93823          	sd	a0,112(s2)

    /* Check if the trace mask for the system call is set */
    if(p->trace_mask & (1 << num)){
    80002be6:	58dc                	lw	a5,52(s1)
    80002be8:	4137d7bb          	sraw	a5,a5,s3
    80002bec:	8b85                	andi	a5,a5,1
    80002bee:	cf9d                	beqz	a5,80002c2c <syscall+0x86>
	    printf("%d: syscall %s -> %ld\n", p->pid, syscallNames[num], \
    80002bf0:	6cb8                	ld	a4,88(s1)
    80002bf2:	098e                	slli	s3,s3,0x3
    80002bf4:	00006797          	auipc	a5,0x6
    80002bf8:	39c78793          	addi	a5,a5,924 # 80008f90 <syscalls>
    80002bfc:	97ce                	add	a5,a5,s3
    80002bfe:	7b34                	ld	a3,112(a4)
    80002c00:	6ff0                	ld	a2,216(a5)
    80002c02:	588c                	lw	a1,48(s1)
    80002c04:	00006517          	auipc	a0,0x6
    80002c08:	8c450513          	addi	a0,a0,-1852 # 800084c8 <etext+0x4c8>
    80002c0c:	8b7fd0ef          	jal	800004c2 <printf>
    80002c10:	a831                	j	80002c2c <syscall+0x86>
			    p->trapframe->a0);
    }
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002c12:	86ce                	mv	a3,s3
    80002c14:	15848613          	addi	a2,s1,344
    80002c18:	588c                	lw	a1,48(s1)
    80002c1a:	00006517          	auipc	a0,0x6
    80002c1e:	8c650513          	addi	a0,a0,-1850 # 800084e0 <etext+0x4e0>
    80002c22:	8a1fd0ef          	jal	800004c2 <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002c26:	6cbc                	ld	a5,88(s1)
    80002c28:	577d                	li	a4,-1
    80002c2a:	fbb8                	sd	a4,112(a5)
  }
}
    80002c2c:	70a2                	ld	ra,40(sp)
    80002c2e:	7402                	ld	s0,32(sp)
    80002c30:	64e2                	ld	s1,24(sp)
    80002c32:	6942                	ld	s2,16(sp)
    80002c34:	69a2                	ld	s3,8(sp)
    80002c36:	6145                	addi	sp,sp,48
    80002c38:	8082                	ret

0000000080002c3a <sys_exit>:
#include "utils.h"
extern uint64 getNumFreePages(void);

uint64
sys_exit(void)
{
    80002c3a:	1101                	addi	sp,sp,-32
    80002c3c:	ec06                	sd	ra,24(sp)
    80002c3e:	e822                	sd	s0,16(sp)
    80002c40:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002c42:	fec40593          	addi	a1,s0,-20
    80002c46:	4501                	li	a0,0
    80002c48:	ef5ff0ef          	jal	80002b3c <argint>
  exit(n);
    80002c4c:	fec42503          	lw	a0,-20(s0)
    80002c50:	e40ff0ef          	jal	80002290 <exit>
  return 0;  /* not reached */
}
    80002c54:	4501                	li	a0,0
    80002c56:	60e2                	ld	ra,24(sp)
    80002c58:	6442                	ld	s0,16(sp)
    80002c5a:	6105                	addi	sp,sp,32
    80002c5c:	8082                	ret

0000000080002c5e <sys_getpid>:

uint64
sys_getpid(void)
{
    80002c5e:	1141                	addi	sp,sp,-16
    80002c60:	e406                	sd	ra,8(sp)
    80002c62:	e022                	sd	s0,0(sp)
    80002c64:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002c66:	f27fe0ef          	jal	80001b8c <myproc>
}
    80002c6a:	5908                	lw	a0,48(a0)
    80002c6c:	60a2                	ld	ra,8(sp)
    80002c6e:	6402                	ld	s0,0(sp)
    80002c70:	0141                	addi	sp,sp,16
    80002c72:	8082                	ret

0000000080002c74 <sys_fork>:

uint64
sys_fork(void)
{
    80002c74:	1141                	addi	sp,sp,-16
    80002c76:	e406                	sd	ra,8(sp)
    80002c78:	e022                	sd	s0,0(sp)
    80002c7a:	0800                	addi	s0,sp,16
  return fork();
    80002c7c:	a44ff0ef          	jal	80001ec0 <fork>
}
    80002c80:	60a2                	ld	ra,8(sp)
    80002c82:	6402                	ld	s0,0(sp)
    80002c84:	0141                	addi	sp,sp,16
    80002c86:	8082                	ret

0000000080002c88 <sys_wait>:

uint64
sys_wait(void)
{
    80002c88:	1101                	addi	sp,sp,-32
    80002c8a:	ec06                	sd	ra,24(sp)
    80002c8c:	e822                	sd	s0,16(sp)
    80002c8e:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002c90:	fe840593          	addi	a1,s0,-24
    80002c94:	4501                	li	a0,0
    80002c96:	ec5ff0ef          	jal	80002b5a <argaddr>
  return wait(p);
    80002c9a:	fe843503          	ld	a0,-24(s0)
    80002c9e:	f48ff0ef          	jal	800023e6 <wait>
}
    80002ca2:	60e2                	ld	ra,24(sp)
    80002ca4:	6442                	ld	s0,16(sp)
    80002ca6:	6105                	addi	sp,sp,32
    80002ca8:	8082                	ret

0000000080002caa <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002caa:	7179                	addi	sp,sp,-48
    80002cac:	f406                	sd	ra,40(sp)
    80002cae:	f022                	sd	s0,32(sp)
    80002cb0:	ec26                	sd	s1,24(sp)
    80002cb2:	1800                	addi	s0,sp,48
  uint64 addr;
  int n;

  argint(0, &n);
    80002cb4:	fdc40593          	addi	a1,s0,-36
    80002cb8:	4501                	li	a0,0
    80002cba:	e83ff0ef          	jal	80002b3c <argint>
  addr = myproc()->sz;
    80002cbe:	ecffe0ef          	jal	80001b8c <myproc>
    80002cc2:	6524                	ld	s1,72(a0)
  if(growproc(n) < 0)
    80002cc4:	fdc42503          	lw	a0,-36(s0)
    80002cc8:	9a8ff0ef          	jal	80001e70 <growproc>
    80002ccc:	00054863          	bltz	a0,80002cdc <sys_sbrk+0x32>
    return -1;
  return addr;
}
    80002cd0:	8526                	mv	a0,s1
    80002cd2:	70a2                	ld	ra,40(sp)
    80002cd4:	7402                	ld	s0,32(sp)
    80002cd6:	64e2                	ld	s1,24(sp)
    80002cd8:	6145                	addi	sp,sp,48
    80002cda:	8082                	ret
    return -1;
    80002cdc:	54fd                	li	s1,-1
    80002cde:	bfcd                	j	80002cd0 <sys_sbrk+0x26>

0000000080002ce0 <sys_sleep>:

uint64
sys_sleep(void)
{
    80002ce0:	7139                	addi	sp,sp,-64
    80002ce2:	fc06                	sd	ra,56(sp)
    80002ce4:	f822                	sd	s0,48(sp)
    80002ce6:	f04a                	sd	s2,32(sp)
    80002ce8:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002cea:	fcc40593          	addi	a1,s0,-52
    80002cee:	4501                	li	a0,0
    80002cf0:	e4dff0ef          	jal	80002b3c <argint>
  if(n < 0)
    80002cf4:	fcc42783          	lw	a5,-52(s0)
    80002cf8:	0607c763          	bltz	a5,80002d66 <sys_sleep+0x86>
    n = 0;
  acquire(&tickslock);
    80002cfc:	00037517          	auipc	a0,0x37
    80002d00:	73c50513          	addi	a0,a0,1852 # 8003a438 <tickslock>
    80002d04:	8ccfe0ef          	jal	80000dd0 <acquire>
  ticks0 = ticks;
    80002d08:	00009917          	auipc	s2,0x9
    80002d0c:	3c092903          	lw	s2,960(s2) # 8000c0c8 <ticks>
  while(ticks - ticks0 < n){
    80002d10:	fcc42783          	lw	a5,-52(s0)
    80002d14:	cf8d                	beqz	a5,80002d4e <sys_sleep+0x6e>
    80002d16:	f426                	sd	s1,40(sp)
    80002d18:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002d1a:	00037997          	auipc	s3,0x37
    80002d1e:	71e98993          	addi	s3,s3,1822 # 8003a438 <tickslock>
    80002d22:	00009497          	auipc	s1,0x9
    80002d26:	3a648493          	addi	s1,s1,934 # 8000c0c8 <ticks>
    if(killed(myproc())){
    80002d2a:	e63fe0ef          	jal	80001b8c <myproc>
    80002d2e:	e8eff0ef          	jal	800023bc <killed>
    80002d32:	ed0d                	bnez	a0,80002d6c <sys_sleep+0x8c>
    sleep(&ticks, &tickslock);
    80002d34:	85ce                	mv	a1,s3
    80002d36:	8526                	mv	a0,s1
    80002d38:	c46ff0ef          	jal	8000217e <sleep>
  while(ticks - ticks0 < n){
    80002d3c:	409c                	lw	a5,0(s1)
    80002d3e:	412787bb          	subw	a5,a5,s2
    80002d42:	fcc42703          	lw	a4,-52(s0)
    80002d46:	fee7e2e3          	bltu	a5,a4,80002d2a <sys_sleep+0x4a>
    80002d4a:	74a2                	ld	s1,40(sp)
    80002d4c:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002d4e:	00037517          	auipc	a0,0x37
    80002d52:	6ea50513          	addi	a0,a0,1770 # 8003a438 <tickslock>
    80002d56:	912fe0ef          	jal	80000e68 <release>
  return 0;
    80002d5a:	4501                	li	a0,0
}
    80002d5c:	70e2                	ld	ra,56(sp)
    80002d5e:	7442                	ld	s0,48(sp)
    80002d60:	7902                	ld	s2,32(sp)
    80002d62:	6121                	addi	sp,sp,64
    80002d64:	8082                	ret
    n = 0;
    80002d66:	fc042623          	sw	zero,-52(s0)
    80002d6a:	bf49                	j	80002cfc <sys_sleep+0x1c>
      release(&tickslock);
    80002d6c:	00037517          	auipc	a0,0x37
    80002d70:	6cc50513          	addi	a0,a0,1740 # 8003a438 <tickslock>
    80002d74:	8f4fe0ef          	jal	80000e68 <release>
      return -1;
    80002d78:	557d                	li	a0,-1
    80002d7a:	74a2                	ld	s1,40(sp)
    80002d7c:	69e2                	ld	s3,24(sp)
    80002d7e:	bff9                	j	80002d5c <sys_sleep+0x7c>

0000000080002d80 <sys_kill>:

uint64
sys_kill(void)
{
    80002d80:	1101                	addi	sp,sp,-32
    80002d82:	ec06                	sd	ra,24(sp)
    80002d84:	e822                	sd	s0,16(sp)
    80002d86:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002d88:	fec40593          	addi	a1,s0,-20
    80002d8c:	4501                	li	a0,0
    80002d8e:	dafff0ef          	jal	80002b3c <argint>
  return kill(pid);
    80002d92:	fec42503          	lw	a0,-20(s0)
    80002d96:	d9cff0ef          	jal	80002332 <kill>
}
    80002d9a:	60e2                	ld	ra,24(sp)
    80002d9c:	6442                	ld	s0,16(sp)
    80002d9e:	6105                	addi	sp,sp,32
    80002da0:	8082                	ret

0000000080002da2 <sys_uptime>:

/* return how many clock tick interrupts have occurred */
/* since start. */
uint64
sys_uptime(void)
{
    80002da2:	1101                	addi	sp,sp,-32
    80002da4:	ec06                	sd	ra,24(sp)
    80002da6:	e822                	sd	s0,16(sp)
    80002da8:	e426                	sd	s1,8(sp)
    80002daa:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002dac:	00037517          	auipc	a0,0x37
    80002db0:	68c50513          	addi	a0,a0,1676 # 8003a438 <tickslock>
    80002db4:	81cfe0ef          	jal	80000dd0 <acquire>
  xticks = ticks;
    80002db8:	00009497          	auipc	s1,0x9
    80002dbc:	3104a483          	lw	s1,784(s1) # 8000c0c8 <ticks>
  release(&tickslock);
    80002dc0:	00037517          	auipc	a0,0x37
    80002dc4:	67850513          	addi	a0,a0,1656 # 8003a438 <tickslock>
    80002dc8:	8a0fe0ef          	jal	80000e68 <release>
  return xticks;
}
    80002dcc:	02049513          	slli	a0,s1,0x20
    80002dd0:	9101                	srli	a0,a0,0x20
    80002dd2:	60e2                	ld	ra,24(sp)
    80002dd4:	6442                	ld	s0,16(sp)
    80002dd6:	64a2                	ld	s1,8(sp)
    80002dd8:	6105                	addi	sp,sp,32
    80002dda:	8082                	ret

0000000080002ddc <sys_trace>:

uint64 sys_trace(void){
    80002ddc:	1101                	addi	sp,sp,-32
    80002dde:	ec06                	sd	ra,24(sp)
    80002de0:	e822                	sd	s0,16(sp)
    80002de2:	1000                	addi	s0,sp,32
    int mask;
    if(argint(0, &mask) < 0){
    80002de4:	fec40593          	addi	a1,s0,-20
    80002de8:	4501                	li	a0,0
    80002dea:	d53ff0ef          	jal	80002b3c <argint>
    	return -1;
    80002dee:	57fd                	li	a5,-1
    if(argint(0, &mask) < 0){
    80002df0:	00054863          	bltz	a0,80002e00 <sys_trace+0x24>
    }
    myproc()->trace_mask = mask;
    80002df4:	d99fe0ef          	jal	80001b8c <myproc>
    80002df8:	fec42783          	lw	a5,-20(s0)
    80002dfc:	d95c                	sw	a5,52(a0)
    return 0;
    80002dfe:	4781                	li	a5,0
}
    80002e00:	853e                	mv	a0,a5
    80002e02:	60e2                	ld	ra,24(sp)
    80002e04:	6442                	ld	s0,16(sp)
    80002e06:	6105                	addi	sp,sp,32
    80002e08:	8082                	ret

0000000080002e0a <sys_acquire_lock>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_acquire_lock(void) {
    80002e0a:	1141                	addi	sp,sp,-16
    80002e0c:	e406                	sd	ra,8(sp)
    80002e0e:	e022                	sd	s0,0(sp)
    80002e10:	0800                	addi	s0,sp,16
    acquire_lock();
    80002e12:	6a8030ef          	jal	800064ba <acquire_lock>
    return 0;
}
    80002e16:	4501                	li	a0,0
    80002e18:	60a2                	ld	ra,8(sp)
    80002e1a:	6402                	ld	s0,0(sp)
    80002e1c:	0141                	addi	sp,sp,16
    80002e1e:	8082                	ret

0000000080002e20 <sys_release_lock>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_release_lock(void) {
    80002e20:	1141                	addi	sp,sp,-16
    80002e22:	e406                	sd	ra,8(sp)
    80002e24:	e022                	sd	s0,0(sp)
    80002e26:	0800                	addi	s0,sp,16
    release_lock();
    80002e28:	6b2030ef          	jal	800064da <release_lock>
    return 0;
}
    80002e2c:	4501                	li	a0,0
    80002e2e:	60a2                	ld	ra,8(sp)
    80002e30:	6402                	ld	s0,0(sp)
    80002e32:	0141                	addi	sp,sp,16
    80002e34:	8082                	ret

0000000080002e36 <sys_cleanup_run_queue>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_cleanup_run_queue(void) {
    80002e36:	1141                	addi	sp,sp,-16
    80002e38:	e406                	sd	ra,8(sp)
    80002e3a:	e022                	sd	s0,0(sp)
    80002e3c:	0800                	addi	s0,sp,16
    cleanup_run_queue();
    80002e3e:	ce9fe0ef          	jal	80001b26 <cleanup_run_queue>
    return 0;
}
    80002e42:	4501                	li	a0,0
    80002e44:	60a2                	ld	ra,8(sp)
    80002e46:	6402                	ld	s0,0(sp)
    80002e48:	0141                	addi	sp,sp,16
    80002e4a:	8082                	ret

0000000080002e4c <sys_getNumFreePages>:

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64 sys_getNumFreePages(void)
{
    80002e4c:	1141                	addi	sp,sp,-16
    80002e4e:	e406                	sd	ra,8(sp)
    80002e50:	e022                	sd	s0,0(sp)
    80002e52:	0800                	addi	s0,sp,16
  return getNumFreePages();
    80002e54:	ec7fd0ef          	jal	80000d1a <getNumFreePages>
}
    80002e58:	60a2                	ld	ra,8(sp)
    80002e5a:	6402                	ld	s0,0(sp)
    80002e5c:	0141                	addi	sp,sp,16
    80002e5e:	8082                	ret

0000000080002e60 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002e60:	7179                	addi	sp,sp,-48
    80002e62:	f406                	sd	ra,40(sp)
    80002e64:	f022                	sd	s0,32(sp)
    80002e66:	ec26                	sd	s1,24(sp)
    80002e68:	e84a                	sd	s2,16(sp)
    80002e6a:	e44e                	sd	s3,8(sp)
    80002e6c:	e052                	sd	s4,0(sp)
    80002e6e:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002e70:	00005597          	auipc	a1,0x5
    80002e74:	7e858593          	addi	a1,a1,2024 # 80008658 <etext+0x658>
    80002e78:	00037517          	auipc	a0,0x37
    80002e7c:	5d850513          	addi	a0,a0,1496 # 8003a450 <bcache>
    80002e80:	ed1fd0ef          	jal	80000d50 <initlock>

  /* Create linked list of buffers */
  bcache.head.prev = &bcache.head;
    80002e84:	0003f797          	auipc	a5,0x3f
    80002e88:	5cc78793          	addi	a5,a5,1484 # 80042450 <bcache+0x8000>
    80002e8c:	00040717          	auipc	a4,0x40
    80002e90:	82c70713          	addi	a4,a4,-2004 # 800426b8 <bcache+0x8268>
    80002e94:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002e98:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002e9c:	00037497          	auipc	s1,0x37
    80002ea0:	5cc48493          	addi	s1,s1,1484 # 8003a468 <bcache+0x18>
    b->next = bcache.head.next;
    80002ea4:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002ea6:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002ea8:	00005a17          	auipc	s4,0x5
    80002eac:	7b8a0a13          	addi	s4,s4,1976 # 80008660 <etext+0x660>
    b->next = bcache.head.next;
    80002eb0:	2b893783          	ld	a5,696(s2)
    80002eb4:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002eb6:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002eba:	85d2                	mv	a1,s4
    80002ebc:	01048513          	addi	a0,s1,16
    80002ec0:	248010ef          	jal	80004108 <initsleeplock>
    bcache.head.next->prev = b;
    80002ec4:	2b893783          	ld	a5,696(s2)
    80002ec8:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002eca:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002ece:	45848493          	addi	s1,s1,1112
    80002ed2:	fd349fe3          	bne	s1,s3,80002eb0 <binit+0x50>
  }
}
    80002ed6:	70a2                	ld	ra,40(sp)
    80002ed8:	7402                	ld	s0,32(sp)
    80002eda:	64e2                	ld	s1,24(sp)
    80002edc:	6942                	ld	s2,16(sp)
    80002ede:	69a2                	ld	s3,8(sp)
    80002ee0:	6a02                	ld	s4,0(sp)
    80002ee2:	6145                	addi	sp,sp,48
    80002ee4:	8082                	ret

0000000080002ee6 <bread>:
}

/* Return a locked buf with the contents of the indicated block. */
struct buf*
bread(uint dev, uint blockno)
{
    80002ee6:	7179                	addi	sp,sp,-48
    80002ee8:	f406                	sd	ra,40(sp)
    80002eea:	f022                	sd	s0,32(sp)
    80002eec:	ec26                	sd	s1,24(sp)
    80002eee:	e84a                	sd	s2,16(sp)
    80002ef0:	e44e                	sd	s3,8(sp)
    80002ef2:	1800                	addi	s0,sp,48
    80002ef4:	892a                	mv	s2,a0
    80002ef6:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002ef8:	00037517          	auipc	a0,0x37
    80002efc:	55850513          	addi	a0,a0,1368 # 8003a450 <bcache>
    80002f00:	ed1fd0ef          	jal	80000dd0 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002f04:	00040497          	auipc	s1,0x40
    80002f08:	8044b483          	ld	s1,-2044(s1) # 80042708 <bcache+0x82b8>
    80002f0c:	0003f797          	auipc	a5,0x3f
    80002f10:	7ac78793          	addi	a5,a5,1964 # 800426b8 <bcache+0x8268>
    80002f14:	02f48b63          	beq	s1,a5,80002f4a <bread+0x64>
    80002f18:	873e                	mv	a4,a5
    80002f1a:	a021                	j	80002f22 <bread+0x3c>
    80002f1c:	68a4                	ld	s1,80(s1)
    80002f1e:	02e48663          	beq	s1,a4,80002f4a <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002f22:	449c                	lw	a5,8(s1)
    80002f24:	ff279ce3          	bne	a5,s2,80002f1c <bread+0x36>
    80002f28:	44dc                	lw	a5,12(s1)
    80002f2a:	ff3799e3          	bne	a5,s3,80002f1c <bread+0x36>
      b->refcnt++;
    80002f2e:	40bc                	lw	a5,64(s1)
    80002f30:	2785                	addiw	a5,a5,1
    80002f32:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f34:	00037517          	auipc	a0,0x37
    80002f38:	51c50513          	addi	a0,a0,1308 # 8003a450 <bcache>
    80002f3c:	f2dfd0ef          	jal	80000e68 <release>
      acquiresleep(&b->lock);
    80002f40:	01048513          	addi	a0,s1,16
    80002f44:	1fa010ef          	jal	8000413e <acquiresleep>
      return b;
    80002f48:	a889                	j	80002f9a <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002f4a:	0003f497          	auipc	s1,0x3f
    80002f4e:	7b64b483          	ld	s1,1974(s1) # 80042700 <bcache+0x82b0>
    80002f52:	0003f797          	auipc	a5,0x3f
    80002f56:	76678793          	addi	a5,a5,1894 # 800426b8 <bcache+0x8268>
    80002f5a:	00f48863          	beq	s1,a5,80002f6a <bread+0x84>
    80002f5e:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002f60:	40bc                	lw	a5,64(s1)
    80002f62:	cb91                	beqz	a5,80002f76 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002f64:	64a4                	ld	s1,72(s1)
    80002f66:	fee49de3          	bne	s1,a4,80002f60 <bread+0x7a>
  panic("bget: no buffers");
    80002f6a:	00005517          	auipc	a0,0x5
    80002f6e:	6fe50513          	addi	a0,a0,1790 # 80008668 <etext+0x668>
    80002f72:	823fd0ef          	jal	80000794 <panic>
      b->dev = dev;
    80002f76:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002f7a:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002f7e:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002f82:	4785                	li	a5,1
    80002f84:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002f86:	00037517          	auipc	a0,0x37
    80002f8a:	4ca50513          	addi	a0,a0,1226 # 8003a450 <bcache>
    80002f8e:	edbfd0ef          	jal	80000e68 <release>
      acquiresleep(&b->lock);
    80002f92:	01048513          	addi	a0,s1,16
    80002f96:	1a8010ef          	jal	8000413e <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002f9a:	409c                	lw	a5,0(s1)
    80002f9c:	cb89                	beqz	a5,80002fae <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002f9e:	8526                	mv	a0,s1
    80002fa0:	70a2                	ld	ra,40(sp)
    80002fa2:	7402                	ld	s0,32(sp)
    80002fa4:	64e2                	ld	s1,24(sp)
    80002fa6:	6942                	ld	s2,16(sp)
    80002fa8:	69a2                	ld	s3,8(sp)
    80002faa:	6145                	addi	sp,sp,48
    80002fac:	8082                	ret
    virtio_disk_rw(b, 0);
    80002fae:	4581                	li	a1,0
    80002fb0:	8526                	mv	a0,s1
    80002fb2:	1ef020ef          	jal	800059a0 <virtio_disk_rw>
    b->valid = 1;
    80002fb6:	4785                	li	a5,1
    80002fb8:	c09c                	sw	a5,0(s1)
  return b;
    80002fba:	b7d5                	j	80002f9e <bread+0xb8>

0000000080002fbc <bwrite>:

/* Write b's contents to disk.  Must be locked. */
void
bwrite(struct buf *b)
{
    80002fbc:	1101                	addi	sp,sp,-32
    80002fbe:	ec06                	sd	ra,24(sp)
    80002fc0:	e822                	sd	s0,16(sp)
    80002fc2:	e426                	sd	s1,8(sp)
    80002fc4:	1000                	addi	s0,sp,32
    80002fc6:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002fc8:	0541                	addi	a0,a0,16
    80002fca:	1f2010ef          	jal	800041bc <holdingsleep>
    80002fce:	c911                	beqz	a0,80002fe2 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002fd0:	4585                	li	a1,1
    80002fd2:	8526                	mv	a0,s1
    80002fd4:	1cd020ef          	jal	800059a0 <virtio_disk_rw>
}
    80002fd8:	60e2                	ld	ra,24(sp)
    80002fda:	6442                	ld	s0,16(sp)
    80002fdc:	64a2                	ld	s1,8(sp)
    80002fde:	6105                	addi	sp,sp,32
    80002fe0:	8082                	ret
    panic("bwrite");
    80002fe2:	00005517          	auipc	a0,0x5
    80002fe6:	69e50513          	addi	a0,a0,1694 # 80008680 <etext+0x680>
    80002fea:	faafd0ef          	jal	80000794 <panic>

0000000080002fee <brelse>:

/* Release a locked buffer. */
/* Move to the head of the most-recently-used list. */
void
brelse(struct buf *b)
{
    80002fee:	1101                	addi	sp,sp,-32
    80002ff0:	ec06                	sd	ra,24(sp)
    80002ff2:	e822                	sd	s0,16(sp)
    80002ff4:	e426                	sd	s1,8(sp)
    80002ff6:	e04a                	sd	s2,0(sp)
    80002ff8:	1000                	addi	s0,sp,32
    80002ffa:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002ffc:	01050913          	addi	s2,a0,16
    80003000:	854a                	mv	a0,s2
    80003002:	1ba010ef          	jal	800041bc <holdingsleep>
    80003006:	c135                	beqz	a0,8000306a <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80003008:	854a                	mv	a0,s2
    8000300a:	17a010ef          	jal	80004184 <releasesleep>

  acquire(&bcache.lock);
    8000300e:	00037517          	auipc	a0,0x37
    80003012:	44250513          	addi	a0,a0,1090 # 8003a450 <bcache>
    80003016:	dbbfd0ef          	jal	80000dd0 <acquire>
  b->refcnt--;
    8000301a:	40bc                	lw	a5,64(s1)
    8000301c:	37fd                	addiw	a5,a5,-1
    8000301e:	0007871b          	sext.w	a4,a5
    80003022:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003024:	e71d                	bnez	a4,80003052 <brelse+0x64>
    /* no one is waiting for it. */
    b->next->prev = b->prev;
    80003026:	68b8                	ld	a4,80(s1)
    80003028:	64bc                	ld	a5,72(s1)
    8000302a:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    8000302c:	68b8                	ld	a4,80(s1)
    8000302e:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80003030:	0003f797          	auipc	a5,0x3f
    80003034:	42078793          	addi	a5,a5,1056 # 80042450 <bcache+0x8000>
    80003038:	2b87b703          	ld	a4,696(a5)
    8000303c:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    8000303e:	0003f717          	auipc	a4,0x3f
    80003042:	67a70713          	addi	a4,a4,1658 # 800426b8 <bcache+0x8268>
    80003046:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003048:	2b87b703          	ld	a4,696(a5)
    8000304c:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    8000304e:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80003052:	00037517          	auipc	a0,0x37
    80003056:	3fe50513          	addi	a0,a0,1022 # 8003a450 <bcache>
    8000305a:	e0ffd0ef          	jal	80000e68 <release>
}
    8000305e:	60e2                	ld	ra,24(sp)
    80003060:	6442                	ld	s0,16(sp)
    80003062:	64a2                	ld	s1,8(sp)
    80003064:	6902                	ld	s2,0(sp)
    80003066:	6105                	addi	sp,sp,32
    80003068:	8082                	ret
    panic("brelse");
    8000306a:	00005517          	auipc	a0,0x5
    8000306e:	61e50513          	addi	a0,a0,1566 # 80008688 <etext+0x688>
    80003072:	f22fd0ef          	jal	80000794 <panic>

0000000080003076 <bpin>:

void
bpin(struct buf *b) {
    80003076:	1101                	addi	sp,sp,-32
    80003078:	ec06                	sd	ra,24(sp)
    8000307a:	e822                	sd	s0,16(sp)
    8000307c:	e426                	sd	s1,8(sp)
    8000307e:	1000                	addi	s0,sp,32
    80003080:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003082:	00037517          	auipc	a0,0x37
    80003086:	3ce50513          	addi	a0,a0,974 # 8003a450 <bcache>
    8000308a:	d47fd0ef          	jal	80000dd0 <acquire>
  b->refcnt++;
    8000308e:	40bc                	lw	a5,64(s1)
    80003090:	2785                	addiw	a5,a5,1
    80003092:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003094:	00037517          	auipc	a0,0x37
    80003098:	3bc50513          	addi	a0,a0,956 # 8003a450 <bcache>
    8000309c:	dcdfd0ef          	jal	80000e68 <release>
}
    800030a0:	60e2                	ld	ra,24(sp)
    800030a2:	6442                	ld	s0,16(sp)
    800030a4:	64a2                	ld	s1,8(sp)
    800030a6:	6105                	addi	sp,sp,32
    800030a8:	8082                	ret

00000000800030aa <bunpin>:

void
bunpin(struct buf *b) {
    800030aa:	1101                	addi	sp,sp,-32
    800030ac:	ec06                	sd	ra,24(sp)
    800030ae:	e822                	sd	s0,16(sp)
    800030b0:	e426                	sd	s1,8(sp)
    800030b2:	1000                	addi	s0,sp,32
    800030b4:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800030b6:	00037517          	auipc	a0,0x37
    800030ba:	39a50513          	addi	a0,a0,922 # 8003a450 <bcache>
    800030be:	d13fd0ef          	jal	80000dd0 <acquire>
  b->refcnt--;
    800030c2:	40bc                	lw	a5,64(s1)
    800030c4:	37fd                	addiw	a5,a5,-1
    800030c6:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800030c8:	00037517          	auipc	a0,0x37
    800030cc:	38850513          	addi	a0,a0,904 # 8003a450 <bcache>
    800030d0:	d99fd0ef          	jal	80000e68 <release>
}
    800030d4:	60e2                	ld	ra,24(sp)
    800030d6:	6442                	ld	s0,16(sp)
    800030d8:	64a2                	ld	s1,8(sp)
    800030da:	6105                	addi	sp,sp,32
    800030dc:	8082                	ret

00000000800030de <bfree>:
}

/* Free a disk block. */
static void
bfree(int dev, uint b)
{
    800030de:	1101                	addi	sp,sp,-32
    800030e0:	ec06                	sd	ra,24(sp)
    800030e2:	e822                	sd	s0,16(sp)
    800030e4:	e426                	sd	s1,8(sp)
    800030e6:	e04a                	sd	s2,0(sp)
    800030e8:	1000                	addi	s0,sp,32
    800030ea:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800030ec:	00d5d59b          	srliw	a1,a1,0xd
    800030f0:	00040797          	auipc	a5,0x40
    800030f4:	a3c7a783          	lw	a5,-1476(a5) # 80042b2c <sb+0x1c>
    800030f8:	9dbd                	addw	a1,a1,a5
    800030fa:	dedff0ef          	jal	80002ee6 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800030fe:	0074f713          	andi	a4,s1,7
    80003102:	4785                	li	a5,1
    80003104:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80003108:	14ce                	slli	s1,s1,0x33
    8000310a:	90d9                	srli	s1,s1,0x36
    8000310c:	00950733          	add	a4,a0,s1
    80003110:	05874703          	lbu	a4,88(a4)
    80003114:	00e7f6b3          	and	a3,a5,a4
    80003118:	c29d                	beqz	a3,8000313e <bfree+0x60>
    8000311a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    8000311c:	94aa                	add	s1,s1,a0
    8000311e:	fff7c793          	not	a5,a5
    80003122:	8f7d                	and	a4,a4,a5
    80003124:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003128:	711000ef          	jal	80004038 <log_write>
  brelse(bp);
    8000312c:	854a                	mv	a0,s2
    8000312e:	ec1ff0ef          	jal	80002fee <brelse>
}
    80003132:	60e2                	ld	ra,24(sp)
    80003134:	6442                	ld	s0,16(sp)
    80003136:	64a2                	ld	s1,8(sp)
    80003138:	6902                	ld	s2,0(sp)
    8000313a:	6105                	addi	sp,sp,32
    8000313c:	8082                	ret
    panic("freeing free block");
    8000313e:	00005517          	auipc	a0,0x5
    80003142:	55250513          	addi	a0,a0,1362 # 80008690 <etext+0x690>
    80003146:	e4efd0ef          	jal	80000794 <panic>

000000008000314a <balloc>:
{
    8000314a:	711d                	addi	sp,sp,-96
    8000314c:	ec86                	sd	ra,88(sp)
    8000314e:	e8a2                	sd	s0,80(sp)
    80003150:	e4a6                	sd	s1,72(sp)
    80003152:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003154:	00040797          	auipc	a5,0x40
    80003158:	9c07a783          	lw	a5,-1600(a5) # 80042b14 <sb+0x4>
    8000315c:	0e078f63          	beqz	a5,8000325a <balloc+0x110>
    80003160:	e0ca                	sd	s2,64(sp)
    80003162:	fc4e                	sd	s3,56(sp)
    80003164:	f852                	sd	s4,48(sp)
    80003166:	f456                	sd	s5,40(sp)
    80003168:	f05a                	sd	s6,32(sp)
    8000316a:	ec5e                	sd	s7,24(sp)
    8000316c:	e862                	sd	s8,16(sp)
    8000316e:	e466                	sd	s9,8(sp)
    80003170:	8baa                	mv	s7,a0
    80003172:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003174:	00040b17          	auipc	s6,0x40
    80003178:	99cb0b13          	addi	s6,s6,-1636 # 80042b10 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000317c:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    8000317e:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003180:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80003182:	6c89                	lui	s9,0x2
    80003184:	a0b5                	j	800031f0 <balloc+0xa6>
        bp->data[bi/8] |= m;  /* Mark block in use. */
    80003186:	97ca                	add	a5,a5,s2
    80003188:	8e55                	or	a2,a2,a3
    8000318a:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    8000318e:	854a                	mv	a0,s2
    80003190:	6a9000ef          	jal	80004038 <log_write>
        brelse(bp);
    80003194:	854a                	mv	a0,s2
    80003196:	e59ff0ef          	jal	80002fee <brelse>
  bp = bread(dev, bno);
    8000319a:	85a6                	mv	a1,s1
    8000319c:	855e                	mv	a0,s7
    8000319e:	d49ff0ef          	jal	80002ee6 <bread>
    800031a2:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800031a4:	40000613          	li	a2,1024
    800031a8:	4581                	li	a1,0
    800031aa:	05850513          	addi	a0,a0,88
    800031ae:	cf7fd0ef          	jal	80000ea4 <memset>
  log_write(bp);
    800031b2:	854a                	mv	a0,s2
    800031b4:	685000ef          	jal	80004038 <log_write>
  brelse(bp);
    800031b8:	854a                	mv	a0,s2
    800031ba:	e35ff0ef          	jal	80002fee <brelse>
}
    800031be:	6906                	ld	s2,64(sp)
    800031c0:	79e2                	ld	s3,56(sp)
    800031c2:	7a42                	ld	s4,48(sp)
    800031c4:	7aa2                	ld	s5,40(sp)
    800031c6:	7b02                	ld	s6,32(sp)
    800031c8:	6be2                	ld	s7,24(sp)
    800031ca:	6c42                	ld	s8,16(sp)
    800031cc:	6ca2                	ld	s9,8(sp)
}
    800031ce:	8526                	mv	a0,s1
    800031d0:	60e6                	ld	ra,88(sp)
    800031d2:	6446                	ld	s0,80(sp)
    800031d4:	64a6                	ld	s1,72(sp)
    800031d6:	6125                	addi	sp,sp,96
    800031d8:	8082                	ret
    brelse(bp);
    800031da:	854a                	mv	a0,s2
    800031dc:	e13ff0ef          	jal	80002fee <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800031e0:	015c87bb          	addw	a5,s9,s5
    800031e4:	00078a9b          	sext.w	s5,a5
    800031e8:	004b2703          	lw	a4,4(s6)
    800031ec:	04eaff63          	bgeu	s5,a4,8000324a <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    800031f0:	41fad79b          	sraiw	a5,s5,0x1f
    800031f4:	0137d79b          	srliw	a5,a5,0x13
    800031f8:	015787bb          	addw	a5,a5,s5
    800031fc:	40d7d79b          	sraiw	a5,a5,0xd
    80003200:	01cb2583          	lw	a1,28(s6)
    80003204:	9dbd                	addw	a1,a1,a5
    80003206:	855e                	mv	a0,s7
    80003208:	cdfff0ef          	jal	80002ee6 <bread>
    8000320c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000320e:	004b2503          	lw	a0,4(s6)
    80003212:	000a849b          	sext.w	s1,s5
    80003216:	8762                	mv	a4,s8
    80003218:	fca4f1e3          	bgeu	s1,a0,800031da <balloc+0x90>
      m = 1 << (bi % 8);
    8000321c:	00777693          	andi	a3,a4,7
    80003220:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  /* Is block free? */
    80003224:	41f7579b          	sraiw	a5,a4,0x1f
    80003228:	01d7d79b          	srliw	a5,a5,0x1d
    8000322c:	9fb9                	addw	a5,a5,a4
    8000322e:	4037d79b          	sraiw	a5,a5,0x3
    80003232:	00f90633          	add	a2,s2,a5
    80003236:	05864603          	lbu	a2,88(a2)
    8000323a:	00c6f5b3          	and	a1,a3,a2
    8000323e:	d5a1                	beqz	a1,80003186 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003240:	2705                	addiw	a4,a4,1
    80003242:	2485                	addiw	s1,s1,1
    80003244:	fd471ae3          	bne	a4,s4,80003218 <balloc+0xce>
    80003248:	bf49                	j	800031da <balloc+0x90>
    8000324a:	6906                	ld	s2,64(sp)
    8000324c:	79e2                	ld	s3,56(sp)
    8000324e:	7a42                	ld	s4,48(sp)
    80003250:	7aa2                	ld	s5,40(sp)
    80003252:	7b02                	ld	s6,32(sp)
    80003254:	6be2                	ld	s7,24(sp)
    80003256:	6c42                	ld	s8,16(sp)
    80003258:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    8000325a:	00005517          	auipc	a0,0x5
    8000325e:	44e50513          	addi	a0,a0,1102 # 800086a8 <etext+0x6a8>
    80003262:	a60fd0ef          	jal	800004c2 <printf>
  return 0;
    80003266:	4481                	li	s1,0
    80003268:	b79d                	j	800031ce <balloc+0x84>

000000008000326a <bmap>:
/* Return the disk block address of the nth block in inode ip. */
/* If there is no such block, bmap allocates one. */
/* returns 0 if out of disk space. */
static uint
bmap(struct inode *ip, uint bn)
{
    8000326a:	7179                	addi	sp,sp,-48
    8000326c:	f406                	sd	ra,40(sp)
    8000326e:	f022                	sd	s0,32(sp)
    80003270:	ec26                	sd	s1,24(sp)
    80003272:	e84a                	sd	s2,16(sp)
    80003274:	e44e                	sd	s3,8(sp)
    80003276:	1800                	addi	s0,sp,48
    80003278:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    8000327a:	47ad                	li	a5,11
    8000327c:	02b7e663          	bltu	a5,a1,800032a8 <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    80003280:	02059793          	slli	a5,a1,0x20
    80003284:	01e7d593          	srli	a1,a5,0x1e
    80003288:	00b504b3          	add	s1,a0,a1
    8000328c:	0504a903          	lw	s2,80(s1)
    80003290:	06091a63          	bnez	s2,80003304 <bmap+0x9a>
      addr = balloc(ip->dev);
    80003294:	4108                	lw	a0,0(a0)
    80003296:	eb5ff0ef          	jal	8000314a <balloc>
    8000329a:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    8000329e:	06090363          	beqz	s2,80003304 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    800032a2:	0524a823          	sw	s2,80(s1)
    800032a6:	a8b9                	j	80003304 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800032a8:	ff45849b          	addiw	s1,a1,-12
    800032ac:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    800032b0:	0ff00793          	li	a5,255
    800032b4:	06e7ee63          	bltu	a5,a4,80003330 <bmap+0xc6>
    /* Load indirect block, allocating if necessary. */
    if((addr = ip->addrs[NDIRECT]) == 0){
    800032b8:	08052903          	lw	s2,128(a0)
    800032bc:	00091d63          	bnez	s2,800032d6 <bmap+0x6c>
      addr = balloc(ip->dev);
    800032c0:	4108                	lw	a0,0(a0)
    800032c2:	e89ff0ef          	jal	8000314a <balloc>
    800032c6:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800032ca:	02090d63          	beqz	s2,80003304 <bmap+0x9a>
    800032ce:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800032d0:	0929a023          	sw	s2,128(s3)
    800032d4:	a011                	j	800032d8 <bmap+0x6e>
    800032d6:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800032d8:	85ca                	mv	a1,s2
    800032da:	0009a503          	lw	a0,0(s3)
    800032de:	c09ff0ef          	jal	80002ee6 <bread>
    800032e2:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    800032e4:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    800032e8:	02049713          	slli	a4,s1,0x20
    800032ec:	01e75593          	srli	a1,a4,0x1e
    800032f0:	00b784b3          	add	s1,a5,a1
    800032f4:	0004a903          	lw	s2,0(s1)
    800032f8:	00090e63          	beqz	s2,80003314 <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800032fc:	8552                	mv	a0,s4
    800032fe:	cf1ff0ef          	jal	80002fee <brelse>
    return addr;
    80003302:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003304:	854a                	mv	a0,s2
    80003306:	70a2                	ld	ra,40(sp)
    80003308:	7402                	ld	s0,32(sp)
    8000330a:	64e2                	ld	s1,24(sp)
    8000330c:	6942                	ld	s2,16(sp)
    8000330e:	69a2                	ld	s3,8(sp)
    80003310:	6145                	addi	sp,sp,48
    80003312:	8082                	ret
      addr = balloc(ip->dev);
    80003314:	0009a503          	lw	a0,0(s3)
    80003318:	e33ff0ef          	jal	8000314a <balloc>
    8000331c:	0005091b          	sext.w	s2,a0
      if(addr){
    80003320:	fc090ee3          	beqz	s2,800032fc <bmap+0x92>
        a[bn] = addr;
    80003324:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80003328:	8552                	mv	a0,s4
    8000332a:	50f000ef          	jal	80004038 <log_write>
    8000332e:	b7f9                	j	800032fc <bmap+0x92>
    80003330:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003332:	00005517          	auipc	a0,0x5
    80003336:	38e50513          	addi	a0,a0,910 # 800086c0 <etext+0x6c0>
    8000333a:	c5afd0ef          	jal	80000794 <panic>

000000008000333e <iget>:
{
    8000333e:	7179                	addi	sp,sp,-48
    80003340:	f406                	sd	ra,40(sp)
    80003342:	f022                	sd	s0,32(sp)
    80003344:	ec26                	sd	s1,24(sp)
    80003346:	e84a                	sd	s2,16(sp)
    80003348:	e44e                	sd	s3,8(sp)
    8000334a:	e052                	sd	s4,0(sp)
    8000334c:	1800                	addi	s0,sp,48
    8000334e:	89aa                	mv	s3,a0
    80003350:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003352:	0003f517          	auipc	a0,0x3f
    80003356:	7de50513          	addi	a0,a0,2014 # 80042b30 <itable>
    8000335a:	a77fd0ef          	jal	80000dd0 <acquire>
  empty = 0;
    8000335e:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003360:	0003f497          	auipc	s1,0x3f
    80003364:	7e848493          	addi	s1,s1,2024 # 80042b48 <itable+0x18>
    80003368:	00041697          	auipc	a3,0x41
    8000336c:	27068693          	addi	a3,a3,624 # 800445d8 <log>
    80003370:	a039                	j	8000337e <iget+0x40>
    if(empty == 0 && ip->ref == 0)    /* Remember empty slot. */
    80003372:	02090963          	beqz	s2,800033a4 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003376:	08848493          	addi	s1,s1,136
    8000337a:	02d48863          	beq	s1,a3,800033aa <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000337e:	449c                	lw	a5,8(s1)
    80003380:	fef059e3          	blez	a5,80003372 <iget+0x34>
    80003384:	4098                	lw	a4,0(s1)
    80003386:	ff3716e3          	bne	a4,s3,80003372 <iget+0x34>
    8000338a:	40d8                	lw	a4,4(s1)
    8000338c:	ff4713e3          	bne	a4,s4,80003372 <iget+0x34>
      ip->ref++;
    80003390:	2785                	addiw	a5,a5,1
    80003392:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003394:	0003f517          	auipc	a0,0x3f
    80003398:	79c50513          	addi	a0,a0,1948 # 80042b30 <itable>
    8000339c:	acdfd0ef          	jal	80000e68 <release>
      return ip;
    800033a0:	8926                	mv	s2,s1
    800033a2:	a02d                	j	800033cc <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    /* Remember empty slot. */
    800033a4:	fbe9                	bnez	a5,80003376 <iget+0x38>
      empty = ip;
    800033a6:	8926                	mv	s2,s1
    800033a8:	b7f9                	j	80003376 <iget+0x38>
  if(empty == 0)
    800033aa:	02090a63          	beqz	s2,800033de <iget+0xa0>
  ip->dev = dev;
    800033ae:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    800033b2:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    800033b6:	4785                	li	a5,1
    800033b8:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    800033bc:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    800033c0:	0003f517          	auipc	a0,0x3f
    800033c4:	77050513          	addi	a0,a0,1904 # 80042b30 <itable>
    800033c8:	aa1fd0ef          	jal	80000e68 <release>
}
    800033cc:	854a                	mv	a0,s2
    800033ce:	70a2                	ld	ra,40(sp)
    800033d0:	7402                	ld	s0,32(sp)
    800033d2:	64e2                	ld	s1,24(sp)
    800033d4:	6942                	ld	s2,16(sp)
    800033d6:	69a2                	ld	s3,8(sp)
    800033d8:	6a02                	ld	s4,0(sp)
    800033da:	6145                	addi	sp,sp,48
    800033dc:	8082                	ret
    panic("iget: no inodes");
    800033de:	00005517          	auipc	a0,0x5
    800033e2:	2fa50513          	addi	a0,a0,762 # 800086d8 <etext+0x6d8>
    800033e6:	baefd0ef          	jal	80000794 <panic>

00000000800033ea <fsinit>:
fsinit(int dev) {
    800033ea:	7179                	addi	sp,sp,-48
    800033ec:	f406                	sd	ra,40(sp)
    800033ee:	f022                	sd	s0,32(sp)
    800033f0:	ec26                	sd	s1,24(sp)
    800033f2:	e84a                	sd	s2,16(sp)
    800033f4:	e44e                	sd	s3,8(sp)
    800033f6:	1800                	addi	s0,sp,48
    800033f8:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800033fa:	4585                	li	a1,1
    800033fc:	aebff0ef          	jal	80002ee6 <bread>
    80003400:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003402:	0003f997          	auipc	s3,0x3f
    80003406:	70e98993          	addi	s3,s3,1806 # 80042b10 <sb>
    8000340a:	02000613          	li	a2,32
    8000340e:	05850593          	addi	a1,a0,88
    80003412:	854e                	mv	a0,s3
    80003414:	aedfd0ef          	jal	80000f00 <memmove>
  brelse(bp);
    80003418:	8526                	mv	a0,s1
    8000341a:	bd5ff0ef          	jal	80002fee <brelse>
  if(sb.magic != FSMAGIC)
    8000341e:	0009a703          	lw	a4,0(s3)
    80003422:	102037b7          	lui	a5,0x10203
    80003426:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    8000342a:	02f71063          	bne	a4,a5,8000344a <fsinit+0x60>
  initlog(dev, &sb);
    8000342e:	0003f597          	auipc	a1,0x3f
    80003432:	6e258593          	addi	a1,a1,1762 # 80042b10 <sb>
    80003436:	854a                	mv	a0,s2
    80003438:	1f9000ef          	jal	80003e30 <initlog>
}
    8000343c:	70a2                	ld	ra,40(sp)
    8000343e:	7402                	ld	s0,32(sp)
    80003440:	64e2                	ld	s1,24(sp)
    80003442:	6942                	ld	s2,16(sp)
    80003444:	69a2                	ld	s3,8(sp)
    80003446:	6145                	addi	sp,sp,48
    80003448:	8082                	ret
    panic("invalid file system");
    8000344a:	00005517          	auipc	a0,0x5
    8000344e:	29e50513          	addi	a0,a0,670 # 800086e8 <etext+0x6e8>
    80003452:	b42fd0ef          	jal	80000794 <panic>

0000000080003456 <iinit>:
{
    80003456:	7179                	addi	sp,sp,-48
    80003458:	f406                	sd	ra,40(sp)
    8000345a:	f022                	sd	s0,32(sp)
    8000345c:	ec26                	sd	s1,24(sp)
    8000345e:	e84a                	sd	s2,16(sp)
    80003460:	e44e                	sd	s3,8(sp)
    80003462:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003464:	00005597          	auipc	a1,0x5
    80003468:	29c58593          	addi	a1,a1,668 # 80008700 <etext+0x700>
    8000346c:	0003f517          	auipc	a0,0x3f
    80003470:	6c450513          	addi	a0,a0,1732 # 80042b30 <itable>
    80003474:	8ddfd0ef          	jal	80000d50 <initlock>
  for(i = 0; i < NINODE; i++) {
    80003478:	0003f497          	auipc	s1,0x3f
    8000347c:	6e048493          	addi	s1,s1,1760 # 80042b58 <itable+0x28>
    80003480:	00041997          	auipc	s3,0x41
    80003484:	16898993          	addi	s3,s3,360 # 800445e8 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003488:	00005917          	auipc	s2,0x5
    8000348c:	28090913          	addi	s2,s2,640 # 80008708 <etext+0x708>
    80003490:	85ca                	mv	a1,s2
    80003492:	8526                	mv	a0,s1
    80003494:	475000ef          	jal	80004108 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003498:	08848493          	addi	s1,s1,136
    8000349c:	ff349ae3          	bne	s1,s3,80003490 <iinit+0x3a>
}
    800034a0:	70a2                	ld	ra,40(sp)
    800034a2:	7402                	ld	s0,32(sp)
    800034a4:	64e2                	ld	s1,24(sp)
    800034a6:	6942                	ld	s2,16(sp)
    800034a8:	69a2                	ld	s3,8(sp)
    800034aa:	6145                	addi	sp,sp,48
    800034ac:	8082                	ret

00000000800034ae <ialloc>:
{
    800034ae:	7139                	addi	sp,sp,-64
    800034b0:	fc06                	sd	ra,56(sp)
    800034b2:	f822                	sd	s0,48(sp)
    800034b4:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    800034b6:	0003f717          	auipc	a4,0x3f
    800034ba:	66672703          	lw	a4,1638(a4) # 80042b1c <sb+0xc>
    800034be:	4785                	li	a5,1
    800034c0:	06e7f063          	bgeu	a5,a4,80003520 <ialloc+0x72>
    800034c4:	f426                	sd	s1,40(sp)
    800034c6:	f04a                	sd	s2,32(sp)
    800034c8:	ec4e                	sd	s3,24(sp)
    800034ca:	e852                	sd	s4,16(sp)
    800034cc:	e456                	sd	s5,8(sp)
    800034ce:	e05a                	sd	s6,0(sp)
    800034d0:	8aaa                	mv	s5,a0
    800034d2:	8b2e                	mv	s6,a1
    800034d4:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800034d6:	0003fa17          	auipc	s4,0x3f
    800034da:	63aa0a13          	addi	s4,s4,1594 # 80042b10 <sb>
    800034de:	00495593          	srli	a1,s2,0x4
    800034e2:	018a2783          	lw	a5,24(s4)
    800034e6:	9dbd                	addw	a1,a1,a5
    800034e8:	8556                	mv	a0,s5
    800034ea:	9fdff0ef          	jal	80002ee6 <bread>
    800034ee:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800034f0:	05850993          	addi	s3,a0,88
    800034f4:	00f97793          	andi	a5,s2,15
    800034f8:	079a                	slli	a5,a5,0x6
    800034fa:	99be                	add	s3,s3,a5
    if(dip->type == 0){  /* a free inode */
    800034fc:	00099783          	lh	a5,0(s3)
    80003500:	cb9d                	beqz	a5,80003536 <ialloc+0x88>
    brelse(bp);
    80003502:	aedff0ef          	jal	80002fee <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80003506:	0905                	addi	s2,s2,1
    80003508:	00ca2703          	lw	a4,12(s4)
    8000350c:	0009079b          	sext.w	a5,s2
    80003510:	fce7e7e3          	bltu	a5,a4,800034de <ialloc+0x30>
    80003514:	74a2                	ld	s1,40(sp)
    80003516:	7902                	ld	s2,32(sp)
    80003518:	69e2                	ld	s3,24(sp)
    8000351a:	6a42                	ld	s4,16(sp)
    8000351c:	6aa2                	ld	s5,8(sp)
    8000351e:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80003520:	00005517          	auipc	a0,0x5
    80003524:	1f050513          	addi	a0,a0,496 # 80008710 <etext+0x710>
    80003528:	f9bfc0ef          	jal	800004c2 <printf>
  return 0;
    8000352c:	4501                	li	a0,0
}
    8000352e:	70e2                	ld	ra,56(sp)
    80003530:	7442                	ld	s0,48(sp)
    80003532:	6121                	addi	sp,sp,64
    80003534:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003536:	04000613          	li	a2,64
    8000353a:	4581                	li	a1,0
    8000353c:	854e                	mv	a0,s3
    8000353e:	967fd0ef          	jal	80000ea4 <memset>
      dip->type = type;
    80003542:	01699023          	sh	s6,0(s3)
      log_write(bp);   /* mark it allocated on the disk */
    80003546:	8526                	mv	a0,s1
    80003548:	2f1000ef          	jal	80004038 <log_write>
      brelse(bp);
    8000354c:	8526                	mv	a0,s1
    8000354e:	aa1ff0ef          	jal	80002fee <brelse>
      return iget(dev, inum);
    80003552:	0009059b          	sext.w	a1,s2
    80003556:	8556                	mv	a0,s5
    80003558:	de7ff0ef          	jal	8000333e <iget>
    8000355c:	74a2                	ld	s1,40(sp)
    8000355e:	7902                	ld	s2,32(sp)
    80003560:	69e2                	ld	s3,24(sp)
    80003562:	6a42                	ld	s4,16(sp)
    80003564:	6aa2                	ld	s5,8(sp)
    80003566:	6b02                	ld	s6,0(sp)
    80003568:	b7d9                	j	8000352e <ialloc+0x80>

000000008000356a <iupdate>:
{
    8000356a:	1101                	addi	sp,sp,-32
    8000356c:	ec06                	sd	ra,24(sp)
    8000356e:	e822                	sd	s0,16(sp)
    80003570:	e426                	sd	s1,8(sp)
    80003572:	e04a                	sd	s2,0(sp)
    80003574:	1000                	addi	s0,sp,32
    80003576:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003578:	415c                	lw	a5,4(a0)
    8000357a:	0047d79b          	srliw	a5,a5,0x4
    8000357e:	0003f597          	auipc	a1,0x3f
    80003582:	5aa5a583          	lw	a1,1450(a1) # 80042b28 <sb+0x18>
    80003586:	9dbd                	addw	a1,a1,a5
    80003588:	4108                	lw	a0,0(a0)
    8000358a:	95dff0ef          	jal	80002ee6 <bread>
    8000358e:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003590:	05850793          	addi	a5,a0,88
    80003594:	40d8                	lw	a4,4(s1)
    80003596:	8b3d                	andi	a4,a4,15
    80003598:	071a                	slli	a4,a4,0x6
    8000359a:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000359c:	04449703          	lh	a4,68(s1)
    800035a0:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    800035a4:	04649703          	lh	a4,70(s1)
    800035a8:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800035ac:	04849703          	lh	a4,72(s1)
    800035b0:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800035b4:	04a49703          	lh	a4,74(s1)
    800035b8:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800035bc:	44f8                	lw	a4,76(s1)
    800035be:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800035c0:	03400613          	li	a2,52
    800035c4:	05048593          	addi	a1,s1,80
    800035c8:	00c78513          	addi	a0,a5,12
    800035cc:	935fd0ef          	jal	80000f00 <memmove>
  log_write(bp);
    800035d0:	854a                	mv	a0,s2
    800035d2:	267000ef          	jal	80004038 <log_write>
  brelse(bp);
    800035d6:	854a                	mv	a0,s2
    800035d8:	a17ff0ef          	jal	80002fee <brelse>
}
    800035dc:	60e2                	ld	ra,24(sp)
    800035de:	6442                	ld	s0,16(sp)
    800035e0:	64a2                	ld	s1,8(sp)
    800035e2:	6902                	ld	s2,0(sp)
    800035e4:	6105                	addi	sp,sp,32
    800035e6:	8082                	ret

00000000800035e8 <idup>:
{
    800035e8:	1101                	addi	sp,sp,-32
    800035ea:	ec06                	sd	ra,24(sp)
    800035ec:	e822                	sd	s0,16(sp)
    800035ee:	e426                	sd	s1,8(sp)
    800035f0:	1000                	addi	s0,sp,32
    800035f2:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800035f4:	0003f517          	auipc	a0,0x3f
    800035f8:	53c50513          	addi	a0,a0,1340 # 80042b30 <itable>
    800035fc:	fd4fd0ef          	jal	80000dd0 <acquire>
  ip->ref++;
    80003600:	449c                	lw	a5,8(s1)
    80003602:	2785                	addiw	a5,a5,1
    80003604:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003606:	0003f517          	auipc	a0,0x3f
    8000360a:	52a50513          	addi	a0,a0,1322 # 80042b30 <itable>
    8000360e:	85bfd0ef          	jal	80000e68 <release>
}
    80003612:	8526                	mv	a0,s1
    80003614:	60e2                	ld	ra,24(sp)
    80003616:	6442                	ld	s0,16(sp)
    80003618:	64a2                	ld	s1,8(sp)
    8000361a:	6105                	addi	sp,sp,32
    8000361c:	8082                	ret

000000008000361e <ilock>:
{
    8000361e:	1101                	addi	sp,sp,-32
    80003620:	ec06                	sd	ra,24(sp)
    80003622:	e822                	sd	s0,16(sp)
    80003624:	e426                	sd	s1,8(sp)
    80003626:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80003628:	cd19                	beqz	a0,80003646 <ilock+0x28>
    8000362a:	84aa                	mv	s1,a0
    8000362c:	451c                	lw	a5,8(a0)
    8000362e:	00f05c63          	blez	a5,80003646 <ilock+0x28>
  acquiresleep(&ip->lock);
    80003632:	0541                	addi	a0,a0,16
    80003634:	30b000ef          	jal	8000413e <acquiresleep>
  if(ip->valid == 0){
    80003638:	40bc                	lw	a5,64(s1)
    8000363a:	cf89                	beqz	a5,80003654 <ilock+0x36>
}
    8000363c:	60e2                	ld	ra,24(sp)
    8000363e:	6442                	ld	s0,16(sp)
    80003640:	64a2                	ld	s1,8(sp)
    80003642:	6105                	addi	sp,sp,32
    80003644:	8082                	ret
    80003646:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003648:	00005517          	auipc	a0,0x5
    8000364c:	0e050513          	addi	a0,a0,224 # 80008728 <etext+0x728>
    80003650:	944fd0ef          	jal	80000794 <panic>
    80003654:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003656:	40dc                	lw	a5,4(s1)
    80003658:	0047d79b          	srliw	a5,a5,0x4
    8000365c:	0003f597          	auipc	a1,0x3f
    80003660:	4cc5a583          	lw	a1,1228(a1) # 80042b28 <sb+0x18>
    80003664:	9dbd                	addw	a1,a1,a5
    80003666:	4088                	lw	a0,0(s1)
    80003668:	87fff0ef          	jal	80002ee6 <bread>
    8000366c:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000366e:	05850593          	addi	a1,a0,88
    80003672:	40dc                	lw	a5,4(s1)
    80003674:	8bbd                	andi	a5,a5,15
    80003676:	079a                	slli	a5,a5,0x6
    80003678:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000367a:	00059783          	lh	a5,0(a1)
    8000367e:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003682:	00259783          	lh	a5,2(a1)
    80003686:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000368a:	00459783          	lh	a5,4(a1)
    8000368e:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003692:	00659783          	lh	a5,6(a1)
    80003696:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000369a:	459c                	lw	a5,8(a1)
    8000369c:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000369e:	03400613          	li	a2,52
    800036a2:	05b1                	addi	a1,a1,12
    800036a4:	05048513          	addi	a0,s1,80
    800036a8:	859fd0ef          	jal	80000f00 <memmove>
    brelse(bp);
    800036ac:	854a                	mv	a0,s2
    800036ae:	941ff0ef          	jal	80002fee <brelse>
    ip->valid = 1;
    800036b2:	4785                	li	a5,1
    800036b4:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    800036b6:	04449783          	lh	a5,68(s1)
    800036ba:	c399                	beqz	a5,800036c0 <ilock+0xa2>
    800036bc:	6902                	ld	s2,0(sp)
    800036be:	bfbd                	j	8000363c <ilock+0x1e>
      panic("ilock: no type");
    800036c0:	00005517          	auipc	a0,0x5
    800036c4:	07050513          	addi	a0,a0,112 # 80008730 <etext+0x730>
    800036c8:	8ccfd0ef          	jal	80000794 <panic>

00000000800036cc <iunlock>:
{
    800036cc:	1101                	addi	sp,sp,-32
    800036ce:	ec06                	sd	ra,24(sp)
    800036d0:	e822                	sd	s0,16(sp)
    800036d2:	e426                	sd	s1,8(sp)
    800036d4:	e04a                	sd	s2,0(sp)
    800036d6:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800036d8:	c505                	beqz	a0,80003700 <iunlock+0x34>
    800036da:	84aa                	mv	s1,a0
    800036dc:	01050913          	addi	s2,a0,16
    800036e0:	854a                	mv	a0,s2
    800036e2:	2db000ef          	jal	800041bc <holdingsleep>
    800036e6:	cd09                	beqz	a0,80003700 <iunlock+0x34>
    800036e8:	449c                	lw	a5,8(s1)
    800036ea:	00f05b63          	blez	a5,80003700 <iunlock+0x34>
  releasesleep(&ip->lock);
    800036ee:	854a                	mv	a0,s2
    800036f0:	295000ef          	jal	80004184 <releasesleep>
}
    800036f4:	60e2                	ld	ra,24(sp)
    800036f6:	6442                	ld	s0,16(sp)
    800036f8:	64a2                	ld	s1,8(sp)
    800036fa:	6902                	ld	s2,0(sp)
    800036fc:	6105                	addi	sp,sp,32
    800036fe:	8082                	ret
    panic("iunlock");
    80003700:	00005517          	auipc	a0,0x5
    80003704:	04050513          	addi	a0,a0,64 # 80008740 <etext+0x740>
    80003708:	88cfd0ef          	jal	80000794 <panic>

000000008000370c <itrunc>:

/* Truncate inode (discard contents). */
/* Caller must hold ip->lock. */
void
itrunc(struct inode *ip)
{
    8000370c:	7179                	addi	sp,sp,-48
    8000370e:	f406                	sd	ra,40(sp)
    80003710:	f022                	sd	s0,32(sp)
    80003712:	ec26                	sd	s1,24(sp)
    80003714:	e84a                	sd	s2,16(sp)
    80003716:	e44e                	sd	s3,8(sp)
    80003718:	1800                	addi	s0,sp,48
    8000371a:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    8000371c:	05050493          	addi	s1,a0,80
    80003720:	08050913          	addi	s2,a0,128
    80003724:	a021                	j	8000372c <itrunc+0x20>
    80003726:	0491                	addi	s1,s1,4
    80003728:	01248b63          	beq	s1,s2,8000373e <itrunc+0x32>
    if(ip->addrs[i]){
    8000372c:	408c                	lw	a1,0(s1)
    8000372e:	dde5                	beqz	a1,80003726 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003730:	0009a503          	lw	a0,0(s3)
    80003734:	9abff0ef          	jal	800030de <bfree>
      ip->addrs[i] = 0;
    80003738:	0004a023          	sw	zero,0(s1)
    8000373c:	b7ed                	j	80003726 <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    8000373e:	0809a583          	lw	a1,128(s3)
    80003742:	ed89                	bnez	a1,8000375c <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003744:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003748:	854e                	mv	a0,s3
    8000374a:	e21ff0ef          	jal	8000356a <iupdate>
}
    8000374e:	70a2                	ld	ra,40(sp)
    80003750:	7402                	ld	s0,32(sp)
    80003752:	64e2                	ld	s1,24(sp)
    80003754:	6942                	ld	s2,16(sp)
    80003756:	69a2                	ld	s3,8(sp)
    80003758:	6145                	addi	sp,sp,48
    8000375a:	8082                	ret
    8000375c:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000375e:	0009a503          	lw	a0,0(s3)
    80003762:	f84ff0ef          	jal	80002ee6 <bread>
    80003766:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003768:	05850493          	addi	s1,a0,88
    8000376c:	45850913          	addi	s2,a0,1112
    80003770:	a021                	j	80003778 <itrunc+0x6c>
    80003772:	0491                	addi	s1,s1,4
    80003774:	01248963          	beq	s1,s2,80003786 <itrunc+0x7a>
      if(a[j])
    80003778:	408c                	lw	a1,0(s1)
    8000377a:	dde5                	beqz	a1,80003772 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    8000377c:	0009a503          	lw	a0,0(s3)
    80003780:	95fff0ef          	jal	800030de <bfree>
    80003784:	b7fd                	j	80003772 <itrunc+0x66>
    brelse(bp);
    80003786:	8552                	mv	a0,s4
    80003788:	867ff0ef          	jal	80002fee <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    8000378c:	0809a583          	lw	a1,128(s3)
    80003790:	0009a503          	lw	a0,0(s3)
    80003794:	94bff0ef          	jal	800030de <bfree>
    ip->addrs[NDIRECT] = 0;
    80003798:	0809a023          	sw	zero,128(s3)
    8000379c:	6a02                	ld	s4,0(sp)
    8000379e:	b75d                	j	80003744 <itrunc+0x38>

00000000800037a0 <iput>:
{
    800037a0:	1101                	addi	sp,sp,-32
    800037a2:	ec06                	sd	ra,24(sp)
    800037a4:	e822                	sd	s0,16(sp)
    800037a6:	e426                	sd	s1,8(sp)
    800037a8:	1000                	addi	s0,sp,32
    800037aa:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800037ac:	0003f517          	auipc	a0,0x3f
    800037b0:	38450513          	addi	a0,a0,900 # 80042b30 <itable>
    800037b4:	e1cfd0ef          	jal	80000dd0 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800037b8:	4498                	lw	a4,8(s1)
    800037ba:	4785                	li	a5,1
    800037bc:	02f70063          	beq	a4,a5,800037dc <iput+0x3c>
  ip->ref--;
    800037c0:	449c                	lw	a5,8(s1)
    800037c2:	37fd                	addiw	a5,a5,-1
    800037c4:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800037c6:	0003f517          	auipc	a0,0x3f
    800037ca:	36a50513          	addi	a0,a0,874 # 80042b30 <itable>
    800037ce:	e9afd0ef          	jal	80000e68 <release>
}
    800037d2:	60e2                	ld	ra,24(sp)
    800037d4:	6442                	ld	s0,16(sp)
    800037d6:	64a2                	ld	s1,8(sp)
    800037d8:	6105                	addi	sp,sp,32
    800037da:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800037dc:	40bc                	lw	a5,64(s1)
    800037de:	d3ed                	beqz	a5,800037c0 <iput+0x20>
    800037e0:	04a49783          	lh	a5,74(s1)
    800037e4:	fff1                	bnez	a5,800037c0 <iput+0x20>
    800037e6:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800037e8:	01048913          	addi	s2,s1,16
    800037ec:	854a                	mv	a0,s2
    800037ee:	151000ef          	jal	8000413e <acquiresleep>
    release(&itable.lock);
    800037f2:	0003f517          	auipc	a0,0x3f
    800037f6:	33e50513          	addi	a0,a0,830 # 80042b30 <itable>
    800037fa:	e6efd0ef          	jal	80000e68 <release>
    itrunc(ip);
    800037fe:	8526                	mv	a0,s1
    80003800:	f0dff0ef          	jal	8000370c <itrunc>
    ip->type = 0;
    80003804:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80003808:	8526                	mv	a0,s1
    8000380a:	d61ff0ef          	jal	8000356a <iupdate>
    ip->valid = 0;
    8000380e:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003812:	854a                	mv	a0,s2
    80003814:	171000ef          	jal	80004184 <releasesleep>
    acquire(&itable.lock);
    80003818:	0003f517          	auipc	a0,0x3f
    8000381c:	31850513          	addi	a0,a0,792 # 80042b30 <itable>
    80003820:	db0fd0ef          	jal	80000dd0 <acquire>
    80003824:	6902                	ld	s2,0(sp)
    80003826:	bf69                	j	800037c0 <iput+0x20>

0000000080003828 <iunlockput>:
{
    80003828:	1101                	addi	sp,sp,-32
    8000382a:	ec06                	sd	ra,24(sp)
    8000382c:	e822                	sd	s0,16(sp)
    8000382e:	e426                	sd	s1,8(sp)
    80003830:	1000                	addi	s0,sp,32
    80003832:	84aa                	mv	s1,a0
  iunlock(ip);
    80003834:	e99ff0ef          	jal	800036cc <iunlock>
  iput(ip);
    80003838:	8526                	mv	a0,s1
    8000383a:	f67ff0ef          	jal	800037a0 <iput>
}
    8000383e:	60e2                	ld	ra,24(sp)
    80003840:	6442                	ld	s0,16(sp)
    80003842:	64a2                	ld	s1,8(sp)
    80003844:	6105                	addi	sp,sp,32
    80003846:	8082                	ret

0000000080003848 <stati>:

/* Copy stat information from inode. */
/* Caller must hold ip->lock. */
void
stati(struct inode *ip, struct stat *st)
{
    80003848:	1141                	addi	sp,sp,-16
    8000384a:	e422                	sd	s0,8(sp)
    8000384c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000384e:	411c                	lw	a5,0(a0)
    80003850:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003852:	415c                	lw	a5,4(a0)
    80003854:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003856:	04451783          	lh	a5,68(a0)
    8000385a:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000385e:	04a51783          	lh	a5,74(a0)
    80003862:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003866:	04c56783          	lwu	a5,76(a0)
    8000386a:	e99c                	sd	a5,16(a1)
}
    8000386c:	6422                	ld	s0,8(sp)
    8000386e:	0141                	addi	sp,sp,16
    80003870:	8082                	ret

0000000080003872 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003872:	457c                	lw	a5,76(a0)
    80003874:	0ed7eb63          	bltu	a5,a3,8000396a <readi+0xf8>
{
    80003878:	7159                	addi	sp,sp,-112
    8000387a:	f486                	sd	ra,104(sp)
    8000387c:	f0a2                	sd	s0,96(sp)
    8000387e:	eca6                	sd	s1,88(sp)
    80003880:	e0d2                	sd	s4,64(sp)
    80003882:	fc56                	sd	s5,56(sp)
    80003884:	f85a                	sd	s6,48(sp)
    80003886:	f45e                	sd	s7,40(sp)
    80003888:	1880                	addi	s0,sp,112
    8000388a:	8b2a                	mv	s6,a0
    8000388c:	8bae                	mv	s7,a1
    8000388e:	8a32                	mv	s4,a2
    80003890:	84b6                	mv	s1,a3
    80003892:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80003894:	9f35                	addw	a4,a4,a3
    return 0;
    80003896:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003898:	0cd76063          	bltu	a4,a3,80003958 <readi+0xe6>
    8000389c:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    8000389e:	00e7f463          	bgeu	a5,a4,800038a6 <readi+0x34>
    n = ip->size - off;
    800038a2:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800038a6:	080a8f63          	beqz	s5,80003944 <readi+0xd2>
    800038aa:	e8ca                	sd	s2,80(sp)
    800038ac:	f062                	sd	s8,32(sp)
    800038ae:	ec66                	sd	s9,24(sp)
    800038b0:	e86a                	sd	s10,16(sp)
    800038b2:	e46e                	sd	s11,8(sp)
    800038b4:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800038b6:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800038ba:	5c7d                	li	s8,-1
    800038bc:	a80d                	j	800038ee <readi+0x7c>
    800038be:	020d1d93          	slli	s11,s10,0x20
    800038c2:	020ddd93          	srli	s11,s11,0x20
    800038c6:	05890613          	addi	a2,s2,88
    800038ca:	86ee                	mv	a3,s11
    800038cc:	963a                	add	a2,a2,a4
    800038ce:	85d2                	mv	a1,s4
    800038d0:	855e                	mv	a0,s7
    800038d2:	c0ffe0ef          	jal	800024e0 <either_copyout>
    800038d6:	05850763          	beq	a0,s8,80003924 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800038da:	854a                	mv	a0,s2
    800038dc:	f12ff0ef          	jal	80002fee <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800038e0:	013d09bb          	addw	s3,s10,s3
    800038e4:	009d04bb          	addw	s1,s10,s1
    800038e8:	9a6e                	add	s4,s4,s11
    800038ea:	0559f763          	bgeu	s3,s5,80003938 <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    800038ee:	00a4d59b          	srliw	a1,s1,0xa
    800038f2:	855a                	mv	a0,s6
    800038f4:	977ff0ef          	jal	8000326a <bmap>
    800038f8:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800038fc:	c5b1                	beqz	a1,80003948 <readi+0xd6>
    bp = bread(ip->dev, addr);
    800038fe:	000b2503          	lw	a0,0(s6)
    80003902:	de4ff0ef          	jal	80002ee6 <bread>
    80003906:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003908:	3ff4f713          	andi	a4,s1,1023
    8000390c:	40ec87bb          	subw	a5,s9,a4
    80003910:	413a86bb          	subw	a3,s5,s3
    80003914:	8d3e                	mv	s10,a5
    80003916:	2781                	sext.w	a5,a5
    80003918:	0006861b          	sext.w	a2,a3
    8000391c:	faf671e3          	bgeu	a2,a5,800038be <readi+0x4c>
    80003920:	8d36                	mv	s10,a3
    80003922:	bf71                	j	800038be <readi+0x4c>
      brelse(bp);
    80003924:	854a                	mv	a0,s2
    80003926:	ec8ff0ef          	jal	80002fee <brelse>
      tot = -1;
    8000392a:	59fd                	li	s3,-1
      break;
    8000392c:	6946                	ld	s2,80(sp)
    8000392e:	7c02                	ld	s8,32(sp)
    80003930:	6ce2                	ld	s9,24(sp)
    80003932:	6d42                	ld	s10,16(sp)
    80003934:	6da2                	ld	s11,8(sp)
    80003936:	a831                	j	80003952 <readi+0xe0>
    80003938:	6946                	ld	s2,80(sp)
    8000393a:	7c02                	ld	s8,32(sp)
    8000393c:	6ce2                	ld	s9,24(sp)
    8000393e:	6d42                	ld	s10,16(sp)
    80003940:	6da2                	ld	s11,8(sp)
    80003942:	a801                	j	80003952 <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003944:	89d6                	mv	s3,s5
    80003946:	a031                	j	80003952 <readi+0xe0>
    80003948:	6946                	ld	s2,80(sp)
    8000394a:	7c02                	ld	s8,32(sp)
    8000394c:	6ce2                	ld	s9,24(sp)
    8000394e:	6d42                	ld	s10,16(sp)
    80003950:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003952:	0009851b          	sext.w	a0,s3
    80003956:	69a6                	ld	s3,72(sp)
}
    80003958:	70a6                	ld	ra,104(sp)
    8000395a:	7406                	ld	s0,96(sp)
    8000395c:	64e6                	ld	s1,88(sp)
    8000395e:	6a06                	ld	s4,64(sp)
    80003960:	7ae2                	ld	s5,56(sp)
    80003962:	7b42                	ld	s6,48(sp)
    80003964:	7ba2                	ld	s7,40(sp)
    80003966:	6165                	addi	sp,sp,112
    80003968:	8082                	ret
    return 0;
    8000396a:	4501                	li	a0,0
}
    8000396c:	8082                	ret

000000008000396e <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000396e:	457c                	lw	a5,76(a0)
    80003970:	10d7e063          	bltu	a5,a3,80003a70 <writei+0x102>
{
    80003974:	7159                	addi	sp,sp,-112
    80003976:	f486                	sd	ra,104(sp)
    80003978:	f0a2                	sd	s0,96(sp)
    8000397a:	e8ca                	sd	s2,80(sp)
    8000397c:	e0d2                	sd	s4,64(sp)
    8000397e:	fc56                	sd	s5,56(sp)
    80003980:	f85a                	sd	s6,48(sp)
    80003982:	f45e                	sd	s7,40(sp)
    80003984:	1880                	addi	s0,sp,112
    80003986:	8aaa                	mv	s5,a0
    80003988:	8bae                	mv	s7,a1
    8000398a:	8a32                	mv	s4,a2
    8000398c:	8936                	mv	s2,a3
    8000398e:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003990:	00e687bb          	addw	a5,a3,a4
    80003994:	0ed7e063          	bltu	a5,a3,80003a74 <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003998:	00043737          	lui	a4,0x43
    8000399c:	0cf76e63          	bltu	a4,a5,80003a78 <writei+0x10a>
    800039a0:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800039a2:	0a0b0f63          	beqz	s6,80003a60 <writei+0xf2>
    800039a6:	eca6                	sd	s1,88(sp)
    800039a8:	f062                	sd	s8,32(sp)
    800039aa:	ec66                	sd	s9,24(sp)
    800039ac:	e86a                	sd	s10,16(sp)
    800039ae:	e46e                	sd	s11,8(sp)
    800039b0:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800039b2:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800039b6:	5c7d                	li	s8,-1
    800039b8:	a825                	j	800039f0 <writei+0x82>
    800039ba:	020d1d93          	slli	s11,s10,0x20
    800039be:	020ddd93          	srli	s11,s11,0x20
    800039c2:	05848513          	addi	a0,s1,88
    800039c6:	86ee                	mv	a3,s11
    800039c8:	8652                	mv	a2,s4
    800039ca:	85de                	mv	a1,s7
    800039cc:	953a                	add	a0,a0,a4
    800039ce:	b5dfe0ef          	jal	8000252a <either_copyin>
    800039d2:	05850a63          	beq	a0,s8,80003a26 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    800039d6:	8526                	mv	a0,s1
    800039d8:	660000ef          	jal	80004038 <log_write>
    brelse(bp);
    800039dc:	8526                	mv	a0,s1
    800039de:	e10ff0ef          	jal	80002fee <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800039e2:	013d09bb          	addw	s3,s10,s3
    800039e6:	012d093b          	addw	s2,s10,s2
    800039ea:	9a6e                	add	s4,s4,s11
    800039ec:	0569f063          	bgeu	s3,s6,80003a2c <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    800039f0:	00a9559b          	srliw	a1,s2,0xa
    800039f4:	8556                	mv	a0,s5
    800039f6:	875ff0ef          	jal	8000326a <bmap>
    800039fa:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800039fe:	c59d                	beqz	a1,80003a2c <writei+0xbe>
    bp = bread(ip->dev, addr);
    80003a00:	000aa503          	lw	a0,0(s5)
    80003a04:	ce2ff0ef          	jal	80002ee6 <bread>
    80003a08:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003a0a:	3ff97713          	andi	a4,s2,1023
    80003a0e:	40ec87bb          	subw	a5,s9,a4
    80003a12:	413b06bb          	subw	a3,s6,s3
    80003a16:	8d3e                	mv	s10,a5
    80003a18:	2781                	sext.w	a5,a5
    80003a1a:	0006861b          	sext.w	a2,a3
    80003a1e:	f8f67ee3          	bgeu	a2,a5,800039ba <writei+0x4c>
    80003a22:	8d36                	mv	s10,a3
    80003a24:	bf59                	j	800039ba <writei+0x4c>
      brelse(bp);
    80003a26:	8526                	mv	a0,s1
    80003a28:	dc6ff0ef          	jal	80002fee <brelse>
  }

  if(off > ip->size)
    80003a2c:	04caa783          	lw	a5,76(s5)
    80003a30:	0327fa63          	bgeu	a5,s2,80003a64 <writei+0xf6>
    ip->size = off;
    80003a34:	052aa623          	sw	s2,76(s5)
    80003a38:	64e6                	ld	s1,88(sp)
    80003a3a:	7c02                	ld	s8,32(sp)
    80003a3c:	6ce2                	ld	s9,24(sp)
    80003a3e:	6d42                	ld	s10,16(sp)
    80003a40:	6da2                	ld	s11,8(sp)

  /* write the i-node back to disk even if the size didn't change */
  /* because the loop above might have called bmap() and added a new */
  /* block to ip->addrs[]. */
  iupdate(ip);
    80003a42:	8556                	mv	a0,s5
    80003a44:	b27ff0ef          	jal	8000356a <iupdate>

  return tot;
    80003a48:	0009851b          	sext.w	a0,s3
    80003a4c:	69a6                	ld	s3,72(sp)
}
    80003a4e:	70a6                	ld	ra,104(sp)
    80003a50:	7406                	ld	s0,96(sp)
    80003a52:	6946                	ld	s2,80(sp)
    80003a54:	6a06                	ld	s4,64(sp)
    80003a56:	7ae2                	ld	s5,56(sp)
    80003a58:	7b42                	ld	s6,48(sp)
    80003a5a:	7ba2                	ld	s7,40(sp)
    80003a5c:	6165                	addi	sp,sp,112
    80003a5e:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003a60:	89da                	mv	s3,s6
    80003a62:	b7c5                	j	80003a42 <writei+0xd4>
    80003a64:	64e6                	ld	s1,88(sp)
    80003a66:	7c02                	ld	s8,32(sp)
    80003a68:	6ce2                	ld	s9,24(sp)
    80003a6a:	6d42                	ld	s10,16(sp)
    80003a6c:	6da2                	ld	s11,8(sp)
    80003a6e:	bfd1                	j	80003a42 <writei+0xd4>
    return -1;
    80003a70:	557d                	li	a0,-1
}
    80003a72:	8082                	ret
    return -1;
    80003a74:	557d                	li	a0,-1
    80003a76:	bfe1                	j	80003a4e <writei+0xe0>
    return -1;
    80003a78:	557d                	li	a0,-1
    80003a7a:	bfd1                	j	80003a4e <writei+0xe0>

0000000080003a7c <namecmp>:

/* Directories */

int
namecmp(const char *s, const char *t)
{
    80003a7c:	1141                	addi	sp,sp,-16
    80003a7e:	e406                	sd	ra,8(sp)
    80003a80:	e022                	sd	s0,0(sp)
    80003a82:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003a84:	4639                	li	a2,14
    80003a86:	ceafd0ef          	jal	80000f70 <strncmp>
}
    80003a8a:	60a2                	ld	ra,8(sp)
    80003a8c:	6402                	ld	s0,0(sp)
    80003a8e:	0141                	addi	sp,sp,16
    80003a90:	8082                	ret

0000000080003a92 <dirlookup>:

/* Look for a directory entry in a directory. */
/* If found, set *poff to byte offset of entry. */
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003a92:	7139                	addi	sp,sp,-64
    80003a94:	fc06                	sd	ra,56(sp)
    80003a96:	f822                	sd	s0,48(sp)
    80003a98:	f426                	sd	s1,40(sp)
    80003a9a:	f04a                	sd	s2,32(sp)
    80003a9c:	ec4e                	sd	s3,24(sp)
    80003a9e:	e852                	sd	s4,16(sp)
    80003aa0:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003aa2:	04451703          	lh	a4,68(a0)
    80003aa6:	4785                	li	a5,1
    80003aa8:	00f71a63          	bne	a4,a5,80003abc <dirlookup+0x2a>
    80003aac:	892a                	mv	s2,a0
    80003aae:	89ae                	mv	s3,a1
    80003ab0:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ab2:	457c                	lw	a5,76(a0)
    80003ab4:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003ab6:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ab8:	e39d                	bnez	a5,80003ade <dirlookup+0x4c>
    80003aba:	a095                	j	80003b1e <dirlookup+0x8c>
    panic("dirlookup not DIR");
    80003abc:	00005517          	auipc	a0,0x5
    80003ac0:	c8c50513          	addi	a0,a0,-884 # 80008748 <etext+0x748>
    80003ac4:	cd1fc0ef          	jal	80000794 <panic>
      panic("dirlookup read");
    80003ac8:	00005517          	auipc	a0,0x5
    80003acc:	c9850513          	addi	a0,a0,-872 # 80008760 <etext+0x760>
    80003ad0:	cc5fc0ef          	jal	80000794 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ad4:	24c1                	addiw	s1,s1,16
    80003ad6:	04c92783          	lw	a5,76(s2)
    80003ada:	04f4f163          	bgeu	s1,a5,80003b1c <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ade:	4741                	li	a4,16
    80003ae0:	86a6                	mv	a3,s1
    80003ae2:	fc040613          	addi	a2,s0,-64
    80003ae6:	4581                	li	a1,0
    80003ae8:	854a                	mv	a0,s2
    80003aea:	d89ff0ef          	jal	80003872 <readi>
    80003aee:	47c1                	li	a5,16
    80003af0:	fcf51ce3          	bne	a0,a5,80003ac8 <dirlookup+0x36>
    if(de.inum == 0)
    80003af4:	fc045783          	lhu	a5,-64(s0)
    80003af8:	dff1                	beqz	a5,80003ad4 <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    80003afa:	fc240593          	addi	a1,s0,-62
    80003afe:	854e                	mv	a0,s3
    80003b00:	f7dff0ef          	jal	80003a7c <namecmp>
    80003b04:	f961                	bnez	a0,80003ad4 <dirlookup+0x42>
      if(poff)
    80003b06:	000a0463          	beqz	s4,80003b0e <dirlookup+0x7c>
        *poff = off;
    80003b0a:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80003b0e:	fc045583          	lhu	a1,-64(s0)
    80003b12:	00092503          	lw	a0,0(s2)
    80003b16:	829ff0ef          	jal	8000333e <iget>
    80003b1a:	a011                	j	80003b1e <dirlookup+0x8c>
  return 0;
    80003b1c:	4501                	li	a0,0
}
    80003b1e:	70e2                	ld	ra,56(sp)
    80003b20:	7442                	ld	s0,48(sp)
    80003b22:	74a2                	ld	s1,40(sp)
    80003b24:	7902                	ld	s2,32(sp)
    80003b26:	69e2                	ld	s3,24(sp)
    80003b28:	6a42                	ld	s4,16(sp)
    80003b2a:	6121                	addi	sp,sp,64
    80003b2c:	8082                	ret

0000000080003b2e <namex>:
/* If parent != 0, return the inode for the parent and copy the final */
/* path element into name, which must have room for DIRSIZ bytes. */
/* Must be called inside a transaction since it calls iput(). */
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003b2e:	711d                	addi	sp,sp,-96
    80003b30:	ec86                	sd	ra,88(sp)
    80003b32:	e8a2                	sd	s0,80(sp)
    80003b34:	e4a6                	sd	s1,72(sp)
    80003b36:	e0ca                	sd	s2,64(sp)
    80003b38:	fc4e                	sd	s3,56(sp)
    80003b3a:	f852                	sd	s4,48(sp)
    80003b3c:	f456                	sd	s5,40(sp)
    80003b3e:	f05a                	sd	s6,32(sp)
    80003b40:	ec5e                	sd	s7,24(sp)
    80003b42:	e862                	sd	s8,16(sp)
    80003b44:	e466                	sd	s9,8(sp)
    80003b46:	1080                	addi	s0,sp,96
    80003b48:	84aa                	mv	s1,a0
    80003b4a:	8b2e                	mv	s6,a1
    80003b4c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003b4e:	00054703          	lbu	a4,0(a0)
    80003b52:	02f00793          	li	a5,47
    80003b56:	00f70e63          	beq	a4,a5,80003b72 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003b5a:	832fe0ef          	jal	80001b8c <myproc>
    80003b5e:	15053503          	ld	a0,336(a0)
    80003b62:	a87ff0ef          	jal	800035e8 <idup>
    80003b66:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003b68:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80003b6c:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003b6e:	4b85                	li	s7,1
    80003b70:	a871                	j	80003c0c <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    80003b72:	4585                	li	a1,1
    80003b74:	4505                	li	a0,1
    80003b76:	fc8ff0ef          	jal	8000333e <iget>
    80003b7a:	8a2a                	mv	s4,a0
    80003b7c:	b7f5                	j	80003b68 <namex+0x3a>
      iunlockput(ip);
    80003b7e:	8552                	mv	a0,s4
    80003b80:	ca9ff0ef          	jal	80003828 <iunlockput>
      return 0;
    80003b84:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003b86:	8552                	mv	a0,s4
    80003b88:	60e6                	ld	ra,88(sp)
    80003b8a:	6446                	ld	s0,80(sp)
    80003b8c:	64a6                	ld	s1,72(sp)
    80003b8e:	6906                	ld	s2,64(sp)
    80003b90:	79e2                	ld	s3,56(sp)
    80003b92:	7a42                	ld	s4,48(sp)
    80003b94:	7aa2                	ld	s5,40(sp)
    80003b96:	7b02                	ld	s6,32(sp)
    80003b98:	6be2                	ld	s7,24(sp)
    80003b9a:	6c42                	ld	s8,16(sp)
    80003b9c:	6ca2                	ld	s9,8(sp)
    80003b9e:	6125                	addi	sp,sp,96
    80003ba0:	8082                	ret
      iunlock(ip);
    80003ba2:	8552                	mv	a0,s4
    80003ba4:	b29ff0ef          	jal	800036cc <iunlock>
      return ip;
    80003ba8:	bff9                	j	80003b86 <namex+0x58>
      iunlockput(ip);
    80003baa:	8552                	mv	a0,s4
    80003bac:	c7dff0ef          	jal	80003828 <iunlockput>
      return 0;
    80003bb0:	8a4e                	mv	s4,s3
    80003bb2:	bfd1                	j	80003b86 <namex+0x58>
  len = path - s;
    80003bb4:	40998633          	sub	a2,s3,s1
    80003bb8:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80003bbc:	099c5063          	bge	s8,s9,80003c3c <namex+0x10e>
    memmove(name, s, DIRSIZ);
    80003bc0:	4639                	li	a2,14
    80003bc2:	85a6                	mv	a1,s1
    80003bc4:	8556                	mv	a0,s5
    80003bc6:	b3afd0ef          	jal	80000f00 <memmove>
    80003bca:	84ce                	mv	s1,s3
  while(*path == '/')
    80003bcc:	0004c783          	lbu	a5,0(s1)
    80003bd0:	01279763          	bne	a5,s2,80003bde <namex+0xb0>
    path++;
    80003bd4:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003bd6:	0004c783          	lbu	a5,0(s1)
    80003bda:	ff278de3          	beq	a5,s2,80003bd4 <namex+0xa6>
    ilock(ip);
    80003bde:	8552                	mv	a0,s4
    80003be0:	a3fff0ef          	jal	8000361e <ilock>
    if(ip->type != T_DIR){
    80003be4:	044a1783          	lh	a5,68(s4)
    80003be8:	f9779be3          	bne	a5,s7,80003b7e <namex+0x50>
    if(nameiparent && *path == '\0'){
    80003bec:	000b0563          	beqz	s6,80003bf6 <namex+0xc8>
    80003bf0:	0004c783          	lbu	a5,0(s1)
    80003bf4:	d7dd                	beqz	a5,80003ba2 <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003bf6:	4601                	li	a2,0
    80003bf8:	85d6                	mv	a1,s5
    80003bfa:	8552                	mv	a0,s4
    80003bfc:	e97ff0ef          	jal	80003a92 <dirlookup>
    80003c00:	89aa                	mv	s3,a0
    80003c02:	d545                	beqz	a0,80003baa <namex+0x7c>
    iunlockput(ip);
    80003c04:	8552                	mv	a0,s4
    80003c06:	c23ff0ef          	jal	80003828 <iunlockput>
    ip = next;
    80003c0a:	8a4e                	mv	s4,s3
  while(*path == '/')
    80003c0c:	0004c783          	lbu	a5,0(s1)
    80003c10:	01279763          	bne	a5,s2,80003c1e <namex+0xf0>
    path++;
    80003c14:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003c16:	0004c783          	lbu	a5,0(s1)
    80003c1a:	ff278de3          	beq	a5,s2,80003c14 <namex+0xe6>
  if(*path == 0)
    80003c1e:	cb8d                	beqz	a5,80003c50 <namex+0x122>
  while(*path != '/' && *path != 0)
    80003c20:	0004c783          	lbu	a5,0(s1)
    80003c24:	89a6                	mv	s3,s1
  len = path - s;
    80003c26:	4c81                	li	s9,0
    80003c28:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80003c2a:	01278963          	beq	a5,s2,80003c3c <namex+0x10e>
    80003c2e:	d3d9                	beqz	a5,80003bb4 <namex+0x86>
    path++;
    80003c30:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80003c32:	0009c783          	lbu	a5,0(s3)
    80003c36:	ff279ce3          	bne	a5,s2,80003c2e <namex+0x100>
    80003c3a:	bfad                	j	80003bb4 <namex+0x86>
    memmove(name, s, len);
    80003c3c:	2601                	sext.w	a2,a2
    80003c3e:	85a6                	mv	a1,s1
    80003c40:	8556                	mv	a0,s5
    80003c42:	abefd0ef          	jal	80000f00 <memmove>
    name[len] = 0;
    80003c46:	9cd6                	add	s9,s9,s5
    80003c48:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003c4c:	84ce                	mv	s1,s3
    80003c4e:	bfbd                	j	80003bcc <namex+0x9e>
  if(nameiparent){
    80003c50:	f20b0be3          	beqz	s6,80003b86 <namex+0x58>
    iput(ip);
    80003c54:	8552                	mv	a0,s4
    80003c56:	b4bff0ef          	jal	800037a0 <iput>
    return 0;
    80003c5a:	4a01                	li	s4,0
    80003c5c:	b72d                	j	80003b86 <namex+0x58>

0000000080003c5e <dirlink>:
{
    80003c5e:	7139                	addi	sp,sp,-64
    80003c60:	fc06                	sd	ra,56(sp)
    80003c62:	f822                	sd	s0,48(sp)
    80003c64:	f04a                	sd	s2,32(sp)
    80003c66:	ec4e                	sd	s3,24(sp)
    80003c68:	e852                	sd	s4,16(sp)
    80003c6a:	0080                	addi	s0,sp,64
    80003c6c:	892a                	mv	s2,a0
    80003c6e:	8a2e                	mv	s4,a1
    80003c70:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003c72:	4601                	li	a2,0
    80003c74:	e1fff0ef          	jal	80003a92 <dirlookup>
    80003c78:	e535                	bnez	a0,80003ce4 <dirlink+0x86>
    80003c7a:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c7c:	04c92483          	lw	s1,76(s2)
    80003c80:	c48d                	beqz	s1,80003caa <dirlink+0x4c>
    80003c82:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c84:	4741                	li	a4,16
    80003c86:	86a6                	mv	a3,s1
    80003c88:	fc040613          	addi	a2,s0,-64
    80003c8c:	4581                	li	a1,0
    80003c8e:	854a                	mv	a0,s2
    80003c90:	be3ff0ef          	jal	80003872 <readi>
    80003c94:	47c1                	li	a5,16
    80003c96:	04f51b63          	bne	a0,a5,80003cec <dirlink+0x8e>
    if(de.inum == 0)
    80003c9a:	fc045783          	lhu	a5,-64(s0)
    80003c9e:	c791                	beqz	a5,80003caa <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ca0:	24c1                	addiw	s1,s1,16
    80003ca2:	04c92783          	lw	a5,76(s2)
    80003ca6:	fcf4efe3          	bltu	s1,a5,80003c84 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003caa:	4639                	li	a2,14
    80003cac:	85d2                	mv	a1,s4
    80003cae:	fc240513          	addi	a0,s0,-62
    80003cb2:	af4fd0ef          	jal	80000fa6 <strncpy>
  de.inum = inum;
    80003cb6:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003cba:	4741                	li	a4,16
    80003cbc:	86a6                	mv	a3,s1
    80003cbe:	fc040613          	addi	a2,s0,-64
    80003cc2:	4581                	li	a1,0
    80003cc4:	854a                	mv	a0,s2
    80003cc6:	ca9ff0ef          	jal	8000396e <writei>
    80003cca:	1541                	addi	a0,a0,-16
    80003ccc:	00a03533          	snez	a0,a0
    80003cd0:	40a00533          	neg	a0,a0
    80003cd4:	74a2                	ld	s1,40(sp)
}
    80003cd6:	70e2                	ld	ra,56(sp)
    80003cd8:	7442                	ld	s0,48(sp)
    80003cda:	7902                	ld	s2,32(sp)
    80003cdc:	69e2                	ld	s3,24(sp)
    80003cde:	6a42                	ld	s4,16(sp)
    80003ce0:	6121                	addi	sp,sp,64
    80003ce2:	8082                	ret
    iput(ip);
    80003ce4:	abdff0ef          	jal	800037a0 <iput>
    return -1;
    80003ce8:	557d                	li	a0,-1
    80003cea:	b7f5                	j	80003cd6 <dirlink+0x78>
      panic("dirlink read");
    80003cec:	00005517          	auipc	a0,0x5
    80003cf0:	a8450513          	addi	a0,a0,-1404 # 80008770 <etext+0x770>
    80003cf4:	aa1fc0ef          	jal	80000794 <panic>

0000000080003cf8 <namei>:

struct inode*
namei(char *path)
{
    80003cf8:	1101                	addi	sp,sp,-32
    80003cfa:	ec06                	sd	ra,24(sp)
    80003cfc:	e822                	sd	s0,16(sp)
    80003cfe:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003d00:	fe040613          	addi	a2,s0,-32
    80003d04:	4581                	li	a1,0
    80003d06:	e29ff0ef          	jal	80003b2e <namex>
}
    80003d0a:	60e2                	ld	ra,24(sp)
    80003d0c:	6442                	ld	s0,16(sp)
    80003d0e:	6105                	addi	sp,sp,32
    80003d10:	8082                	ret

0000000080003d12 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003d12:	1141                	addi	sp,sp,-16
    80003d14:	e406                	sd	ra,8(sp)
    80003d16:	e022                	sd	s0,0(sp)
    80003d18:	0800                	addi	s0,sp,16
    80003d1a:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003d1c:	4585                	li	a1,1
    80003d1e:	e11ff0ef          	jal	80003b2e <namex>
}
    80003d22:	60a2                	ld	ra,8(sp)
    80003d24:	6402                	ld	s0,0(sp)
    80003d26:	0141                	addi	sp,sp,16
    80003d28:	8082                	ret

0000000080003d2a <write_head>:
/* Write in-memory log header to disk. */
/* This is the true point at which the */
/* current transaction commits. */
static void
write_head(void)
{
    80003d2a:	1101                	addi	sp,sp,-32
    80003d2c:	ec06                	sd	ra,24(sp)
    80003d2e:	e822                	sd	s0,16(sp)
    80003d30:	e426                	sd	s1,8(sp)
    80003d32:	e04a                	sd	s2,0(sp)
    80003d34:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003d36:	00041917          	auipc	s2,0x41
    80003d3a:	8a290913          	addi	s2,s2,-1886 # 800445d8 <log>
    80003d3e:	01892583          	lw	a1,24(s2)
    80003d42:	02892503          	lw	a0,40(s2)
    80003d46:	9a0ff0ef          	jal	80002ee6 <bread>
    80003d4a:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003d4c:	02c92603          	lw	a2,44(s2)
    80003d50:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003d52:	00c05f63          	blez	a2,80003d70 <write_head+0x46>
    80003d56:	00041717          	auipc	a4,0x41
    80003d5a:	8b270713          	addi	a4,a4,-1870 # 80044608 <log+0x30>
    80003d5e:	87aa                	mv	a5,a0
    80003d60:	060a                	slli	a2,a2,0x2
    80003d62:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003d64:	4314                	lw	a3,0(a4)
    80003d66:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003d68:	0711                	addi	a4,a4,4
    80003d6a:	0791                	addi	a5,a5,4
    80003d6c:	fec79ce3          	bne	a5,a2,80003d64 <write_head+0x3a>
  }
  bwrite(buf);
    80003d70:	8526                	mv	a0,s1
    80003d72:	a4aff0ef          	jal	80002fbc <bwrite>
  brelse(buf);
    80003d76:	8526                	mv	a0,s1
    80003d78:	a76ff0ef          	jal	80002fee <brelse>
}
    80003d7c:	60e2                	ld	ra,24(sp)
    80003d7e:	6442                	ld	s0,16(sp)
    80003d80:	64a2                	ld	s1,8(sp)
    80003d82:	6902                	ld	s2,0(sp)
    80003d84:	6105                	addi	sp,sp,32
    80003d86:	8082                	ret

0000000080003d88 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d88:	00041797          	auipc	a5,0x41
    80003d8c:	87c7a783          	lw	a5,-1924(a5) # 80044604 <log+0x2c>
    80003d90:	08f05f63          	blez	a5,80003e2e <install_trans+0xa6>
{
    80003d94:	7139                	addi	sp,sp,-64
    80003d96:	fc06                	sd	ra,56(sp)
    80003d98:	f822                	sd	s0,48(sp)
    80003d9a:	f426                	sd	s1,40(sp)
    80003d9c:	f04a                	sd	s2,32(sp)
    80003d9e:	ec4e                	sd	s3,24(sp)
    80003da0:	e852                	sd	s4,16(sp)
    80003da2:	e456                	sd	s5,8(sp)
    80003da4:	e05a                	sd	s6,0(sp)
    80003da6:	0080                	addi	s0,sp,64
    80003da8:	8b2a                	mv	s6,a0
    80003daa:	00041a97          	auipc	s5,0x41
    80003dae:	85ea8a93          	addi	s5,s5,-1954 # 80044608 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003db2:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); /* read log block */
    80003db4:	00041997          	auipc	s3,0x41
    80003db8:	82498993          	addi	s3,s3,-2012 # 800445d8 <log>
    80003dbc:	a829                	j	80003dd6 <install_trans+0x4e>
    brelse(lbuf);
    80003dbe:	854a                	mv	a0,s2
    80003dc0:	a2eff0ef          	jal	80002fee <brelse>
    brelse(dbuf);
    80003dc4:	8526                	mv	a0,s1
    80003dc6:	a28ff0ef          	jal	80002fee <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003dca:	2a05                	addiw	s4,s4,1
    80003dcc:	0a91                	addi	s5,s5,4
    80003dce:	02c9a783          	lw	a5,44(s3)
    80003dd2:	04fa5463          	bge	s4,a5,80003e1a <install_trans+0x92>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); /* read log block */
    80003dd6:	0189a583          	lw	a1,24(s3)
    80003dda:	014585bb          	addw	a1,a1,s4
    80003dde:	2585                	addiw	a1,a1,1
    80003de0:	0289a503          	lw	a0,40(s3)
    80003de4:	902ff0ef          	jal	80002ee6 <bread>
    80003de8:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); /* read dst */
    80003dea:	000aa583          	lw	a1,0(s5)
    80003dee:	0289a503          	lw	a0,40(s3)
    80003df2:	8f4ff0ef          	jal	80002ee6 <bread>
    80003df6:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  /* copy block to dst */
    80003df8:	40000613          	li	a2,1024
    80003dfc:	05890593          	addi	a1,s2,88
    80003e00:	05850513          	addi	a0,a0,88
    80003e04:	8fcfd0ef          	jal	80000f00 <memmove>
    bwrite(dbuf);  /* write dst to disk */
    80003e08:	8526                	mv	a0,s1
    80003e0a:	9b2ff0ef          	jal	80002fbc <bwrite>
    if(recovering == 0)
    80003e0e:	fa0b18e3          	bnez	s6,80003dbe <install_trans+0x36>
      bunpin(dbuf);
    80003e12:	8526                	mv	a0,s1
    80003e14:	a96ff0ef          	jal	800030aa <bunpin>
    80003e18:	b75d                	j	80003dbe <install_trans+0x36>
}
    80003e1a:	70e2                	ld	ra,56(sp)
    80003e1c:	7442                	ld	s0,48(sp)
    80003e1e:	74a2                	ld	s1,40(sp)
    80003e20:	7902                	ld	s2,32(sp)
    80003e22:	69e2                	ld	s3,24(sp)
    80003e24:	6a42                	ld	s4,16(sp)
    80003e26:	6aa2                	ld	s5,8(sp)
    80003e28:	6b02                	ld	s6,0(sp)
    80003e2a:	6121                	addi	sp,sp,64
    80003e2c:	8082                	ret
    80003e2e:	8082                	ret

0000000080003e30 <initlog>:
{
    80003e30:	7179                	addi	sp,sp,-48
    80003e32:	f406                	sd	ra,40(sp)
    80003e34:	f022                	sd	s0,32(sp)
    80003e36:	ec26                	sd	s1,24(sp)
    80003e38:	e84a                	sd	s2,16(sp)
    80003e3a:	e44e                	sd	s3,8(sp)
    80003e3c:	1800                	addi	s0,sp,48
    80003e3e:	892a                	mv	s2,a0
    80003e40:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003e42:	00040497          	auipc	s1,0x40
    80003e46:	79648493          	addi	s1,s1,1942 # 800445d8 <log>
    80003e4a:	00005597          	auipc	a1,0x5
    80003e4e:	93658593          	addi	a1,a1,-1738 # 80008780 <etext+0x780>
    80003e52:	8526                	mv	a0,s1
    80003e54:	efdfc0ef          	jal	80000d50 <initlock>
  log.start = sb->logstart;
    80003e58:	0149a583          	lw	a1,20(s3)
    80003e5c:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    80003e5e:	0109a783          	lw	a5,16(s3)
    80003e62:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    80003e64:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003e68:	854a                	mv	a0,s2
    80003e6a:	87cff0ef          	jal	80002ee6 <bread>
  log.lh.n = lh->n;
    80003e6e:	4d30                	lw	a2,88(a0)
    80003e70:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003e72:	00c05f63          	blez	a2,80003e90 <initlog+0x60>
    80003e76:	87aa                	mv	a5,a0
    80003e78:	00040717          	auipc	a4,0x40
    80003e7c:	79070713          	addi	a4,a4,1936 # 80044608 <log+0x30>
    80003e80:	060a                	slli	a2,a2,0x2
    80003e82:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003e84:	4ff4                	lw	a3,92(a5)
    80003e86:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003e88:	0791                	addi	a5,a5,4
    80003e8a:	0711                	addi	a4,a4,4
    80003e8c:	fec79ce3          	bne	a5,a2,80003e84 <initlog+0x54>
  brelse(buf);
    80003e90:	95eff0ef          	jal	80002fee <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); /* if committed, copy from log to disk */
    80003e94:	4505                	li	a0,1
    80003e96:	ef3ff0ef          	jal	80003d88 <install_trans>
  log.lh.n = 0;
    80003e9a:	00040797          	auipc	a5,0x40
    80003e9e:	7607a523          	sw	zero,1898(a5) # 80044604 <log+0x2c>
  write_head(); /* clear the log */
    80003ea2:	e89ff0ef          	jal	80003d2a <write_head>
}
    80003ea6:	70a2                	ld	ra,40(sp)
    80003ea8:	7402                	ld	s0,32(sp)
    80003eaa:	64e2                	ld	s1,24(sp)
    80003eac:	6942                	ld	s2,16(sp)
    80003eae:	69a2                	ld	s3,8(sp)
    80003eb0:	6145                	addi	sp,sp,48
    80003eb2:	8082                	ret

0000000080003eb4 <begin_op>:
}

/* called at the start of each FS system call. */
void
begin_op(void)
{
    80003eb4:	1101                	addi	sp,sp,-32
    80003eb6:	ec06                	sd	ra,24(sp)
    80003eb8:	e822                	sd	s0,16(sp)
    80003eba:	e426                	sd	s1,8(sp)
    80003ebc:	e04a                	sd	s2,0(sp)
    80003ebe:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003ec0:	00040517          	auipc	a0,0x40
    80003ec4:	71850513          	addi	a0,a0,1816 # 800445d8 <log>
    80003ec8:	f09fc0ef          	jal	80000dd0 <acquire>
  while(1){
    if(log.committing){
    80003ecc:	00040497          	auipc	s1,0x40
    80003ed0:	70c48493          	addi	s1,s1,1804 # 800445d8 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80003ed4:	4979                	li	s2,30
    80003ed6:	a029                	j	80003ee0 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003ed8:	85a6                	mv	a1,s1
    80003eda:	8526                	mv	a0,s1
    80003edc:	aa2fe0ef          	jal	8000217e <sleep>
    if(log.committing){
    80003ee0:	50dc                	lw	a5,36(s1)
    80003ee2:	fbfd                	bnez	a5,80003ed8 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80003ee4:	5098                	lw	a4,32(s1)
    80003ee6:	2705                	addiw	a4,a4,1
    80003ee8:	0027179b          	slliw	a5,a4,0x2
    80003eec:	9fb9                	addw	a5,a5,a4
    80003eee:	0017979b          	slliw	a5,a5,0x1
    80003ef2:	54d4                	lw	a3,44(s1)
    80003ef4:	9fb5                	addw	a5,a5,a3
    80003ef6:	00f95763          	bge	s2,a5,80003f04 <begin_op+0x50>
      /* this op might exhaust log space; wait for commit. */
      sleep(&log, &log.lock);
    80003efa:	85a6                	mv	a1,s1
    80003efc:	8526                	mv	a0,s1
    80003efe:	a80fe0ef          	jal	8000217e <sleep>
    80003f02:	bff9                	j	80003ee0 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003f04:	00040517          	auipc	a0,0x40
    80003f08:	6d450513          	addi	a0,a0,1748 # 800445d8 <log>
    80003f0c:	d118                	sw	a4,32(a0)
      release(&log.lock);
    80003f0e:	f5bfc0ef          	jal	80000e68 <release>
      break;
    }
  }
}
    80003f12:	60e2                	ld	ra,24(sp)
    80003f14:	6442                	ld	s0,16(sp)
    80003f16:	64a2                	ld	s1,8(sp)
    80003f18:	6902                	ld	s2,0(sp)
    80003f1a:	6105                	addi	sp,sp,32
    80003f1c:	8082                	ret

0000000080003f1e <end_op>:

/* called at the end of each FS system call. */
/* commits if this was the last outstanding operation. */
void
end_op(void)
{
    80003f1e:	7139                	addi	sp,sp,-64
    80003f20:	fc06                	sd	ra,56(sp)
    80003f22:	f822                	sd	s0,48(sp)
    80003f24:	f426                	sd	s1,40(sp)
    80003f26:	f04a                	sd	s2,32(sp)
    80003f28:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003f2a:	00040497          	auipc	s1,0x40
    80003f2e:	6ae48493          	addi	s1,s1,1710 # 800445d8 <log>
    80003f32:	8526                	mv	a0,s1
    80003f34:	e9dfc0ef          	jal	80000dd0 <acquire>
  log.outstanding -= 1;
    80003f38:	509c                	lw	a5,32(s1)
    80003f3a:	37fd                	addiw	a5,a5,-1
    80003f3c:	0007891b          	sext.w	s2,a5
    80003f40:	d09c                	sw	a5,32(s1)
  if(log.committing)
    80003f42:	50dc                	lw	a5,36(s1)
    80003f44:	ef9d                	bnez	a5,80003f82 <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80003f46:	04091763          	bnez	s2,80003f94 <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003f4a:	00040497          	auipc	s1,0x40
    80003f4e:	68e48493          	addi	s1,s1,1678 # 800445d8 <log>
    80003f52:	4785                	li	a5,1
    80003f54:	d0dc                	sw	a5,36(s1)
    /* begin_op() may be waiting for log space, */
    /* and decrementing log.outstanding has decreased */
    /* the amount of reserved space. */
    wakeup(&log);
  }
  release(&log.lock);
    80003f56:	8526                	mv	a0,s1
    80003f58:	f11fc0ef          	jal	80000e68 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003f5c:	54dc                	lw	a5,44(s1)
    80003f5e:	04f04b63          	bgtz	a5,80003fb4 <end_op+0x96>
    acquire(&log.lock);
    80003f62:	00040497          	auipc	s1,0x40
    80003f66:	67648493          	addi	s1,s1,1654 # 800445d8 <log>
    80003f6a:	8526                	mv	a0,s1
    80003f6c:	e65fc0ef          	jal	80000dd0 <acquire>
    log.committing = 0;
    80003f70:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    80003f74:	8526                	mv	a0,s1
    80003f76:	a54fe0ef          	jal	800021ca <wakeup>
    release(&log.lock);
    80003f7a:	8526                	mv	a0,s1
    80003f7c:	eedfc0ef          	jal	80000e68 <release>
}
    80003f80:	a025                	j	80003fa8 <end_op+0x8a>
    80003f82:	ec4e                	sd	s3,24(sp)
    80003f84:	e852                	sd	s4,16(sp)
    80003f86:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003f88:	00005517          	auipc	a0,0x5
    80003f8c:	80050513          	addi	a0,a0,-2048 # 80008788 <etext+0x788>
    80003f90:	805fc0ef          	jal	80000794 <panic>
    wakeup(&log);
    80003f94:	00040497          	auipc	s1,0x40
    80003f98:	64448493          	addi	s1,s1,1604 # 800445d8 <log>
    80003f9c:	8526                	mv	a0,s1
    80003f9e:	a2cfe0ef          	jal	800021ca <wakeup>
  release(&log.lock);
    80003fa2:	8526                	mv	a0,s1
    80003fa4:	ec5fc0ef          	jal	80000e68 <release>
}
    80003fa8:	70e2                	ld	ra,56(sp)
    80003faa:	7442                	ld	s0,48(sp)
    80003fac:	74a2                	ld	s1,40(sp)
    80003fae:	7902                	ld	s2,32(sp)
    80003fb0:	6121                	addi	sp,sp,64
    80003fb2:	8082                	ret
    80003fb4:	ec4e                	sd	s3,24(sp)
    80003fb6:	e852                	sd	s4,16(sp)
    80003fb8:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003fba:	00040a97          	auipc	s5,0x40
    80003fbe:	64ea8a93          	addi	s5,s5,1614 # 80044608 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); /* log block */
    80003fc2:	00040a17          	auipc	s4,0x40
    80003fc6:	616a0a13          	addi	s4,s4,1558 # 800445d8 <log>
    80003fca:	018a2583          	lw	a1,24(s4)
    80003fce:	012585bb          	addw	a1,a1,s2
    80003fd2:	2585                	addiw	a1,a1,1
    80003fd4:	028a2503          	lw	a0,40(s4)
    80003fd8:	f0ffe0ef          	jal	80002ee6 <bread>
    80003fdc:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); /* cache block */
    80003fde:	000aa583          	lw	a1,0(s5)
    80003fe2:	028a2503          	lw	a0,40(s4)
    80003fe6:	f01fe0ef          	jal	80002ee6 <bread>
    80003fea:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003fec:	40000613          	li	a2,1024
    80003ff0:	05850593          	addi	a1,a0,88
    80003ff4:	05848513          	addi	a0,s1,88
    80003ff8:	f09fc0ef          	jal	80000f00 <memmove>
    bwrite(to);  /* write the log */
    80003ffc:	8526                	mv	a0,s1
    80003ffe:	fbffe0ef          	jal	80002fbc <bwrite>
    brelse(from);
    80004002:	854e                	mv	a0,s3
    80004004:	febfe0ef          	jal	80002fee <brelse>
    brelse(to);
    80004008:	8526                	mv	a0,s1
    8000400a:	fe5fe0ef          	jal	80002fee <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000400e:	2905                	addiw	s2,s2,1
    80004010:	0a91                	addi	s5,s5,4
    80004012:	02ca2783          	lw	a5,44(s4)
    80004016:	faf94ae3          	blt	s2,a5,80003fca <end_op+0xac>
    write_log();     /* Write modified blocks from cache to log */
    write_head();    /* Write header to disk -- the real commit */
    8000401a:	d11ff0ef          	jal	80003d2a <write_head>
    install_trans(0); /* Now install writes to home locations */
    8000401e:	4501                	li	a0,0
    80004020:	d69ff0ef          	jal	80003d88 <install_trans>
    log.lh.n = 0;
    80004024:	00040797          	auipc	a5,0x40
    80004028:	5e07a023          	sw	zero,1504(a5) # 80044604 <log+0x2c>
    write_head();    /* Erase the transaction from the log */
    8000402c:	cffff0ef          	jal	80003d2a <write_head>
    80004030:	69e2                	ld	s3,24(sp)
    80004032:	6a42                	ld	s4,16(sp)
    80004034:	6aa2                	ld	s5,8(sp)
    80004036:	b735                	j	80003f62 <end_op+0x44>

0000000080004038 <log_write>:
/*   modify bp->data[] */
/*   log_write(bp) */
/*   brelse(bp) */
void
log_write(struct buf *b)
{
    80004038:	1101                	addi	sp,sp,-32
    8000403a:	ec06                	sd	ra,24(sp)
    8000403c:	e822                	sd	s0,16(sp)
    8000403e:	e426                	sd	s1,8(sp)
    80004040:	e04a                	sd	s2,0(sp)
    80004042:	1000                	addi	s0,sp,32
    80004044:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004046:	00040917          	auipc	s2,0x40
    8000404a:	59290913          	addi	s2,s2,1426 # 800445d8 <log>
    8000404e:	854a                	mv	a0,s2
    80004050:	d81fc0ef          	jal	80000dd0 <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    80004054:	02c92603          	lw	a2,44(s2)
    80004058:	47f5                	li	a5,29
    8000405a:	06c7c363          	blt	a5,a2,800040c0 <log_write+0x88>
    8000405e:	00040797          	auipc	a5,0x40
    80004062:	5967a783          	lw	a5,1430(a5) # 800445f4 <log+0x1c>
    80004066:	37fd                	addiw	a5,a5,-1
    80004068:	04f65c63          	bge	a2,a5,800040c0 <log_write+0x88>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000406c:	00040797          	auipc	a5,0x40
    80004070:	58c7a783          	lw	a5,1420(a5) # 800445f8 <log+0x20>
    80004074:	04f05c63          	blez	a5,800040cc <log_write+0x94>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004078:	4781                	li	a5,0
    8000407a:	04c05f63          	blez	a2,800040d8 <log_write+0xa0>
    if (log.lh.block[i] == b->blockno)   /* log absorption */
    8000407e:	44cc                	lw	a1,12(s1)
    80004080:	00040717          	auipc	a4,0x40
    80004084:	58870713          	addi	a4,a4,1416 # 80044608 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80004088:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   /* log absorption */
    8000408a:	4314                	lw	a3,0(a4)
    8000408c:	04b68663          	beq	a3,a1,800040d8 <log_write+0xa0>
  for (i = 0; i < log.lh.n; i++) {
    80004090:	2785                	addiw	a5,a5,1
    80004092:	0711                	addi	a4,a4,4
    80004094:	fef61be3          	bne	a2,a5,8000408a <log_write+0x52>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004098:	0621                	addi	a2,a2,8
    8000409a:	060a                	slli	a2,a2,0x2
    8000409c:	00040797          	auipc	a5,0x40
    800040a0:	53c78793          	addi	a5,a5,1340 # 800445d8 <log>
    800040a4:	97b2                	add	a5,a5,a2
    800040a6:	44d8                	lw	a4,12(s1)
    800040a8:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  /* Add new block to log? */
    bpin(b);
    800040aa:	8526                	mv	a0,s1
    800040ac:	fcbfe0ef          	jal	80003076 <bpin>
    log.lh.n++;
    800040b0:	00040717          	auipc	a4,0x40
    800040b4:	52870713          	addi	a4,a4,1320 # 800445d8 <log>
    800040b8:	575c                	lw	a5,44(a4)
    800040ba:	2785                	addiw	a5,a5,1
    800040bc:	d75c                	sw	a5,44(a4)
    800040be:	a80d                	j	800040f0 <log_write+0xb8>
    panic("too big a transaction");
    800040c0:	00004517          	auipc	a0,0x4
    800040c4:	6d850513          	addi	a0,a0,1752 # 80008798 <etext+0x798>
    800040c8:	eccfc0ef          	jal	80000794 <panic>
    panic("log_write outside of trans");
    800040cc:	00004517          	auipc	a0,0x4
    800040d0:	6e450513          	addi	a0,a0,1764 # 800087b0 <etext+0x7b0>
    800040d4:	ec0fc0ef          	jal	80000794 <panic>
  log.lh.block[i] = b->blockno;
    800040d8:	00878693          	addi	a3,a5,8
    800040dc:	068a                	slli	a3,a3,0x2
    800040de:	00040717          	auipc	a4,0x40
    800040e2:	4fa70713          	addi	a4,a4,1274 # 800445d8 <log>
    800040e6:	9736                	add	a4,a4,a3
    800040e8:	44d4                	lw	a3,12(s1)
    800040ea:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  /* Add new block to log? */
    800040ec:	faf60fe3          	beq	a2,a5,800040aa <log_write+0x72>
  }
  release(&log.lock);
    800040f0:	00040517          	auipc	a0,0x40
    800040f4:	4e850513          	addi	a0,a0,1256 # 800445d8 <log>
    800040f8:	d71fc0ef          	jal	80000e68 <release>
}
    800040fc:	60e2                	ld	ra,24(sp)
    800040fe:	6442                	ld	s0,16(sp)
    80004100:	64a2                	ld	s1,8(sp)
    80004102:	6902                	ld	s2,0(sp)
    80004104:	6105                	addi	sp,sp,32
    80004106:	8082                	ret

0000000080004108 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004108:	1101                	addi	sp,sp,-32
    8000410a:	ec06                	sd	ra,24(sp)
    8000410c:	e822                	sd	s0,16(sp)
    8000410e:	e426                	sd	s1,8(sp)
    80004110:	e04a                	sd	s2,0(sp)
    80004112:	1000                	addi	s0,sp,32
    80004114:	84aa                	mv	s1,a0
    80004116:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004118:	00004597          	auipc	a1,0x4
    8000411c:	6b858593          	addi	a1,a1,1720 # 800087d0 <etext+0x7d0>
    80004120:	0521                	addi	a0,a0,8
    80004122:	c2ffc0ef          	jal	80000d50 <initlock>
  lk->name = name;
    80004126:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000412a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000412e:	0204a423          	sw	zero,40(s1)
}
    80004132:	60e2                	ld	ra,24(sp)
    80004134:	6442                	ld	s0,16(sp)
    80004136:	64a2                	ld	s1,8(sp)
    80004138:	6902                	ld	s2,0(sp)
    8000413a:	6105                	addi	sp,sp,32
    8000413c:	8082                	ret

000000008000413e <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000413e:	1101                	addi	sp,sp,-32
    80004140:	ec06                	sd	ra,24(sp)
    80004142:	e822                	sd	s0,16(sp)
    80004144:	e426                	sd	s1,8(sp)
    80004146:	e04a                	sd	s2,0(sp)
    80004148:	1000                	addi	s0,sp,32
    8000414a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000414c:	00850913          	addi	s2,a0,8
    80004150:	854a                	mv	a0,s2
    80004152:	c7ffc0ef          	jal	80000dd0 <acquire>
  while (lk->locked) {
    80004156:	409c                	lw	a5,0(s1)
    80004158:	c799                	beqz	a5,80004166 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    8000415a:	85ca                	mv	a1,s2
    8000415c:	8526                	mv	a0,s1
    8000415e:	820fe0ef          	jal	8000217e <sleep>
  while (lk->locked) {
    80004162:	409c                	lw	a5,0(s1)
    80004164:	fbfd                	bnez	a5,8000415a <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004166:	4785                	li	a5,1
    80004168:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    8000416a:	a23fd0ef          	jal	80001b8c <myproc>
    8000416e:	591c                	lw	a5,48(a0)
    80004170:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004172:	854a                	mv	a0,s2
    80004174:	cf5fc0ef          	jal	80000e68 <release>
}
    80004178:	60e2                	ld	ra,24(sp)
    8000417a:	6442                	ld	s0,16(sp)
    8000417c:	64a2                	ld	s1,8(sp)
    8000417e:	6902                	ld	s2,0(sp)
    80004180:	6105                	addi	sp,sp,32
    80004182:	8082                	ret

0000000080004184 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004184:	1101                	addi	sp,sp,-32
    80004186:	ec06                	sd	ra,24(sp)
    80004188:	e822                	sd	s0,16(sp)
    8000418a:	e426                	sd	s1,8(sp)
    8000418c:	e04a                	sd	s2,0(sp)
    8000418e:	1000                	addi	s0,sp,32
    80004190:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004192:	00850913          	addi	s2,a0,8
    80004196:	854a                	mv	a0,s2
    80004198:	c39fc0ef          	jal	80000dd0 <acquire>
  lk->locked = 0;
    8000419c:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800041a0:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800041a4:	8526                	mv	a0,s1
    800041a6:	824fe0ef          	jal	800021ca <wakeup>
  release(&lk->lk);
    800041aa:	854a                	mv	a0,s2
    800041ac:	cbdfc0ef          	jal	80000e68 <release>
}
    800041b0:	60e2                	ld	ra,24(sp)
    800041b2:	6442                	ld	s0,16(sp)
    800041b4:	64a2                	ld	s1,8(sp)
    800041b6:	6902                	ld	s2,0(sp)
    800041b8:	6105                	addi	sp,sp,32
    800041ba:	8082                	ret

00000000800041bc <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800041bc:	7179                	addi	sp,sp,-48
    800041be:	f406                	sd	ra,40(sp)
    800041c0:	f022                	sd	s0,32(sp)
    800041c2:	ec26                	sd	s1,24(sp)
    800041c4:	e84a                	sd	s2,16(sp)
    800041c6:	1800                	addi	s0,sp,48
    800041c8:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800041ca:	00850913          	addi	s2,a0,8
    800041ce:	854a                	mv	a0,s2
    800041d0:	c01fc0ef          	jal	80000dd0 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800041d4:	409c                	lw	a5,0(s1)
    800041d6:	ef81                	bnez	a5,800041ee <holdingsleep+0x32>
    800041d8:	4481                	li	s1,0
  release(&lk->lk);
    800041da:	854a                	mv	a0,s2
    800041dc:	c8dfc0ef          	jal	80000e68 <release>
  return r;
}
    800041e0:	8526                	mv	a0,s1
    800041e2:	70a2                	ld	ra,40(sp)
    800041e4:	7402                	ld	s0,32(sp)
    800041e6:	64e2                	ld	s1,24(sp)
    800041e8:	6942                	ld	s2,16(sp)
    800041ea:	6145                	addi	sp,sp,48
    800041ec:	8082                	ret
    800041ee:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800041f0:	0284a983          	lw	s3,40(s1)
    800041f4:	999fd0ef          	jal	80001b8c <myproc>
    800041f8:	5904                	lw	s1,48(a0)
    800041fa:	413484b3          	sub	s1,s1,s3
    800041fe:	0014b493          	seqz	s1,s1
    80004202:	69a2                	ld	s3,8(sp)
    80004204:	bfd9                	j	800041da <holdingsleep+0x1e>

0000000080004206 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004206:	1141                	addi	sp,sp,-16
    80004208:	e406                	sd	ra,8(sp)
    8000420a:	e022                	sd	s0,0(sp)
    8000420c:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000420e:	00004597          	auipc	a1,0x4
    80004212:	5d258593          	addi	a1,a1,1490 # 800087e0 <etext+0x7e0>
    80004216:	00040517          	auipc	a0,0x40
    8000421a:	50a50513          	addi	a0,a0,1290 # 80044720 <ftable>
    8000421e:	b33fc0ef          	jal	80000d50 <initlock>
}
    80004222:	60a2                	ld	ra,8(sp)
    80004224:	6402                	ld	s0,0(sp)
    80004226:	0141                	addi	sp,sp,16
    80004228:	8082                	ret

000000008000422a <filealloc>:

/* Allocate a file structure. */
struct file*
filealloc(void)
{
    8000422a:	1101                	addi	sp,sp,-32
    8000422c:	ec06                	sd	ra,24(sp)
    8000422e:	e822                	sd	s0,16(sp)
    80004230:	e426                	sd	s1,8(sp)
    80004232:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004234:	00040517          	auipc	a0,0x40
    80004238:	4ec50513          	addi	a0,a0,1260 # 80044720 <ftable>
    8000423c:	b95fc0ef          	jal	80000dd0 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004240:	00040497          	auipc	s1,0x40
    80004244:	4f848493          	addi	s1,s1,1272 # 80044738 <ftable+0x18>
    80004248:	00041717          	auipc	a4,0x41
    8000424c:	49070713          	addi	a4,a4,1168 # 800456d8 <disk>
    if(f->ref == 0){
    80004250:	40dc                	lw	a5,4(s1)
    80004252:	cf89                	beqz	a5,8000426c <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004254:	02848493          	addi	s1,s1,40
    80004258:	fee49ce3          	bne	s1,a4,80004250 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    8000425c:	00040517          	auipc	a0,0x40
    80004260:	4c450513          	addi	a0,a0,1220 # 80044720 <ftable>
    80004264:	c05fc0ef          	jal	80000e68 <release>
  return 0;
    80004268:	4481                	li	s1,0
    8000426a:	a809                	j	8000427c <filealloc+0x52>
      f->ref = 1;
    8000426c:	4785                	li	a5,1
    8000426e:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004270:	00040517          	auipc	a0,0x40
    80004274:	4b050513          	addi	a0,a0,1200 # 80044720 <ftable>
    80004278:	bf1fc0ef          	jal	80000e68 <release>
}
    8000427c:	8526                	mv	a0,s1
    8000427e:	60e2                	ld	ra,24(sp)
    80004280:	6442                	ld	s0,16(sp)
    80004282:	64a2                	ld	s1,8(sp)
    80004284:	6105                	addi	sp,sp,32
    80004286:	8082                	ret

0000000080004288 <filedup>:

/* Increment ref count for file f. */
struct file*
filedup(struct file *f)
{
    80004288:	1101                	addi	sp,sp,-32
    8000428a:	ec06                	sd	ra,24(sp)
    8000428c:	e822                	sd	s0,16(sp)
    8000428e:	e426                	sd	s1,8(sp)
    80004290:	1000                	addi	s0,sp,32
    80004292:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004294:	00040517          	auipc	a0,0x40
    80004298:	48c50513          	addi	a0,a0,1164 # 80044720 <ftable>
    8000429c:	b35fc0ef          	jal	80000dd0 <acquire>
  if(f->ref < 1)
    800042a0:	40dc                	lw	a5,4(s1)
    800042a2:	02f05063          	blez	a5,800042c2 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800042a6:	2785                	addiw	a5,a5,1
    800042a8:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800042aa:	00040517          	auipc	a0,0x40
    800042ae:	47650513          	addi	a0,a0,1142 # 80044720 <ftable>
    800042b2:	bb7fc0ef          	jal	80000e68 <release>
  return f;
}
    800042b6:	8526                	mv	a0,s1
    800042b8:	60e2                	ld	ra,24(sp)
    800042ba:	6442                	ld	s0,16(sp)
    800042bc:	64a2                	ld	s1,8(sp)
    800042be:	6105                	addi	sp,sp,32
    800042c0:	8082                	ret
    panic("filedup");
    800042c2:	00004517          	auipc	a0,0x4
    800042c6:	52650513          	addi	a0,a0,1318 # 800087e8 <etext+0x7e8>
    800042ca:	ccafc0ef          	jal	80000794 <panic>

00000000800042ce <fileclose>:

/* Close file f.  (Decrement ref count, close when reaches 0.) */
void
fileclose(struct file *f)
{
    800042ce:	7139                	addi	sp,sp,-64
    800042d0:	fc06                	sd	ra,56(sp)
    800042d2:	f822                	sd	s0,48(sp)
    800042d4:	f426                	sd	s1,40(sp)
    800042d6:	0080                	addi	s0,sp,64
    800042d8:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800042da:	00040517          	auipc	a0,0x40
    800042de:	44650513          	addi	a0,a0,1094 # 80044720 <ftable>
    800042e2:	aeffc0ef          	jal	80000dd0 <acquire>
  if(f->ref < 1)
    800042e6:	40dc                	lw	a5,4(s1)
    800042e8:	04f05a63          	blez	a5,8000433c <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    800042ec:	37fd                	addiw	a5,a5,-1
    800042ee:	0007871b          	sext.w	a4,a5
    800042f2:	c0dc                	sw	a5,4(s1)
    800042f4:	04e04e63          	bgtz	a4,80004350 <fileclose+0x82>
    800042f8:	f04a                	sd	s2,32(sp)
    800042fa:	ec4e                	sd	s3,24(sp)
    800042fc:	e852                	sd	s4,16(sp)
    800042fe:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004300:	0004a903          	lw	s2,0(s1)
    80004304:	0094ca83          	lbu	s5,9(s1)
    80004308:	0104ba03          	ld	s4,16(s1)
    8000430c:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004310:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004314:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004318:	00040517          	auipc	a0,0x40
    8000431c:	40850513          	addi	a0,a0,1032 # 80044720 <ftable>
    80004320:	b49fc0ef          	jal	80000e68 <release>

  if(ff.type == FD_PIPE){
    80004324:	4785                	li	a5,1
    80004326:	04f90063          	beq	s2,a5,80004366 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    8000432a:	3979                	addiw	s2,s2,-2
    8000432c:	4785                	li	a5,1
    8000432e:	0527f563          	bgeu	a5,s2,80004378 <fileclose+0xaa>
    80004332:	7902                	ld	s2,32(sp)
    80004334:	69e2                	ld	s3,24(sp)
    80004336:	6a42                	ld	s4,16(sp)
    80004338:	6aa2                	ld	s5,8(sp)
    8000433a:	a00d                	j	8000435c <fileclose+0x8e>
    8000433c:	f04a                	sd	s2,32(sp)
    8000433e:	ec4e                	sd	s3,24(sp)
    80004340:	e852                	sd	s4,16(sp)
    80004342:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004344:	00004517          	auipc	a0,0x4
    80004348:	4ac50513          	addi	a0,a0,1196 # 800087f0 <etext+0x7f0>
    8000434c:	c48fc0ef          	jal	80000794 <panic>
    release(&ftable.lock);
    80004350:	00040517          	auipc	a0,0x40
    80004354:	3d050513          	addi	a0,a0,976 # 80044720 <ftable>
    80004358:	b11fc0ef          	jal	80000e68 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    8000435c:	70e2                	ld	ra,56(sp)
    8000435e:	7442                	ld	s0,48(sp)
    80004360:	74a2                	ld	s1,40(sp)
    80004362:	6121                	addi	sp,sp,64
    80004364:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004366:	85d6                	mv	a1,s5
    80004368:	8552                	mv	a0,s4
    8000436a:	336000ef          	jal	800046a0 <pipeclose>
    8000436e:	7902                	ld	s2,32(sp)
    80004370:	69e2                	ld	s3,24(sp)
    80004372:	6a42                	ld	s4,16(sp)
    80004374:	6aa2                	ld	s5,8(sp)
    80004376:	b7dd                	j	8000435c <fileclose+0x8e>
    begin_op();
    80004378:	b3dff0ef          	jal	80003eb4 <begin_op>
    iput(ff.ip);
    8000437c:	854e                	mv	a0,s3
    8000437e:	c22ff0ef          	jal	800037a0 <iput>
    end_op();
    80004382:	b9dff0ef          	jal	80003f1e <end_op>
    80004386:	7902                	ld	s2,32(sp)
    80004388:	69e2                	ld	s3,24(sp)
    8000438a:	6a42                	ld	s4,16(sp)
    8000438c:	6aa2                	ld	s5,8(sp)
    8000438e:	b7f9                	j	8000435c <fileclose+0x8e>

0000000080004390 <filestat>:

/* Get metadata about file f. */
/* addr is a user virtual address, pointing to a struct stat. */
int
filestat(struct file *f, uint64 addr)
{
    80004390:	715d                	addi	sp,sp,-80
    80004392:	e486                	sd	ra,72(sp)
    80004394:	e0a2                	sd	s0,64(sp)
    80004396:	fc26                	sd	s1,56(sp)
    80004398:	f44e                	sd	s3,40(sp)
    8000439a:	0880                	addi	s0,sp,80
    8000439c:	84aa                	mv	s1,a0
    8000439e:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800043a0:	fecfd0ef          	jal	80001b8c <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800043a4:	409c                	lw	a5,0(s1)
    800043a6:	37f9                	addiw	a5,a5,-2
    800043a8:	4705                	li	a4,1
    800043aa:	04f76063          	bltu	a4,a5,800043ea <filestat+0x5a>
    800043ae:	f84a                	sd	s2,48(sp)
    800043b0:	892a                	mv	s2,a0
    ilock(f->ip);
    800043b2:	6c88                	ld	a0,24(s1)
    800043b4:	a6aff0ef          	jal	8000361e <ilock>
    stati(f->ip, &st);
    800043b8:	fb840593          	addi	a1,s0,-72
    800043bc:	6c88                	ld	a0,24(s1)
    800043be:	c8aff0ef          	jal	80003848 <stati>
    iunlock(f->ip);
    800043c2:	6c88                	ld	a0,24(s1)
    800043c4:	b08ff0ef          	jal	800036cc <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800043c8:	46e1                	li	a3,24
    800043ca:	fb840613          	addi	a2,s0,-72
    800043ce:	85ce                	mv	a1,s3
    800043d0:	05093503          	ld	a0,80(s2)
    800043d4:	b54fd0ef          	jal	80001728 <copyout>
    800043d8:	41f5551b          	sraiw	a0,a0,0x1f
    800043dc:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800043de:	60a6                	ld	ra,72(sp)
    800043e0:	6406                	ld	s0,64(sp)
    800043e2:	74e2                	ld	s1,56(sp)
    800043e4:	79a2                	ld	s3,40(sp)
    800043e6:	6161                	addi	sp,sp,80
    800043e8:	8082                	ret
  return -1;
    800043ea:	557d                	li	a0,-1
    800043ec:	bfcd                	j	800043de <filestat+0x4e>

00000000800043ee <fileread>:

/* Read from file f. */
/* addr is a user virtual address. */
int
fileread(struct file *f, uint64 addr, int n)
{
    800043ee:	7179                	addi	sp,sp,-48
    800043f0:	f406                	sd	ra,40(sp)
    800043f2:	f022                	sd	s0,32(sp)
    800043f4:	e84a                	sd	s2,16(sp)
    800043f6:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800043f8:	00854783          	lbu	a5,8(a0)
    800043fc:	cfd1                	beqz	a5,80004498 <fileread+0xaa>
    800043fe:	ec26                	sd	s1,24(sp)
    80004400:	e44e                	sd	s3,8(sp)
    80004402:	84aa                	mv	s1,a0
    80004404:	89ae                	mv	s3,a1
    80004406:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004408:	411c                	lw	a5,0(a0)
    8000440a:	4705                	li	a4,1
    8000440c:	04e78363          	beq	a5,a4,80004452 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004410:	470d                	li	a4,3
    80004412:	04e78763          	beq	a5,a4,80004460 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80004416:	4709                	li	a4,2
    80004418:	06e79a63          	bne	a5,a4,8000448c <fileread+0x9e>
    ilock(f->ip);
    8000441c:	6d08                	ld	a0,24(a0)
    8000441e:	a00ff0ef          	jal	8000361e <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004422:	874a                	mv	a4,s2
    80004424:	5094                	lw	a3,32(s1)
    80004426:	864e                	mv	a2,s3
    80004428:	4585                	li	a1,1
    8000442a:	6c88                	ld	a0,24(s1)
    8000442c:	c46ff0ef          	jal	80003872 <readi>
    80004430:	892a                	mv	s2,a0
    80004432:	00a05563          	blez	a0,8000443c <fileread+0x4e>
      f->off += r;
    80004436:	509c                	lw	a5,32(s1)
    80004438:	9fa9                	addw	a5,a5,a0
    8000443a:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000443c:	6c88                	ld	a0,24(s1)
    8000443e:	a8eff0ef          	jal	800036cc <iunlock>
    80004442:	64e2                	ld	s1,24(sp)
    80004444:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004446:	854a                	mv	a0,s2
    80004448:	70a2                	ld	ra,40(sp)
    8000444a:	7402                	ld	s0,32(sp)
    8000444c:	6942                	ld	s2,16(sp)
    8000444e:	6145                	addi	sp,sp,48
    80004450:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004452:	6908                	ld	a0,16(a0)
    80004454:	388000ef          	jal	800047dc <piperead>
    80004458:	892a                	mv	s2,a0
    8000445a:	64e2                	ld	s1,24(sp)
    8000445c:	69a2                	ld	s3,8(sp)
    8000445e:	b7e5                	j	80004446 <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004460:	02451783          	lh	a5,36(a0)
    80004464:	03079693          	slli	a3,a5,0x30
    80004468:	92c1                	srli	a3,a3,0x30
    8000446a:	4725                	li	a4,9
    8000446c:	02d76863          	bltu	a4,a3,8000449c <fileread+0xae>
    80004470:	0792                	slli	a5,a5,0x4
    80004472:	00040717          	auipc	a4,0x40
    80004476:	20e70713          	addi	a4,a4,526 # 80044680 <devsw>
    8000447a:	97ba                	add	a5,a5,a4
    8000447c:	639c                	ld	a5,0(a5)
    8000447e:	c39d                	beqz	a5,800044a4 <fileread+0xb6>
    r = devsw[f->major].read(1, addr, n);
    80004480:	4505                	li	a0,1
    80004482:	9782                	jalr	a5
    80004484:	892a                	mv	s2,a0
    80004486:	64e2                	ld	s1,24(sp)
    80004488:	69a2                	ld	s3,8(sp)
    8000448a:	bf75                	j	80004446 <fileread+0x58>
    panic("fileread");
    8000448c:	00004517          	auipc	a0,0x4
    80004490:	37450513          	addi	a0,a0,884 # 80008800 <etext+0x800>
    80004494:	b00fc0ef          	jal	80000794 <panic>
    return -1;
    80004498:	597d                	li	s2,-1
    8000449a:	b775                	j	80004446 <fileread+0x58>
      return -1;
    8000449c:	597d                	li	s2,-1
    8000449e:	64e2                	ld	s1,24(sp)
    800044a0:	69a2                	ld	s3,8(sp)
    800044a2:	b755                	j	80004446 <fileread+0x58>
    800044a4:	597d                	li	s2,-1
    800044a6:	64e2                	ld	s1,24(sp)
    800044a8:	69a2                	ld	s3,8(sp)
    800044aa:	bf71                	j	80004446 <fileread+0x58>

00000000800044ac <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800044ac:	00954783          	lbu	a5,9(a0)
    800044b0:	10078b63          	beqz	a5,800045c6 <filewrite+0x11a>
{
    800044b4:	715d                	addi	sp,sp,-80
    800044b6:	e486                	sd	ra,72(sp)
    800044b8:	e0a2                	sd	s0,64(sp)
    800044ba:	f84a                	sd	s2,48(sp)
    800044bc:	f052                	sd	s4,32(sp)
    800044be:	e85a                	sd	s6,16(sp)
    800044c0:	0880                	addi	s0,sp,80
    800044c2:	892a                	mv	s2,a0
    800044c4:	8b2e                	mv	s6,a1
    800044c6:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    800044c8:	411c                	lw	a5,0(a0)
    800044ca:	4705                	li	a4,1
    800044cc:	02e78763          	beq	a5,a4,800044fa <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800044d0:	470d                	li	a4,3
    800044d2:	02e78863          	beq	a5,a4,80004502 <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    800044d6:	4709                	li	a4,2
    800044d8:	0ce79c63          	bne	a5,a4,800045b0 <filewrite+0x104>
    800044dc:	f44e                	sd	s3,40(sp)
    /* and 2 blocks of slop for non-aligned writes. */
    /* this really belongs lower down, since writei() */
    /* might be writing a device like the console. */
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    800044de:	0ac05863          	blez	a2,8000458e <filewrite+0xe2>
    800044e2:	fc26                	sd	s1,56(sp)
    800044e4:	ec56                	sd	s5,24(sp)
    800044e6:	e45e                	sd	s7,8(sp)
    800044e8:	e062                	sd	s8,0(sp)
    int i = 0;
    800044ea:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    800044ec:	6b85                	lui	s7,0x1
    800044ee:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800044f2:	6c05                	lui	s8,0x1
    800044f4:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    800044f8:	a8b5                	j	80004574 <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    800044fa:	6908                	ld	a0,16(a0)
    800044fc:	1fc000ef          	jal	800046f8 <pipewrite>
    80004500:	a04d                	j	800045a2 <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004502:	02451783          	lh	a5,36(a0)
    80004506:	03079693          	slli	a3,a5,0x30
    8000450a:	92c1                	srli	a3,a3,0x30
    8000450c:	4725                	li	a4,9
    8000450e:	0ad76e63          	bltu	a4,a3,800045ca <filewrite+0x11e>
    80004512:	0792                	slli	a5,a5,0x4
    80004514:	00040717          	auipc	a4,0x40
    80004518:	16c70713          	addi	a4,a4,364 # 80044680 <devsw>
    8000451c:	97ba                	add	a5,a5,a4
    8000451e:	679c                	ld	a5,8(a5)
    80004520:	c7dd                	beqz	a5,800045ce <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004522:	4505                	li	a0,1
    80004524:	9782                	jalr	a5
    80004526:	a8b5                	j	800045a2 <filewrite+0xf6>
      if(n1 > max)
    80004528:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    8000452c:	989ff0ef          	jal	80003eb4 <begin_op>
      ilock(f->ip);
    80004530:	01893503          	ld	a0,24(s2)
    80004534:	8eaff0ef          	jal	8000361e <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004538:	8756                	mv	a4,s5
    8000453a:	02092683          	lw	a3,32(s2)
    8000453e:	01698633          	add	a2,s3,s6
    80004542:	4585                	li	a1,1
    80004544:	01893503          	ld	a0,24(s2)
    80004548:	c26ff0ef          	jal	8000396e <writei>
    8000454c:	84aa                	mv	s1,a0
    8000454e:	00a05763          	blez	a0,8000455c <filewrite+0xb0>
        f->off += r;
    80004552:	02092783          	lw	a5,32(s2)
    80004556:	9fa9                	addw	a5,a5,a0
    80004558:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    8000455c:	01893503          	ld	a0,24(s2)
    80004560:	96cff0ef          	jal	800036cc <iunlock>
      end_op();
    80004564:	9bbff0ef          	jal	80003f1e <end_op>

      if(r != n1){
    80004568:	029a9563          	bne	s5,s1,80004592 <filewrite+0xe6>
        /* error from writei */
        break;
      }
      i += r;
    8000456c:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004570:	0149da63          	bge	s3,s4,80004584 <filewrite+0xd8>
      int n1 = n - i;
    80004574:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    80004578:	0004879b          	sext.w	a5,s1
    8000457c:	fafbd6e3          	bge	s7,a5,80004528 <filewrite+0x7c>
    80004580:	84e2                	mv	s1,s8
    80004582:	b75d                	j	80004528 <filewrite+0x7c>
    80004584:	74e2                	ld	s1,56(sp)
    80004586:	6ae2                	ld	s5,24(sp)
    80004588:	6ba2                	ld	s7,8(sp)
    8000458a:	6c02                	ld	s8,0(sp)
    8000458c:	a039                	j	8000459a <filewrite+0xee>
    int i = 0;
    8000458e:	4981                	li	s3,0
    80004590:	a029                	j	8000459a <filewrite+0xee>
    80004592:	74e2                	ld	s1,56(sp)
    80004594:	6ae2                	ld	s5,24(sp)
    80004596:	6ba2                	ld	s7,8(sp)
    80004598:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    8000459a:	033a1c63          	bne	s4,s3,800045d2 <filewrite+0x126>
    8000459e:	8552                	mv	a0,s4
    800045a0:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800045a2:	60a6                	ld	ra,72(sp)
    800045a4:	6406                	ld	s0,64(sp)
    800045a6:	7942                	ld	s2,48(sp)
    800045a8:	7a02                	ld	s4,32(sp)
    800045aa:	6b42                	ld	s6,16(sp)
    800045ac:	6161                	addi	sp,sp,80
    800045ae:	8082                	ret
    800045b0:	fc26                	sd	s1,56(sp)
    800045b2:	f44e                	sd	s3,40(sp)
    800045b4:	ec56                	sd	s5,24(sp)
    800045b6:	e45e                	sd	s7,8(sp)
    800045b8:	e062                	sd	s8,0(sp)
    panic("filewrite");
    800045ba:	00004517          	auipc	a0,0x4
    800045be:	25650513          	addi	a0,a0,598 # 80008810 <etext+0x810>
    800045c2:	9d2fc0ef          	jal	80000794 <panic>
    return -1;
    800045c6:	557d                	li	a0,-1
}
    800045c8:	8082                	ret
      return -1;
    800045ca:	557d                	li	a0,-1
    800045cc:	bfd9                	j	800045a2 <filewrite+0xf6>
    800045ce:	557d                	li	a0,-1
    800045d0:	bfc9                	j	800045a2 <filewrite+0xf6>
    ret = (i == n ? n : -1);
    800045d2:	557d                	li	a0,-1
    800045d4:	79a2                	ld	s3,40(sp)
    800045d6:	b7f1                	j	800045a2 <filewrite+0xf6>

00000000800045d8 <pipealloc>:
  int writeopen;  /* write fd is still open */
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800045d8:	7179                	addi	sp,sp,-48
    800045da:	f406                	sd	ra,40(sp)
    800045dc:	f022                	sd	s0,32(sp)
    800045de:	ec26                	sd	s1,24(sp)
    800045e0:	e052                	sd	s4,0(sp)
    800045e2:	1800                	addi	s0,sp,48
    800045e4:	84aa                	mv	s1,a0
    800045e6:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800045e8:	0005b023          	sd	zero,0(a1)
    800045ec:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800045f0:	c3bff0ef          	jal	8000422a <filealloc>
    800045f4:	e088                	sd	a0,0(s1)
    800045f6:	c549                	beqz	a0,80004680 <pipealloc+0xa8>
    800045f8:	c33ff0ef          	jal	8000422a <filealloc>
    800045fc:	00aa3023          	sd	a0,0(s4)
    80004600:	cd25                	beqz	a0,80004678 <pipealloc+0xa0>
    80004602:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004604:	e9efc0ef          	jal	80000ca2 <kalloc>
    80004608:	892a                	mv	s2,a0
    8000460a:	c12d                	beqz	a0,8000466c <pipealloc+0x94>
    8000460c:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    8000460e:	4985                	li	s3,1
    80004610:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004614:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004618:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    8000461c:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004620:	00004597          	auipc	a1,0x4
    80004624:	20058593          	addi	a1,a1,512 # 80008820 <etext+0x820>
    80004628:	f28fc0ef          	jal	80000d50 <initlock>
  (*f0)->type = FD_PIPE;
    8000462c:	609c                	ld	a5,0(s1)
    8000462e:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004632:	609c                	ld	a5,0(s1)
    80004634:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004638:	609c                	ld	a5,0(s1)
    8000463a:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    8000463e:	609c                	ld	a5,0(s1)
    80004640:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004644:	000a3783          	ld	a5,0(s4)
    80004648:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    8000464c:	000a3783          	ld	a5,0(s4)
    80004650:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004654:	000a3783          	ld	a5,0(s4)
    80004658:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    8000465c:	000a3783          	ld	a5,0(s4)
    80004660:	0127b823          	sd	s2,16(a5)
  return 0;
    80004664:	4501                	li	a0,0
    80004666:	6942                	ld	s2,16(sp)
    80004668:	69a2                	ld	s3,8(sp)
    8000466a:	a01d                	j	80004690 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    8000466c:	6088                	ld	a0,0(s1)
    8000466e:	c119                	beqz	a0,80004674 <pipealloc+0x9c>
    80004670:	6942                	ld	s2,16(sp)
    80004672:	a029                	j	8000467c <pipealloc+0xa4>
    80004674:	6942                	ld	s2,16(sp)
    80004676:	a029                	j	80004680 <pipealloc+0xa8>
    80004678:	6088                	ld	a0,0(s1)
    8000467a:	c10d                	beqz	a0,8000469c <pipealloc+0xc4>
    fileclose(*f0);
    8000467c:	c53ff0ef          	jal	800042ce <fileclose>
  if(*f1)
    80004680:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004684:	557d                	li	a0,-1
  if(*f1)
    80004686:	c789                	beqz	a5,80004690 <pipealloc+0xb8>
    fileclose(*f1);
    80004688:	853e                	mv	a0,a5
    8000468a:	c45ff0ef          	jal	800042ce <fileclose>
  return -1;
    8000468e:	557d                	li	a0,-1
}
    80004690:	70a2                	ld	ra,40(sp)
    80004692:	7402                	ld	s0,32(sp)
    80004694:	64e2                	ld	s1,24(sp)
    80004696:	6a02                	ld	s4,0(sp)
    80004698:	6145                	addi	sp,sp,48
    8000469a:	8082                	ret
  return -1;
    8000469c:	557d                	li	a0,-1
    8000469e:	bfcd                	j	80004690 <pipealloc+0xb8>

00000000800046a0 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800046a0:	1101                	addi	sp,sp,-32
    800046a2:	ec06                	sd	ra,24(sp)
    800046a4:	e822                	sd	s0,16(sp)
    800046a6:	e426                	sd	s1,8(sp)
    800046a8:	e04a                	sd	s2,0(sp)
    800046aa:	1000                	addi	s0,sp,32
    800046ac:	84aa                	mv	s1,a0
    800046ae:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800046b0:	f20fc0ef          	jal	80000dd0 <acquire>
  if(writable){
    800046b4:	02090763          	beqz	s2,800046e2 <pipeclose+0x42>
    pi->writeopen = 0;
    800046b8:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800046bc:	21848513          	addi	a0,s1,536
    800046c0:	b0bfd0ef          	jal	800021ca <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800046c4:	2204b783          	ld	a5,544(s1)
    800046c8:	e785                	bnez	a5,800046f0 <pipeclose+0x50>
    release(&pi->lock);
    800046ca:	8526                	mv	a0,s1
    800046cc:	f9cfc0ef          	jal	80000e68 <release>
    kfree((char*)pi);
    800046d0:	8526                	mv	a0,s1
    800046d2:	bf0fc0ef          	jal	80000ac2 <kfree>
  } else
    release(&pi->lock);
}
    800046d6:	60e2                	ld	ra,24(sp)
    800046d8:	6442                	ld	s0,16(sp)
    800046da:	64a2                	ld	s1,8(sp)
    800046dc:	6902                	ld	s2,0(sp)
    800046de:	6105                	addi	sp,sp,32
    800046e0:	8082                	ret
    pi->readopen = 0;
    800046e2:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800046e6:	21c48513          	addi	a0,s1,540
    800046ea:	ae1fd0ef          	jal	800021ca <wakeup>
    800046ee:	bfd9                	j	800046c4 <pipeclose+0x24>
    release(&pi->lock);
    800046f0:	8526                	mv	a0,s1
    800046f2:	f76fc0ef          	jal	80000e68 <release>
}
    800046f6:	b7c5                	j	800046d6 <pipeclose+0x36>

00000000800046f8 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800046f8:	711d                	addi	sp,sp,-96
    800046fa:	ec86                	sd	ra,88(sp)
    800046fc:	e8a2                	sd	s0,80(sp)
    800046fe:	e4a6                	sd	s1,72(sp)
    80004700:	e0ca                	sd	s2,64(sp)
    80004702:	fc4e                	sd	s3,56(sp)
    80004704:	f852                	sd	s4,48(sp)
    80004706:	f456                	sd	s5,40(sp)
    80004708:	1080                	addi	s0,sp,96
    8000470a:	84aa                	mv	s1,a0
    8000470c:	8aae                	mv	s5,a1
    8000470e:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004710:	c7cfd0ef          	jal	80001b8c <myproc>
    80004714:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004716:	8526                	mv	a0,s1
    80004718:	eb8fc0ef          	jal	80000dd0 <acquire>
  while(i < n){
    8000471c:	0b405a63          	blez	s4,800047d0 <pipewrite+0xd8>
    80004720:	f05a                	sd	s6,32(sp)
    80004722:	ec5e                	sd	s7,24(sp)
    80004724:	e862                	sd	s8,16(sp)
  int i = 0;
    80004726:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ /*DOC: pipewrite-full */
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004728:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    8000472a:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    8000472e:	21c48b93          	addi	s7,s1,540
    80004732:	a81d                	j	80004768 <pipewrite+0x70>
      release(&pi->lock);
    80004734:	8526                	mv	a0,s1
    80004736:	f32fc0ef          	jal	80000e68 <release>
      return -1;
    8000473a:	597d                	li	s2,-1
    8000473c:	7b02                	ld	s6,32(sp)
    8000473e:	6be2                	ld	s7,24(sp)
    80004740:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004742:	854a                	mv	a0,s2
    80004744:	60e6                	ld	ra,88(sp)
    80004746:	6446                	ld	s0,80(sp)
    80004748:	64a6                	ld	s1,72(sp)
    8000474a:	6906                	ld	s2,64(sp)
    8000474c:	79e2                	ld	s3,56(sp)
    8000474e:	7a42                	ld	s4,48(sp)
    80004750:	7aa2                	ld	s5,40(sp)
    80004752:	6125                	addi	sp,sp,96
    80004754:	8082                	ret
      wakeup(&pi->nread);
    80004756:	8562                	mv	a0,s8
    80004758:	a73fd0ef          	jal	800021ca <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    8000475c:	85a6                	mv	a1,s1
    8000475e:	855e                	mv	a0,s7
    80004760:	a1ffd0ef          	jal	8000217e <sleep>
  while(i < n){
    80004764:	05495b63          	bge	s2,s4,800047ba <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    80004768:	2204a783          	lw	a5,544(s1)
    8000476c:	d7e1                	beqz	a5,80004734 <pipewrite+0x3c>
    8000476e:	854e                	mv	a0,s3
    80004770:	c4dfd0ef          	jal	800023bc <killed>
    80004774:	f161                	bnez	a0,80004734 <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ /*DOC: pipewrite-full */
    80004776:	2184a783          	lw	a5,536(s1)
    8000477a:	21c4a703          	lw	a4,540(s1)
    8000477e:	2007879b          	addiw	a5,a5,512
    80004782:	fcf70ae3          	beq	a4,a5,80004756 <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004786:	4685                	li	a3,1
    80004788:	01590633          	add	a2,s2,s5
    8000478c:	faf40593          	addi	a1,s0,-81
    80004790:	0509b503          	ld	a0,80(s3)
    80004794:	86afd0ef          	jal	800017fe <copyin>
    80004798:	03650e63          	beq	a0,s6,800047d4 <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    8000479c:	21c4a783          	lw	a5,540(s1)
    800047a0:	0017871b          	addiw	a4,a5,1
    800047a4:	20e4ae23          	sw	a4,540(s1)
    800047a8:	1ff7f793          	andi	a5,a5,511
    800047ac:	97a6                	add	a5,a5,s1
    800047ae:	faf44703          	lbu	a4,-81(s0)
    800047b2:	00e78c23          	sb	a4,24(a5)
      i++;
    800047b6:	2905                	addiw	s2,s2,1
    800047b8:	b775                	j	80004764 <pipewrite+0x6c>
    800047ba:	7b02                	ld	s6,32(sp)
    800047bc:	6be2                	ld	s7,24(sp)
    800047be:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    800047c0:	21848513          	addi	a0,s1,536
    800047c4:	a07fd0ef          	jal	800021ca <wakeup>
  release(&pi->lock);
    800047c8:	8526                	mv	a0,s1
    800047ca:	e9efc0ef          	jal	80000e68 <release>
  return i;
    800047ce:	bf95                	j	80004742 <pipewrite+0x4a>
  int i = 0;
    800047d0:	4901                	li	s2,0
    800047d2:	b7fd                	j	800047c0 <pipewrite+0xc8>
    800047d4:	7b02                	ld	s6,32(sp)
    800047d6:	6be2                	ld	s7,24(sp)
    800047d8:	6c42                	ld	s8,16(sp)
    800047da:	b7dd                	j	800047c0 <pipewrite+0xc8>

00000000800047dc <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800047dc:	715d                	addi	sp,sp,-80
    800047de:	e486                	sd	ra,72(sp)
    800047e0:	e0a2                	sd	s0,64(sp)
    800047e2:	fc26                	sd	s1,56(sp)
    800047e4:	f84a                	sd	s2,48(sp)
    800047e6:	f44e                	sd	s3,40(sp)
    800047e8:	f052                	sd	s4,32(sp)
    800047ea:	ec56                	sd	s5,24(sp)
    800047ec:	0880                	addi	s0,sp,80
    800047ee:	84aa                	mv	s1,a0
    800047f0:	892e                	mv	s2,a1
    800047f2:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800047f4:	b98fd0ef          	jal	80001b8c <myproc>
    800047f8:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    800047fa:	8526                	mv	a0,s1
    800047fc:	dd4fc0ef          	jal	80000dd0 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  /*DOC: pipe-empty */
    80004800:	2184a703          	lw	a4,536(s1)
    80004804:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); /*DOC: piperead-sleep */
    80004808:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  /*DOC: pipe-empty */
    8000480c:	02f71563          	bne	a4,a5,80004836 <piperead+0x5a>
    80004810:	2244a783          	lw	a5,548(s1)
    80004814:	cb85                	beqz	a5,80004844 <piperead+0x68>
    if(killed(pr)){
    80004816:	8552                	mv	a0,s4
    80004818:	ba5fd0ef          	jal	800023bc <killed>
    8000481c:	ed19                	bnez	a0,8000483a <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); /*DOC: piperead-sleep */
    8000481e:	85a6                	mv	a1,s1
    80004820:	854e                	mv	a0,s3
    80004822:	95dfd0ef          	jal	8000217e <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  /*DOC: pipe-empty */
    80004826:	2184a703          	lw	a4,536(s1)
    8000482a:	21c4a783          	lw	a5,540(s1)
    8000482e:	fef701e3          	beq	a4,a5,80004810 <piperead+0x34>
    80004832:	e85a                	sd	s6,16(sp)
    80004834:	a809                	j	80004846 <piperead+0x6a>
    80004836:	e85a                	sd	s6,16(sp)
    80004838:	a039                	j	80004846 <piperead+0x6a>
      release(&pi->lock);
    8000483a:	8526                	mv	a0,s1
    8000483c:	e2cfc0ef          	jal	80000e68 <release>
      return -1;
    80004840:	59fd                	li	s3,-1
    80004842:	a8b1                	j	8000489e <piperead+0xc2>
    80004844:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  /*DOC: piperead-copy */
    80004846:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004848:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  /*DOC: piperead-copy */
    8000484a:	05505263          	blez	s5,8000488e <piperead+0xb2>
    if(pi->nread == pi->nwrite)
    8000484e:	2184a783          	lw	a5,536(s1)
    80004852:	21c4a703          	lw	a4,540(s1)
    80004856:	02f70c63          	beq	a4,a5,8000488e <piperead+0xb2>
    ch = pi->data[pi->nread++ % PIPESIZE];
    8000485a:	0017871b          	addiw	a4,a5,1
    8000485e:	20e4ac23          	sw	a4,536(s1)
    80004862:	1ff7f793          	andi	a5,a5,511
    80004866:	97a6                	add	a5,a5,s1
    80004868:	0187c783          	lbu	a5,24(a5)
    8000486c:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004870:	4685                	li	a3,1
    80004872:	fbf40613          	addi	a2,s0,-65
    80004876:	85ca                	mv	a1,s2
    80004878:	050a3503          	ld	a0,80(s4)
    8000487c:	eadfc0ef          	jal	80001728 <copyout>
    80004880:	01650763          	beq	a0,s6,8000488e <piperead+0xb2>
  for(i = 0; i < n; i++){  /*DOC: piperead-copy */
    80004884:	2985                	addiw	s3,s3,1
    80004886:	0905                	addi	s2,s2,1
    80004888:	fd3a93e3          	bne	s5,s3,8000484e <piperead+0x72>
    8000488c:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  /*DOC: piperead-wakeup */
    8000488e:	21c48513          	addi	a0,s1,540
    80004892:	939fd0ef          	jal	800021ca <wakeup>
  release(&pi->lock);
    80004896:	8526                	mv	a0,s1
    80004898:	dd0fc0ef          	jal	80000e68 <release>
    8000489c:	6b42                	ld	s6,16(sp)
  return i;
}
    8000489e:	854e                	mv	a0,s3
    800048a0:	60a6                	ld	ra,72(sp)
    800048a2:	6406                	ld	s0,64(sp)
    800048a4:	74e2                	ld	s1,56(sp)
    800048a6:	7942                	ld	s2,48(sp)
    800048a8:	79a2                	ld	s3,40(sp)
    800048aa:	7a02                	ld	s4,32(sp)
    800048ac:	6ae2                	ld	s5,24(sp)
    800048ae:	6161                	addi	sp,sp,80
    800048b0:	8082                	ret

00000000800048b2 <flags2perm>:
#include "elf.h"

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

int flags2perm(int flags)
{
    800048b2:	1141                	addi	sp,sp,-16
    800048b4:	e422                	sd	s0,8(sp)
    800048b6:	0800                	addi	s0,sp,16
    800048b8:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    800048ba:	8905                	andi	a0,a0,1
    800048bc:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    800048be:	8b89                	andi	a5,a5,2
    800048c0:	c399                	beqz	a5,800048c6 <flags2perm+0x14>
      perm |= PTE_W;
    800048c2:	00456513          	ori	a0,a0,4
    return perm;
}
    800048c6:	6422                	ld	s0,8(sp)
    800048c8:	0141                	addi	sp,sp,16
    800048ca:	8082                	ret

00000000800048cc <exec>:

int
exec(char *path, char **argv)
{
    800048cc:	df010113          	addi	sp,sp,-528
    800048d0:	20113423          	sd	ra,520(sp)
    800048d4:	20813023          	sd	s0,512(sp)
    800048d8:	ffa6                	sd	s1,504(sp)
    800048da:	fbca                	sd	s2,496(sp)
    800048dc:	0c00                	addi	s0,sp,528
    800048de:	892a                	mv	s2,a0
    800048e0:	dea43c23          	sd	a0,-520(s0)
    800048e4:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800048e8:	aa4fd0ef          	jal	80001b8c <myproc>
    800048ec:	84aa                	mv	s1,a0

  begin_op();
    800048ee:	dc6ff0ef          	jal	80003eb4 <begin_op>

  if((ip = namei(path)) == 0){
    800048f2:	854a                	mv	a0,s2
    800048f4:	c04ff0ef          	jal	80003cf8 <namei>
    800048f8:	c931                	beqz	a0,8000494c <exec+0x80>
    800048fa:	f3d2                	sd	s4,480(sp)
    800048fc:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800048fe:	d21fe0ef          	jal	8000361e <ilock>

  /* Check ELF header */
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004902:	04000713          	li	a4,64
    80004906:	4681                	li	a3,0
    80004908:	e5040613          	addi	a2,s0,-432
    8000490c:	4581                	li	a1,0
    8000490e:	8552                	mv	a0,s4
    80004910:	f63fe0ef          	jal	80003872 <readi>
    80004914:	04000793          	li	a5,64
    80004918:	00f51a63          	bne	a0,a5,8000492c <exec+0x60>
    goto bad;

  if(elf.magic != ELF_MAGIC)
    8000491c:	e5042703          	lw	a4,-432(s0)
    80004920:	464c47b7          	lui	a5,0x464c4
    80004924:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004928:	02f70663          	beq	a4,a5,80004954 <exec+0x88>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    8000492c:	8552                	mv	a0,s4
    8000492e:	efbfe0ef          	jal	80003828 <iunlockput>
    end_op();
    80004932:	decff0ef          	jal	80003f1e <end_op>
  }
  return -1;
    80004936:	557d                	li	a0,-1
    80004938:	7a1e                	ld	s4,480(sp)
}
    8000493a:	20813083          	ld	ra,520(sp)
    8000493e:	20013403          	ld	s0,512(sp)
    80004942:	74fe                	ld	s1,504(sp)
    80004944:	795e                	ld	s2,496(sp)
    80004946:	21010113          	addi	sp,sp,528
    8000494a:	8082                	ret
    end_op();
    8000494c:	dd2ff0ef          	jal	80003f1e <end_op>
    return -1;
    80004950:	557d                	li	a0,-1
    80004952:	b7e5                	j	8000493a <exec+0x6e>
    80004954:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80004956:	8526                	mv	a0,s1
    80004958:	adcfd0ef          	jal	80001c34 <proc_pagetable>
    8000495c:	8b2a                	mv	s6,a0
    8000495e:	2c050b63          	beqz	a0,80004c34 <exec+0x368>
    80004962:	f7ce                	sd	s3,488(sp)
    80004964:	efd6                	sd	s5,472(sp)
    80004966:	e7de                	sd	s7,456(sp)
    80004968:	e3e2                	sd	s8,448(sp)
    8000496a:	ff66                	sd	s9,440(sp)
    8000496c:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000496e:	e7042d03          	lw	s10,-400(s0)
    80004972:	e8845783          	lhu	a5,-376(s0)
    80004976:	12078963          	beqz	a5,80004aa8 <exec+0x1dc>
    8000497a:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000497c:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000497e:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    80004980:	6c85                	lui	s9,0x1
    80004982:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004986:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    8000498a:	6a85                	lui	s5,0x1
    8000498c:	a085                	j	800049ec <exec+0x120>
      panic("loadseg: address should exist");
    8000498e:	00004517          	auipc	a0,0x4
    80004992:	e9a50513          	addi	a0,a0,-358 # 80008828 <etext+0x828>
    80004996:	dfffb0ef          	jal	80000794 <panic>
    if(sz - i < PGSIZE)
    8000499a:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    8000499c:	8726                	mv	a4,s1
    8000499e:	012c06bb          	addw	a3,s8,s2
    800049a2:	4581                	li	a1,0
    800049a4:	8552                	mv	a0,s4
    800049a6:	ecdfe0ef          	jal	80003872 <readi>
    800049aa:	2501                	sext.w	a0,a0
    800049ac:	24a49a63          	bne	s1,a0,80004c00 <exec+0x334>
  for(i = 0; i < sz; i += PGSIZE){
    800049b0:	012a893b          	addw	s2,s5,s2
    800049b4:	03397363          	bgeu	s2,s3,800049da <exec+0x10e>
    pa = walkaddr(pagetable, va + i);
    800049b8:	02091593          	slli	a1,s2,0x20
    800049bc:	9181                	srli	a1,a1,0x20
    800049be:	95de                	add	a1,a1,s7
    800049c0:	855a                	mv	a0,s6
    800049c2:	ff0fc0ef          	jal	800011b2 <walkaddr>
    800049c6:	862a                	mv	a2,a0
    if(pa == 0)
    800049c8:	d179                	beqz	a0,8000498e <exec+0xc2>
    if(sz - i < PGSIZE)
    800049ca:	412984bb          	subw	s1,s3,s2
    800049ce:	0004879b          	sext.w	a5,s1
    800049d2:	fcfcf4e3          	bgeu	s9,a5,8000499a <exec+0xce>
    800049d6:	84d6                	mv	s1,s5
    800049d8:	b7c9                	j	8000499a <exec+0xce>
    sz = sz1;
    800049da:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800049de:	2d85                	addiw	s11,s11,1
    800049e0:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    800049e4:	e8845783          	lhu	a5,-376(s0)
    800049e8:	08fdd063          	bge	s11,a5,80004a68 <exec+0x19c>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800049ec:	2d01                	sext.w	s10,s10
    800049ee:	03800713          	li	a4,56
    800049f2:	86ea                	mv	a3,s10
    800049f4:	e1840613          	addi	a2,s0,-488
    800049f8:	4581                	li	a1,0
    800049fa:	8552                	mv	a0,s4
    800049fc:	e77fe0ef          	jal	80003872 <readi>
    80004a00:	03800793          	li	a5,56
    80004a04:	1cf51663          	bne	a0,a5,80004bd0 <exec+0x304>
    if(ph.type != ELF_PROG_LOAD)
    80004a08:	e1842783          	lw	a5,-488(s0)
    80004a0c:	4705                	li	a4,1
    80004a0e:	fce798e3          	bne	a5,a4,800049de <exec+0x112>
    if(ph.memsz < ph.filesz)
    80004a12:	e4043483          	ld	s1,-448(s0)
    80004a16:	e3843783          	ld	a5,-456(s0)
    80004a1a:	1af4ef63          	bltu	s1,a5,80004bd8 <exec+0x30c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004a1e:	e2843783          	ld	a5,-472(s0)
    80004a22:	94be                	add	s1,s1,a5
    80004a24:	1af4ee63          	bltu	s1,a5,80004be0 <exec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    80004a28:	df043703          	ld	a4,-528(s0)
    80004a2c:	8ff9                	and	a5,a5,a4
    80004a2e:	1a079d63          	bnez	a5,80004be8 <exec+0x31c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004a32:	e1c42503          	lw	a0,-484(s0)
    80004a36:	e7dff0ef          	jal	800048b2 <flags2perm>
    80004a3a:	86aa                	mv	a3,a0
    80004a3c:	8626                	mv	a2,s1
    80004a3e:	85ca                	mv	a1,s2
    80004a40:	855a                	mv	a0,s6
    80004a42:	ad9fc0ef          	jal	8000151a <uvmalloc>
    80004a46:	e0a43423          	sd	a0,-504(s0)
    80004a4a:	1a050363          	beqz	a0,80004bf0 <exec+0x324>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004a4e:	e2843b83          	ld	s7,-472(s0)
    80004a52:	e2042c03          	lw	s8,-480(s0)
    80004a56:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004a5a:	00098463          	beqz	s3,80004a62 <exec+0x196>
    80004a5e:	4901                	li	s2,0
    80004a60:	bfa1                	j	800049b8 <exec+0xec>
    sz = sz1;
    80004a62:	e0843903          	ld	s2,-504(s0)
    80004a66:	bfa5                	j	800049de <exec+0x112>
    80004a68:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004a6a:	8552                	mv	a0,s4
    80004a6c:	dbdfe0ef          	jal	80003828 <iunlockput>
  end_op();
    80004a70:	caeff0ef          	jal	80003f1e <end_op>
  p = myproc();
    80004a74:	918fd0ef          	jal	80001b8c <myproc>
    80004a78:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004a7a:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    80004a7e:	6985                	lui	s3,0x1
    80004a80:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80004a82:	99ca                	add	s3,s3,s2
    80004a84:	77fd                	lui	a5,0xfffff
    80004a86:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80004a8a:	4691                	li	a3,4
    80004a8c:	6609                	lui	a2,0x2
    80004a8e:	964e                	add	a2,a2,s3
    80004a90:	85ce                	mv	a1,s3
    80004a92:	855a                	mv	a0,s6
    80004a94:	a87fc0ef          	jal	8000151a <uvmalloc>
    80004a98:	892a                	mv	s2,a0
    80004a9a:	e0a43423          	sd	a0,-504(s0)
    80004a9e:	e519                	bnez	a0,80004aac <exec+0x1e0>
  if(pagetable)
    80004aa0:	e1343423          	sd	s3,-504(s0)
    80004aa4:	4a01                	li	s4,0
    80004aa6:	aab1                	j	80004c02 <exec+0x336>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004aa8:	4901                	li	s2,0
    80004aaa:	b7c1                	j	80004a6a <exec+0x19e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80004aac:	75f9                	lui	a1,0xffffe
    80004aae:	95aa                	add	a1,a1,a0
    80004ab0:	855a                	mv	a0,s6
    80004ab2:	c4dfc0ef          	jal	800016fe <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80004ab6:	7bfd                	lui	s7,0xfffff
    80004ab8:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80004aba:	e0043783          	ld	a5,-512(s0)
    80004abe:	6388                	ld	a0,0(a5)
    80004ac0:	cd39                	beqz	a0,80004b1e <exec+0x252>
    80004ac2:	e9040993          	addi	s3,s0,-368
    80004ac6:	f9040c13          	addi	s8,s0,-112
    80004aca:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004acc:	d48fc0ef          	jal	80001014 <strlen>
    80004ad0:	0015079b          	addiw	a5,a0,1
    80004ad4:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; /* riscv sp must be 16-byte aligned */
    80004ad8:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004adc:	11796e63          	bltu	s2,s7,80004bf8 <exec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004ae0:	e0043d03          	ld	s10,-512(s0)
    80004ae4:	000d3a03          	ld	s4,0(s10)
    80004ae8:	8552                	mv	a0,s4
    80004aea:	d2afc0ef          	jal	80001014 <strlen>
    80004aee:	0015069b          	addiw	a3,a0,1
    80004af2:	8652                	mv	a2,s4
    80004af4:	85ca                	mv	a1,s2
    80004af6:	855a                	mv	a0,s6
    80004af8:	c31fc0ef          	jal	80001728 <copyout>
    80004afc:	10054063          	bltz	a0,80004bfc <exec+0x330>
    ustack[argc] = sp;
    80004b00:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004b04:	0485                	addi	s1,s1,1
    80004b06:	008d0793          	addi	a5,s10,8
    80004b0a:	e0f43023          	sd	a5,-512(s0)
    80004b0e:	008d3503          	ld	a0,8(s10)
    80004b12:	c909                	beqz	a0,80004b24 <exec+0x258>
    if(argc >= MAXARG)
    80004b14:	09a1                	addi	s3,s3,8
    80004b16:	fb899be3          	bne	s3,s8,80004acc <exec+0x200>
  ip = 0;
    80004b1a:	4a01                	li	s4,0
    80004b1c:	a0dd                	j	80004c02 <exec+0x336>
  sp = sz;
    80004b1e:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    80004b22:	4481                	li	s1,0
  ustack[argc] = 0;
    80004b24:	00349793          	slli	a5,s1,0x3
    80004b28:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ff617f8>
    80004b2c:	97a2                	add	a5,a5,s0
    80004b2e:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004b32:	00148693          	addi	a3,s1,1
    80004b36:	068e                	slli	a3,a3,0x3
    80004b38:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004b3c:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004b40:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    80004b44:	f5796ee3          	bltu	s2,s7,80004aa0 <exec+0x1d4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004b48:	e9040613          	addi	a2,s0,-368
    80004b4c:	85ca                	mv	a1,s2
    80004b4e:	855a                	mv	a0,s6
    80004b50:	bd9fc0ef          	jal	80001728 <copyout>
    80004b54:	0e054263          	bltz	a0,80004c38 <exec+0x36c>
  p->trapframe->a1 = sp;
    80004b58:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80004b5c:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80004b60:	df843783          	ld	a5,-520(s0)
    80004b64:	0007c703          	lbu	a4,0(a5)
    80004b68:	cf11                	beqz	a4,80004b84 <exec+0x2b8>
    80004b6a:	0785                	addi	a5,a5,1
    if(*s == '/')
    80004b6c:	02f00693          	li	a3,47
    80004b70:	a039                	j	80004b7e <exec+0x2b2>
      last = s+1;
    80004b72:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    80004b76:	0785                	addi	a5,a5,1
    80004b78:	fff7c703          	lbu	a4,-1(a5)
    80004b7c:	c701                	beqz	a4,80004b84 <exec+0x2b8>
    if(*s == '/')
    80004b7e:	fed71ce3          	bne	a4,a3,80004b76 <exec+0x2aa>
    80004b82:	bfc5                	j	80004b72 <exec+0x2a6>
  safestrcpy(p->name, last, sizeof(p->name));
    80004b84:	4641                	li	a2,16
    80004b86:	df843583          	ld	a1,-520(s0)
    80004b8a:	158a8513          	addi	a0,s5,344
    80004b8e:	c54fc0ef          	jal	80000fe2 <safestrcpy>
  oldpagetable = p->pagetable;
    80004b92:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80004b96:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80004b9a:	e0843783          	ld	a5,-504(s0)
    80004b9e:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  /* initial program counter = main */
    80004ba2:	058ab783          	ld	a5,88(s5)
    80004ba6:	e6843703          	ld	a4,-408(s0)
    80004baa:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; /* initial stack pointer */
    80004bac:	058ab783          	ld	a5,88(s5)
    80004bb0:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004bb4:	85e6                	mv	a1,s9
    80004bb6:	902fd0ef          	jal	80001cb8 <proc_freepagetable>
  return argc; /* this ends up in a0, the first argument to main(argc, argv) */
    80004bba:	0004851b          	sext.w	a0,s1
    80004bbe:	79be                	ld	s3,488(sp)
    80004bc0:	7a1e                	ld	s4,480(sp)
    80004bc2:	6afe                	ld	s5,472(sp)
    80004bc4:	6b5e                	ld	s6,464(sp)
    80004bc6:	6bbe                	ld	s7,456(sp)
    80004bc8:	6c1e                	ld	s8,448(sp)
    80004bca:	7cfa                	ld	s9,440(sp)
    80004bcc:	7d5a                	ld	s10,432(sp)
    80004bce:	b3b5                	j	8000493a <exec+0x6e>
    80004bd0:	e1243423          	sd	s2,-504(s0)
    80004bd4:	7dba                	ld	s11,424(sp)
    80004bd6:	a035                	j	80004c02 <exec+0x336>
    80004bd8:	e1243423          	sd	s2,-504(s0)
    80004bdc:	7dba                	ld	s11,424(sp)
    80004bde:	a015                	j	80004c02 <exec+0x336>
    80004be0:	e1243423          	sd	s2,-504(s0)
    80004be4:	7dba                	ld	s11,424(sp)
    80004be6:	a831                	j	80004c02 <exec+0x336>
    80004be8:	e1243423          	sd	s2,-504(s0)
    80004bec:	7dba                	ld	s11,424(sp)
    80004bee:	a811                	j	80004c02 <exec+0x336>
    80004bf0:	e1243423          	sd	s2,-504(s0)
    80004bf4:	7dba                	ld	s11,424(sp)
    80004bf6:	a031                	j	80004c02 <exec+0x336>
  ip = 0;
    80004bf8:	4a01                	li	s4,0
    80004bfa:	a021                	j	80004c02 <exec+0x336>
    80004bfc:	4a01                	li	s4,0
  if(pagetable)
    80004bfe:	a011                	j	80004c02 <exec+0x336>
    80004c00:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004c02:	e0843583          	ld	a1,-504(s0)
    80004c06:	855a                	mv	a0,s6
    80004c08:	8b0fd0ef          	jal	80001cb8 <proc_freepagetable>
  return -1;
    80004c0c:	557d                	li	a0,-1
  if(ip){
    80004c0e:	000a1b63          	bnez	s4,80004c24 <exec+0x358>
    80004c12:	79be                	ld	s3,488(sp)
    80004c14:	7a1e                	ld	s4,480(sp)
    80004c16:	6afe                	ld	s5,472(sp)
    80004c18:	6b5e                	ld	s6,464(sp)
    80004c1a:	6bbe                	ld	s7,456(sp)
    80004c1c:	6c1e                	ld	s8,448(sp)
    80004c1e:	7cfa                	ld	s9,440(sp)
    80004c20:	7d5a                	ld	s10,432(sp)
    80004c22:	bb21                	j	8000493a <exec+0x6e>
    80004c24:	79be                	ld	s3,488(sp)
    80004c26:	6afe                	ld	s5,472(sp)
    80004c28:	6b5e                	ld	s6,464(sp)
    80004c2a:	6bbe                	ld	s7,456(sp)
    80004c2c:	6c1e                	ld	s8,448(sp)
    80004c2e:	7cfa                	ld	s9,440(sp)
    80004c30:	7d5a                	ld	s10,432(sp)
    80004c32:	b9ed                	j	8000492c <exec+0x60>
    80004c34:	6b5e                	ld	s6,464(sp)
    80004c36:	b9dd                	j	8000492c <exec+0x60>
  sz = sz1;
    80004c38:	e0843983          	ld	s3,-504(s0)
    80004c3c:	b595                	j	80004aa0 <exec+0x1d4>

0000000080004c3e <argfd>:

/* Fetch the nth word-sized system call argument as a file descriptor */
/* and return both the descriptor and the corresponding struct file. */
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004c3e:	7179                	addi	sp,sp,-48
    80004c40:	f406                	sd	ra,40(sp)
    80004c42:	f022                	sd	s0,32(sp)
    80004c44:	ec26                	sd	s1,24(sp)
    80004c46:	e84a                	sd	s2,16(sp)
    80004c48:	1800                	addi	s0,sp,48
    80004c4a:	892e                	mv	s2,a1
    80004c4c:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004c4e:	fdc40593          	addi	a1,s0,-36
    80004c52:	eebfd0ef          	jal	80002b3c <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004c56:	fdc42703          	lw	a4,-36(s0)
    80004c5a:	47bd                	li	a5,15
    80004c5c:	02e7e963          	bltu	a5,a4,80004c8e <argfd+0x50>
    80004c60:	f2dfc0ef          	jal	80001b8c <myproc>
    80004c64:	fdc42703          	lw	a4,-36(s0)
    80004c68:	01a70793          	addi	a5,a4,26
    80004c6c:	078e                	slli	a5,a5,0x3
    80004c6e:	953e                	add	a0,a0,a5
    80004c70:	611c                	ld	a5,0(a0)
    80004c72:	c385                	beqz	a5,80004c92 <argfd+0x54>
    return -1;
  if(pfd)
    80004c74:	00090463          	beqz	s2,80004c7c <argfd+0x3e>
    *pfd = fd;
    80004c78:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004c7c:	4501                	li	a0,0
  if(pf)
    80004c7e:	c091                	beqz	s1,80004c82 <argfd+0x44>
    *pf = f;
    80004c80:	e09c                	sd	a5,0(s1)
}
    80004c82:	70a2                	ld	ra,40(sp)
    80004c84:	7402                	ld	s0,32(sp)
    80004c86:	64e2                	ld	s1,24(sp)
    80004c88:	6942                	ld	s2,16(sp)
    80004c8a:	6145                	addi	sp,sp,48
    80004c8c:	8082                	ret
    return -1;
    80004c8e:	557d                	li	a0,-1
    80004c90:	bfcd                	j	80004c82 <argfd+0x44>
    80004c92:	557d                	li	a0,-1
    80004c94:	b7fd                	j	80004c82 <argfd+0x44>

0000000080004c96 <fdalloc>:

/* Allocate a file descriptor for the given file. */
/* Takes over file reference from caller on success. */
static int
fdalloc(struct file *f)
{
    80004c96:	1101                	addi	sp,sp,-32
    80004c98:	ec06                	sd	ra,24(sp)
    80004c9a:	e822                	sd	s0,16(sp)
    80004c9c:	e426                	sd	s1,8(sp)
    80004c9e:	1000                	addi	s0,sp,32
    80004ca0:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004ca2:	eebfc0ef          	jal	80001b8c <myproc>
    80004ca6:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004ca8:	0d050793          	addi	a5,a0,208
    80004cac:	4501                	li	a0,0
    80004cae:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004cb0:	6398                	ld	a4,0(a5)
    80004cb2:	cb19                	beqz	a4,80004cc8 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004cb4:	2505                	addiw	a0,a0,1
    80004cb6:	07a1                	addi	a5,a5,8
    80004cb8:	fed51ce3          	bne	a0,a3,80004cb0 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004cbc:	557d                	li	a0,-1
}
    80004cbe:	60e2                	ld	ra,24(sp)
    80004cc0:	6442                	ld	s0,16(sp)
    80004cc2:	64a2                	ld	s1,8(sp)
    80004cc4:	6105                	addi	sp,sp,32
    80004cc6:	8082                	ret
      p->ofile[fd] = f;
    80004cc8:	01a50793          	addi	a5,a0,26
    80004ccc:	078e                	slli	a5,a5,0x3
    80004cce:	963e                	add	a2,a2,a5
    80004cd0:	e204                	sd	s1,0(a2)
      return fd;
    80004cd2:	b7f5                	j	80004cbe <fdalloc+0x28>

0000000080004cd4 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004cd4:	715d                	addi	sp,sp,-80
    80004cd6:	e486                	sd	ra,72(sp)
    80004cd8:	e0a2                	sd	s0,64(sp)
    80004cda:	fc26                	sd	s1,56(sp)
    80004cdc:	f84a                	sd	s2,48(sp)
    80004cde:	f44e                	sd	s3,40(sp)
    80004ce0:	ec56                	sd	s5,24(sp)
    80004ce2:	e85a                	sd	s6,16(sp)
    80004ce4:	0880                	addi	s0,sp,80
    80004ce6:	8b2e                	mv	s6,a1
    80004ce8:	89b2                	mv	s3,a2
    80004cea:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004cec:	fb040593          	addi	a1,s0,-80
    80004cf0:	822ff0ef          	jal	80003d12 <nameiparent>
    80004cf4:	84aa                	mv	s1,a0
    80004cf6:	10050a63          	beqz	a0,80004e0a <create+0x136>
    return 0;

  ilock(dp);
    80004cfa:	925fe0ef          	jal	8000361e <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004cfe:	4601                	li	a2,0
    80004d00:	fb040593          	addi	a1,s0,-80
    80004d04:	8526                	mv	a0,s1
    80004d06:	d8dfe0ef          	jal	80003a92 <dirlookup>
    80004d0a:	8aaa                	mv	s5,a0
    80004d0c:	c129                	beqz	a0,80004d4e <create+0x7a>
    iunlockput(dp);
    80004d0e:	8526                	mv	a0,s1
    80004d10:	b19fe0ef          	jal	80003828 <iunlockput>
    ilock(ip);
    80004d14:	8556                	mv	a0,s5
    80004d16:	909fe0ef          	jal	8000361e <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004d1a:	4789                	li	a5,2
    80004d1c:	02fb1463          	bne	s6,a5,80004d44 <create+0x70>
    80004d20:	044ad783          	lhu	a5,68(s5)
    80004d24:	37f9                	addiw	a5,a5,-2
    80004d26:	17c2                	slli	a5,a5,0x30
    80004d28:	93c1                	srli	a5,a5,0x30
    80004d2a:	4705                	li	a4,1
    80004d2c:	00f76c63          	bltu	a4,a5,80004d44 <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004d30:	8556                	mv	a0,s5
    80004d32:	60a6                	ld	ra,72(sp)
    80004d34:	6406                	ld	s0,64(sp)
    80004d36:	74e2                	ld	s1,56(sp)
    80004d38:	7942                	ld	s2,48(sp)
    80004d3a:	79a2                	ld	s3,40(sp)
    80004d3c:	6ae2                	ld	s5,24(sp)
    80004d3e:	6b42                	ld	s6,16(sp)
    80004d40:	6161                	addi	sp,sp,80
    80004d42:	8082                	ret
    iunlockput(ip);
    80004d44:	8556                	mv	a0,s5
    80004d46:	ae3fe0ef          	jal	80003828 <iunlockput>
    return 0;
    80004d4a:	4a81                	li	s5,0
    80004d4c:	b7d5                	j	80004d30 <create+0x5c>
    80004d4e:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80004d50:	85da                	mv	a1,s6
    80004d52:	4088                	lw	a0,0(s1)
    80004d54:	f5afe0ef          	jal	800034ae <ialloc>
    80004d58:	8a2a                	mv	s4,a0
    80004d5a:	cd15                	beqz	a0,80004d96 <create+0xc2>
  ilock(ip);
    80004d5c:	8c3fe0ef          	jal	8000361e <ilock>
  ip->major = major;
    80004d60:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80004d64:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004d68:	4905                	li	s2,1
    80004d6a:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80004d6e:	8552                	mv	a0,s4
    80004d70:	ffafe0ef          	jal	8000356a <iupdate>
  if(type == T_DIR){  /* Create . and .. entries. */
    80004d74:	032b0763          	beq	s6,s2,80004da2 <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004d78:	004a2603          	lw	a2,4(s4)
    80004d7c:	fb040593          	addi	a1,s0,-80
    80004d80:	8526                	mv	a0,s1
    80004d82:	eddfe0ef          	jal	80003c5e <dirlink>
    80004d86:	06054563          	bltz	a0,80004df0 <create+0x11c>
  iunlockput(dp);
    80004d8a:	8526                	mv	a0,s1
    80004d8c:	a9dfe0ef          	jal	80003828 <iunlockput>
  return ip;
    80004d90:	8ad2                	mv	s5,s4
    80004d92:	7a02                	ld	s4,32(sp)
    80004d94:	bf71                	j	80004d30 <create+0x5c>
    iunlockput(dp);
    80004d96:	8526                	mv	a0,s1
    80004d98:	a91fe0ef          	jal	80003828 <iunlockput>
    return 0;
    80004d9c:	8ad2                	mv	s5,s4
    80004d9e:	7a02                	ld	s4,32(sp)
    80004da0:	bf41                	j	80004d30 <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004da2:	004a2603          	lw	a2,4(s4)
    80004da6:	00004597          	auipc	a1,0x4
    80004daa:	aa258593          	addi	a1,a1,-1374 # 80008848 <etext+0x848>
    80004dae:	8552                	mv	a0,s4
    80004db0:	eaffe0ef          	jal	80003c5e <dirlink>
    80004db4:	02054e63          	bltz	a0,80004df0 <create+0x11c>
    80004db8:	40d0                	lw	a2,4(s1)
    80004dba:	00004597          	auipc	a1,0x4
    80004dbe:	a9658593          	addi	a1,a1,-1386 # 80008850 <etext+0x850>
    80004dc2:	8552                	mv	a0,s4
    80004dc4:	e9bfe0ef          	jal	80003c5e <dirlink>
    80004dc8:	02054463          	bltz	a0,80004df0 <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004dcc:	004a2603          	lw	a2,4(s4)
    80004dd0:	fb040593          	addi	a1,s0,-80
    80004dd4:	8526                	mv	a0,s1
    80004dd6:	e89fe0ef          	jal	80003c5e <dirlink>
    80004dda:	00054b63          	bltz	a0,80004df0 <create+0x11c>
    dp->nlink++;  /* for ".." */
    80004dde:	04a4d783          	lhu	a5,74(s1)
    80004de2:	2785                	addiw	a5,a5,1
    80004de4:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004de8:	8526                	mv	a0,s1
    80004dea:	f80fe0ef          	jal	8000356a <iupdate>
    80004dee:	bf71                	j	80004d8a <create+0xb6>
  ip->nlink = 0;
    80004df0:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80004df4:	8552                	mv	a0,s4
    80004df6:	f74fe0ef          	jal	8000356a <iupdate>
  iunlockput(ip);
    80004dfa:	8552                	mv	a0,s4
    80004dfc:	a2dfe0ef          	jal	80003828 <iunlockput>
  iunlockput(dp);
    80004e00:	8526                	mv	a0,s1
    80004e02:	a27fe0ef          	jal	80003828 <iunlockput>
  return 0;
    80004e06:	7a02                	ld	s4,32(sp)
    80004e08:	b725                	j	80004d30 <create+0x5c>
    return 0;
    80004e0a:	8aaa                	mv	s5,a0
    80004e0c:	b715                	j	80004d30 <create+0x5c>

0000000080004e0e <sys_dup>:
{
    80004e0e:	7179                	addi	sp,sp,-48
    80004e10:	f406                	sd	ra,40(sp)
    80004e12:	f022                	sd	s0,32(sp)
    80004e14:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004e16:	fd840613          	addi	a2,s0,-40
    80004e1a:	4581                	li	a1,0
    80004e1c:	4501                	li	a0,0
    80004e1e:	e21ff0ef          	jal	80004c3e <argfd>
    return -1;
    80004e22:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004e24:	02054363          	bltz	a0,80004e4a <sys_dup+0x3c>
    80004e28:	ec26                	sd	s1,24(sp)
    80004e2a:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004e2c:	fd843903          	ld	s2,-40(s0)
    80004e30:	854a                	mv	a0,s2
    80004e32:	e65ff0ef          	jal	80004c96 <fdalloc>
    80004e36:	84aa                	mv	s1,a0
    return -1;
    80004e38:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004e3a:	00054d63          	bltz	a0,80004e54 <sys_dup+0x46>
  filedup(f);
    80004e3e:	854a                	mv	a0,s2
    80004e40:	c48ff0ef          	jal	80004288 <filedup>
  return fd;
    80004e44:	87a6                	mv	a5,s1
    80004e46:	64e2                	ld	s1,24(sp)
    80004e48:	6942                	ld	s2,16(sp)
}
    80004e4a:	853e                	mv	a0,a5
    80004e4c:	70a2                	ld	ra,40(sp)
    80004e4e:	7402                	ld	s0,32(sp)
    80004e50:	6145                	addi	sp,sp,48
    80004e52:	8082                	ret
    80004e54:	64e2                	ld	s1,24(sp)
    80004e56:	6942                	ld	s2,16(sp)
    80004e58:	bfcd                	j	80004e4a <sys_dup+0x3c>

0000000080004e5a <sys_read>:
{
    80004e5a:	7179                	addi	sp,sp,-48
    80004e5c:	f406                	sd	ra,40(sp)
    80004e5e:	f022                	sd	s0,32(sp)
    80004e60:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004e62:	fd840593          	addi	a1,s0,-40
    80004e66:	4505                	li	a0,1
    80004e68:	cf3fd0ef          	jal	80002b5a <argaddr>
  argint(2, &n);
    80004e6c:	fe440593          	addi	a1,s0,-28
    80004e70:	4509                	li	a0,2
    80004e72:	ccbfd0ef          	jal	80002b3c <argint>
  if(argfd(0, 0, &f) < 0)
    80004e76:	fe840613          	addi	a2,s0,-24
    80004e7a:	4581                	li	a1,0
    80004e7c:	4501                	li	a0,0
    80004e7e:	dc1ff0ef          	jal	80004c3e <argfd>
    80004e82:	87aa                	mv	a5,a0
    return -1;
    80004e84:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004e86:	0007ca63          	bltz	a5,80004e9a <sys_read+0x40>
  return fileread(f, p, n);
    80004e8a:	fe442603          	lw	a2,-28(s0)
    80004e8e:	fd843583          	ld	a1,-40(s0)
    80004e92:	fe843503          	ld	a0,-24(s0)
    80004e96:	d58ff0ef          	jal	800043ee <fileread>
}
    80004e9a:	70a2                	ld	ra,40(sp)
    80004e9c:	7402                	ld	s0,32(sp)
    80004e9e:	6145                	addi	sp,sp,48
    80004ea0:	8082                	ret

0000000080004ea2 <sys_write>:
{
    80004ea2:	7179                	addi	sp,sp,-48
    80004ea4:	f406                	sd	ra,40(sp)
    80004ea6:	f022                	sd	s0,32(sp)
    80004ea8:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004eaa:	fd840593          	addi	a1,s0,-40
    80004eae:	4505                	li	a0,1
    80004eb0:	cabfd0ef          	jal	80002b5a <argaddr>
  argint(2, &n);
    80004eb4:	fe440593          	addi	a1,s0,-28
    80004eb8:	4509                	li	a0,2
    80004eba:	c83fd0ef          	jal	80002b3c <argint>
  if(argfd(0, 0, &f) < 0)
    80004ebe:	fe840613          	addi	a2,s0,-24
    80004ec2:	4581                	li	a1,0
    80004ec4:	4501                	li	a0,0
    80004ec6:	d79ff0ef          	jal	80004c3e <argfd>
    80004eca:	87aa                	mv	a5,a0
    return -1;
    80004ecc:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004ece:	0007ca63          	bltz	a5,80004ee2 <sys_write+0x40>
  return filewrite(f, p, n);
    80004ed2:	fe442603          	lw	a2,-28(s0)
    80004ed6:	fd843583          	ld	a1,-40(s0)
    80004eda:	fe843503          	ld	a0,-24(s0)
    80004ede:	dceff0ef          	jal	800044ac <filewrite>
}
    80004ee2:	70a2                	ld	ra,40(sp)
    80004ee4:	7402                	ld	s0,32(sp)
    80004ee6:	6145                	addi	sp,sp,48
    80004ee8:	8082                	ret

0000000080004eea <sys_close>:
{
    80004eea:	1101                	addi	sp,sp,-32
    80004eec:	ec06                	sd	ra,24(sp)
    80004eee:	e822                	sd	s0,16(sp)
    80004ef0:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004ef2:	fe040613          	addi	a2,s0,-32
    80004ef6:	fec40593          	addi	a1,s0,-20
    80004efa:	4501                	li	a0,0
    80004efc:	d43ff0ef          	jal	80004c3e <argfd>
    return -1;
    80004f00:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004f02:	02054063          	bltz	a0,80004f22 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004f06:	c87fc0ef          	jal	80001b8c <myproc>
    80004f0a:	fec42783          	lw	a5,-20(s0)
    80004f0e:	07e9                	addi	a5,a5,26
    80004f10:	078e                	slli	a5,a5,0x3
    80004f12:	953e                	add	a0,a0,a5
    80004f14:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004f18:	fe043503          	ld	a0,-32(s0)
    80004f1c:	bb2ff0ef          	jal	800042ce <fileclose>
  return 0;
    80004f20:	4781                	li	a5,0
}
    80004f22:	853e                	mv	a0,a5
    80004f24:	60e2                	ld	ra,24(sp)
    80004f26:	6442                	ld	s0,16(sp)
    80004f28:	6105                	addi	sp,sp,32
    80004f2a:	8082                	ret

0000000080004f2c <sys_fstat>:
{
    80004f2c:	1101                	addi	sp,sp,-32
    80004f2e:	ec06                	sd	ra,24(sp)
    80004f30:	e822                	sd	s0,16(sp)
    80004f32:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004f34:	fe040593          	addi	a1,s0,-32
    80004f38:	4505                	li	a0,1
    80004f3a:	c21fd0ef          	jal	80002b5a <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004f3e:	fe840613          	addi	a2,s0,-24
    80004f42:	4581                	li	a1,0
    80004f44:	4501                	li	a0,0
    80004f46:	cf9ff0ef          	jal	80004c3e <argfd>
    80004f4a:	87aa                	mv	a5,a0
    return -1;
    80004f4c:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004f4e:	0007c863          	bltz	a5,80004f5e <sys_fstat+0x32>
  return filestat(f, st);
    80004f52:	fe043583          	ld	a1,-32(s0)
    80004f56:	fe843503          	ld	a0,-24(s0)
    80004f5a:	c36ff0ef          	jal	80004390 <filestat>
}
    80004f5e:	60e2                	ld	ra,24(sp)
    80004f60:	6442                	ld	s0,16(sp)
    80004f62:	6105                	addi	sp,sp,32
    80004f64:	8082                	ret

0000000080004f66 <sys_link>:
{
    80004f66:	7169                	addi	sp,sp,-304
    80004f68:	f606                	sd	ra,296(sp)
    80004f6a:	f222                	sd	s0,288(sp)
    80004f6c:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f6e:	08000613          	li	a2,128
    80004f72:	ed040593          	addi	a1,s0,-304
    80004f76:	4501                	li	a0,0
    80004f78:	bfffd0ef          	jal	80002b76 <argstr>
    return -1;
    80004f7c:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f7e:	0c054e63          	bltz	a0,8000505a <sys_link+0xf4>
    80004f82:	08000613          	li	a2,128
    80004f86:	f5040593          	addi	a1,s0,-176
    80004f8a:	4505                	li	a0,1
    80004f8c:	bebfd0ef          	jal	80002b76 <argstr>
    return -1;
    80004f90:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f92:	0c054463          	bltz	a0,8000505a <sys_link+0xf4>
    80004f96:	ee26                	sd	s1,280(sp)
  begin_op();
    80004f98:	f1dfe0ef          	jal	80003eb4 <begin_op>
  if((ip = namei(old)) == 0){
    80004f9c:	ed040513          	addi	a0,s0,-304
    80004fa0:	d59fe0ef          	jal	80003cf8 <namei>
    80004fa4:	84aa                	mv	s1,a0
    80004fa6:	c53d                	beqz	a0,80005014 <sys_link+0xae>
  ilock(ip);
    80004fa8:	e76fe0ef          	jal	8000361e <ilock>
  if(ip->type == T_DIR){
    80004fac:	04449703          	lh	a4,68(s1)
    80004fb0:	4785                	li	a5,1
    80004fb2:	06f70663          	beq	a4,a5,8000501e <sys_link+0xb8>
    80004fb6:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004fb8:	04a4d783          	lhu	a5,74(s1)
    80004fbc:	2785                	addiw	a5,a5,1
    80004fbe:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004fc2:	8526                	mv	a0,s1
    80004fc4:	da6fe0ef          	jal	8000356a <iupdate>
  iunlock(ip);
    80004fc8:	8526                	mv	a0,s1
    80004fca:	f02fe0ef          	jal	800036cc <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004fce:	fd040593          	addi	a1,s0,-48
    80004fd2:	f5040513          	addi	a0,s0,-176
    80004fd6:	d3dfe0ef          	jal	80003d12 <nameiparent>
    80004fda:	892a                	mv	s2,a0
    80004fdc:	cd21                	beqz	a0,80005034 <sys_link+0xce>
  ilock(dp);
    80004fde:	e40fe0ef          	jal	8000361e <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004fe2:	00092703          	lw	a4,0(s2)
    80004fe6:	409c                	lw	a5,0(s1)
    80004fe8:	04f71363          	bne	a4,a5,8000502e <sys_link+0xc8>
    80004fec:	40d0                	lw	a2,4(s1)
    80004fee:	fd040593          	addi	a1,s0,-48
    80004ff2:	854a                	mv	a0,s2
    80004ff4:	c6bfe0ef          	jal	80003c5e <dirlink>
    80004ff8:	02054b63          	bltz	a0,8000502e <sys_link+0xc8>
  iunlockput(dp);
    80004ffc:	854a                	mv	a0,s2
    80004ffe:	82bfe0ef          	jal	80003828 <iunlockput>
  iput(ip);
    80005002:	8526                	mv	a0,s1
    80005004:	f9cfe0ef          	jal	800037a0 <iput>
  end_op();
    80005008:	f17fe0ef          	jal	80003f1e <end_op>
  return 0;
    8000500c:	4781                	li	a5,0
    8000500e:	64f2                	ld	s1,280(sp)
    80005010:	6952                	ld	s2,272(sp)
    80005012:	a0a1                	j	8000505a <sys_link+0xf4>
    end_op();
    80005014:	f0bfe0ef          	jal	80003f1e <end_op>
    return -1;
    80005018:	57fd                	li	a5,-1
    8000501a:	64f2                	ld	s1,280(sp)
    8000501c:	a83d                	j	8000505a <sys_link+0xf4>
    iunlockput(ip);
    8000501e:	8526                	mv	a0,s1
    80005020:	809fe0ef          	jal	80003828 <iunlockput>
    end_op();
    80005024:	efbfe0ef          	jal	80003f1e <end_op>
    return -1;
    80005028:	57fd                	li	a5,-1
    8000502a:	64f2                	ld	s1,280(sp)
    8000502c:	a03d                	j	8000505a <sys_link+0xf4>
    iunlockput(dp);
    8000502e:	854a                	mv	a0,s2
    80005030:	ff8fe0ef          	jal	80003828 <iunlockput>
  ilock(ip);
    80005034:	8526                	mv	a0,s1
    80005036:	de8fe0ef          	jal	8000361e <ilock>
  ip->nlink--;
    8000503a:	04a4d783          	lhu	a5,74(s1)
    8000503e:	37fd                	addiw	a5,a5,-1
    80005040:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005044:	8526                	mv	a0,s1
    80005046:	d24fe0ef          	jal	8000356a <iupdate>
  iunlockput(ip);
    8000504a:	8526                	mv	a0,s1
    8000504c:	fdcfe0ef          	jal	80003828 <iunlockput>
  end_op();
    80005050:	ecffe0ef          	jal	80003f1e <end_op>
  return -1;
    80005054:	57fd                	li	a5,-1
    80005056:	64f2                	ld	s1,280(sp)
    80005058:	6952                	ld	s2,272(sp)
}
    8000505a:	853e                	mv	a0,a5
    8000505c:	70b2                	ld	ra,296(sp)
    8000505e:	7412                	ld	s0,288(sp)
    80005060:	6155                	addi	sp,sp,304
    80005062:	8082                	ret

0000000080005064 <sys_unlink>:
{
    80005064:	7151                	addi	sp,sp,-240
    80005066:	f586                	sd	ra,232(sp)
    80005068:	f1a2                	sd	s0,224(sp)
    8000506a:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    8000506c:	08000613          	li	a2,128
    80005070:	f3040593          	addi	a1,s0,-208
    80005074:	4501                	li	a0,0
    80005076:	b01fd0ef          	jal	80002b76 <argstr>
    8000507a:	16054063          	bltz	a0,800051da <sys_unlink+0x176>
    8000507e:	eda6                	sd	s1,216(sp)
  begin_op();
    80005080:	e35fe0ef          	jal	80003eb4 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80005084:	fb040593          	addi	a1,s0,-80
    80005088:	f3040513          	addi	a0,s0,-208
    8000508c:	c87fe0ef          	jal	80003d12 <nameiparent>
    80005090:	84aa                	mv	s1,a0
    80005092:	c945                	beqz	a0,80005142 <sys_unlink+0xde>
  ilock(dp);
    80005094:	d8afe0ef          	jal	8000361e <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005098:	00003597          	auipc	a1,0x3
    8000509c:	7b058593          	addi	a1,a1,1968 # 80008848 <etext+0x848>
    800050a0:	fb040513          	addi	a0,s0,-80
    800050a4:	9d9fe0ef          	jal	80003a7c <namecmp>
    800050a8:	10050e63          	beqz	a0,800051c4 <sys_unlink+0x160>
    800050ac:	00003597          	auipc	a1,0x3
    800050b0:	7a458593          	addi	a1,a1,1956 # 80008850 <etext+0x850>
    800050b4:	fb040513          	addi	a0,s0,-80
    800050b8:	9c5fe0ef          	jal	80003a7c <namecmp>
    800050bc:	10050463          	beqz	a0,800051c4 <sys_unlink+0x160>
    800050c0:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    800050c2:	f2c40613          	addi	a2,s0,-212
    800050c6:	fb040593          	addi	a1,s0,-80
    800050ca:	8526                	mv	a0,s1
    800050cc:	9c7fe0ef          	jal	80003a92 <dirlookup>
    800050d0:	892a                	mv	s2,a0
    800050d2:	0e050863          	beqz	a0,800051c2 <sys_unlink+0x15e>
  ilock(ip);
    800050d6:	d48fe0ef          	jal	8000361e <ilock>
  if(ip->nlink < 1)
    800050da:	04a91783          	lh	a5,74(s2)
    800050de:	06f05763          	blez	a5,8000514c <sys_unlink+0xe8>
  if(ip->type == T_DIR && !isdirempty(ip)){
    800050e2:	04491703          	lh	a4,68(s2)
    800050e6:	4785                	li	a5,1
    800050e8:	06f70963          	beq	a4,a5,8000515a <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    800050ec:	4641                	li	a2,16
    800050ee:	4581                	li	a1,0
    800050f0:	fc040513          	addi	a0,s0,-64
    800050f4:	db1fb0ef          	jal	80000ea4 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800050f8:	4741                	li	a4,16
    800050fa:	f2c42683          	lw	a3,-212(s0)
    800050fe:	fc040613          	addi	a2,s0,-64
    80005102:	4581                	li	a1,0
    80005104:	8526                	mv	a0,s1
    80005106:	869fe0ef          	jal	8000396e <writei>
    8000510a:	47c1                	li	a5,16
    8000510c:	08f51b63          	bne	a0,a5,800051a2 <sys_unlink+0x13e>
  if(ip->type == T_DIR){
    80005110:	04491703          	lh	a4,68(s2)
    80005114:	4785                	li	a5,1
    80005116:	08f70d63          	beq	a4,a5,800051b0 <sys_unlink+0x14c>
  iunlockput(dp);
    8000511a:	8526                	mv	a0,s1
    8000511c:	f0cfe0ef          	jal	80003828 <iunlockput>
  ip->nlink--;
    80005120:	04a95783          	lhu	a5,74(s2)
    80005124:	37fd                	addiw	a5,a5,-1
    80005126:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    8000512a:	854a                	mv	a0,s2
    8000512c:	c3efe0ef          	jal	8000356a <iupdate>
  iunlockput(ip);
    80005130:	854a                	mv	a0,s2
    80005132:	ef6fe0ef          	jal	80003828 <iunlockput>
  end_op();
    80005136:	de9fe0ef          	jal	80003f1e <end_op>
  return 0;
    8000513a:	4501                	li	a0,0
    8000513c:	64ee                	ld	s1,216(sp)
    8000513e:	694e                	ld	s2,208(sp)
    80005140:	a849                	j	800051d2 <sys_unlink+0x16e>
    end_op();
    80005142:	dddfe0ef          	jal	80003f1e <end_op>
    return -1;
    80005146:	557d                	li	a0,-1
    80005148:	64ee                	ld	s1,216(sp)
    8000514a:	a061                	j	800051d2 <sys_unlink+0x16e>
    8000514c:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    8000514e:	00003517          	auipc	a0,0x3
    80005152:	70a50513          	addi	a0,a0,1802 # 80008858 <etext+0x858>
    80005156:	e3efb0ef          	jal	80000794 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    8000515a:	04c92703          	lw	a4,76(s2)
    8000515e:	02000793          	li	a5,32
    80005162:	f8e7f5e3          	bgeu	a5,a4,800050ec <sys_unlink+0x88>
    80005166:	e5ce                	sd	s3,200(sp)
    80005168:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000516c:	4741                	li	a4,16
    8000516e:	86ce                	mv	a3,s3
    80005170:	f1840613          	addi	a2,s0,-232
    80005174:	4581                	li	a1,0
    80005176:	854a                	mv	a0,s2
    80005178:	efafe0ef          	jal	80003872 <readi>
    8000517c:	47c1                	li	a5,16
    8000517e:	00f51c63          	bne	a0,a5,80005196 <sys_unlink+0x132>
    if(de.inum != 0)
    80005182:	f1845783          	lhu	a5,-232(s0)
    80005186:	efa1                	bnez	a5,800051de <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005188:	29c1                	addiw	s3,s3,16
    8000518a:	04c92783          	lw	a5,76(s2)
    8000518e:	fcf9efe3          	bltu	s3,a5,8000516c <sys_unlink+0x108>
    80005192:	69ae                	ld	s3,200(sp)
    80005194:	bfa1                	j	800050ec <sys_unlink+0x88>
      panic("isdirempty: readi");
    80005196:	00003517          	auipc	a0,0x3
    8000519a:	6da50513          	addi	a0,a0,1754 # 80008870 <etext+0x870>
    8000519e:	df6fb0ef          	jal	80000794 <panic>
    800051a2:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    800051a4:	00003517          	auipc	a0,0x3
    800051a8:	6e450513          	addi	a0,a0,1764 # 80008888 <etext+0x888>
    800051ac:	de8fb0ef          	jal	80000794 <panic>
    dp->nlink--;
    800051b0:	04a4d783          	lhu	a5,74(s1)
    800051b4:	37fd                	addiw	a5,a5,-1
    800051b6:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800051ba:	8526                	mv	a0,s1
    800051bc:	baefe0ef          	jal	8000356a <iupdate>
    800051c0:	bfa9                	j	8000511a <sys_unlink+0xb6>
    800051c2:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800051c4:	8526                	mv	a0,s1
    800051c6:	e62fe0ef          	jal	80003828 <iunlockput>
  end_op();
    800051ca:	d55fe0ef          	jal	80003f1e <end_op>
  return -1;
    800051ce:	557d                	li	a0,-1
    800051d0:	64ee                	ld	s1,216(sp)
}
    800051d2:	70ae                	ld	ra,232(sp)
    800051d4:	740e                	ld	s0,224(sp)
    800051d6:	616d                	addi	sp,sp,240
    800051d8:	8082                	ret
    return -1;
    800051da:	557d                	li	a0,-1
    800051dc:	bfdd                	j	800051d2 <sys_unlink+0x16e>
    iunlockput(ip);
    800051de:	854a                	mv	a0,s2
    800051e0:	e48fe0ef          	jal	80003828 <iunlockput>
    goto bad;
    800051e4:	694e                	ld	s2,208(sp)
    800051e6:	69ae                	ld	s3,200(sp)
    800051e8:	bff1                	j	800051c4 <sys_unlink+0x160>

00000000800051ea <sys_open>:

uint64
sys_open(void)
{
    800051ea:	7131                	addi	sp,sp,-192
    800051ec:	fd06                	sd	ra,184(sp)
    800051ee:	f922                	sd	s0,176(sp)
    800051f0:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800051f2:	f4c40593          	addi	a1,s0,-180
    800051f6:	4505                	li	a0,1
    800051f8:	945fd0ef          	jal	80002b3c <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    800051fc:	08000613          	li	a2,128
    80005200:	f5040593          	addi	a1,s0,-176
    80005204:	4501                	li	a0,0
    80005206:	971fd0ef          	jal	80002b76 <argstr>
    8000520a:	87aa                	mv	a5,a0
    return -1;
    8000520c:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000520e:	0a07c263          	bltz	a5,800052b2 <sys_open+0xc8>
    80005212:	f526                	sd	s1,168(sp)

  begin_op();
    80005214:	ca1fe0ef          	jal	80003eb4 <begin_op>

  if(omode & O_CREATE){
    80005218:	f4c42783          	lw	a5,-180(s0)
    8000521c:	2007f793          	andi	a5,a5,512
    80005220:	c3d5                	beqz	a5,800052c4 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80005222:	4681                	li	a3,0
    80005224:	4601                	li	a2,0
    80005226:	4589                	li	a1,2
    80005228:	f5040513          	addi	a0,s0,-176
    8000522c:	aa9ff0ef          	jal	80004cd4 <create>
    80005230:	84aa                	mv	s1,a0
    if(ip == 0){
    80005232:	c541                	beqz	a0,800052ba <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005234:	04449703          	lh	a4,68(s1)
    80005238:	478d                	li	a5,3
    8000523a:	00f71763          	bne	a4,a5,80005248 <sys_open+0x5e>
    8000523e:	0464d703          	lhu	a4,70(s1)
    80005242:	47a5                	li	a5,9
    80005244:	0ae7ed63          	bltu	a5,a4,800052fe <sys_open+0x114>
    80005248:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    8000524a:	fe1fe0ef          	jal	8000422a <filealloc>
    8000524e:	892a                	mv	s2,a0
    80005250:	c179                	beqz	a0,80005316 <sys_open+0x12c>
    80005252:	ed4e                	sd	s3,152(sp)
    80005254:	a43ff0ef          	jal	80004c96 <fdalloc>
    80005258:	89aa                	mv	s3,a0
    8000525a:	0a054a63          	bltz	a0,8000530e <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    8000525e:	04449703          	lh	a4,68(s1)
    80005262:	478d                	li	a5,3
    80005264:	0cf70263          	beq	a4,a5,80005328 <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005268:	4789                	li	a5,2
    8000526a:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    8000526e:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005272:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005276:	f4c42783          	lw	a5,-180(s0)
    8000527a:	0017c713          	xori	a4,a5,1
    8000527e:	8b05                	andi	a4,a4,1
    80005280:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005284:	0037f713          	andi	a4,a5,3
    80005288:	00e03733          	snez	a4,a4
    8000528c:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005290:	4007f793          	andi	a5,a5,1024
    80005294:	c791                	beqz	a5,800052a0 <sys_open+0xb6>
    80005296:	04449703          	lh	a4,68(s1)
    8000529a:	4789                	li	a5,2
    8000529c:	08f70d63          	beq	a4,a5,80005336 <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800052a0:	8526                	mv	a0,s1
    800052a2:	c2afe0ef          	jal	800036cc <iunlock>
  end_op();
    800052a6:	c79fe0ef          	jal	80003f1e <end_op>

  return fd;
    800052aa:	854e                	mv	a0,s3
    800052ac:	74aa                	ld	s1,168(sp)
    800052ae:	790a                	ld	s2,160(sp)
    800052b0:	69ea                	ld	s3,152(sp)
}
    800052b2:	70ea                	ld	ra,184(sp)
    800052b4:	744a                	ld	s0,176(sp)
    800052b6:	6129                	addi	sp,sp,192
    800052b8:	8082                	ret
      end_op();
    800052ba:	c65fe0ef          	jal	80003f1e <end_op>
      return -1;
    800052be:	557d                	li	a0,-1
    800052c0:	74aa                	ld	s1,168(sp)
    800052c2:	bfc5                	j	800052b2 <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    800052c4:	f5040513          	addi	a0,s0,-176
    800052c8:	a31fe0ef          	jal	80003cf8 <namei>
    800052cc:	84aa                	mv	s1,a0
    800052ce:	c11d                	beqz	a0,800052f4 <sys_open+0x10a>
    ilock(ip);
    800052d0:	b4efe0ef          	jal	8000361e <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800052d4:	04449703          	lh	a4,68(s1)
    800052d8:	4785                	li	a5,1
    800052da:	f4f71de3          	bne	a4,a5,80005234 <sys_open+0x4a>
    800052de:	f4c42783          	lw	a5,-180(s0)
    800052e2:	d3bd                	beqz	a5,80005248 <sys_open+0x5e>
      iunlockput(ip);
    800052e4:	8526                	mv	a0,s1
    800052e6:	d42fe0ef          	jal	80003828 <iunlockput>
      end_op();
    800052ea:	c35fe0ef          	jal	80003f1e <end_op>
      return -1;
    800052ee:	557d                	li	a0,-1
    800052f0:	74aa                	ld	s1,168(sp)
    800052f2:	b7c1                	j	800052b2 <sys_open+0xc8>
      end_op();
    800052f4:	c2bfe0ef          	jal	80003f1e <end_op>
      return -1;
    800052f8:	557d                	li	a0,-1
    800052fa:	74aa                	ld	s1,168(sp)
    800052fc:	bf5d                	j	800052b2 <sys_open+0xc8>
    iunlockput(ip);
    800052fe:	8526                	mv	a0,s1
    80005300:	d28fe0ef          	jal	80003828 <iunlockput>
    end_op();
    80005304:	c1bfe0ef          	jal	80003f1e <end_op>
    return -1;
    80005308:	557d                	li	a0,-1
    8000530a:	74aa                	ld	s1,168(sp)
    8000530c:	b75d                	j	800052b2 <sys_open+0xc8>
      fileclose(f);
    8000530e:	854a                	mv	a0,s2
    80005310:	fbffe0ef          	jal	800042ce <fileclose>
    80005314:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005316:	8526                	mv	a0,s1
    80005318:	d10fe0ef          	jal	80003828 <iunlockput>
    end_op();
    8000531c:	c03fe0ef          	jal	80003f1e <end_op>
    return -1;
    80005320:	557d                	li	a0,-1
    80005322:	74aa                	ld	s1,168(sp)
    80005324:	790a                	ld	s2,160(sp)
    80005326:	b771                	j	800052b2 <sys_open+0xc8>
    f->type = FD_DEVICE;
    80005328:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    8000532c:	04649783          	lh	a5,70(s1)
    80005330:	02f91223          	sh	a5,36(s2)
    80005334:	bf3d                	j	80005272 <sys_open+0x88>
    itrunc(ip);
    80005336:	8526                	mv	a0,s1
    80005338:	bd4fe0ef          	jal	8000370c <itrunc>
    8000533c:	b795                	j	800052a0 <sys_open+0xb6>

000000008000533e <sys_mkdir>:

uint64
sys_mkdir(void)
{
    8000533e:	7175                	addi	sp,sp,-144
    80005340:	e506                	sd	ra,136(sp)
    80005342:	e122                	sd	s0,128(sp)
    80005344:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005346:	b6ffe0ef          	jal	80003eb4 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000534a:	08000613          	li	a2,128
    8000534e:	f7040593          	addi	a1,s0,-144
    80005352:	4501                	li	a0,0
    80005354:	823fd0ef          	jal	80002b76 <argstr>
    80005358:	02054363          	bltz	a0,8000537e <sys_mkdir+0x40>
    8000535c:	4681                	li	a3,0
    8000535e:	4601                	li	a2,0
    80005360:	4585                	li	a1,1
    80005362:	f7040513          	addi	a0,s0,-144
    80005366:	96fff0ef          	jal	80004cd4 <create>
    8000536a:	c911                	beqz	a0,8000537e <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000536c:	cbcfe0ef          	jal	80003828 <iunlockput>
  end_op();
    80005370:	baffe0ef          	jal	80003f1e <end_op>
  return 0;
    80005374:	4501                	li	a0,0
}
    80005376:	60aa                	ld	ra,136(sp)
    80005378:	640a                	ld	s0,128(sp)
    8000537a:	6149                	addi	sp,sp,144
    8000537c:	8082                	ret
    end_op();
    8000537e:	ba1fe0ef          	jal	80003f1e <end_op>
    return -1;
    80005382:	557d                	li	a0,-1
    80005384:	bfcd                	j	80005376 <sys_mkdir+0x38>

0000000080005386 <sys_mknod>:

uint64
sys_mknod(void)
{
    80005386:	7135                	addi	sp,sp,-160
    80005388:	ed06                	sd	ra,152(sp)
    8000538a:	e922                	sd	s0,144(sp)
    8000538c:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    8000538e:	b27fe0ef          	jal	80003eb4 <begin_op>
  argint(1, &major);
    80005392:	f6c40593          	addi	a1,s0,-148
    80005396:	4505                	li	a0,1
    80005398:	fa4fd0ef          	jal	80002b3c <argint>
  argint(2, &minor);
    8000539c:	f6840593          	addi	a1,s0,-152
    800053a0:	4509                	li	a0,2
    800053a2:	f9afd0ef          	jal	80002b3c <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800053a6:	08000613          	li	a2,128
    800053aa:	f7040593          	addi	a1,s0,-144
    800053ae:	4501                	li	a0,0
    800053b0:	fc6fd0ef          	jal	80002b76 <argstr>
    800053b4:	02054563          	bltz	a0,800053de <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800053b8:	f6841683          	lh	a3,-152(s0)
    800053bc:	f6c41603          	lh	a2,-148(s0)
    800053c0:	458d                	li	a1,3
    800053c2:	f7040513          	addi	a0,s0,-144
    800053c6:	90fff0ef          	jal	80004cd4 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800053ca:	c911                	beqz	a0,800053de <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800053cc:	c5cfe0ef          	jal	80003828 <iunlockput>
  end_op();
    800053d0:	b4ffe0ef          	jal	80003f1e <end_op>
  return 0;
    800053d4:	4501                	li	a0,0
}
    800053d6:	60ea                	ld	ra,152(sp)
    800053d8:	644a                	ld	s0,144(sp)
    800053da:	610d                	addi	sp,sp,160
    800053dc:	8082                	ret
    end_op();
    800053de:	b41fe0ef          	jal	80003f1e <end_op>
    return -1;
    800053e2:	557d                	li	a0,-1
    800053e4:	bfcd                	j	800053d6 <sys_mknod+0x50>

00000000800053e6 <sys_chdir>:

uint64
sys_chdir(void)
{
    800053e6:	7135                	addi	sp,sp,-160
    800053e8:	ed06                	sd	ra,152(sp)
    800053ea:	e922                	sd	s0,144(sp)
    800053ec:	e14a                	sd	s2,128(sp)
    800053ee:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800053f0:	f9cfc0ef          	jal	80001b8c <myproc>
    800053f4:	892a                	mv	s2,a0
  
  begin_op();
    800053f6:	abffe0ef          	jal	80003eb4 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    800053fa:	08000613          	li	a2,128
    800053fe:	f6040593          	addi	a1,s0,-160
    80005402:	4501                	li	a0,0
    80005404:	f72fd0ef          	jal	80002b76 <argstr>
    80005408:	04054363          	bltz	a0,8000544e <sys_chdir+0x68>
    8000540c:	e526                	sd	s1,136(sp)
    8000540e:	f6040513          	addi	a0,s0,-160
    80005412:	8e7fe0ef          	jal	80003cf8 <namei>
    80005416:	84aa                	mv	s1,a0
    80005418:	c915                	beqz	a0,8000544c <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000541a:	a04fe0ef          	jal	8000361e <ilock>
  if(ip->type != T_DIR){
    8000541e:	04449703          	lh	a4,68(s1)
    80005422:	4785                	li	a5,1
    80005424:	02f71963          	bne	a4,a5,80005456 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005428:	8526                	mv	a0,s1
    8000542a:	aa2fe0ef          	jal	800036cc <iunlock>
  iput(p->cwd);
    8000542e:	15093503          	ld	a0,336(s2)
    80005432:	b6efe0ef          	jal	800037a0 <iput>
  end_op();
    80005436:	ae9fe0ef          	jal	80003f1e <end_op>
  p->cwd = ip;
    8000543a:	14993823          	sd	s1,336(s2)
  return 0;
    8000543e:	4501                	li	a0,0
    80005440:	64aa                	ld	s1,136(sp)
}
    80005442:	60ea                	ld	ra,152(sp)
    80005444:	644a                	ld	s0,144(sp)
    80005446:	690a                	ld	s2,128(sp)
    80005448:	610d                	addi	sp,sp,160
    8000544a:	8082                	ret
    8000544c:	64aa                	ld	s1,136(sp)
    end_op();
    8000544e:	ad1fe0ef          	jal	80003f1e <end_op>
    return -1;
    80005452:	557d                	li	a0,-1
    80005454:	b7fd                	j	80005442 <sys_chdir+0x5c>
    iunlockput(ip);
    80005456:	8526                	mv	a0,s1
    80005458:	bd0fe0ef          	jal	80003828 <iunlockput>
    end_op();
    8000545c:	ac3fe0ef          	jal	80003f1e <end_op>
    return -1;
    80005460:	557d                	li	a0,-1
    80005462:	64aa                	ld	s1,136(sp)
    80005464:	bff9                	j	80005442 <sys_chdir+0x5c>

0000000080005466 <sys_exec>:

uint64
sys_exec(void)
{
    80005466:	7121                	addi	sp,sp,-448
    80005468:	ff06                	sd	ra,440(sp)
    8000546a:	fb22                	sd	s0,432(sp)
    8000546c:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    8000546e:	e4840593          	addi	a1,s0,-440
    80005472:	4505                	li	a0,1
    80005474:	ee6fd0ef          	jal	80002b5a <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80005478:	08000613          	li	a2,128
    8000547c:	f5040593          	addi	a1,s0,-176
    80005480:	4501                	li	a0,0
    80005482:	ef4fd0ef          	jal	80002b76 <argstr>
    80005486:	87aa                	mv	a5,a0
    return -1;
    80005488:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    8000548a:	0c07c463          	bltz	a5,80005552 <sys_exec+0xec>
    8000548e:	f726                	sd	s1,424(sp)
    80005490:	f34a                	sd	s2,416(sp)
    80005492:	ef4e                	sd	s3,408(sp)
    80005494:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005496:	10000613          	li	a2,256
    8000549a:	4581                	li	a1,0
    8000549c:	e5040513          	addi	a0,s0,-432
    800054a0:	a05fb0ef          	jal	80000ea4 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    800054a4:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800054a8:	89a6                	mv	s3,s1
    800054aa:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    800054ac:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800054b0:	00391513          	slli	a0,s2,0x3
    800054b4:	e4040593          	addi	a1,s0,-448
    800054b8:	e4843783          	ld	a5,-440(s0)
    800054bc:	953e                	add	a0,a0,a5
    800054be:	df4fd0ef          	jal	80002ab2 <fetchaddr>
    800054c2:	02054663          	bltz	a0,800054ee <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    800054c6:	e4043783          	ld	a5,-448(s0)
    800054ca:	c3a9                	beqz	a5,8000550c <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    800054cc:	fd6fb0ef          	jal	80000ca2 <kalloc>
    800054d0:	85aa                	mv	a1,a0
    800054d2:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800054d6:	cd01                	beqz	a0,800054ee <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800054d8:	6605                	lui	a2,0x1
    800054da:	e4043503          	ld	a0,-448(s0)
    800054de:	e1efd0ef          	jal	80002afc <fetchstr>
    800054e2:	00054663          	bltz	a0,800054ee <sys_exec+0x88>
    if(i >= NELEM(argv)){
    800054e6:	0905                	addi	s2,s2,1
    800054e8:	09a1                	addi	s3,s3,8
    800054ea:	fd4913e3          	bne	s2,s4,800054b0 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054ee:	f5040913          	addi	s2,s0,-176
    800054f2:	6088                	ld	a0,0(s1)
    800054f4:	c931                	beqz	a0,80005548 <sys_exec+0xe2>
    kfree(argv[i]);
    800054f6:	dccfb0ef          	jal	80000ac2 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054fa:	04a1                	addi	s1,s1,8
    800054fc:	ff249be3          	bne	s1,s2,800054f2 <sys_exec+0x8c>
  return -1;
    80005500:	557d                	li	a0,-1
    80005502:	74ba                	ld	s1,424(sp)
    80005504:	791a                	ld	s2,416(sp)
    80005506:	69fa                	ld	s3,408(sp)
    80005508:	6a5a                	ld	s4,400(sp)
    8000550a:	a0a1                	j	80005552 <sys_exec+0xec>
      argv[i] = 0;
    8000550c:	0009079b          	sext.w	a5,s2
    80005510:	078e                	slli	a5,a5,0x3
    80005512:	fd078793          	addi	a5,a5,-48
    80005516:	97a2                	add	a5,a5,s0
    80005518:	e807b023          	sd	zero,-384(a5)
  int ret = exec(path, argv);
    8000551c:	e5040593          	addi	a1,s0,-432
    80005520:	f5040513          	addi	a0,s0,-176
    80005524:	ba8ff0ef          	jal	800048cc <exec>
    80005528:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000552a:	f5040993          	addi	s3,s0,-176
    8000552e:	6088                	ld	a0,0(s1)
    80005530:	c511                	beqz	a0,8000553c <sys_exec+0xd6>
    kfree(argv[i]);
    80005532:	d90fb0ef          	jal	80000ac2 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005536:	04a1                	addi	s1,s1,8
    80005538:	ff349be3          	bne	s1,s3,8000552e <sys_exec+0xc8>
  return ret;
    8000553c:	854a                	mv	a0,s2
    8000553e:	74ba                	ld	s1,424(sp)
    80005540:	791a                	ld	s2,416(sp)
    80005542:	69fa                	ld	s3,408(sp)
    80005544:	6a5a                	ld	s4,400(sp)
    80005546:	a031                	j	80005552 <sys_exec+0xec>
  return -1;
    80005548:	557d                	li	a0,-1
    8000554a:	74ba                	ld	s1,424(sp)
    8000554c:	791a                	ld	s2,416(sp)
    8000554e:	69fa                	ld	s3,408(sp)
    80005550:	6a5a                	ld	s4,400(sp)
}
    80005552:	70fa                	ld	ra,440(sp)
    80005554:	745a                	ld	s0,432(sp)
    80005556:	6139                	addi	sp,sp,448
    80005558:	8082                	ret

000000008000555a <sys_pipe>:

uint64
sys_pipe(void)
{
    8000555a:	7139                	addi	sp,sp,-64
    8000555c:	fc06                	sd	ra,56(sp)
    8000555e:	f822                	sd	s0,48(sp)
    80005560:	f426                	sd	s1,40(sp)
    80005562:	0080                	addi	s0,sp,64
  uint64 fdarray; /* user pointer to array of two integers */
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005564:	e28fc0ef          	jal	80001b8c <myproc>
    80005568:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000556a:	fd840593          	addi	a1,s0,-40
    8000556e:	4501                	li	a0,0
    80005570:	deafd0ef          	jal	80002b5a <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80005574:	fc840593          	addi	a1,s0,-56
    80005578:	fd040513          	addi	a0,s0,-48
    8000557c:	85cff0ef          	jal	800045d8 <pipealloc>
    return -1;
    80005580:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005582:	0a054463          	bltz	a0,8000562a <sys_pipe+0xd0>
  fd0 = -1;
    80005586:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    8000558a:	fd043503          	ld	a0,-48(s0)
    8000558e:	f08ff0ef          	jal	80004c96 <fdalloc>
    80005592:	fca42223          	sw	a0,-60(s0)
    80005596:	08054163          	bltz	a0,80005618 <sys_pipe+0xbe>
    8000559a:	fc843503          	ld	a0,-56(s0)
    8000559e:	ef8ff0ef          	jal	80004c96 <fdalloc>
    800055a2:	fca42023          	sw	a0,-64(s0)
    800055a6:	06054063          	bltz	a0,80005606 <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800055aa:	4691                	li	a3,4
    800055ac:	fc440613          	addi	a2,s0,-60
    800055b0:	fd843583          	ld	a1,-40(s0)
    800055b4:	68a8                	ld	a0,80(s1)
    800055b6:	972fc0ef          	jal	80001728 <copyout>
    800055ba:	00054e63          	bltz	a0,800055d6 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800055be:	4691                	li	a3,4
    800055c0:	fc040613          	addi	a2,s0,-64
    800055c4:	fd843583          	ld	a1,-40(s0)
    800055c8:	0591                	addi	a1,a1,4
    800055ca:	68a8                	ld	a0,80(s1)
    800055cc:	95cfc0ef          	jal	80001728 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800055d0:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800055d2:	04055c63          	bgez	a0,8000562a <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    800055d6:	fc442783          	lw	a5,-60(s0)
    800055da:	07e9                	addi	a5,a5,26
    800055dc:	078e                	slli	a5,a5,0x3
    800055de:	97a6                	add	a5,a5,s1
    800055e0:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800055e4:	fc042783          	lw	a5,-64(s0)
    800055e8:	07e9                	addi	a5,a5,26
    800055ea:	078e                	slli	a5,a5,0x3
    800055ec:	94be                	add	s1,s1,a5
    800055ee:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    800055f2:	fd043503          	ld	a0,-48(s0)
    800055f6:	cd9fe0ef          	jal	800042ce <fileclose>
    fileclose(wf);
    800055fa:	fc843503          	ld	a0,-56(s0)
    800055fe:	cd1fe0ef          	jal	800042ce <fileclose>
    return -1;
    80005602:	57fd                	li	a5,-1
    80005604:	a01d                	j	8000562a <sys_pipe+0xd0>
    if(fd0 >= 0)
    80005606:	fc442783          	lw	a5,-60(s0)
    8000560a:	0007c763          	bltz	a5,80005618 <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    8000560e:	07e9                	addi	a5,a5,26
    80005610:	078e                	slli	a5,a5,0x3
    80005612:	97a6                	add	a5,a5,s1
    80005614:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005618:	fd043503          	ld	a0,-48(s0)
    8000561c:	cb3fe0ef          	jal	800042ce <fileclose>
    fileclose(wf);
    80005620:	fc843503          	ld	a0,-56(s0)
    80005624:	cabfe0ef          	jal	800042ce <fileclose>
    return -1;
    80005628:	57fd                	li	a5,-1
}
    8000562a:	853e                	mv	a0,a5
    8000562c:	70e2                	ld	ra,56(sp)
    8000562e:	7442                	ld	s0,48(sp)
    80005630:	74a2                	ld	s1,40(sp)
    80005632:	6121                	addi	sp,sp,64
    80005634:	8082                	ret
	...

0000000080005640 <kernelvec>:
    80005640:	7111                	addi	sp,sp,-256
    80005642:	e006                	sd	ra,0(sp)
    80005644:	e40a                	sd	sp,8(sp)
    80005646:	e80e                	sd	gp,16(sp)
    80005648:	ec12                	sd	tp,24(sp)
    8000564a:	f016                	sd	t0,32(sp)
    8000564c:	f41a                	sd	t1,40(sp)
    8000564e:	f81e                	sd	t2,48(sp)
    80005650:	e4aa                	sd	a0,72(sp)
    80005652:	e8ae                	sd	a1,80(sp)
    80005654:	ecb2                	sd	a2,88(sp)
    80005656:	f0b6                	sd	a3,96(sp)
    80005658:	f4ba                	sd	a4,104(sp)
    8000565a:	f8be                	sd	a5,112(sp)
    8000565c:	fcc2                	sd	a6,120(sp)
    8000565e:	e146                	sd	a7,128(sp)
    80005660:	edf2                	sd	t3,216(sp)
    80005662:	f1f6                	sd	t4,224(sp)
    80005664:	f5fa                	sd	t5,232(sp)
    80005666:	f9fe                	sd	t6,240(sp)
    80005668:	b5afd0ef          	jal	800029c2 <kerneltrap>
    8000566c:	6082                	ld	ra,0(sp)
    8000566e:	6122                	ld	sp,8(sp)
    80005670:	61c2                	ld	gp,16(sp)
    80005672:	7282                	ld	t0,32(sp)
    80005674:	7322                	ld	t1,40(sp)
    80005676:	73c2                	ld	t2,48(sp)
    80005678:	6526                	ld	a0,72(sp)
    8000567a:	65c6                	ld	a1,80(sp)
    8000567c:	6666                	ld	a2,88(sp)
    8000567e:	7686                	ld	a3,96(sp)
    80005680:	7726                	ld	a4,104(sp)
    80005682:	77c6                	ld	a5,112(sp)
    80005684:	7866                	ld	a6,120(sp)
    80005686:	688a                	ld	a7,128(sp)
    80005688:	6e6e                	ld	t3,216(sp)
    8000568a:	7e8e                	ld	t4,224(sp)
    8000568c:	7f2e                	ld	t5,232(sp)
    8000568e:	7fce                	ld	t6,240(sp)
    80005690:	6111                	addi	sp,sp,256
    80005692:	10200073          	sret
	...

000000008000569e <plicinit>:
/* the riscv Platform Level Interrupt Controller (PLIC). */
/* */

void
plicinit(void)
{
    8000569e:	1141                	addi	sp,sp,-16
    800056a0:	e422                	sd	s0,8(sp)
    800056a2:	0800                	addi	s0,sp,16
  /* set desired IRQ priorities non-zero (otherwise disabled). */
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800056a4:	0c0007b7          	lui	a5,0xc000
    800056a8:	4705                	li	a4,1
    800056aa:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800056ac:	0c0007b7          	lui	a5,0xc000
    800056b0:	c3d8                	sw	a4,4(a5)
}
    800056b2:	6422                	ld	s0,8(sp)
    800056b4:	0141                	addi	sp,sp,16
    800056b6:	8082                	ret

00000000800056b8 <plicinithart>:

void
plicinithart(void)
{
    800056b8:	1141                	addi	sp,sp,-16
    800056ba:	e406                	sd	ra,8(sp)
    800056bc:	e022                	sd	s0,0(sp)
    800056be:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800056c0:	ca0fc0ef          	jal	80001b60 <cpuid>
  
  /* set enable bits for this hart's S-mode */
  /* for the uart and virtio disk. */
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800056c4:	0085171b          	slliw	a4,a0,0x8
    800056c8:	0c0027b7          	lui	a5,0xc002
    800056cc:	97ba                	add	a5,a5,a4
    800056ce:	40200713          	li	a4,1026
    800056d2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  /* set this hart's S-mode priority threshold to 0. */
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800056d6:	00d5151b          	slliw	a0,a0,0xd
    800056da:	0c2017b7          	lui	a5,0xc201
    800056de:	97aa                	add	a5,a5,a0
    800056e0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800056e4:	60a2                	ld	ra,8(sp)
    800056e6:	6402                	ld	s0,0(sp)
    800056e8:	0141                	addi	sp,sp,16
    800056ea:	8082                	ret

00000000800056ec <plic_claim>:

/* ask the PLIC what interrupt we should serve. */
int
plic_claim(void)
{
    800056ec:	1141                	addi	sp,sp,-16
    800056ee:	e406                	sd	ra,8(sp)
    800056f0:	e022                	sd	s0,0(sp)
    800056f2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800056f4:	c6cfc0ef          	jal	80001b60 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800056f8:	00d5151b          	slliw	a0,a0,0xd
    800056fc:	0c2017b7          	lui	a5,0xc201
    80005700:	97aa                	add	a5,a5,a0
  return irq;
}
    80005702:	43c8                	lw	a0,4(a5)
    80005704:	60a2                	ld	ra,8(sp)
    80005706:	6402                	ld	s0,0(sp)
    80005708:	0141                	addi	sp,sp,16
    8000570a:	8082                	ret

000000008000570c <plic_complete>:

/* tell the PLIC we've served this IRQ. */
void
plic_complete(int irq)
{
    8000570c:	1101                	addi	sp,sp,-32
    8000570e:	ec06                	sd	ra,24(sp)
    80005710:	e822                	sd	s0,16(sp)
    80005712:	e426                	sd	s1,8(sp)
    80005714:	1000                	addi	s0,sp,32
    80005716:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005718:	c48fc0ef          	jal	80001b60 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000571c:	00d5151b          	slliw	a0,a0,0xd
    80005720:	0c2017b7          	lui	a5,0xc201
    80005724:	97aa                	add	a5,a5,a0
    80005726:	c3c4                	sw	s1,4(a5)
}
    80005728:	60e2                	ld	ra,24(sp)
    8000572a:	6442                	ld	s0,16(sp)
    8000572c:	64a2                	ld	s1,8(sp)
    8000572e:	6105                	addi	sp,sp,32
    80005730:	8082                	ret

0000000080005732 <free_desc>:
}

/* mark a descriptor as free. */
static void
free_desc(int i)
{
    80005732:	1141                	addi	sp,sp,-16
    80005734:	e406                	sd	ra,8(sp)
    80005736:	e022                	sd	s0,0(sp)
    80005738:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000573a:	479d                	li	a5,7
    8000573c:	04a7ca63          	blt	a5,a0,80005790 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005740:	00040797          	auipc	a5,0x40
    80005744:	f9878793          	addi	a5,a5,-104 # 800456d8 <disk>
    80005748:	97aa                	add	a5,a5,a0
    8000574a:	0187c783          	lbu	a5,24(a5)
    8000574e:	e7b9                	bnez	a5,8000579c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005750:	00451693          	slli	a3,a0,0x4
    80005754:	00040797          	auipc	a5,0x40
    80005758:	f8478793          	addi	a5,a5,-124 # 800456d8 <disk>
    8000575c:	6398                	ld	a4,0(a5)
    8000575e:	9736                	add	a4,a4,a3
    80005760:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005764:	6398                	ld	a4,0(a5)
    80005766:	9736                	add	a4,a4,a3
    80005768:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000576c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005770:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005774:	97aa                	add	a5,a5,a0
    80005776:	4705                	li	a4,1
    80005778:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000577c:	00040517          	auipc	a0,0x40
    80005780:	f7450513          	addi	a0,a0,-140 # 800456f0 <disk+0x18>
    80005784:	a47fc0ef          	jal	800021ca <wakeup>
}
    80005788:	60a2                	ld	ra,8(sp)
    8000578a:	6402                	ld	s0,0(sp)
    8000578c:	0141                	addi	sp,sp,16
    8000578e:	8082                	ret
    panic("free_desc 1");
    80005790:	00003517          	auipc	a0,0x3
    80005794:	10850513          	addi	a0,a0,264 # 80008898 <etext+0x898>
    80005798:	ffdfa0ef          	jal	80000794 <panic>
    panic("free_desc 2");
    8000579c:	00003517          	auipc	a0,0x3
    800057a0:	10c50513          	addi	a0,a0,268 # 800088a8 <etext+0x8a8>
    800057a4:	ff1fa0ef          	jal	80000794 <panic>

00000000800057a8 <virtio_disk_init>:
{
    800057a8:	1101                	addi	sp,sp,-32
    800057aa:	ec06                	sd	ra,24(sp)
    800057ac:	e822                	sd	s0,16(sp)
    800057ae:	e426                	sd	s1,8(sp)
    800057b0:	e04a                	sd	s2,0(sp)
    800057b2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800057b4:	00003597          	auipc	a1,0x3
    800057b8:	10458593          	addi	a1,a1,260 # 800088b8 <etext+0x8b8>
    800057bc:	00040517          	auipc	a0,0x40
    800057c0:	04450513          	addi	a0,a0,68 # 80045800 <disk+0x128>
    800057c4:	d8cfb0ef          	jal	80000d50 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800057c8:	100017b7          	lui	a5,0x10001
    800057cc:	4398                	lw	a4,0(a5)
    800057ce:	2701                	sext.w	a4,a4
    800057d0:	747277b7          	lui	a5,0x74727
    800057d4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800057d8:	18f71063          	bne	a4,a5,80005958 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800057dc:	100017b7          	lui	a5,0x10001
    800057e0:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    800057e2:	439c                	lw	a5,0(a5)
    800057e4:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800057e6:	4709                	li	a4,2
    800057e8:	16e79863          	bne	a5,a4,80005958 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800057ec:	100017b7          	lui	a5,0x10001
    800057f0:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    800057f2:	439c                	lw	a5,0(a5)
    800057f4:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800057f6:	16e79163          	bne	a5,a4,80005958 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    800057fa:	100017b7          	lui	a5,0x10001
    800057fe:	47d8                	lw	a4,12(a5)
    80005800:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005802:	554d47b7          	lui	a5,0x554d4
    80005806:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    8000580a:	14f71763          	bne	a4,a5,80005958 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000580e:	100017b7          	lui	a5,0x10001
    80005812:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005816:	4705                	li	a4,1
    80005818:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000581a:	470d                	li	a4,3
    8000581c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000581e:	10001737          	lui	a4,0x10001
    80005822:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005824:	c7ffe737          	lui	a4,0xc7ffe
    80005828:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47f60fc7>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    8000582c:	8ef9                	and	a3,a3,a4
    8000582e:	10001737          	lui	a4,0x10001
    80005832:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005834:	472d                	li	a4,11
    80005836:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005838:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    8000583c:	439c                	lw	a5,0(a5)
    8000583e:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005842:	8ba1                	andi	a5,a5,8
    80005844:	12078063          	beqz	a5,80005964 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005848:	100017b7          	lui	a5,0x10001
    8000584c:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80005850:	100017b7          	lui	a5,0x10001
    80005854:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80005858:	439c                	lw	a5,0(a5)
    8000585a:	2781                	sext.w	a5,a5
    8000585c:	10079a63          	bnez	a5,80005970 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005860:	100017b7          	lui	a5,0x10001
    80005864:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80005868:	439c                	lw	a5,0(a5)
    8000586a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000586c:	10078863          	beqz	a5,8000597c <virtio_disk_init+0x1d4>
  if(max < NUM)
    80005870:	471d                	li	a4,7
    80005872:	10f77b63          	bgeu	a4,a5,80005988 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    80005876:	c2cfb0ef          	jal	80000ca2 <kalloc>
    8000587a:	00040497          	auipc	s1,0x40
    8000587e:	e5e48493          	addi	s1,s1,-418 # 800456d8 <disk>
    80005882:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005884:	c1efb0ef          	jal	80000ca2 <kalloc>
    80005888:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000588a:	c18fb0ef          	jal	80000ca2 <kalloc>
    8000588e:	87aa                	mv	a5,a0
    80005890:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80005892:	6088                	ld	a0,0(s1)
    80005894:	10050063          	beqz	a0,80005994 <virtio_disk_init+0x1ec>
    80005898:	00040717          	auipc	a4,0x40
    8000589c:	e4873703          	ld	a4,-440(a4) # 800456e0 <disk+0x8>
    800058a0:	0e070a63          	beqz	a4,80005994 <virtio_disk_init+0x1ec>
    800058a4:	0e078863          	beqz	a5,80005994 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    800058a8:	6605                	lui	a2,0x1
    800058aa:	4581                	li	a1,0
    800058ac:	df8fb0ef          	jal	80000ea4 <memset>
  memset(disk.avail, 0, PGSIZE);
    800058b0:	00040497          	auipc	s1,0x40
    800058b4:	e2848493          	addi	s1,s1,-472 # 800456d8 <disk>
    800058b8:	6605                	lui	a2,0x1
    800058ba:	4581                	li	a1,0
    800058bc:	6488                	ld	a0,8(s1)
    800058be:	de6fb0ef          	jal	80000ea4 <memset>
  memset(disk.used, 0, PGSIZE);
    800058c2:	6605                	lui	a2,0x1
    800058c4:	4581                	li	a1,0
    800058c6:	6888                	ld	a0,16(s1)
    800058c8:	ddcfb0ef          	jal	80000ea4 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800058cc:	100017b7          	lui	a5,0x10001
    800058d0:	4721                	li	a4,8
    800058d2:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800058d4:	4098                	lw	a4,0(s1)
    800058d6:	100017b7          	lui	a5,0x10001
    800058da:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800058de:	40d8                	lw	a4,4(s1)
    800058e0:	100017b7          	lui	a5,0x10001
    800058e4:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800058e8:	649c                	ld	a5,8(s1)
    800058ea:	0007869b          	sext.w	a3,a5
    800058ee:	10001737          	lui	a4,0x10001
    800058f2:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800058f6:	9781                	srai	a5,a5,0x20
    800058f8:	10001737          	lui	a4,0x10001
    800058fc:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005900:	689c                	ld	a5,16(s1)
    80005902:	0007869b          	sext.w	a3,a5
    80005906:	10001737          	lui	a4,0x10001
    8000590a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000590e:	9781                	srai	a5,a5,0x20
    80005910:	10001737          	lui	a4,0x10001
    80005914:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005918:	10001737          	lui	a4,0x10001
    8000591c:	4785                	li	a5,1
    8000591e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005920:	00f48c23          	sb	a5,24(s1)
    80005924:	00f48ca3          	sb	a5,25(s1)
    80005928:	00f48d23          	sb	a5,26(s1)
    8000592c:	00f48da3          	sb	a5,27(s1)
    80005930:	00f48e23          	sb	a5,28(s1)
    80005934:	00f48ea3          	sb	a5,29(s1)
    80005938:	00f48f23          	sb	a5,30(s1)
    8000593c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005940:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005944:	100017b7          	lui	a5,0x10001
    80005948:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    8000594c:	60e2                	ld	ra,24(sp)
    8000594e:	6442                	ld	s0,16(sp)
    80005950:	64a2                	ld	s1,8(sp)
    80005952:	6902                	ld	s2,0(sp)
    80005954:	6105                	addi	sp,sp,32
    80005956:	8082                	ret
    panic("could not find virtio disk");
    80005958:	00003517          	auipc	a0,0x3
    8000595c:	f7050513          	addi	a0,a0,-144 # 800088c8 <etext+0x8c8>
    80005960:	e35fa0ef          	jal	80000794 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005964:	00003517          	auipc	a0,0x3
    80005968:	f8450513          	addi	a0,a0,-124 # 800088e8 <etext+0x8e8>
    8000596c:	e29fa0ef          	jal	80000794 <panic>
    panic("virtio disk should not be ready");
    80005970:	00003517          	auipc	a0,0x3
    80005974:	f9850513          	addi	a0,a0,-104 # 80008908 <etext+0x908>
    80005978:	e1dfa0ef          	jal	80000794 <panic>
    panic("virtio disk has no queue 0");
    8000597c:	00003517          	auipc	a0,0x3
    80005980:	fac50513          	addi	a0,a0,-84 # 80008928 <etext+0x928>
    80005984:	e11fa0ef          	jal	80000794 <panic>
    panic("virtio disk max queue too short");
    80005988:	00003517          	auipc	a0,0x3
    8000598c:	fc050513          	addi	a0,a0,-64 # 80008948 <etext+0x948>
    80005990:	e05fa0ef          	jal	80000794 <panic>
    panic("virtio disk kalloc");
    80005994:	00003517          	auipc	a0,0x3
    80005998:	fd450513          	addi	a0,a0,-44 # 80008968 <etext+0x968>
    8000599c:	df9fa0ef          	jal	80000794 <panic>

00000000800059a0 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800059a0:	7159                	addi	sp,sp,-112
    800059a2:	f486                	sd	ra,104(sp)
    800059a4:	f0a2                	sd	s0,96(sp)
    800059a6:	eca6                	sd	s1,88(sp)
    800059a8:	e8ca                	sd	s2,80(sp)
    800059aa:	e4ce                	sd	s3,72(sp)
    800059ac:	e0d2                	sd	s4,64(sp)
    800059ae:	fc56                	sd	s5,56(sp)
    800059b0:	f85a                	sd	s6,48(sp)
    800059b2:	f45e                	sd	s7,40(sp)
    800059b4:	f062                	sd	s8,32(sp)
    800059b6:	ec66                	sd	s9,24(sp)
    800059b8:	1880                	addi	s0,sp,112
    800059ba:	8a2a                	mv	s4,a0
    800059bc:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800059be:	00c52c83          	lw	s9,12(a0)
    800059c2:	001c9c9b          	slliw	s9,s9,0x1
    800059c6:	1c82                	slli	s9,s9,0x20
    800059c8:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800059cc:	00040517          	auipc	a0,0x40
    800059d0:	e3450513          	addi	a0,a0,-460 # 80045800 <disk+0x128>
    800059d4:	bfcfb0ef          	jal	80000dd0 <acquire>
  for(int i = 0; i < 3; i++){
    800059d8:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    800059da:	44a1                	li	s1,8
      disk.free[i] = 0;
    800059dc:	00040b17          	auipc	s6,0x40
    800059e0:	cfcb0b13          	addi	s6,s6,-772 # 800456d8 <disk>
  for(int i = 0; i < 3; i++){
    800059e4:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    800059e6:	00040c17          	auipc	s8,0x40
    800059ea:	e1ac0c13          	addi	s8,s8,-486 # 80045800 <disk+0x128>
    800059ee:	a8b9                	j	80005a4c <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    800059f0:	00fb0733          	add	a4,s6,a5
    800059f4:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    800059f8:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    800059fa:	0207c563          	bltz	a5,80005a24 <virtio_disk_rw+0x84>
  for(int i = 0; i < 3; i++){
    800059fe:	2905                	addiw	s2,s2,1
    80005a00:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005a02:	05590963          	beq	s2,s5,80005a54 <virtio_disk_rw+0xb4>
    idx[i] = alloc_desc();
    80005a06:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80005a08:	00040717          	auipc	a4,0x40
    80005a0c:	cd070713          	addi	a4,a4,-816 # 800456d8 <disk>
    80005a10:	87ce                	mv	a5,s3
    if(disk.free[i]){
    80005a12:	01874683          	lbu	a3,24(a4)
    80005a16:	fee9                	bnez	a3,800059f0 <virtio_disk_rw+0x50>
  for(int i = 0; i < NUM; i++){
    80005a18:	2785                	addiw	a5,a5,1
    80005a1a:	0705                	addi	a4,a4,1
    80005a1c:	fe979be3          	bne	a5,s1,80005a12 <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80005a20:	57fd                	li	a5,-1
    80005a22:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    80005a24:	01205d63          	blez	s2,80005a3e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005a28:	f9042503          	lw	a0,-112(s0)
    80005a2c:	d07ff0ef          	jal	80005732 <free_desc>
      for(int j = 0; j < i; j++)
    80005a30:	4785                	li	a5,1
    80005a32:	0127d663          	bge	a5,s2,80005a3e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005a36:	f9442503          	lw	a0,-108(s0)
    80005a3a:	cf9ff0ef          	jal	80005732 <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005a3e:	85e2                	mv	a1,s8
    80005a40:	00040517          	auipc	a0,0x40
    80005a44:	cb050513          	addi	a0,a0,-848 # 800456f0 <disk+0x18>
    80005a48:	f36fc0ef          	jal	8000217e <sleep>
  for(int i = 0; i < 3; i++){
    80005a4c:	f9040613          	addi	a2,s0,-112
    80005a50:	894e                	mv	s2,s3
    80005a52:	bf55                	j	80005a06 <virtio_disk_rw+0x66>
  }

  /* format the three descriptors. */
  /* qemu's virtio-blk.c reads them. */

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a54:	f9042503          	lw	a0,-112(s0)
    80005a58:	00451693          	slli	a3,a0,0x4

  if(write)
    80005a5c:	00040797          	auipc	a5,0x40
    80005a60:	c7c78793          	addi	a5,a5,-900 # 800456d8 <disk>
    80005a64:	00a50713          	addi	a4,a0,10
    80005a68:	0712                	slli	a4,a4,0x4
    80005a6a:	973e                	add	a4,a4,a5
    80005a6c:	01703633          	snez	a2,s7
    80005a70:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; /* write the disk */
  else
    buf0->type = VIRTIO_BLK_T_IN; /* read the disk */
  buf0->reserved = 0;
    80005a72:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005a76:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005a7a:	6398                	ld	a4,0(a5)
    80005a7c:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a7e:	0a868613          	addi	a2,a3,168
    80005a82:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005a84:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005a86:	6390                	ld	a2,0(a5)
    80005a88:	00d605b3          	add	a1,a2,a3
    80005a8c:	4741                	li	a4,16
    80005a8e:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005a90:	4805                	li	a6,1
    80005a92:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80005a96:	f9442703          	lw	a4,-108(s0)
    80005a9a:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80005a9e:	0712                	slli	a4,a4,0x4
    80005aa0:	963a                	add	a2,a2,a4
    80005aa2:	058a0593          	addi	a1,s4,88
    80005aa6:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005aa8:	0007b883          	ld	a7,0(a5)
    80005aac:	9746                	add	a4,a4,a7
    80005aae:	40000613          	li	a2,1024
    80005ab2:	c710                	sw	a2,8(a4)
  if(write)
    80005ab4:	001bb613          	seqz	a2,s7
    80005ab8:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; /* device reads b->data */
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; /* device writes b->data */
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005abc:	00166613          	ori	a2,a2,1
    80005ac0:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005ac4:	f9842583          	lw	a1,-104(s0)
    80005ac8:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; /* device writes 0 on success */
    80005acc:	00250613          	addi	a2,a0,2
    80005ad0:	0612                	slli	a2,a2,0x4
    80005ad2:	963e                	add	a2,a2,a5
    80005ad4:	577d                	li	a4,-1
    80005ad6:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80005ada:	0592                	slli	a1,a1,0x4
    80005adc:	98ae                	add	a7,a7,a1
    80005ade:	03068713          	addi	a4,a3,48
    80005ae2:	973e                	add	a4,a4,a5
    80005ae4:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005ae8:	6398                	ld	a4,0(a5)
    80005aea:	972e                	add	a4,a4,a1
    80005aec:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; /* device writes the status */
    80005af0:	4689                	li	a3,2
    80005af2:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005af6:	00071723          	sh	zero,14(a4)

  /* record struct buf for virtio_disk_intr(). */
  b->disk = 1;
    80005afa:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80005afe:	01463423          	sd	s4,8(a2)

  /* tell the device the first index in our chain of descriptors. */
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005b02:	6794                	ld	a3,8(a5)
    80005b04:	0026d703          	lhu	a4,2(a3)
    80005b08:	8b1d                	andi	a4,a4,7
    80005b0a:	0706                	slli	a4,a4,0x1
    80005b0c:	96ba                	add	a3,a3,a4
    80005b0e:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005b12:	0ff0000f          	fence

  /* tell the device another avail ring entry is available. */
  disk.avail->idx += 1; /* not % NUM ... */
    80005b16:	6798                	ld	a4,8(a5)
    80005b18:	00275783          	lhu	a5,2(a4)
    80005b1c:	2785                	addiw	a5,a5,1
    80005b1e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005b22:	0ff0000f          	fence

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; /* value is queue number */
    80005b26:	100017b7          	lui	a5,0x10001
    80005b2a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  /* Wait for virtio_disk_intr() to say request has finished. */
  while(b->disk == 1) {
    80005b2e:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80005b32:	00040917          	auipc	s2,0x40
    80005b36:	cce90913          	addi	s2,s2,-818 # 80045800 <disk+0x128>
  while(b->disk == 1) {
    80005b3a:	4485                	li	s1,1
    80005b3c:	01079a63          	bne	a5,a6,80005b50 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005b40:	85ca                	mv	a1,s2
    80005b42:	8552                	mv	a0,s4
    80005b44:	e3afc0ef          	jal	8000217e <sleep>
  while(b->disk == 1) {
    80005b48:	004a2783          	lw	a5,4(s4)
    80005b4c:	fe978ae3          	beq	a5,s1,80005b40 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005b50:	f9042903          	lw	s2,-112(s0)
    80005b54:	00290713          	addi	a4,s2,2
    80005b58:	0712                	slli	a4,a4,0x4
    80005b5a:	00040797          	auipc	a5,0x40
    80005b5e:	b7e78793          	addi	a5,a5,-1154 # 800456d8 <disk>
    80005b62:	97ba                	add	a5,a5,a4
    80005b64:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005b68:	00040997          	auipc	s3,0x40
    80005b6c:	b7098993          	addi	s3,s3,-1168 # 800456d8 <disk>
    80005b70:	00491713          	slli	a4,s2,0x4
    80005b74:	0009b783          	ld	a5,0(s3)
    80005b78:	97ba                	add	a5,a5,a4
    80005b7a:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005b7e:	854a                	mv	a0,s2
    80005b80:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005b84:	bafff0ef          	jal	80005732 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005b88:	8885                	andi	s1,s1,1
    80005b8a:	f0fd                	bnez	s1,80005b70 <virtio_disk_rw+0x1d0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005b8c:	00040517          	auipc	a0,0x40
    80005b90:	c7450513          	addi	a0,a0,-908 # 80045800 <disk+0x128>
    80005b94:	ad4fb0ef          	jal	80000e68 <release>
}
    80005b98:	70a6                	ld	ra,104(sp)
    80005b9a:	7406                	ld	s0,96(sp)
    80005b9c:	64e6                	ld	s1,88(sp)
    80005b9e:	6946                	ld	s2,80(sp)
    80005ba0:	69a6                	ld	s3,72(sp)
    80005ba2:	6a06                	ld	s4,64(sp)
    80005ba4:	7ae2                	ld	s5,56(sp)
    80005ba6:	7b42                	ld	s6,48(sp)
    80005ba8:	7ba2                	ld	s7,40(sp)
    80005baa:	7c02                	ld	s8,32(sp)
    80005bac:	6ce2                	ld	s9,24(sp)
    80005bae:	6165                	addi	sp,sp,112
    80005bb0:	8082                	ret

0000000080005bb2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005bb2:	1101                	addi	sp,sp,-32
    80005bb4:	ec06                	sd	ra,24(sp)
    80005bb6:	e822                	sd	s0,16(sp)
    80005bb8:	e426                	sd	s1,8(sp)
    80005bba:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005bbc:	00040497          	auipc	s1,0x40
    80005bc0:	b1c48493          	addi	s1,s1,-1252 # 800456d8 <disk>
    80005bc4:	00040517          	auipc	a0,0x40
    80005bc8:	c3c50513          	addi	a0,a0,-964 # 80045800 <disk+0x128>
    80005bcc:	a04fb0ef          	jal	80000dd0 <acquire>
  /* we've seen this interrupt, which the following line does. */
  /* this may race with the device writing new entries to */
  /* the "used" ring, in which case we may process the new */
  /* completion entries in this interrupt, and have nothing to do */
  /* in the next interrupt, which is harmless. */
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005bd0:	100017b7          	lui	a5,0x10001
    80005bd4:	53b8                	lw	a4,96(a5)
    80005bd6:	8b0d                	andi	a4,a4,3
    80005bd8:	100017b7          	lui	a5,0x10001
    80005bdc:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    80005bde:	0ff0000f          	fence

  /* the device increments disk.used->idx when it */
  /* adds an entry to the used ring. */

  while(disk.used_idx != disk.used->idx){
    80005be2:	689c                	ld	a5,16(s1)
    80005be4:	0204d703          	lhu	a4,32(s1)
    80005be8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005bec:	04f70663          	beq	a4,a5,80005c38 <virtio_disk_intr+0x86>
    __sync_synchronize();
    80005bf0:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005bf4:	6898                	ld	a4,16(s1)
    80005bf6:	0204d783          	lhu	a5,32(s1)
    80005bfa:	8b9d                	andi	a5,a5,7
    80005bfc:	078e                	slli	a5,a5,0x3
    80005bfe:	97ba                	add	a5,a5,a4
    80005c00:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005c02:	00278713          	addi	a4,a5,2
    80005c06:	0712                	slli	a4,a4,0x4
    80005c08:	9726                	add	a4,a4,s1
    80005c0a:	01074703          	lbu	a4,16(a4)
    80005c0e:	e321                	bnez	a4,80005c4e <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005c10:	0789                	addi	a5,a5,2
    80005c12:	0792                	slli	a5,a5,0x4
    80005c14:	97a6                	add	a5,a5,s1
    80005c16:	6788                	ld	a0,8(a5)
    b->disk = 0;   /* disk is done with buf */
    80005c18:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005c1c:	daefc0ef          	jal	800021ca <wakeup>

    disk.used_idx += 1;
    80005c20:	0204d783          	lhu	a5,32(s1)
    80005c24:	2785                	addiw	a5,a5,1
    80005c26:	17c2                	slli	a5,a5,0x30
    80005c28:	93c1                	srli	a5,a5,0x30
    80005c2a:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005c2e:	6898                	ld	a4,16(s1)
    80005c30:	00275703          	lhu	a4,2(a4)
    80005c34:	faf71ee3          	bne	a4,a5,80005bf0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005c38:	00040517          	auipc	a0,0x40
    80005c3c:	bc850513          	addi	a0,a0,-1080 # 80045800 <disk+0x128>
    80005c40:	a28fb0ef          	jal	80000e68 <release>
}
    80005c44:	60e2                	ld	ra,24(sp)
    80005c46:	6442                	ld	s0,16(sp)
    80005c48:	64a2                	ld	s1,8(sp)
    80005c4a:	6105                	addi	sp,sp,32
    80005c4c:	8082                	ret
      panic("virtio_disk_intr status");
    80005c4e:	00003517          	auipc	a0,0x3
    80005c52:	d3250513          	addi	a0,a0,-718 # 80008980 <etext+0x980>
    80005c56:	b3ffa0ef          	jal	80000794 <panic>

0000000080005c5a <ListCount>:
#include <stdlib.h>
#include "list.h"

int ListCount(LIST* list){
    /* Checks if null else returns count */
    if (list == NULL){
    80005c5a:	c511                	beqz	a0,80005c66 <ListCount+0xc>
        printf("Error in procedure \"ListCount\", null list acquired. \n");
    } else {
        return list->count;
    80005c5c:	67a5                	lui	a5,0x9
    80005c5e:	953e                	add	a0,a0,a5
    80005c60:	cb852503          	lw	a0,-840(a0)
    }
    return 0;
}
    80005c64:	8082                	ret
int ListCount(LIST* list){
    80005c66:	1141                	addi	sp,sp,-16
    80005c68:	e406                	sd	ra,8(sp)
    80005c6a:	e022                	sd	s0,0(sp)
    80005c6c:	0800                	addi	s0,sp,16
        printf("Error in procedure \"ListCount\", null list acquired. \n");
    80005c6e:	00003517          	auipc	a0,0x3
    80005c72:	d2a50513          	addi	a0,a0,-726 # 80008998 <etext+0x998>
    80005c76:	84dfa0ef          	jal	800004c2 <printf>
    return 0;
    80005c7a:	4501                	li	a0,0
}
    80005c7c:	60a2                	ld	ra,8(sp)
    80005c7e:	6402                	ld	s0,0(sp)
    80005c80:	0141                	addi	sp,sp,16
    80005c82:	8082                	ret

0000000080005c84 <ListFirst>:

void *ListFirst(LIST* list) {
    80005c84:	1101                	addi	sp,sp,-32
    80005c86:	ec06                	sd	ra,24(sp)
    80005c88:	e822                	sd	s0,16(sp)
    80005c8a:	e426                	sd	s1,8(sp)
    80005c8c:	1000                	addi	s0,sp,32
    80005c8e:	84aa                	mv	s1,a0
    if (list == NULL) {
    80005c90:	c11d                	beqz	a0,80005cb6 <ListFirst+0x32>
        printf("Error: \"ListFirst\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
    80005c92:	67a5                	lui	a5,0x9
    80005c94:	97aa                	add	a5,a5,a0
    80005c96:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80005c9a:	c795                	beqz	a5,80005cc6 <ListFirst+0x42>
        printf("Warning: \"ListFirst\", list is empty.\n");
        return NULL;
    }

    /* Sets current to head of list */
    list->current = list->head;
    80005c9c:	67a5                	lui	a5,0x9
    80005c9e:	00f504b3          	add	s1,a0,a5
    80005ca2:	ca04b783          	ld	a5,-864(s1)
    80005ca6:	caf4b823          	sd	a5,-848(s1)
    return list->current->item;
    80005caa:	6388                	ld	a0,0(a5)
}
    80005cac:	60e2                	ld	ra,24(sp)
    80005cae:	6442                	ld	s0,16(sp)
    80005cb0:	64a2                	ld	s1,8(sp)
    80005cb2:	6105                	addi	sp,sp,32
    80005cb4:	8082                	ret
        printf("Error: \"ListFirst\", null list acquired.\n");
    80005cb6:	00003517          	auipc	a0,0x3
    80005cba:	d1a50513          	addi	a0,a0,-742 # 800089d0 <etext+0x9d0>
    80005cbe:	805fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005cc2:	8526                	mv	a0,s1
    80005cc4:	b7e5                	j	80005cac <ListFirst+0x28>
        printf("Warning: \"ListFirst\", list is empty.\n");
    80005cc6:	00003517          	auipc	a0,0x3
    80005cca:	d3a50513          	addi	a0,a0,-710 # 80008a00 <etext+0xa00>
    80005cce:	ff4fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005cd2:	4501                	li	a0,0
    80005cd4:	bfe1                	j	80005cac <ListFirst+0x28>

0000000080005cd6 <ListLast>:

void *ListLast(LIST* list) {
    80005cd6:	1101                	addi	sp,sp,-32
    80005cd8:	ec06                	sd	ra,24(sp)
    80005cda:	e822                	sd	s0,16(sp)
    80005cdc:	e426                	sd	s1,8(sp)
    80005cde:	1000                	addi	s0,sp,32
    80005ce0:	84aa                	mv	s1,a0
    if (list == NULL) {
    80005ce2:	c11d                	beqz	a0,80005d08 <ListLast+0x32>
        printf("Error: \"ListLast\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
    80005ce4:	67a5                	lui	a5,0x9
    80005ce6:	97aa                	add	a5,a5,a0
    80005ce8:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80005cec:	c795                	beqz	a5,80005d18 <ListLast+0x42>
        printf("Warning: \"ListLast\", list is empty.\n");
        return NULL;
    }

    /* Sets current to tail of list */
    list->current = list->tail;
    80005cee:	67a5                	lui	a5,0x9
    80005cf0:	00f504b3          	add	s1,a0,a5
    80005cf4:	ca84b783          	ld	a5,-856(s1)
    80005cf8:	caf4b823          	sd	a5,-848(s1)
    return list->tail->item;
    80005cfc:	6388                	ld	a0,0(a5)
}
    80005cfe:	60e2                	ld	ra,24(sp)
    80005d00:	6442                	ld	s0,16(sp)
    80005d02:	64a2                	ld	s1,8(sp)
    80005d04:	6105                	addi	sp,sp,32
    80005d06:	8082                	ret
        printf("Error: \"ListLast\", null list acquired.\n");
    80005d08:	00003517          	auipc	a0,0x3
    80005d0c:	d2050513          	addi	a0,a0,-736 # 80008a28 <etext+0xa28>
    80005d10:	fb2fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005d14:	8526                	mv	a0,s1
    80005d16:	b7e5                	j	80005cfe <ListLast+0x28>
        printf("Warning: \"ListLast\", list is empty.\n");
    80005d18:	00003517          	auipc	a0,0x3
    80005d1c:	d3850513          	addi	a0,a0,-712 # 80008a50 <etext+0xa50>
    80005d20:	fa2fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005d24:	4501                	li	a0,0
    80005d26:	bfe1                	j	80005cfe <ListLast+0x28>

0000000080005d28 <ListNext>:

void *ListNext(LIST* list) {
    80005d28:	1101                	addi	sp,sp,-32
    80005d2a:	ec06                	sd	ra,24(sp)
    80005d2c:	e822                	sd	s0,16(sp)
    80005d2e:	e426                	sd	s1,8(sp)
    80005d30:	1000                	addi	s0,sp,32
    80005d32:	84aa                	mv	s1,a0
    if (list == NULL) {
    80005d34:	c51d                	beqz	a0,80005d62 <ListNext+0x3a>
        printf("Error: \"ListNext\", null list acquired.\n");
        return NULL;
    }

    if (list->current == NULL) {
    80005d36:	67a5                	lui	a5,0x9
    80005d38:	97aa                	add	a5,a5,a0
    80005d3a:	cb07b503          	ld	a0,-848(a5) # 8cb0 <_entry-0x7fff7350>
    80005d3e:	cd09                	beqz	a0,80005d58 <ListNext+0x30>
        /* printf("Warning: \"ListNext\", current node is NULL.\n"); */
        return NULL;
    }

    if (list->count == 0){
    80005d40:	67a5                	lui	a5,0x9
    80005d42:	97a6                	add	a5,a5,s1
    80005d44:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80005d48:	c78d                	beqz	a5,80005d72 <ListNext+0x4a>
        printf("Warning: \"ListNext\", list is empty.\n");
        return NULL;
    }

    if (list->current->next == NULL) {
    80005d4a:	6508                	ld	a0,8(a0)
    80005d4c:	c511                	beqz	a0,80005d58 <ListNext+0x30>
        return NULL;
    }

    /* Sets current to next element in list */
    list->current = list->current->next;
    80005d4e:	67a5                	lui	a5,0x9
    80005d50:	94be                	add	s1,s1,a5
    80005d52:	caa4b823          	sd	a0,-848(s1)

    return list->current->item;
    80005d56:	6108                	ld	a0,0(a0)
}
    80005d58:	60e2                	ld	ra,24(sp)
    80005d5a:	6442                	ld	s0,16(sp)
    80005d5c:	64a2                	ld	s1,8(sp)
    80005d5e:	6105                	addi	sp,sp,32
    80005d60:	8082                	ret
        printf("Error: \"ListNext\", null list acquired.\n");
    80005d62:	00003517          	auipc	a0,0x3
    80005d66:	d1650513          	addi	a0,a0,-746 # 80008a78 <etext+0xa78>
    80005d6a:	f58fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005d6e:	8526                	mv	a0,s1
    80005d70:	b7e5                	j	80005d58 <ListNext+0x30>
        printf("Warning: \"ListNext\", list is empty.\n");
    80005d72:	00003517          	auipc	a0,0x3
    80005d76:	d2e50513          	addi	a0,a0,-722 # 80008aa0 <etext+0xaa0>
    80005d7a:	f48fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005d7e:	4501                	li	a0,0
    80005d80:	bfe1                	j	80005d58 <ListNext+0x30>

0000000080005d82 <ListPrev>:

void *ListPrev(LIST* list) {
    80005d82:	1101                	addi	sp,sp,-32
    80005d84:	ec06                	sd	ra,24(sp)
    80005d86:	e822                	sd	s0,16(sp)
    80005d88:	e426                	sd	s1,8(sp)
    80005d8a:	e04a                	sd	s2,0(sp)
    80005d8c:	1000                	addi	s0,sp,32
    80005d8e:	84aa                	mv	s1,a0
    if (list == NULL) {
    80005d90:	cd15                	beqz	a0,80005dcc <ListPrev+0x4a>
        printf("Error: \"ListPrev\", null list acquired.\n");
        return NULL;
    }

    if (list->current == NULL) {
    80005d92:	67a5                	lui	a5,0x9
    80005d94:	97aa                	add	a5,a5,a0
    80005d96:	cb07b903          	ld	s2,-848(a5) # 8cb0 <_entry-0x7fff7350>
    80005d9a:	04090163          	beqz	s2,80005ddc <ListPrev+0x5a>
        printf("Warning: \"ListPrev\", current node is NULL.\n");
        return NULL;
    }

    if (list->count == 0){
    80005d9e:	67a5                	lui	a5,0x9
    80005da0:	97aa                	add	a5,a5,a0
    80005da2:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80005da6:	c3b1                	beqz	a5,80005dea <ListPrev+0x68>
        printf("Warning: \"ListPrev\", list is empty.\n");
        return NULL;
    }

    if (list->current->prev == NULL) {
    80005da8:	01093903          	ld	s2,16(s2)
    80005dac:	00090963          	beqz	s2,80005dbe <ListPrev+0x3c>
        return NULL;
    }

    /* Sets current to previous element in list */
    list->current = list->current->prev;
    80005db0:	67a5                	lui	a5,0x9
    80005db2:	00f504b3          	add	s1,a0,a5
    80005db6:	cb24b823          	sd	s2,-848(s1)

    return list->current->item;
    80005dba:	00093903          	ld	s2,0(s2)
}
    80005dbe:	854a                	mv	a0,s2
    80005dc0:	60e2                	ld	ra,24(sp)
    80005dc2:	6442                	ld	s0,16(sp)
    80005dc4:	64a2                	ld	s1,8(sp)
    80005dc6:	6902                	ld	s2,0(sp)
    80005dc8:	6105                	addi	sp,sp,32
    80005dca:	8082                	ret
        printf("Error: \"ListPrev\", null list acquired.\n");
    80005dcc:	00003517          	auipc	a0,0x3
    80005dd0:	cfc50513          	addi	a0,a0,-772 # 80008ac8 <etext+0xac8>
    80005dd4:	eeefa0ef          	jal	800004c2 <printf>
        return NULL;
    80005dd8:	8926                	mv	s2,s1
    80005dda:	b7d5                	j	80005dbe <ListPrev+0x3c>
        printf("Warning: \"ListPrev\", current node is NULL.\n");
    80005ddc:	00003517          	auipc	a0,0x3
    80005de0:	d1450513          	addi	a0,a0,-748 # 80008af0 <etext+0xaf0>
    80005de4:	edefa0ef          	jal	800004c2 <printf>
        return NULL;
    80005de8:	bfd9                	j	80005dbe <ListPrev+0x3c>
        printf("Warning: \"ListPrev\", list is empty.\n");
    80005dea:	00003517          	auipc	a0,0x3
    80005dee:	d3650513          	addi	a0,a0,-714 # 80008b20 <etext+0xb20>
    80005df2:	ed0fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005df6:	4901                	li	s2,0
    80005df8:	b7d9                	j	80005dbe <ListPrev+0x3c>

0000000080005dfa <ListCurr>:

void *ListCurr(LIST* list) {
    80005dfa:	1101                	addi	sp,sp,-32
    80005dfc:	ec06                	sd	ra,24(sp)
    80005dfe:	e822                	sd	s0,16(sp)
    80005e00:	e426                	sd	s1,8(sp)
    80005e02:	1000                	addi	s0,sp,32
    80005e04:	84aa                	mv	s1,a0
    if (list == NULL) {
    80005e06:	c10d                	beqz	a0,80005e28 <ListCurr+0x2e>
        printf("Error: \"ListCurr\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
    80005e08:	67a5                	lui	a5,0x9
    80005e0a:	97aa                	add	a5,a5,a0
    80005e0c:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80005e10:	c785                	beqz	a5,80005e38 <ListCurr+0x3e>
        printf("Warning: \"ListCurr\", list is empty.\n");
        return NULL;
    }

    /* Returns current item in list */
    return list->current->item;
    80005e12:	67a5                	lui	a5,0x9
    80005e14:	00f504b3          	add	s1,a0,a5
    80005e18:	cb04b783          	ld	a5,-848(s1)
    80005e1c:	6388                	ld	a0,0(a5)
}
    80005e1e:	60e2                	ld	ra,24(sp)
    80005e20:	6442                	ld	s0,16(sp)
    80005e22:	64a2                	ld	s1,8(sp)
    80005e24:	6105                	addi	sp,sp,32
    80005e26:	8082                	ret
        printf("Error: \"ListCurr\", null list acquired.\n");
    80005e28:	00003517          	auipc	a0,0x3
    80005e2c:	d2050513          	addi	a0,a0,-736 # 80008b48 <etext+0xb48>
    80005e30:	e92fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005e34:	8526                	mv	a0,s1
    80005e36:	b7e5                	j	80005e1e <ListCurr+0x24>
        printf("Warning: \"ListCurr\", list is empty.\n");
    80005e38:	00003517          	auipc	a0,0x3
    80005e3c:	d3850513          	addi	a0,a0,-712 # 80008b70 <etext+0xb70>
    80005e40:	e82fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005e44:	4501                	li	a0,0
    80005e46:	bfe1                	j	80005e1e <ListCurr+0x24>

0000000080005e48 <ListSearch>:

void *ListSearch(LIST* list, int (*comparator) (void* item1, void* item2), 
                 void* comparisonArg) {
    80005e48:	7139                	addi	sp,sp,-64
    80005e4a:	fc06                	sd	ra,56(sp)
    80005e4c:	f822                	sd	s0,48(sp)
    80005e4e:	f426                	sd	s1,40(sp)
    80005e50:	0080                	addi	s0,sp,64
    NODE *current = list->current;
    80005e52:	67a5                	lui	a5,0x9
    80005e54:	97aa                	add	a5,a5,a0
    80005e56:	cb07b483          	ld	s1,-848(a5) # 8cb0 <_entry-0x7fff7350>
    if (list == NULL) {
        printf("Error: \"ListSearch\", null list acquired.\n");
        return NULL;
    }

    if (list->count == 0){
    80005e5a:	cb87a783          	lw	a5,-840(a5)
    80005e5e:	cf9d                	beqz	a5,80005e9c <ListSearch+0x54>
    80005e60:	f04a                	sd	s2,32(sp)
    80005e62:	ec4e                	sd	s3,24(sp)
    80005e64:	e852                	sd	s4,16(sp)
    80005e66:	e456                	sd	s5,8(sp)
    80005e68:	8aaa                	mv	s5,a0
    80005e6a:	892e                	mv	s2,a1
    80005e6c:	89b2                	mv	s3,a2
        return NULL;
    }

    /* While not at end of list */
    while (current != NULL) {
        if (comparator(current->item, comparisonArg) == 1) {
    80005e6e:	4a05                	li	s4,1
    while (current != NULL) {
    80005e70:	c881                	beqz	s1,80005e80 <ListSearch+0x38>
        if (comparator(current->item, comparisonArg) == 1) {
    80005e72:	85ce                	mv	a1,s3
    80005e74:	6088                	ld	a0,0(s1)
    80005e76:	9902                	jalr	s2
    80005e78:	03450a63          	beq	a0,s4,80005eac <ListSearch+0x64>
            /* Returns searched item if found */
            list->current = current;
            return current->item;
        }
        current = current->next;
    80005e7c:	6484                	ld	s1,8(s1)
    while (current != NULL) {
    80005e7e:	f8f5                	bnez	s1,80005e72 <ListSearch+0x2a>
    }

    /* Else returns NULL */
    list->current = NULL;
    80005e80:	67a5                	lui	a5,0x9
    80005e82:	9abe                	add	s5,s5,a5
    80005e84:	ca0ab823          	sd	zero,-848(s5)

    return NULL;
    80005e88:	4501                	li	a0,0
    80005e8a:	7902                	ld	s2,32(sp)
    80005e8c:	69e2                	ld	s3,24(sp)
    80005e8e:	6a42                	ld	s4,16(sp)
    80005e90:	6aa2                	ld	s5,8(sp)
}
    80005e92:	70e2                	ld	ra,56(sp)
    80005e94:	7442                	ld	s0,48(sp)
    80005e96:	74a2                	ld	s1,40(sp)
    80005e98:	6121                	addi	sp,sp,64
    80005e9a:	8082                	ret
        printf("Warning: \"ListSearch\", list is empty.\n");
    80005e9c:	00003517          	auipc	a0,0x3
    80005ea0:	cfc50513          	addi	a0,a0,-772 # 80008b98 <etext+0xb98>
    80005ea4:	e1efa0ef          	jal	800004c2 <printf>
        return NULL;
    80005ea8:	4501                	li	a0,0
    80005eaa:	b7e5                	j	80005e92 <ListSearch+0x4a>
            list->current = current;
    80005eac:	67a5                	lui	a5,0x9
    80005eae:	97d6                	add	a5,a5,s5
    80005eb0:	ca97b823          	sd	s1,-848(a5) # 8cb0 <_entry-0x7fff7350>
            return current->item;
    80005eb4:	6088                	ld	a0,0(s1)
    80005eb6:	7902                	ld	s2,32(sp)
    80005eb8:	69e2                	ld	s3,24(sp)
    80005eba:	6a42                	ld	s4,16(sp)
    80005ebc:	6aa2                	ld	s5,8(sp)
    80005ebe:	bfd1                	j	80005e92 <ListSearch+0x4a>

0000000080005ec0 <ListRemove>:
#include <stdio.h>
#include <stdlib.h>
#include "list.h"


void *ListRemove(LIST* list) {
    80005ec0:	1101                	addi	sp,sp,-32
    80005ec2:	ec06                	sd	ra,24(sp)
    80005ec4:	e822                	sd	s0,16(sp)
    80005ec6:	e426                	sd	s1,8(sp)
    80005ec8:	1000                	addi	s0,sp,32
    80005eca:	84aa                	mv	s1,a0
	NODE* nodeToRemove = NULL;
	void* itemToReturn = NULL;
    if (list == NULL) {
    80005ecc:	c539                	beqz	a0,80005f1a <ListRemove+0x5a>
    80005ece:	e04a                	sd	s2,0(sp)
        printf("Error: \"ListRemove\", null list acquired.\n");
        return NULL;
    }

	if (list->current == NULL) {
    80005ed0:	67a5                	lui	a5,0x9
    80005ed2:	97aa                	add	a5,a5,a0
    80005ed4:	cb07b903          	ld	s2,-848(a5) # 8cb0 <_entry-0x7fff7350>
    80005ed8:	04090963          	beqz	s2,80005f2a <ListRemove+0x6a>
		printf("Error: \"ListRemove\", no current item to remove.\n");
		return NULL;
	}

	nodeToRemove = list->current;
	itemToReturn = list->current->item;
    80005edc:	00093503          	ld	a0,0(s2)

	/* Adjusting previous pointer of deleted node */
	if (nodeToRemove->prev != NULL) {
    80005ee0:	01093783          	ld	a5,16(s2)
    80005ee4:	cfa1                	beqz	a5,80005f3c <ListRemove+0x7c>
		nodeToRemove->prev->next = nodeToRemove->next;
    80005ee6:	00893703          	ld	a4,8(s2)
    80005eea:	e798                	sd	a4,8(a5)
	} else {
		list->head = nodeToRemove->next;
	}

	/* Adjusting next pointer of deleted node */
	if (nodeToRemove->next != NULL) {
    80005eec:	00893783          	ld	a5,8(s2)
    80005ef0:	cfa9                	beqz	a5,80005f4a <ListRemove+0x8a>
		nodeToRemove->next->prev = nodeToRemove->prev;
    80005ef2:	01093703          	ld	a4,16(s2)
    80005ef6:	eb98                	sd	a4,16(a5)
	} else {
		list->tail = nodeToRemove->prev;
	}

	/* Setting new current node */
	list->current = nodeToRemove->next;
    80005ef8:	00893783          	ld	a5,8(s2)
    80005efc:	6725                	lui	a4,0x9
    80005efe:	94ba                	add	s1,s1,a4
    80005f00:	caf4b823          	sd	a5,-848(s1)

	/* Decrementing count */
    list->count--;
    80005f04:	cb84a783          	lw	a5,-840(s1)
    80005f08:	37fd                	addiw	a5,a5,-1
    80005f0a:	caf4ac23          	sw	a5,-840(s1)
    80005f0e:	6902                	ld	s2,0(sp)

	return itemToReturn;
}
    80005f10:	60e2                	ld	ra,24(sp)
    80005f12:	6442                	ld	s0,16(sp)
    80005f14:	64a2                	ld	s1,8(sp)
    80005f16:	6105                	addi	sp,sp,32
    80005f18:	8082                	ret
        printf("Error: \"ListRemove\", null list acquired.\n");
    80005f1a:	00003517          	auipc	a0,0x3
    80005f1e:	ca650513          	addi	a0,a0,-858 # 80008bc0 <etext+0xbc0>
    80005f22:	da0fa0ef          	jal	800004c2 <printf>
        return NULL;
    80005f26:	8526                	mv	a0,s1
    80005f28:	b7e5                	j	80005f10 <ListRemove+0x50>
		printf("Error: \"ListRemove\", no current item to remove.\n");
    80005f2a:	00003517          	auipc	a0,0x3
    80005f2e:	cc650513          	addi	a0,a0,-826 # 80008bf0 <etext+0xbf0>
    80005f32:	d90fa0ef          	jal	800004c2 <printf>
		return NULL;
    80005f36:	854a                	mv	a0,s2
    80005f38:	6902                	ld	s2,0(sp)
    80005f3a:	bfd9                	j	80005f10 <ListRemove+0x50>
		list->head = nodeToRemove->next;
    80005f3c:	00893703          	ld	a4,8(s2)
    80005f40:	67a5                	lui	a5,0x9
    80005f42:	97a6                	add	a5,a5,s1
    80005f44:	cae7b023          	sd	a4,-864(a5) # 8ca0 <_entry-0x7fff7360>
    80005f48:	b755                	j	80005eec <ListRemove+0x2c>
		list->tail = nodeToRemove->prev;
    80005f4a:	01093703          	ld	a4,16(s2)
    80005f4e:	67a5                	lui	a5,0x9
    80005f50:	97a6                	add	a5,a5,s1
    80005f52:	cae7b423          	sd	a4,-856(a5) # 8ca8 <_entry-0x7fff7358>
    80005f56:	b74d                	j	80005ef8 <ListRemove+0x38>

0000000080005f58 <ListFree>:


void ListFree(LIST *list, void (*itemFree)(void *)) {
    80005f58:	7179                	addi	sp,sp,-48
    80005f5a:	f406                	sd	ra,40(sp)
    80005f5c:	f022                	sd	s0,32(sp)
    80005f5e:	1800                	addi	s0,sp,48
	NODE *current = NULL;
	NODE *next;
	if (list == NULL) {
    80005f60:	cd0d                	beqz	a0,80005f9a <ListFree+0x42>
    80005f62:	ec26                	sd	s1,24(sp)
    80005f64:	e84a                	sd	s2,16(sp)
    80005f66:	e44e                	sd	s3,8(sp)
    80005f68:	89aa                	mv	s3,a0
    80005f6a:	892e                	mv	s2,a1
		printf("Error: \"ListFree\", null list acquired.\n");
		return;
	}

	current = list->head;
    80005f6c:	67a5                	lui	a5,0x9
    80005f6e:	97aa                	add	a5,a5,a0
    80005f70:	ca07b483          	ld	s1,-864(a5) # 8ca0 <_entry-0x7fff7360>

	/* Frees each node */
	while (current != NULL) {
    80005f74:	e89d                	bnez	s1,80005faa <ListFree+0x52>

		current = next;
	}

	/* Reset the list pointers */
	list->head = NULL;
    80005f76:	67a5                	lui	a5,0x9
    80005f78:	00f98533          	add	a0,s3,a5
    80005f7c:	ca053023          	sd	zero,-864(a0)
	list->tail = NULL;
    80005f80:	ca053423          	sd	zero,-856(a0)
	list->current = NULL;
    80005f84:	ca053823          	sd	zero,-848(a0)
	list->count = 0;
    80005f88:	ca052c23          	sw	zero,-840(a0)
    80005f8c:	64e2                	ld	s1,24(sp)
    80005f8e:	6942                	ld	s2,16(sp)
    80005f90:	69a2                	ld	s3,8(sp)

}
    80005f92:	70a2                	ld	ra,40(sp)
    80005f94:	7402                	ld	s0,32(sp)
    80005f96:	6145                	addi	sp,sp,48
    80005f98:	8082                	ret
		printf("Error: \"ListFree\", null list acquired.\n");
    80005f9a:	00003517          	auipc	a0,0x3
    80005f9e:	c8e50513          	addi	a0,a0,-882 # 80008c28 <etext+0xc28>
    80005fa2:	d20fa0ef          	jal	800004c2 <printf>
		return;
    80005fa6:	b7f5                	j	80005f92 <ListFree+0x3a>
	while (current != NULL) {
    80005fa8:	d4f9                	beqz	s1,80005f76 <ListFree+0x1e>
		next = current->next;
    80005faa:	87a6                	mv	a5,s1
    80005fac:	6484                	ld	s1,8(s1)
		if (current->item && itemFree) {
    80005fae:	6388                	ld	a0,0(a5)
    80005fb0:	dd65                	beqz	a0,80005fa8 <ListFree+0x50>
    80005fb2:	fe090be3          	beqz	s2,80005fa8 <ListFree+0x50>
			(*itemFree)(current->item);
    80005fb6:	9902                	jalr	s2
    80005fb8:	bfc5                	j	80005fa8 <ListFree+0x50>

0000000080005fba <ListTrim>:


void *ListTrim(LIST* list) {
    80005fba:	1101                	addi	sp,sp,-32
    80005fbc:	ec06                	sd	ra,24(sp)
    80005fbe:	e822                	sd	s0,16(sp)
    80005fc0:	e426                	sd	s1,8(sp)
    80005fc2:	1000                	addi	s0,sp,32
    80005fc4:	84aa                	mv	s1,a0
	void* itemToReturn = NULL;
	NODE* nodeToRemove = NULL;
    if (list == NULL) {
    80005fc6:	c521                	beqz	a0,8000600e <ListTrim+0x54>
        printf("Error: \"ListTrim\", null list acquired.\n");
        return NULL;
    }

	if (list->count == 0) {
    80005fc8:	67a5                	lui	a5,0x9
    80005fca:	97aa                	add	a5,a5,a0
    80005fcc:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80005fd0:	c7b9                	beqz	a5,8000601e <ListTrim+0x64>
		printf("Error: \"ListTrim\", the list is empty.\n");
		return NULL;
	}

	list->current = list->tail;
    80005fd2:	6725                	lui	a4,0x9
    80005fd4:	972a                	add	a4,a4,a0
    80005fd6:	ca873783          	ld	a5,-856(a4) # 8ca8 <_entry-0x7fff7358>
    80005fda:	caf73823          	sd	a5,-848(a4)


	nodeToRemove = list->current;
	itemToReturn = list->current->item;
    80005fde:	6388                	ld	a0,0(a5)

	/* Adjusting previous pointer of deleted node */
	if (nodeToRemove->prev != NULL) {
    80005fe0:	6b98                	ld	a4,16(a5)
    80005fe2:	c731                	beqz	a4,8000602e <ListTrim+0x74>
		nodeToRemove->prev->next = nodeToRemove->next;
    80005fe4:	6794                	ld	a3,8(a5)
    80005fe6:	e714                	sd	a3,8(a4)
	} else {
		list->head = nodeToRemove->next;
	}

	/* Adjusting next pointer of deleted node */
	if (nodeToRemove->next != NULL) {
    80005fe8:	6798                	ld	a4,8(a5)
    80005fea:	cb21                	beqz	a4,8000603a <ListTrim+0x80>
		nodeToRemove->next->prev = nodeToRemove->prev;
    80005fec:	6b94                	ld	a3,16(a5)
    80005fee:	eb14                	sd	a3,16(a4)
	} else {
		list->tail = nodeToRemove->prev;
	}

	/* Setting new current node */
	list->current = nodeToRemove->next;
    80005ff0:	679c                	ld	a5,8(a5)
    80005ff2:	6725                	lui	a4,0x9
    80005ff4:	94ba                	add	s1,s1,a4
    80005ff6:	caf4b823          	sd	a5,-848(s1)

	/* Decrementing count */
	list->count--;
    80005ffa:	cb84a783          	lw	a5,-840(s1)
    80005ffe:	37fd                	addiw	a5,a5,-1
    80006000:	caf4ac23          	sw	a5,-840(s1)

    return itemToReturn;
}
    80006004:	60e2                	ld	ra,24(sp)
    80006006:	6442                	ld	s0,16(sp)
    80006008:	64a2                	ld	s1,8(sp)
    8000600a:	6105                	addi	sp,sp,32
    8000600c:	8082                	ret
        printf("Error: \"ListTrim\", null list acquired.\n");
    8000600e:	00003517          	auipc	a0,0x3
    80006012:	c4250513          	addi	a0,a0,-958 # 80008c50 <etext+0xc50>
    80006016:	cacfa0ef          	jal	800004c2 <printf>
        return NULL;
    8000601a:	8526                	mv	a0,s1
    8000601c:	b7e5                	j	80006004 <ListTrim+0x4a>
		printf("Error: \"ListTrim\", the list is empty.\n");
    8000601e:	00003517          	auipc	a0,0x3
    80006022:	c5a50513          	addi	a0,a0,-934 # 80008c78 <etext+0xc78>
    80006026:	c9cfa0ef          	jal	800004c2 <printf>
		return NULL;
    8000602a:	4501                	li	a0,0
    8000602c:	bfe1                	j	80006004 <ListTrim+0x4a>
		list->head = nodeToRemove->next;
    8000602e:	6794                	ld	a3,8(a5)
    80006030:	6725                	lui	a4,0x9
    80006032:	9726                	add	a4,a4,s1
    80006034:	cad73023          	sd	a3,-864(a4) # 8ca0 <_entry-0x7fff7360>
    80006038:	bf45                	j	80005fe8 <ListTrim+0x2e>
		list->tail = nodeToRemove->prev;
    8000603a:	6b94                	ld	a3,16(a5)
    8000603c:	6725                	lui	a4,0x9
    8000603e:	9726                	add	a4,a4,s1
    80006040:	cad73423          	sd	a3,-856(a4) # 8ca8 <_entry-0x7fff7358>
    80006044:	b775                	j	80005ff0 <ListTrim+0x36>

0000000080006046 <ListCreate>:
    static int available_list_index = 0;
    int i;
    int j;

    /* Ensures lists are initialized only once */
    if (!initialized) {
    80006046:	00006797          	auipc	a5,0x6
    8000604a:	08a7a783          	lw	a5,138(a5) # 8000c0d0 <initialized.2>
    8000604e:	ebb1                	bnez	a5,800060a2 <ListCreate+0x5c>
    80006050:	00048717          	auipc	a4,0x48
    80006054:	46870713          	addi	a4,a4,1128 # 8004e4b8 <lists.1+0x8ca0>
    80006058:	000a0597          	auipc	a1,0xa0
    8000605c:	3e058593          	addi	a1,a1,992 # 800a6438 <end+0x8ca0>
    80006060:	765d                	lui	a2,0xffff7
    80006062:	36060613          	addi	a2,a2,864 # ffffffffffff7360 <end+0xffffffff7ff59bc8>
        for (i = 0; i < MAX_LIST; i++) {
    80006066:	66a5                	lui	a3,0x9
    80006068:	cc068693          	addi	a3,a3,-832 # 8cc0 <_entry-0x7fff7340>
            lists[i].head = NULL;
    8000606c:	00073023          	sd	zero,0(a4)
            lists[i].tail = NULL;
    80006070:	00073423          	sd	zero,8(a4)
            lists[i].current = NULL;
    80006074:	00073823          	sd	zero,16(a4)
            lists[i].count = 0;
    80006078:	00072c23          	sw	zero,24(a4)

	    for (j = 0; j < MAX_NODE; j++) {
    8000607c:	00c707b3          	add	a5,a4,a2
                lists[i].nodes[j].item = NULL;
    80006080:	0007b023          	sd	zero,0(a5)
                lists[i].nodes[j].next = NULL;
    80006084:	0007b423          	sd	zero,8(a5)
                lists[i].nodes[j].prev = NULL;
    80006088:	0007b823          	sd	zero,16(a5)
	    for (j = 0; j < MAX_NODE; j++) {
    8000608c:	07e1                	addi	a5,a5,24
    8000608e:	fee799e3          	bne	a5,a4,80006080 <ListCreate+0x3a>
        for (i = 0; i < MAX_LIST; i++) {
    80006092:	9736                	add	a4,a4,a3
    80006094:	fcb71ce3          	bne	a4,a1,8000606c <ListCreate+0x26>
            }
        }
        initialized = 1;
    80006098:	4785                	li	a5,1
    8000609a:	00006717          	auipc	a4,0x6
    8000609e:	02f72b23          	sw	a5,54(a4) # 8000c0d0 <initialized.2>
    }

    /* Check if there are available lists */
    if (available_list_index < MAX_LIST) {
    800060a2:	00006797          	auipc	a5,0x6
    800060a6:	02a7a783          	lw	a5,42(a5) # 8000c0cc <available_list_index.0>
    800060aa:	4725                	li	a4,9
    800060ac:	02f74463          	blt	a4,a5,800060d4 <ListCreate+0x8e>
        return &lists[available_list_index++];
    800060b0:	0017871b          	addiw	a4,a5,1
    800060b4:	00006697          	auipc	a3,0x6
    800060b8:	00e6ac23          	sw	a4,24(a3) # 8000c0cc <available_list_index.0>
    800060bc:	6725                	lui	a4,0x9
    800060be:	cc070713          	addi	a4,a4,-832 # 8cc0 <_entry-0x7fff7340>
    800060c2:	02e787b3          	mul	a5,a5,a4
    800060c6:	0003f717          	auipc	a4,0x3f
    800060ca:	75270713          	addi	a4,a4,1874 # 80045818 <lists.1>
    800060ce:	00e78533          	add	a0,a5,a4
    } else {
        printf("Error: No available list slots.\n");
        return NULL;
    }
}
    800060d2:	8082                	ret
LIST *ListCreate() {
    800060d4:	1141                	addi	sp,sp,-16
    800060d6:	e406                	sd	ra,8(sp)
    800060d8:	e022                	sd	s0,0(sp)
    800060da:	0800                	addi	s0,sp,16
        printf("Error: No available list slots.\n");
    800060dc:	00003517          	auipc	a0,0x3
    800060e0:	bc450513          	addi	a0,a0,-1084 # 80008ca0 <etext+0xca0>
    800060e4:	bdefa0ef          	jal	800004c2 <printf>
        return NULL;
    800060e8:	4501                	li	a0,0
}
    800060ea:	60a2                	ld	ra,8(sp)
    800060ec:	6402                	ld	s0,0(sp)
    800060ee:	0141                	addi	sp,sp,16
    800060f0:	8082                	ret

00000000800060f2 <ListAdd>:


int ListAdd(LIST* list, void* item) {
    800060f2:	1141                	addi	sp,sp,-16
    800060f4:	e406                	sd	ra,8(sp)
    800060f6:	e022                	sd	s0,0(sp)
    800060f8:	0800                	addi	s0,sp,16
	NODE *new_node;

	if (list == NULL) {
    800060fa:	c929                	beqz	a0,8000614c <ListAdd+0x5a>
		printf("Error in procedure \"ListAdd\", null list acquired.\n");
		return -1;
	}

	if (item == NULL) {
    800060fc:	c1a5                	beqz	a1,8000615c <ListAdd+0x6a>
		printf("Error in procedure \"ListAdd\", null item acquired.\n");
		return -1;
	}

	if (list->count >= MAX_NODE) {
    800060fe:	67a5                	lui	a5,0x9
    80006100:	97aa                	add	a5,a5,a0
    80006102:	cb87a703          	lw	a4,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80006106:	5db00793          	li	a5,1499
    8000610a:	06e7c163          	blt	a5,a4,8000616c <ListAdd+0x7a>
                 "Max number of nodes reached.\n");
		return -1;
	}

	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
    8000610e:	00171793          	slli	a5,a4,0x1
    80006112:	97ba                	add	a5,a5,a4
    80006114:	078e                	slli	a5,a5,0x3
    80006116:	97aa                	add	a5,a5,a0
	new_node->item = item;
    80006118:	e38c                	sd	a1,0(a5)

	/* If pointer is at tail or list is empty insert at tail */
	if (list->count == 0) {
    8000611a:	e32d                	bnez	a4,8000617c <ListAdd+0x8a>
		new_node->next = NULL;
    8000611c:	00053423          	sd	zero,8(a0)
		new_node->prev = NULL;
    80006120:	00053823          	sd	zero,16(a0)

		list->head = new_node;
    80006124:	6725                	lui	a4,0x9
    80006126:	972a                	add	a4,a4,a0
    80006128:	caf73023          	sd	a5,-864(a4) # 8ca0 <_entry-0x7fff7360>
		list->tail = new_node;
    8000612c:	caf73423          	sd	a5,-856(a4)

		list->current->next->prev = new_node;
		list->current->next = new_node;
	}

	list->current = new_node;
    80006130:	6725                	lui	a4,0x9
    80006132:	953a                	add	a0,a0,a4
    80006134:	caf53823          	sd	a5,-848(a0)

	list->count++;
    80006138:	cb852783          	lw	a5,-840(a0)
    8000613c:	2785                	addiw	a5,a5,1
    8000613e:	caf52c23          	sw	a5,-840(a0)

	return 0;
    80006142:	4501                	li	a0,0
}
    80006144:	60a2                	ld	ra,8(sp)
    80006146:	6402                	ld	s0,0(sp)
    80006148:	0141                	addi	sp,sp,16
    8000614a:	8082                	ret
		printf("Error in procedure \"ListAdd\", null list acquired.\n");
    8000614c:	00003517          	auipc	a0,0x3
    80006150:	b7c50513          	addi	a0,a0,-1156 # 80008cc8 <etext+0xcc8>
    80006154:	b6efa0ef          	jal	800004c2 <printf>
		return -1;
    80006158:	557d                	li	a0,-1
    8000615a:	b7ed                	j	80006144 <ListAdd+0x52>
		printf("Error in procedure \"ListAdd\", null item acquired.\n");
    8000615c:	00003517          	auipc	a0,0x3
    80006160:	ba450513          	addi	a0,a0,-1116 # 80008d00 <etext+0xd00>
    80006164:	b5efa0ef          	jal	800004c2 <printf>
		return -1;
    80006168:	557d                	li	a0,-1
    8000616a:	bfe9                	j	80006144 <ListAdd+0x52>
		printf("Error in procedure \"ListAdd\", "\
    8000616c:	00003517          	auipc	a0,0x3
    80006170:	bcc50513          	addi	a0,a0,-1076 # 80008d38 <etext+0xd38>
    80006174:	b4efa0ef          	jal	800004c2 <printf>
		return -1;
    80006178:	557d                	li	a0,-1
    8000617a:	b7e9                	j	80006144 <ListAdd+0x52>
	} else if (list->current == list->tail) {
    8000617c:	66a5                	lui	a3,0x9
    8000617e:	96aa                	add	a3,a3,a0
    80006180:	cb06b603          	ld	a2,-848(a3) # 8cb0 <_entry-0x7fff7350>
    80006184:	ca86b683          	ld	a3,-856(a3)
    80006188:	02d60163          	beq	a2,a3,800061aa <ListAdd+0xb8>
		new_node->prev = list->current;
    8000618c:	00171693          	slli	a3,a4,0x1
    80006190:	9736                	add	a4,a4,a3
    80006192:	070e                	slli	a4,a4,0x3
    80006194:	972a                	add	a4,a4,a0
    80006196:	eb10                	sd	a2,16(a4)
		new_node->next = list->current->next;
    80006198:	6618                	ld	a4,8(a2)
    8000619a:	e798                	sd	a4,8(a5)
		list->current->next->prev = new_node;
    8000619c:	eb1c                	sd	a5,16(a4)
		list->current->next = new_node;
    8000619e:	6725                	lui	a4,0x9
    800061a0:	972a                	add	a4,a4,a0
    800061a2:	cb073703          	ld	a4,-848(a4) # 8cb0 <_entry-0x7fff7350>
    800061a6:	e71c                	sd	a5,8(a4)
    800061a8:	b761                	j	80006130 <ListAdd+0x3e>
		new_node->next = NULL;
    800061aa:	0007b423          	sd	zero,8(a5)
		new_node->prev = list->current;
    800061ae:	00171693          	slli	a3,a4,0x1
    800061b2:	9736                	add	a4,a4,a3
    800061b4:	070e                	slli	a4,a4,0x3
    800061b6:	972a                	add	a4,a4,a0
    800061b8:	eb10                	sd	a2,16(a4)
		list->current->next = new_node;
    800061ba:	e61c                	sd	a5,8(a2)
		list->tail = new_node;
    800061bc:	6725                	lui	a4,0x9
    800061be:	972a                	add	a4,a4,a0
    800061c0:	caf73423          	sd	a5,-856(a4) # 8ca8 <_entry-0x7fff7358>
    800061c4:	b7b5                	j	80006130 <ListAdd+0x3e>

00000000800061c6 <ListInsert>:



int ListInsert(LIST* list, void* item){
    800061c6:	1141                	addi	sp,sp,-16
    800061c8:	e406                	sd	ra,8(sp)
    800061ca:	e022                	sd	s0,0(sp)
    800061cc:	0800                	addi	s0,sp,16
	NODE *new_node;
	if (list == NULL) {
    800061ce:	c929                	beqz	a0,80006220 <ListInsert+0x5a>
		printf("Error in procedure \"ListInsert\", null list acquired.\n");
		return -1;
	}

	if (item == NULL) {
    800061d0:	c1a5                	beqz	a1,80006230 <ListInsert+0x6a>
		printf("Error in procedure \"ListInsert\", null item acquired.\n");
		return -1;
	}

	if (list->count >= MAX_NODE) {
    800061d2:	67a5                	lui	a5,0x9
    800061d4:	97aa                	add	a5,a5,a0
    800061d6:	cb87a703          	lw	a4,-840(a5) # 8cb8 <_entry-0x7fff7348>
    800061da:	5db00793          	li	a5,1499
    800061de:	06e7c163          	blt	a5,a4,80006240 <ListInsert+0x7a>
                "reached.\n");
		return -1;
	}

	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
    800061e2:	00171793          	slli	a5,a4,0x1
    800061e6:	97ba                	add	a5,a5,a4
    800061e8:	078e                	slli	a5,a5,0x3
    800061ea:	97aa                	add	a5,a5,a0
	new_node->item = item;
    800061ec:	e38c                	sd	a1,0(a5)

    /* If pointer is at head or list is empty insert at head */
    if (list->count == 0) {
    800061ee:	e32d                	bnez	a4,80006250 <ListInsert+0x8a>
        new_node->next = NULL;
    800061f0:	00053423          	sd	zero,8(a0)
        new_node->prev = NULL;
    800061f4:	00053823          	sd	zero,16(a0)

        list->head = new_node;
    800061f8:	6725                	lui	a4,0x9
    800061fa:	972a                	add	a4,a4,a0
    800061fc:	caf73023          	sd	a5,-864(a4) # 8ca0 <_entry-0x7fff7360>
        list->tail = new_node;
    80006200:	caf73423          	sd	a5,-856(a4)

    	list->current->prev->next = new_node;
    	list->current->prev = new_node;
    }

    list->current = new_node;
    80006204:	6725                	lui	a4,0x9
    80006206:	953a                	add	a0,a0,a4
    80006208:	caf53823          	sd	a5,-848(a0)

    list->count++;
    8000620c:	cb852783          	lw	a5,-840(a0)
    80006210:	2785                	addiw	a5,a5,1
    80006212:	caf52c23          	sw	a5,-840(a0)

	return 0;
    80006216:	4501                	li	a0,0
}
    80006218:	60a2                	ld	ra,8(sp)
    8000621a:	6402                	ld	s0,0(sp)
    8000621c:	0141                	addi	sp,sp,16
    8000621e:	8082                	ret
		printf("Error in procedure \"ListInsert\", null list acquired.\n");
    80006220:	00003517          	auipc	a0,0x3
    80006224:	b5850513          	addi	a0,a0,-1192 # 80008d78 <etext+0xd78>
    80006228:	a9afa0ef          	jal	800004c2 <printf>
		return -1;
    8000622c:	557d                	li	a0,-1
    8000622e:	b7ed                	j	80006218 <ListInsert+0x52>
		printf("Error in procedure \"ListInsert\", null item acquired.\n");
    80006230:	00003517          	auipc	a0,0x3
    80006234:	b8050513          	addi	a0,a0,-1152 # 80008db0 <etext+0xdb0>
    80006238:	a8afa0ef          	jal	800004c2 <printf>
		return -1;
    8000623c:	557d                	li	a0,-1
    8000623e:	bfe9                	j	80006218 <ListInsert+0x52>
		printf("Error in procedure \"ListAdd\", Max number of nodes "
    80006240:	00003517          	auipc	a0,0x3
    80006244:	af850513          	addi	a0,a0,-1288 # 80008d38 <etext+0xd38>
    80006248:	a7afa0ef          	jal	800004c2 <printf>
		return -1;
    8000624c:	557d                	li	a0,-1
    8000624e:	b7e9                	j	80006218 <ListInsert+0x52>
    } else if (list->current == list->head) {
    80006250:	66a5                	lui	a3,0x9
    80006252:	96aa                	add	a3,a3,a0
    80006254:	cb06b603          	ld	a2,-848(a3) # 8cb0 <_entry-0x7fff7350>
    80006258:	ca06b683          	ld	a3,-864(a3)
    8000625c:	02d60163          	beq	a2,a3,8000627e <ListInsert+0xb8>
    	new_node->next = list->current;
    80006260:	e790                	sd	a2,8(a5)
    	new_node->prev = list->current->prev;
    80006262:	6a10                	ld	a2,16(a2)
    80006264:	00171693          	slli	a3,a4,0x1
    80006268:	9736                	add	a4,a4,a3
    8000626a:	070e                	slli	a4,a4,0x3
    8000626c:	972a                	add	a4,a4,a0
    8000626e:	eb10                	sd	a2,16(a4)
    	list->current->prev->next = new_node;
    80006270:	e61c                	sd	a5,8(a2)
    	list->current->prev = new_node;
    80006272:	6725                	lui	a4,0x9
    80006274:	972a                	add	a4,a4,a0
    80006276:	cb073703          	ld	a4,-848(a4) # 8cb0 <_entry-0x7fff7350>
    8000627a:	eb1c                	sd	a5,16(a4)
    8000627c:	b761                	j	80006204 <ListInsert+0x3e>
    	new_node->next = list->head;
    8000627e:	e794                	sd	a3,8(a5)
    	new_node->prev = NULL;
    80006280:	00171693          	slli	a3,a4,0x1
    80006284:	9736                	add	a4,a4,a3
    80006286:	070e                	slli	a4,a4,0x3
    80006288:	972a                	add	a4,a4,a0
    8000628a:	00073823          	sd	zero,16(a4)
    	list->current->prev = new_node;
    8000628e:	ea1c                	sd	a5,16(a2)
    	list->head = new_node;
    80006290:	6725                	lui	a4,0x9
    80006292:	972a                	add	a4,a4,a0
    80006294:	caf73023          	sd	a5,-864(a4) # 8ca0 <_entry-0x7fff7360>
    80006298:	b7b5                	j	80006204 <ListInsert+0x3e>

000000008000629a <ListAppend>:

int ListAppend(LIST* list, void* item){
    8000629a:	1141                	addi	sp,sp,-16
    8000629c:	e406                	sd	ra,8(sp)
    8000629e:	e022                	sd	s0,0(sp)
    800062a0:	0800                	addi	s0,sp,16
	NODE *new_node;
	if (list == NULL){
    800062a2:	c929                	beqz	a0,800062f4 <ListAppend+0x5a>
	    printf("Error in procedure \"ListAppend\", null list acquired. \n");
        return -1;
	}		
	if (item == NULL){
    800062a4:	c1a5                	beqz	a1,80006304 <ListAppend+0x6a>
        printf("Error in procedure \"ListAppend\", null item acquired. \n");
        return -1;
	}

	if (list->count >= MAX_NODE) {
    800062a6:	67a5                	lui	a5,0x9
    800062a8:	97aa                	add	a5,a5,a0
    800062aa:	cb87a703          	lw	a4,-840(a5) # 8cb8 <_entry-0x7fff7348>
    800062ae:	5db00793          	li	a5,1499
    800062b2:	06e7c163          	blt	a5,a4,80006314 <ListAppend+0x7a>
			   "reached.\n");
		return -1;
	}

	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
    800062b6:	00171793          	slli	a5,a4,0x1
    800062ba:	97ba                	add	a5,a5,a4
    800062bc:	078e                	slli	a5,a5,0x3
    800062be:	97aa                	add	a5,a5,a0
	new_node->item = item;
    800062c0:	e38c                	sd	a1,0(a5)
	new_node->next = NULL;
    800062c2:	0007b423          	sd	zero,8(a5)

	/* If list empty set as head and tail */
	if (list->count == 0) {
    800062c6:	ef39                	bnez	a4,80006324 <ListAppend+0x8a>
		new_node->prev = NULL;
    800062c8:	00053823          	sd	zero,16(a0)

		list->head = new_node;
    800062cc:	6725                	lui	a4,0x9
    800062ce:	972a                	add	a4,a4,a0
    800062d0:	caf73023          	sd	a5,-864(a4) # 8ca0 <_entry-0x7fff7360>
        list->tail = new_node;
    800062d4:	6725                	lui	a4,0x9
    800062d6:	953a                	add	a0,a0,a4
    800062d8:	caf53423          	sd	a5,-856(a0)

		list->tail->next = new_node;
		list->tail = new_node;
    }

	list->count++;
    800062dc:	cb852703          	lw	a4,-840(a0)
    800062e0:	2705                	addiw	a4,a4,1 # 9001 <_entry-0x7fff6fff>
    800062e2:	cae52c23          	sw	a4,-840(a0)
	list->current = new_node;
    800062e6:	caf53823          	sd	a5,-848(a0)

	return 0;
    800062ea:	4501                	li	a0,0
}
    800062ec:	60a2                	ld	ra,8(sp)
    800062ee:	6402                	ld	s0,0(sp)
    800062f0:	0141                	addi	sp,sp,16
    800062f2:	8082                	ret
	    printf("Error in procedure \"ListAppend\", null list acquired. \n");
    800062f4:	00003517          	auipc	a0,0x3
    800062f8:	af450513          	addi	a0,a0,-1292 # 80008de8 <etext+0xde8>
    800062fc:	9c6fa0ef          	jal	800004c2 <printf>
        return -1;
    80006300:	557d                	li	a0,-1
    80006302:	b7ed                	j	800062ec <ListAppend+0x52>
        printf("Error in procedure \"ListAppend\", null item acquired. \n");
    80006304:	00003517          	auipc	a0,0x3
    80006308:	b1c50513          	addi	a0,a0,-1252 # 80008e20 <etext+0xe20>
    8000630c:	9b6fa0ef          	jal	800004c2 <printf>
        return -1;
    80006310:	557d                	li	a0,-1
    80006312:	bfe9                	j	800062ec <ListAppend+0x52>
		printf("Error in procedure \"ListAdd\", Max number of nodes "
    80006314:	00003517          	auipc	a0,0x3
    80006318:	a2450513          	addi	a0,a0,-1500 # 80008d38 <etext+0xd38>
    8000631c:	9a6fa0ef          	jal	800004c2 <printf>
		return -1;
    80006320:	557d                	li	a0,-1
    80006322:	b7e9                	j	800062ec <ListAppend+0x52>
		new_node->prev = list->tail;
    80006324:	66a5                	lui	a3,0x9
    80006326:	96aa                	add	a3,a3,a0
    80006328:	ca86b603          	ld	a2,-856(a3) # 8ca8 <_entry-0x7fff7358>
    8000632c:	00171693          	slli	a3,a4,0x1
    80006330:	9736                	add	a4,a4,a3
    80006332:	070e                	slli	a4,a4,0x3
    80006334:	972a                	add	a4,a4,a0
    80006336:	eb10                	sd	a2,16(a4)
		list->tail->next = new_node;
    80006338:	e61c                	sd	a5,8(a2)
		list->tail = new_node;
    8000633a:	bf69                	j	800062d4 <ListAppend+0x3a>

000000008000633c <ListPrepend>:

int ListPrepend(LIST* list, void* item){
    8000633c:	1141                	addi	sp,sp,-16
    8000633e:	e406                	sd	ra,8(sp)
    80006340:	e022                	sd	s0,0(sp)
    80006342:	0800                	addi	s0,sp,16
	NODE *new_node;
	if (list == NULL){
    80006344:	cd39                	beqz	a0,800063a2 <ListPrepend+0x66>
	    printf("Error in procedure \"ListPrepend\", null list acquired. "
			    "\n");
        return -1;
	}		
	if (item == NULL){
    80006346:	c5b5                	beqz	a1,800063b2 <ListPrepend+0x76>
	    printf("Error in procedure \"ListPrepend\", null item acquired. "
			    "\n");
        return -1;
	}

	if (list->count >= MAX_NODE) {
    80006348:	67a5                	lui	a5,0x9
    8000634a:	97aa                	add	a5,a5,a0
    8000634c:	cb87a703          	lw	a4,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80006350:	5db00793          	li	a5,1499
    80006354:	06e7c763          	blt	a5,a4,800063c2 <ListPrepend+0x86>
		printf("Error in procedure \"ListAdd\", Max number of nodes "
                "reached.\n");
		return -1;
	}

	list->current = list->head;
    80006358:	67a5                	lui	a5,0x9
    8000635a:	97aa                	add	a5,a5,a0
    8000635c:	ca07b683          	ld	a3,-864(a5) # 8ca0 <_entry-0x7fff7360>
    80006360:	cad7b823          	sd	a3,-848(a5)


	/* Allocate new node from the node pool in the list */
	new_node = &list->nodes[list->count];
    80006364:	00171793          	slli	a5,a4,0x1
    80006368:	97ba                	add	a5,a5,a4
    8000636a:	078e                	slli	a5,a5,0x3
    8000636c:	97aa                	add	a5,a5,a0
	new_node->item = item;
    8000636e:	e38c                	sd	a1,0(a5)

	/* If pointer is at tail or list is empty insert at tail */
	if (list->count == 0) {
    80006370:	e32d                	bnez	a4,800063d2 <ListPrepend+0x96>
		new_node->next = NULL;
    80006372:	00053423          	sd	zero,8(a0)
		new_node->prev = NULL;
    80006376:	00053823          	sd	zero,16(a0)

		list->head = new_node;
    8000637a:	6725                	lui	a4,0x9
    8000637c:	972a                	add	a4,a4,a0
    8000637e:	caf73023          	sd	a5,-864(a4) # 8ca0 <_entry-0x7fff7360>
		list->tail = new_node;
    80006382:	caf73423          	sd	a5,-856(a4)

		list->current->next->prev = new_node;
		list->current->next = new_node;
	}

	list->current = new_node;
    80006386:	6725                	lui	a4,0x9
    80006388:	953a                	add	a0,a0,a4
    8000638a:	caf53823          	sd	a5,-848(a0)

	list->count++;
    8000638e:	cb852783          	lw	a5,-840(a0)
    80006392:	2785                	addiw	a5,a5,1
    80006394:	caf52c23          	sw	a5,-840(a0)

	return 0;
    80006398:	4501                	li	a0,0
}
    8000639a:	60a2                	ld	ra,8(sp)
    8000639c:	6402                	ld	s0,0(sp)
    8000639e:	0141                	addi	sp,sp,16
    800063a0:	8082                	ret
	    printf("Error in procedure \"ListPrepend\", null list acquired. "
    800063a2:	00003517          	auipc	a0,0x3
    800063a6:	ab650513          	addi	a0,a0,-1354 # 80008e58 <etext+0xe58>
    800063aa:	918fa0ef          	jal	800004c2 <printf>
        return -1;
    800063ae:	557d                	li	a0,-1
    800063b0:	b7ed                	j	8000639a <ListPrepend+0x5e>
	    printf("Error in procedure \"ListPrepend\", null item acquired. "
    800063b2:	00003517          	auipc	a0,0x3
    800063b6:	ade50513          	addi	a0,a0,-1314 # 80008e90 <etext+0xe90>
    800063ba:	908fa0ef          	jal	800004c2 <printf>
        return -1;
    800063be:	557d                	li	a0,-1
    800063c0:	bfe9                	j	8000639a <ListPrepend+0x5e>
		printf("Error in procedure \"ListAdd\", Max number of nodes "
    800063c2:	00003517          	auipc	a0,0x3
    800063c6:	97650513          	addi	a0,a0,-1674 # 80008d38 <etext+0xd38>
    800063ca:	8f8fa0ef          	jal	800004c2 <printf>
		return -1;
    800063ce:	557d                	li	a0,-1
    800063d0:	b7e9                	j	8000639a <ListPrepend+0x5e>
	} else if (list->current == list->tail) {
    800063d2:	6625                	lui	a2,0x9
    800063d4:	962a                	add	a2,a2,a0
    800063d6:	ca863603          	ld	a2,-856(a2) # 8ca8 <_entry-0x7fff7358>
    800063da:	02c68163          	beq	a3,a2,800063fc <ListPrepend+0xc0>
		new_node->prev = list->current;
    800063de:	00171613          	slli	a2,a4,0x1
    800063e2:	9732                	add	a4,a4,a2
    800063e4:	070e                	slli	a4,a4,0x3
    800063e6:	972a                	add	a4,a4,a0
    800063e8:	eb14                	sd	a3,16(a4)
		new_node->next = list->current->next;
    800063ea:	6698                	ld	a4,8(a3)
    800063ec:	e798                	sd	a4,8(a5)
		list->current->next->prev = new_node;
    800063ee:	eb1c                	sd	a5,16(a4)
		list->current->next = new_node;
    800063f0:	6725                	lui	a4,0x9
    800063f2:	972a                	add	a4,a4,a0
    800063f4:	cb073703          	ld	a4,-848(a4) # 8cb0 <_entry-0x7fff7350>
    800063f8:	e71c                	sd	a5,8(a4)
    800063fa:	b771                	j	80006386 <ListPrepend+0x4a>
		new_node->next = NULL;
    800063fc:	0007b423          	sd	zero,8(a5)
		new_node->prev = list->current;
    80006400:	00171613          	slli	a2,a4,0x1
    80006404:	9732                	add	a4,a4,a2
    80006406:	070e                	slli	a4,a4,0x3
    80006408:	972a                	add	a4,a4,a0
    8000640a:	eb14                	sd	a3,16(a4)
		list->current->next = new_node;
    8000640c:	e69c                	sd	a5,8(a3)
		list->tail = new_node;
    8000640e:	6725                	lui	a4,0x9
    80006410:	972a                	add	a4,a4,a0
    80006412:	caf73423          	sd	a5,-856(a4) # 8ca8 <_entry-0x7fff7358>
    80006416:	bf85                	j	80006386 <ListPrepend+0x4a>

0000000080006418 <ListConcat>:


void ListConcat(LIST* list1, LIST* list2) {
    80006418:	1141                	addi	sp,sp,-16
    8000641a:	e406                	sd	ra,8(sp)
    8000641c:	e022                	sd	s0,0(sp)
    8000641e:	0800                	addi	s0,sp,16
	if (list1 == NULL || list2 == NULL) {
    80006420:	c929                	beqz	a0,80006472 <ListConcat+0x5a>
    80006422:	c9a1                	beqz	a1,80006472 <ListConcat+0x5a>
		printf("Error in procedure \"ListConcat\", null list acquired.\n");
		return;
	}

	if (list2->count == 0) {
    80006424:	67a5                	lui	a5,0x9
    80006426:	97ae                	add	a5,a5,a1
    80006428:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    8000642c:	cbb1                	beqz	a5,80006480 <ListConcat+0x68>
		printf("List2 is empty, nothing to concatenate.\n");
		return;
	}

	/* If list1 is empty, copy list2 to list1 */
	if (list1->count == 0) {
    8000642e:	67a5                	lui	a5,0x9
    80006430:	97aa                	add	a5,a5,a0
    80006432:	cb87a783          	lw	a5,-840(a5) # 8cb8 <_entry-0x7fff7348>
    80006436:	efa1                	bnez	a5,8000648e <ListConcat+0x76>
		list1->head = list2->head;
    80006438:	67a5                	lui	a5,0x9
    8000643a:	00f58733          	add	a4,a1,a5
    8000643e:	ca073683          	ld	a3,-864(a4)
    80006442:	97aa                	add	a5,a5,a0
    80006444:	cad7b023          	sd	a3,-864(a5) # 8ca0 <_entry-0x7fff7360>
		list1->tail = list2->tail;
    80006448:	ca873683          	ld	a3,-856(a4)
    8000644c:	cad7b423          	sd	a3,-856(a5)
		list1->count = list2->count;
    80006450:	cb872703          	lw	a4,-840(a4)
    80006454:	67a5                	lui	a5,0x9
    80006456:	953e                	add	a0,a0,a5
    80006458:	cae52c23          	sw	a4,-840(a0)
		list1->tail = list2->tail;
		list1->count += list2->count;
	}

	/* Reset list2 without freeing nodes or the list itself */
	list2->head = NULL;
    8000645c:	95be                	add	a1,a1,a5
    8000645e:	ca05b023          	sd	zero,-864(a1)
	list2->tail = NULL;
    80006462:	ca05b423          	sd	zero,-856(a1)
	list2->count = 0;
    80006466:	ca05ac23          	sw	zero,-840(a1)

}
    8000646a:	60a2                	ld	ra,8(sp)
    8000646c:	6402                	ld	s0,0(sp)
    8000646e:	0141                	addi	sp,sp,16
    80006470:	8082                	ret
		printf("Error in procedure \"ListConcat\", null list acquired.\n");
    80006472:	00003517          	auipc	a0,0x3
    80006476:	a5650513          	addi	a0,a0,-1450 # 80008ec8 <etext+0xec8>
    8000647a:	848fa0ef          	jal	800004c2 <printf>
		return;
    8000647e:	b7f5                	j	8000646a <ListConcat+0x52>
		printf("List2 is empty, nothing to concatenate.\n");
    80006480:	00003517          	auipc	a0,0x3
    80006484:	a8050513          	addi	a0,a0,-1408 # 80008f00 <etext+0xf00>
    80006488:	83afa0ef          	jal	800004c2 <printf>
		return;
    8000648c:	bff9                	j	8000646a <ListConcat+0x52>
		list1->tail->next = list2->head;
    8000648e:	67a5                	lui	a5,0x9
    80006490:	00f50733          	add	a4,a0,a5
    80006494:	ca873603          	ld	a2,-856(a4)
    80006498:	97ae                	add	a5,a5,a1
    8000649a:	ca07b683          	ld	a3,-864(a5) # 8ca0 <_entry-0x7fff7360>
    8000649e:	e614                	sd	a3,8(a2)
		list2->head->prev = list1->tail;
    800064a0:	ca873603          	ld	a2,-856(a4)
    800064a4:	ea90                	sd	a2,16(a3)
		list1->tail = list2->tail;
    800064a6:	ca87b683          	ld	a3,-856(a5)
    800064aa:	cad73423          	sd	a3,-856(a4)
		list1->count += list2->count;
    800064ae:	cb872683          	lw	a3,-840(a4)
    800064b2:	cb87a703          	lw	a4,-840(a5)
    800064b6:	9f35                	addw	a4,a4,a3
    800064b8:	bf71                	j	80006454 <ListConcat+0x3c>

00000000800064ba <acquire_lock>:
 * TO SLOVE CONCURRENCY ISSUES IN PRINTF */

#include "kernel/types.h"
static int lock = 0;

void acquire_lock() {
    800064ba:	1141                	addi	sp,sp,-16
    800064bc:	e422                	sd	s0,8(sp)
    800064be:	0800                	addi	s0,sp,16
    while (__sync_lock_test_and_set(&lock, 1)) {
    800064c0:	00006717          	auipc	a4,0x6
    800064c4:	c1470713          	addi	a4,a4,-1004 # 8000c0d4 <lock>
    800064c8:	4685                	li	a3,1
    800064ca:	87b6                	mv	a5,a3
    800064cc:	0cf727af          	amoswap.w.aq	a5,a5,(a4)
    800064d0:	2781                	sext.w	a5,a5
    800064d2:	ffe5                	bnez	a5,800064ca <acquire_lock+0x10>
        /* Busy-wait until the lock is released */
    }
}
    800064d4:	6422                	ld	s0,8(sp)
    800064d6:	0141                	addi	sp,sp,16
    800064d8:	8082                	ret

00000000800064da <release_lock>:

void release_lock() {
    800064da:	1141                	addi	sp,sp,-16
    800064dc:	e422                	sd	s0,8(sp)
    800064de:	0800                	addi	s0,sp,16
    __sync_lock_release(&lock);
    800064e0:	00006797          	auipc	a5,0x6
    800064e4:	bf478793          	addi	a5,a5,-1036 # 8000c0d4 <lock>
    800064e8:	0f50000f          	fence	iorw,ow
    800064ec:	0807a02f          	amoswap.w	zero,zero,(a5)
}
    800064f0:	6422                	ld	s0,8(sp)
    800064f2:	0141                	addi	sp,sp,16
    800064f4:	8082                	ret

00000000800064f6 <reset_lock>:

void reset_lock() {
    800064f6:	1141                	addi	sp,sp,-16
    800064f8:	e422                	sd	s0,8(sp)
    800064fa:	0800                	addi	s0,sp,16
    lock = 0;
    800064fc:	00006797          	auipc	a5,0x6
    80006500:	bc07ac23          	sw	zero,-1064(a5) # 8000c0d4 <lock>
}
    80006504:	6422                	ld	s0,8(sp)
    80006506:	0141                	addi	sp,sp,16
    80006508:	8082                	ret
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	slli	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	8282                	jr	t0

000000008000709c <userret>:
    8000709c:	12000073          	sfence.vma
    800070a0:	18051073          	csrw	satp,a0
    800070a4:	12000073          	sfence.vma
    800070a8:	02000537          	lui	a0,0x2000
    800070ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070ae:	0536                	slli	a0,a0,0xd
    800070b0:	02853083          	ld	ra,40(a0)
    800070b4:	03053103          	ld	sp,48(a0)
    800070b8:	03853183          	ld	gp,56(a0)
    800070bc:	04053203          	ld	tp,64(a0)
    800070c0:	04853283          	ld	t0,72(a0)
    800070c4:	05053303          	ld	t1,80(a0)
    800070c8:	05853383          	ld	t2,88(a0)
    800070cc:	7120                	ld	s0,96(a0)
    800070ce:	7524                	ld	s1,104(a0)
    800070d0:	7d2c                	ld	a1,120(a0)
    800070d2:	6150                	ld	a2,128(a0)
    800070d4:	6554                	ld	a3,136(a0)
    800070d6:	6958                	ld	a4,144(a0)
    800070d8:	6d5c                	ld	a5,152(a0)
    800070da:	0a053803          	ld	a6,160(a0)
    800070de:	0a853883          	ld	a7,168(a0)
    800070e2:	0b053903          	ld	s2,176(a0)
    800070e6:	0b853983          	ld	s3,184(a0)
    800070ea:	0c053a03          	ld	s4,192(a0)
    800070ee:	0c853a83          	ld	s5,200(a0)
    800070f2:	0d053b03          	ld	s6,208(a0)
    800070f6:	0d853b83          	ld	s7,216(a0)
    800070fa:	0e053c03          	ld	s8,224(a0)
    800070fe:	0e853c83          	ld	s9,232(a0)
    80007102:	0f053d03          	ld	s10,240(a0)
    80007106:	0f853d83          	ld	s11,248(a0)
    8000710a:	10053e03          	ld	t3,256(a0)
    8000710e:	10853e83          	ld	t4,264(a0)
    80007112:	11053f03          	ld	t5,272(a0)
    80007116:	11853f83          	ld	t6,280(a0)
    8000711a:	7928                	ld	a0,112(a0)
    8000711c:	10200073          	sret
	...
