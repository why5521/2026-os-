
obj/__user_exit.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	312000ef          	jal	ra,800332 <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <__panic>:
#include <stdio.h>
#include <ulib.h>
#include <error.h>

void
__panic(const char *file, int line, const char *fmt, ...) {
  800026:	7159                	addi	sp,sp,-112
  800028:	fc06                	sd	ra,56(sp)
  80002a:	f822                	sd	s0,48(sp)
  80002c:	0080                	addi	s0,sp,64
  80002e:	fca43c23          	sd	a0,-40(s0)
  800032:	fcc43423          	sd	a2,-56(s0)
  800036:	e414                	sd	a3,8(s0)
  800038:	e818                	sd	a4,16(s0)
  80003a:	ec1c                	sd	a5,24(s0)
  80003c:	03043023          	sd	a6,32(s0)
  800040:	03143423          	sd	a7,40(s0)
  800044:	87ae                	mv	a5,a1
  800046:	fcf42a23          	sw	a5,-44(s0)
    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
  80004a:	03040793          	addi	a5,s0,48
  80004e:	fcf43023          	sd	a5,-64(s0)
  800052:	fc043783          	ld	a5,-64(s0)
  800056:	fd878793          	addi	a5,a5,-40
  80005a:	fef43423          	sd	a5,-24(s0)
    cprintf("user panic at %s:%d:\n    ", file, line);
  80005e:	fd442783          	lw	a5,-44(s0)
  800062:	863e                	mv	a2,a5
  800064:	fd843583          	ld	a1,-40(s0)
  800068:	00001517          	auipc	a0,0x1
  80006c:	84050513          	addi	a0,a0,-1984 # 8008a8 <main+0x150>
  800070:	098000ef          	jal	ra,800108 <cprintf>
    vcprintf(fmt, ap);
  800074:	fe843783          	ld	a5,-24(s0)
  800078:	85be                	mv	a1,a5
  80007a:	fc843503          	ld	a0,-56(s0)
  80007e:	04e000ef          	jal	ra,8000cc <vcprintf>
    cprintf("\n");
  800082:	00001517          	auipc	a0,0x1
  800086:	84650513          	addi	a0,a0,-1978 # 8008c8 <main+0x170>
  80008a:	07e000ef          	jal	ra,800108 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  80008e:	5559                	li	a0,-10
  800090:	206000ef          	jal	ra,800296 <exit>

0000000000800094 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800094:	1101                	addi	sp,sp,-32
  800096:	ec06                	sd	ra,24(sp)
  800098:	e822                	sd	s0,16(sp)
  80009a:	1000                	addi	s0,sp,32
  80009c:	87aa                	mv	a5,a0
  80009e:	feb43023          	sd	a1,-32(s0)
  8000a2:	fef42623          	sw	a5,-20(s0)
    sys_putc(c);
  8000a6:	fec42783          	lw	a5,-20(s0)
  8000aa:	853e                	mv	a0,a5
  8000ac:	1c8000ef          	jal	ra,800274 <sys_putc>
    (*cnt) ++;
  8000b0:	fe043783          	ld	a5,-32(s0)
  8000b4:	439c                	lw	a5,0(a5)
  8000b6:	2785                	addiw	a5,a5,1
  8000b8:	0007871b          	sext.w	a4,a5
  8000bc:	fe043783          	ld	a5,-32(s0)
  8000c0:	c398                	sw	a4,0(a5)
}
  8000c2:	0001                	nop
  8000c4:	60e2                	ld	ra,24(sp)
  8000c6:	6442                	ld	s0,16(sp)
  8000c8:	6105                	addi	sp,sp,32
  8000ca:	8082                	ret

00000000008000cc <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int
vcprintf(const char *fmt, va_list ap) {
  8000cc:	7179                	addi	sp,sp,-48
  8000ce:	f406                	sd	ra,40(sp)
  8000d0:	f022                	sd	s0,32(sp)
  8000d2:	1800                	addi	s0,sp,48
  8000d4:	fca43c23          	sd	a0,-40(s0)
  8000d8:	fcb43823          	sd	a1,-48(s0)
    int cnt = 0;
  8000dc:	fe042623          	sw	zero,-20(s0)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000e0:	fec40793          	addi	a5,s0,-20
  8000e4:	fd043683          	ld	a3,-48(s0)
  8000e8:	fd843603          	ld	a2,-40(s0)
  8000ec:	85be                	mv	a1,a5
  8000ee:	00000517          	auipc	a0,0x0
  8000f2:	fa650513          	addi	a0,a0,-90 # 800094 <cputch>
  8000f6:	2c4000ef          	jal	ra,8003ba <vprintfmt>
    return cnt;
  8000fa:	fec42783          	lw	a5,-20(s0)
}
  8000fe:	853e                	mv	a0,a5
  800100:	70a2                	ld	ra,40(sp)
  800102:	7402                	ld	s0,32(sp)
  800104:	6145                	addi	sp,sp,48
  800106:	8082                	ret

0000000000800108 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  800108:	7159                	addi	sp,sp,-112
  80010a:	f406                	sd	ra,40(sp)
  80010c:	f022                	sd	s0,32(sp)
  80010e:	1800                	addi	s0,sp,48
  800110:	fca43c23          	sd	a0,-40(s0)
  800114:	e40c                	sd	a1,8(s0)
  800116:	e810                	sd	a2,16(s0)
  800118:	ec14                	sd	a3,24(s0)
  80011a:	f018                	sd	a4,32(s0)
  80011c:	f41c                	sd	a5,40(s0)
  80011e:	03043823          	sd	a6,48(s0)
  800122:	03143c23          	sd	a7,56(s0)
    va_list ap;

    va_start(ap, fmt);
  800126:	04040793          	addi	a5,s0,64
  80012a:	fcf43823          	sd	a5,-48(s0)
  80012e:	fd043783          	ld	a5,-48(s0)
  800132:	fc878793          	addi	a5,a5,-56
  800136:	fef43023          	sd	a5,-32(s0)
    int cnt = vcprintf(fmt, ap);
  80013a:	fe043783          	ld	a5,-32(s0)
  80013e:	85be                	mv	a1,a5
  800140:	fd843503          	ld	a0,-40(s0)
  800144:	f89ff0ef          	jal	ra,8000cc <vcprintf>
  800148:	87aa                	mv	a5,a0
  80014a:	fef42623          	sw	a5,-20(s0)
    va_end(ap);

    return cnt;
  80014e:	fec42783          	lw	a5,-20(s0)
}
  800152:	853e                	mv	a0,a5
  800154:	70a2                	ld	ra,40(sp)
  800156:	7402                	ld	s0,32(sp)
  800158:	6165                	addi	sp,sp,112
  80015a:	8082                	ret

000000000080015c <syscall>:
#include <syscall.h>

#define MAX_ARGS            5

static inline int
syscall(int64_t num, ...) {
  80015c:	7135                	addi	sp,sp,-160
  80015e:	eca2                	sd	s0,88(sp)
  800160:	1080                	addi	s0,sp,96
  800162:	faa43423          	sd	a0,-88(s0)
  800166:	e40c                	sd	a1,8(s0)
  800168:	e810                	sd	a2,16(s0)
  80016a:	ec14                	sd	a3,24(s0)
  80016c:	f018                	sd	a4,32(s0)
  80016e:	f41c                	sd	a5,40(s0)
  800170:	03043823          	sd	a6,48(s0)
  800174:	03143c23          	sd	a7,56(s0)
    va_list ap;
    va_start(ap, num);
  800178:	04040793          	addi	a5,s0,64
  80017c:	faf43023          	sd	a5,-96(s0)
  800180:	fa043783          	ld	a5,-96(s0)
  800184:	fc878793          	addi	a5,a5,-56
  800188:	fef43023          	sd	a5,-32(s0)
    uint64_t a[MAX_ARGS];
    int i, ret;
    for (i = 0; i < MAX_ARGS; i ++) {
  80018c:	fe042623          	sw	zero,-20(s0)
  800190:	a02d                	j	8001ba <syscall+0x5e>
        a[i] = va_arg(ap, uint64_t);
  800192:	fe043783          	ld	a5,-32(s0)
  800196:	00878713          	addi	a4,a5,8
  80019a:	fee43023          	sd	a4,-32(s0)
  80019e:	6398                	ld	a4,0(a5)
  8001a0:	fec42783          	lw	a5,-20(s0)
  8001a4:	078e                	slli	a5,a5,0x3
  8001a6:	ff040693          	addi	a3,s0,-16
  8001aa:	97b6                	add	a5,a5,a3
  8001ac:	fce7b423          	sd	a4,-56(a5)
    for (i = 0; i < MAX_ARGS; i ++) {
  8001b0:	fec42783          	lw	a5,-20(s0)
  8001b4:	2785                	addiw	a5,a5,1
  8001b6:	fef42623          	sw	a5,-20(s0)
  8001ba:	fec42783          	lw	a5,-20(s0)
  8001be:	0007871b          	sext.w	a4,a5
  8001c2:	4791                	li	a5,4
  8001c4:	fce7d7e3          	bge	a5,a4,800192 <syscall+0x36>
    }
    va_end(ap);

    asm volatile (
  8001c8:	fa843503          	ld	a0,-88(s0)
  8001cc:	fb843583          	ld	a1,-72(s0)
  8001d0:	fc043603          	ld	a2,-64(s0)
  8001d4:	fc843683          	ld	a3,-56(s0)
  8001d8:	fd043703          	ld	a4,-48(s0)
  8001dc:	fd843783          	ld	a5,-40(s0)
  8001e0:	00000073          	ecall
  8001e4:	faa43a23          	sd	a0,-76(s0)
        "ecall\n"
        "sd a0, %0"
        : "=m" (ret)
        : "m"(num), "m"(a[0]), "m"(a[1]), "m"(a[2]), "m"(a[3]), "m"(a[4])
        :"memory");
    return ret;
  8001e8:	fb442783          	lw	a5,-76(s0)
}
  8001ec:	853e                	mv	a0,a5
  8001ee:	6466                	ld	s0,88(sp)
  8001f0:	610d                	addi	sp,sp,160
  8001f2:	8082                	ret

00000000008001f4 <sys_exit>:

int
sys_exit(int64_t error_code) {
  8001f4:	1101                	addi	sp,sp,-32
  8001f6:	ec06                	sd	ra,24(sp)
  8001f8:	e822                	sd	s0,16(sp)
  8001fa:	1000                	addi	s0,sp,32
  8001fc:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_exit, error_code);
  800200:	fe843583          	ld	a1,-24(s0)
  800204:	4505                	li	a0,1
  800206:	f57ff0ef          	jal	ra,80015c <syscall>
  80020a:	87aa                	mv	a5,a0
}
  80020c:	853e                	mv	a0,a5
  80020e:	60e2                	ld	ra,24(sp)
  800210:	6442                	ld	s0,16(sp)
  800212:	6105                	addi	sp,sp,32
  800214:	8082                	ret

0000000000800216 <sys_fork>:

int
sys_fork(void) {
  800216:	1141                	addi	sp,sp,-16
  800218:	e406                	sd	ra,8(sp)
  80021a:	e022                	sd	s0,0(sp)
  80021c:	0800                	addi	s0,sp,16
    return syscall(SYS_fork);
  80021e:	4509                	li	a0,2
  800220:	f3dff0ef          	jal	ra,80015c <syscall>
  800224:	87aa                	mv	a5,a0
}
  800226:	853e                	mv	a0,a5
  800228:	60a2                	ld	ra,8(sp)
  80022a:	6402                	ld	s0,0(sp)
  80022c:	0141                	addi	sp,sp,16
  80022e:	8082                	ret

0000000000800230 <sys_wait>:

int
sys_wait(int64_t pid, int *store) {
  800230:	1101                	addi	sp,sp,-32
  800232:	ec06                	sd	ra,24(sp)
  800234:	e822                	sd	s0,16(sp)
  800236:	1000                	addi	s0,sp,32
  800238:	fea43423          	sd	a0,-24(s0)
  80023c:	feb43023          	sd	a1,-32(s0)
    return syscall(SYS_wait, pid, store);
  800240:	fe043603          	ld	a2,-32(s0)
  800244:	fe843583          	ld	a1,-24(s0)
  800248:	450d                	li	a0,3
  80024a:	f13ff0ef          	jal	ra,80015c <syscall>
  80024e:	87aa                	mv	a5,a0
}
  800250:	853e                	mv	a0,a5
  800252:	60e2                	ld	ra,24(sp)
  800254:	6442                	ld	s0,16(sp)
  800256:	6105                	addi	sp,sp,32
  800258:	8082                	ret

000000000080025a <sys_yield>:

int
sys_yield(void) {
  80025a:	1141                	addi	sp,sp,-16
  80025c:	e406                	sd	ra,8(sp)
  80025e:	e022                	sd	s0,0(sp)
  800260:	0800                	addi	s0,sp,16
    return syscall(SYS_yield);
  800262:	4529                	li	a0,10
  800264:	ef9ff0ef          	jal	ra,80015c <syscall>
  800268:	87aa                	mv	a5,a0
}
  80026a:	853e                	mv	a0,a5
  80026c:	60a2                	ld	ra,8(sp)
  80026e:	6402                	ld	s0,0(sp)
  800270:	0141                	addi	sp,sp,16
  800272:	8082                	ret

0000000000800274 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  800274:	1101                	addi	sp,sp,-32
  800276:	ec06                	sd	ra,24(sp)
  800278:	e822                	sd	s0,16(sp)
  80027a:	1000                	addi	s0,sp,32
  80027c:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  800280:	fe843583          	ld	a1,-24(s0)
  800284:	4579                	li	a0,30
  800286:	ed7ff0ef          	jal	ra,80015c <syscall>
  80028a:	87aa                	mv	a5,a0
}
  80028c:	853e                	mv	a0,a5
  80028e:	60e2                	ld	ra,24(sp)
  800290:	6442                	ld	s0,16(sp)
  800292:	6105                	addi	sp,sp,32
  800294:	8082                	ret

0000000000800296 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800296:	1101                	addi	sp,sp,-32
  800298:	ec06                	sd	ra,24(sp)
  80029a:	e822                	sd	s0,16(sp)
  80029c:	1000                	addi	s0,sp,32
  80029e:	87aa                	mv	a5,a0
  8002a0:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  8002a4:	fec42783          	lw	a5,-20(s0)
  8002a8:	853e                	mv	a0,a5
  8002aa:	f4bff0ef          	jal	ra,8001f4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8002ae:	00000517          	auipc	a0,0x0
  8002b2:	64250513          	addi	a0,a0,1602 # 8008f0 <main+0x198>
  8002b6:	e53ff0ef          	jal	ra,800108 <cprintf>
    while (1);
  8002ba:	a001                	j	8002ba <exit+0x24>

00000000008002bc <fork>:
}

int
fork(void) {
  8002bc:	1141                	addi	sp,sp,-16
  8002be:	e406                	sd	ra,8(sp)
  8002c0:	e022                	sd	s0,0(sp)
  8002c2:	0800                	addi	s0,sp,16
    return sys_fork();
  8002c4:	f53ff0ef          	jal	ra,800216 <sys_fork>
  8002c8:	87aa                	mv	a5,a0
}
  8002ca:	853e                	mv	a0,a5
  8002cc:	60a2                	ld	ra,8(sp)
  8002ce:	6402                	ld	s0,0(sp)
  8002d0:	0141                	addi	sp,sp,16
  8002d2:	8082                	ret

00000000008002d4 <wait>:

int
wait(void) {
  8002d4:	1141                	addi	sp,sp,-16
  8002d6:	e406                	sd	ra,8(sp)
  8002d8:	e022                	sd	s0,0(sp)
  8002da:	0800                	addi	s0,sp,16
    return sys_wait(0, NULL);
  8002dc:	4581                	li	a1,0
  8002de:	4501                	li	a0,0
  8002e0:	f51ff0ef          	jal	ra,800230 <sys_wait>
  8002e4:	87aa                	mv	a5,a0
}
  8002e6:	853e                	mv	a0,a5
  8002e8:	60a2                	ld	ra,8(sp)
  8002ea:	6402                	ld	s0,0(sp)
  8002ec:	0141                	addi	sp,sp,16
  8002ee:	8082                	ret

00000000008002f0 <waitpid>:

int
waitpid(int pid, int *store) {
  8002f0:	1101                	addi	sp,sp,-32
  8002f2:	ec06                	sd	ra,24(sp)
  8002f4:	e822                	sd	s0,16(sp)
  8002f6:	1000                	addi	s0,sp,32
  8002f8:	87aa                	mv	a5,a0
  8002fa:	feb43023          	sd	a1,-32(s0)
  8002fe:	fef42623          	sw	a5,-20(s0)
    return sys_wait(pid, store);
  800302:	fec42783          	lw	a5,-20(s0)
  800306:	fe043583          	ld	a1,-32(s0)
  80030a:	853e                	mv	a0,a5
  80030c:	f25ff0ef          	jal	ra,800230 <sys_wait>
  800310:	87aa                	mv	a5,a0
}
  800312:	853e                	mv	a0,a5
  800314:	60e2                	ld	ra,24(sp)
  800316:	6442                	ld	s0,16(sp)
  800318:	6105                	addi	sp,sp,32
  80031a:	8082                	ret

000000000080031c <yield>:

void
yield(void) {
  80031c:	1141                	addi	sp,sp,-16
  80031e:	e406                	sd	ra,8(sp)
  800320:	e022                	sd	s0,0(sp)
  800322:	0800                	addi	s0,sp,16
    sys_yield();
  800324:	f37ff0ef          	jal	ra,80025a <sys_yield>
}
  800328:	0001                	nop
  80032a:	60a2                	ld	ra,8(sp)
  80032c:	6402                	ld	s0,0(sp)
  80032e:	0141                	addi	sp,sp,16
  800330:	8082                	ret

0000000000800332 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800332:	1101                	addi	sp,sp,-32
  800334:	ec06                	sd	ra,24(sp)
  800336:	e822                	sd	s0,16(sp)
  800338:	1000                	addi	s0,sp,32
    int ret = main();
  80033a:	41e000ef          	jal	ra,800758 <main>
  80033e:	87aa                	mv	a5,a0
  800340:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  800344:	fec42783          	lw	a5,-20(s0)
  800348:	853e                	mv	a0,a5
  80034a:	f4dff0ef          	jal	ra,800296 <exit>

000000000080034e <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  80034e:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800352:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800354:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800358:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80035a:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  80035e:	f022                	sd	s0,32(sp)
  800360:	ec26                	sd	s1,24(sp)
  800362:	e84a                	sd	s2,16(sp)
  800364:	f406                	sd	ra,40(sp)
  800366:	e44e                	sd	s3,8(sp)
  800368:	84aa                	mv	s1,a0
  80036a:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80036c:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800370:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800372:	03067e63          	bgeu	a2,a6,8003ae <printnum+0x60>
  800376:	89be                	mv	s3,a5
        while (-- width > 0)
  800378:	00805763          	blez	s0,800386 <printnum+0x38>
  80037c:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80037e:	85ca                	mv	a1,s2
  800380:	854e                	mv	a0,s3
  800382:	9482                	jalr	s1
        while (-- width > 0)
  800384:	fc65                	bnez	s0,80037c <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800386:	1a02                	slli	s4,s4,0x20
  800388:	00000797          	auipc	a5,0x0
  80038c:	58078793          	addi	a5,a5,1408 # 800908 <main+0x1b0>
  800390:	020a5a13          	srli	s4,s4,0x20
  800394:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800396:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800398:	000a4503          	lbu	a0,0(s4)
}
  80039c:	70a2                	ld	ra,40(sp)
  80039e:	69a2                	ld	s3,8(sp)
  8003a0:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8003a2:	85ca                	mv	a1,s2
  8003a4:	87a6                	mv	a5,s1
}
  8003a6:	6942                	ld	s2,16(sp)
  8003a8:	64e2                	ld	s1,24(sp)
  8003aa:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8003ac:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8003ae:	03065633          	divu	a2,a2,a6
  8003b2:	8722                	mv	a4,s0
  8003b4:	f9bff0ef          	jal	ra,80034e <printnum>
  8003b8:	b7f9                	j	800386 <printnum+0x38>

00000000008003ba <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8003ba:	7119                	addi	sp,sp,-128
  8003bc:	f4a6                	sd	s1,104(sp)
  8003be:	f0ca                	sd	s2,96(sp)
  8003c0:	ecce                	sd	s3,88(sp)
  8003c2:	e8d2                	sd	s4,80(sp)
  8003c4:	e4d6                	sd	s5,72(sp)
  8003c6:	e0da                	sd	s6,64(sp)
  8003c8:	fc5e                	sd	s7,56(sp)
  8003ca:	f06a                	sd	s10,32(sp)
  8003cc:	fc86                	sd	ra,120(sp)
  8003ce:	f8a2                	sd	s0,112(sp)
  8003d0:	f862                	sd	s8,48(sp)
  8003d2:	f466                	sd	s9,40(sp)
  8003d4:	ec6e                	sd	s11,24(sp)
  8003d6:	892a                	mv	s2,a0
  8003d8:	84ae                	mv	s1,a1
  8003da:	8d32                	mv	s10,a2
  8003dc:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003de:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  8003e2:	5b7d                	li	s6,-1
  8003e4:	00000a97          	auipc	s5,0x0
  8003e8:	558a8a93          	addi	s5,s5,1368 # 80093c <main+0x1e4>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003ec:	00000b97          	auipc	s7,0x0
  8003f0:	76cb8b93          	addi	s7,s7,1900 # 800b58 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003f4:	000d4503          	lbu	a0,0(s10)
  8003f8:	001d0413          	addi	s0,s10,1
  8003fc:	01350a63          	beq	a0,s3,800410 <vprintfmt+0x56>
            if (ch == '\0') {
  800400:	c121                	beqz	a0,800440 <vprintfmt+0x86>
            putch(ch, putdat);
  800402:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800404:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800406:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800408:	fff44503          	lbu	a0,-1(s0)
  80040c:	ff351ae3          	bne	a0,s3,800400 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  800410:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800414:	02000793          	li	a5,32
        lflag = altflag = 0;
  800418:	4c81                	li	s9,0
  80041a:	4881                	li	a7,0
        width = precision = -1;
  80041c:	5c7d                	li	s8,-1
  80041e:	5dfd                	li	s11,-1
  800420:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800424:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800426:	fdd6059b          	addiw	a1,a2,-35
  80042a:	0ff5f593          	zext.b	a1,a1
  80042e:	00140d13          	addi	s10,s0,1
  800432:	04b56263          	bltu	a0,a1,800476 <vprintfmt+0xbc>
  800436:	058a                	slli	a1,a1,0x2
  800438:	95d6                	add	a1,a1,s5
  80043a:	4194                	lw	a3,0(a1)
  80043c:	96d6                	add	a3,a3,s5
  80043e:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800440:	70e6                	ld	ra,120(sp)
  800442:	7446                	ld	s0,112(sp)
  800444:	74a6                	ld	s1,104(sp)
  800446:	7906                	ld	s2,96(sp)
  800448:	69e6                	ld	s3,88(sp)
  80044a:	6a46                	ld	s4,80(sp)
  80044c:	6aa6                	ld	s5,72(sp)
  80044e:	6b06                	ld	s6,64(sp)
  800450:	7be2                	ld	s7,56(sp)
  800452:	7c42                	ld	s8,48(sp)
  800454:	7ca2                	ld	s9,40(sp)
  800456:	7d02                	ld	s10,32(sp)
  800458:	6de2                	ld	s11,24(sp)
  80045a:	6109                	addi	sp,sp,128
  80045c:	8082                	ret
            padc = '0';
  80045e:	87b2                	mv	a5,a2
            goto reswitch;
  800460:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800464:	846a                	mv	s0,s10
  800466:	00140d13          	addi	s10,s0,1
  80046a:	fdd6059b          	addiw	a1,a2,-35
  80046e:	0ff5f593          	zext.b	a1,a1
  800472:	fcb572e3          	bgeu	a0,a1,800436 <vprintfmt+0x7c>
            putch('%', putdat);
  800476:	85a6                	mv	a1,s1
  800478:	02500513          	li	a0,37
  80047c:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80047e:	fff44783          	lbu	a5,-1(s0)
  800482:	8d22                	mv	s10,s0
  800484:	f73788e3          	beq	a5,s3,8003f4 <vprintfmt+0x3a>
  800488:	ffed4783          	lbu	a5,-2(s10)
  80048c:	1d7d                	addi	s10,s10,-1
  80048e:	ff379de3          	bne	a5,s3,800488 <vprintfmt+0xce>
  800492:	b78d                	j	8003f4 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800494:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  800498:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80049c:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  80049e:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8004a2:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8004a6:	02d86463          	bltu	a6,a3,8004ce <vprintfmt+0x114>
                ch = *fmt;
  8004aa:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  8004ae:	002c169b          	slliw	a3,s8,0x2
  8004b2:	0186873b          	addw	a4,a3,s8
  8004b6:	0017171b          	slliw	a4,a4,0x1
  8004ba:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8004bc:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8004c0:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8004c2:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8004c6:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8004ca:	fed870e3          	bgeu	a6,a3,8004aa <vprintfmt+0xf0>
            if (width < 0)
  8004ce:	f40ddce3          	bgez	s11,800426 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8004d2:	8de2                	mv	s11,s8
  8004d4:	5c7d                	li	s8,-1
  8004d6:	bf81                	j	800426 <vprintfmt+0x6c>
            if (width < 0)
  8004d8:	fffdc693          	not	a3,s11
  8004dc:	96fd                	srai	a3,a3,0x3f
  8004de:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  8004e2:	00144603          	lbu	a2,1(s0)
  8004e6:	2d81                	sext.w	s11,s11
  8004e8:	846a                	mv	s0,s10
            goto reswitch;
  8004ea:	bf35                	j	800426 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  8004ec:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8004f0:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  8004f4:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  8004f6:	846a                	mv	s0,s10
            goto process_precision;
  8004f8:	bfd9                	j	8004ce <vprintfmt+0x114>
    if (lflag >= 2) {
  8004fa:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8004fc:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800500:	01174463          	blt	a4,a7,800508 <vprintfmt+0x14e>
    else if (lflag) {
  800504:	1a088e63          	beqz	a7,8006c0 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  800508:	000a3603          	ld	a2,0(s4)
  80050c:	46c1                	li	a3,16
  80050e:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  800510:	2781                	sext.w	a5,a5
  800512:	876e                	mv	a4,s11
  800514:	85a6                	mv	a1,s1
  800516:	854a                	mv	a0,s2
  800518:	e37ff0ef          	jal	ra,80034e <printnum>
            break;
  80051c:	bde1                	j	8003f4 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  80051e:	000a2503          	lw	a0,0(s4)
  800522:	85a6                	mv	a1,s1
  800524:	0a21                	addi	s4,s4,8
  800526:	9902                	jalr	s2
            break;
  800528:	b5f1                	j	8003f4 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80052a:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80052c:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800530:	01174463          	blt	a4,a7,800538 <vprintfmt+0x17e>
    else if (lflag) {
  800534:	18088163          	beqz	a7,8006b6 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800538:	000a3603          	ld	a2,0(s4)
  80053c:	46a9                	li	a3,10
  80053e:	8a2e                	mv	s4,a1
  800540:	bfc1                	j	800510 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800542:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800546:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800548:	846a                	mv	s0,s10
            goto reswitch;
  80054a:	bdf1                	j	800426 <vprintfmt+0x6c>
            putch(ch, putdat);
  80054c:	85a6                	mv	a1,s1
  80054e:	02500513          	li	a0,37
  800552:	9902                	jalr	s2
            break;
  800554:	b545                	j	8003f4 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800556:	00144603          	lbu	a2,1(s0)
            lflag ++;
  80055a:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  80055c:	846a                	mv	s0,s10
            goto reswitch;
  80055e:	b5e1                	j	800426 <vprintfmt+0x6c>
    if (lflag >= 2) {
  800560:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800562:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800566:	01174463          	blt	a4,a7,80056e <vprintfmt+0x1b4>
    else if (lflag) {
  80056a:	14088163          	beqz	a7,8006ac <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  80056e:	000a3603          	ld	a2,0(s4)
  800572:	46a1                	li	a3,8
  800574:	8a2e                	mv	s4,a1
  800576:	bf69                	j	800510 <vprintfmt+0x156>
            putch('0', putdat);
  800578:	03000513          	li	a0,48
  80057c:	85a6                	mv	a1,s1
  80057e:	e03e                	sd	a5,0(sp)
  800580:	9902                	jalr	s2
            putch('x', putdat);
  800582:	85a6                	mv	a1,s1
  800584:	07800513          	li	a0,120
  800588:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80058a:	0a21                	addi	s4,s4,8
            goto number;
  80058c:	6782                	ld	a5,0(sp)
  80058e:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800590:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800594:	bfb5                	j	800510 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800596:	000a3403          	ld	s0,0(s4)
  80059a:	008a0713          	addi	a4,s4,8
  80059e:	e03a                	sd	a4,0(sp)
  8005a0:	14040263          	beqz	s0,8006e4 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  8005a4:	0fb05763          	blez	s11,800692 <vprintfmt+0x2d8>
  8005a8:	02d00693          	li	a3,45
  8005ac:	0cd79163          	bne	a5,a3,80066e <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005b0:	00044783          	lbu	a5,0(s0)
  8005b4:	0007851b          	sext.w	a0,a5
  8005b8:	cf85                	beqz	a5,8005f0 <vprintfmt+0x236>
  8005ba:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8005be:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005c2:	000c4563          	bltz	s8,8005cc <vprintfmt+0x212>
  8005c6:	3c7d                	addiw	s8,s8,-1
  8005c8:	036c0263          	beq	s8,s6,8005ec <vprintfmt+0x232>
                    putch('?', putdat);
  8005cc:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8005ce:	0e0c8e63          	beqz	s9,8006ca <vprintfmt+0x310>
  8005d2:	3781                	addiw	a5,a5,-32
  8005d4:	0ef47b63          	bgeu	s0,a5,8006ca <vprintfmt+0x310>
                    putch('?', putdat);
  8005d8:	03f00513          	li	a0,63
  8005dc:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005de:	000a4783          	lbu	a5,0(s4)
  8005e2:	3dfd                	addiw	s11,s11,-1
  8005e4:	0a05                	addi	s4,s4,1
  8005e6:	0007851b          	sext.w	a0,a5
  8005ea:	ffe1                	bnez	a5,8005c2 <vprintfmt+0x208>
            for (; width > 0; width --) {
  8005ec:	01b05963          	blez	s11,8005fe <vprintfmt+0x244>
  8005f0:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  8005f2:	85a6                	mv	a1,s1
  8005f4:	02000513          	li	a0,32
  8005f8:	9902                	jalr	s2
            for (; width > 0; width --) {
  8005fa:	fe0d9be3          	bnez	s11,8005f0 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  8005fe:	6a02                	ld	s4,0(sp)
  800600:	bbd5                	j	8003f4 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800602:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800604:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  800608:	01174463          	blt	a4,a7,800610 <vprintfmt+0x256>
    else if (lflag) {
  80060c:	08088d63          	beqz	a7,8006a6 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  800610:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800614:	0a044d63          	bltz	s0,8006ce <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800618:	8622                	mv	a2,s0
  80061a:	8a66                	mv	s4,s9
  80061c:	46a9                	li	a3,10
  80061e:	bdcd                	j	800510 <vprintfmt+0x156>
            err = va_arg(ap, int);
  800620:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800624:	4761                	li	a4,24
            err = va_arg(ap, int);
  800626:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800628:	41f7d69b          	sraiw	a3,a5,0x1f
  80062c:	8fb5                	xor	a5,a5,a3
  80062e:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800632:	02d74163          	blt	a4,a3,800654 <vprintfmt+0x29a>
  800636:	00369793          	slli	a5,a3,0x3
  80063a:	97de                	add	a5,a5,s7
  80063c:	639c                	ld	a5,0(a5)
  80063e:	cb99                	beqz	a5,800654 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  800640:	86be                	mv	a3,a5
  800642:	00000617          	auipc	a2,0x0
  800646:	2f660613          	addi	a2,a2,758 # 800938 <main+0x1e0>
  80064a:	85a6                	mv	a1,s1
  80064c:	854a                	mv	a0,s2
  80064e:	0ce000ef          	jal	ra,80071c <printfmt>
  800652:	b34d                	j	8003f4 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800654:	00000617          	auipc	a2,0x0
  800658:	2d460613          	addi	a2,a2,724 # 800928 <main+0x1d0>
  80065c:	85a6                	mv	a1,s1
  80065e:	854a                	mv	a0,s2
  800660:	0bc000ef          	jal	ra,80071c <printfmt>
  800664:	bb41                	j	8003f4 <vprintfmt+0x3a>
                p = "(null)";
  800666:	00000417          	auipc	s0,0x0
  80066a:	2ba40413          	addi	s0,s0,698 # 800920 <main+0x1c8>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80066e:	85e2                	mv	a1,s8
  800670:	8522                	mv	a0,s0
  800672:	e43e                	sd	a5,8(sp)
  800674:	0c8000ef          	jal	ra,80073c <strnlen>
  800678:	40ad8dbb          	subw	s11,s11,a0
  80067c:	01b05b63          	blez	s11,800692 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  800680:	67a2                	ld	a5,8(sp)
  800682:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  800686:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  800688:	85a6                	mv	a1,s1
  80068a:	8552                	mv	a0,s4
  80068c:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80068e:	fe0d9ce3          	bnez	s11,800686 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800692:	00044783          	lbu	a5,0(s0)
  800696:	00140a13          	addi	s4,s0,1
  80069a:	0007851b          	sext.w	a0,a5
  80069e:	d3a5                	beqz	a5,8005fe <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8006a0:	05e00413          	li	s0,94
  8006a4:	bf39                	j	8005c2 <vprintfmt+0x208>
        return va_arg(*ap, int);
  8006a6:	000a2403          	lw	s0,0(s4)
  8006aa:	b7ad                	j	800614 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  8006ac:	000a6603          	lwu	a2,0(s4)
  8006b0:	46a1                	li	a3,8
  8006b2:	8a2e                	mv	s4,a1
  8006b4:	bdb1                	j	800510 <vprintfmt+0x156>
  8006b6:	000a6603          	lwu	a2,0(s4)
  8006ba:	46a9                	li	a3,10
  8006bc:	8a2e                	mv	s4,a1
  8006be:	bd89                	j	800510 <vprintfmt+0x156>
  8006c0:	000a6603          	lwu	a2,0(s4)
  8006c4:	46c1                	li	a3,16
  8006c6:	8a2e                	mv	s4,a1
  8006c8:	b5a1                	j	800510 <vprintfmt+0x156>
                    putch(ch, putdat);
  8006ca:	9902                	jalr	s2
  8006cc:	bf09                	j	8005de <vprintfmt+0x224>
                putch('-', putdat);
  8006ce:	85a6                	mv	a1,s1
  8006d0:	02d00513          	li	a0,45
  8006d4:	e03e                	sd	a5,0(sp)
  8006d6:	9902                	jalr	s2
                num = -(long long)num;
  8006d8:	6782                	ld	a5,0(sp)
  8006da:	8a66                	mv	s4,s9
  8006dc:	40800633          	neg	a2,s0
  8006e0:	46a9                	li	a3,10
  8006e2:	b53d                	j	800510 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  8006e4:	03b05163          	blez	s11,800706 <vprintfmt+0x34c>
  8006e8:	02d00693          	li	a3,45
  8006ec:	f6d79de3          	bne	a5,a3,800666 <vprintfmt+0x2ac>
                p = "(null)";
  8006f0:	00000417          	auipc	s0,0x0
  8006f4:	23040413          	addi	s0,s0,560 # 800920 <main+0x1c8>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8006f8:	02800793          	li	a5,40
  8006fc:	02800513          	li	a0,40
  800700:	00140a13          	addi	s4,s0,1
  800704:	bd6d                	j	8005be <vprintfmt+0x204>
  800706:	00000a17          	auipc	s4,0x0
  80070a:	21ba0a13          	addi	s4,s4,539 # 800921 <main+0x1c9>
  80070e:	02800513          	li	a0,40
  800712:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800716:	05e00413          	li	s0,94
  80071a:	b565                	j	8005c2 <vprintfmt+0x208>

000000000080071c <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80071c:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80071e:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800722:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800724:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800726:	ec06                	sd	ra,24(sp)
  800728:	f83a                	sd	a4,48(sp)
  80072a:	fc3e                	sd	a5,56(sp)
  80072c:	e0c2                	sd	a6,64(sp)
  80072e:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800730:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800732:	c89ff0ef          	jal	ra,8003ba <vprintfmt>
}
  800736:	60e2                	ld	ra,24(sp)
  800738:	6161                	addi	sp,sp,80
  80073a:	8082                	ret

000000000080073c <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80073c:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80073e:	e589                	bnez	a1,800748 <strnlen+0xc>
  800740:	a811                	j	800754 <strnlen+0x18>
        cnt ++;
  800742:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800744:	00f58863          	beq	a1,a5,800754 <strnlen+0x18>
  800748:	00f50733          	add	a4,a0,a5
  80074c:	00074703          	lbu	a4,0(a4)
  800750:	fb6d                	bnez	a4,800742 <strnlen+0x6>
  800752:	85be                	mv	a1,a5
    }
    return cnt;
}
  800754:	852e                	mv	a0,a1
  800756:	8082                	ret

0000000000800758 <main>:
#include <ulib.h>

int magic = -0x10384;

int
main(void) {
  800758:	1101                	addi	sp,sp,-32
  80075a:	ec06                	sd	ra,24(sp)
  80075c:	e822                	sd	s0,16(sp)
  80075e:	1000                	addi	s0,sp,32
    int pid, code;
    cprintf("I am the parent. Forking the child...\n");
  800760:	00000517          	auipc	a0,0x0
  800764:	4c050513          	addi	a0,a0,1216 # 800c20 <error_string+0xc8>
  800768:	9a1ff0ef          	jal	ra,800108 <cprintf>
    if ((pid = fork()) == 0) {
  80076c:	b51ff0ef          	jal	ra,8002bc <fork>
  800770:	87aa                	mv	a5,a0
  800772:	fef42623          	sw	a5,-20(s0)
  800776:	fec42783          	lw	a5,-20(s0)
  80077a:	2781                	sext.w	a5,a5
  80077c:	ef8d                	bnez	a5,8007b6 <main+0x5e>
        cprintf("I am the child.\n");
  80077e:	00000517          	auipc	a0,0x0
  800782:	4ca50513          	addi	a0,a0,1226 # 800c48 <error_string+0xf0>
  800786:	983ff0ef          	jal	ra,800108 <cprintf>
        yield();
  80078a:	b93ff0ef          	jal	ra,80031c <yield>
        yield();
  80078e:	b8fff0ef          	jal	ra,80031c <yield>
        yield();
  800792:	b8bff0ef          	jal	ra,80031c <yield>
        yield();
  800796:	b87ff0ef          	jal	ra,80031c <yield>
        yield();
  80079a:	b83ff0ef          	jal	ra,80031c <yield>
        yield();
  80079e:	b7fff0ef          	jal	ra,80031c <yield>
        yield();
  8007a2:	b7bff0ef          	jal	ra,80031c <yield>
        exit(magic);
  8007a6:	00001797          	auipc	a5,0x1
  8007aa:	85a78793          	addi	a5,a5,-1958 # 801000 <magic>
  8007ae:	439c                	lw	a5,0(a5)
  8007b0:	853e                	mv	a0,a5
  8007b2:	ae5ff0ef          	jal	ra,800296 <exit>
    }
    else {
        cprintf("I am parent, fork a child pid %d\n",pid);
  8007b6:	fec42783          	lw	a5,-20(s0)
  8007ba:	85be                	mv	a1,a5
  8007bc:	00000517          	auipc	a0,0x0
  8007c0:	4a450513          	addi	a0,a0,1188 # 800c60 <error_string+0x108>
  8007c4:	945ff0ef          	jal	ra,800108 <cprintf>
    }
    assert(pid > 0);
  8007c8:	fec42783          	lw	a5,-20(s0)
  8007cc:	2781                	sext.w	a5,a5
  8007ce:	02f04163          	bgtz	a5,8007f0 <main+0x98>
  8007d2:	00000697          	auipc	a3,0x0
  8007d6:	4b668693          	addi	a3,a3,1206 # 800c88 <error_string+0x130>
  8007da:	00000617          	auipc	a2,0x0
  8007de:	4b660613          	addi	a2,a2,1206 # 800c90 <error_string+0x138>
  8007e2:	45e1                	li	a1,24
  8007e4:	00000517          	auipc	a0,0x0
  8007e8:	4c450513          	addi	a0,a0,1220 # 800ca8 <error_string+0x150>
  8007ec:	83bff0ef          	jal	ra,800026 <__panic>
    cprintf("I am the parent, waiting now..\n");
  8007f0:	00000517          	auipc	a0,0x0
  8007f4:	4c850513          	addi	a0,a0,1224 # 800cb8 <error_string+0x160>
  8007f8:	911ff0ef          	jal	ra,800108 <cprintf>

    assert(waitpid(pid, &code) == 0 && code == magic);
  8007fc:	fe840713          	addi	a4,s0,-24
  800800:	fec42783          	lw	a5,-20(s0)
  800804:	85ba                	mv	a1,a4
  800806:	853e                	mv	a0,a5
  800808:	ae9ff0ef          	jal	ra,8002f0 <waitpid>
  80080c:	87aa                	mv	a5,a0
  80080e:	eb91                	bnez	a5,800822 <main+0xca>
  800810:	fe842703          	lw	a4,-24(s0)
  800814:	00000797          	auipc	a5,0x0
  800818:	7ec78793          	addi	a5,a5,2028 # 801000 <magic>
  80081c:	439c                	lw	a5,0(a5)
  80081e:	02f70163          	beq	a4,a5,800840 <main+0xe8>
  800822:	00000697          	auipc	a3,0x0
  800826:	4b668693          	addi	a3,a3,1206 # 800cd8 <error_string+0x180>
  80082a:	00000617          	auipc	a2,0x0
  80082e:	46660613          	addi	a2,a2,1126 # 800c90 <error_string+0x138>
  800832:	45ed                	li	a1,27
  800834:	00000517          	auipc	a0,0x0
  800838:	47450513          	addi	a0,a0,1140 # 800ca8 <error_string+0x150>
  80083c:	feaff0ef          	jal	ra,800026 <__panic>
    assert(waitpid(pid, &code) != 0 && wait() != 0);
  800840:	fe840713          	addi	a4,s0,-24
  800844:	fec42783          	lw	a5,-20(s0)
  800848:	85ba                	mv	a1,a4
  80084a:	853e                	mv	a0,a5
  80084c:	aa5ff0ef          	jal	ra,8002f0 <waitpid>
  800850:	87aa                	mv	a5,a0
  800852:	c789                	beqz	a5,80085c <main+0x104>
  800854:	a81ff0ef          	jal	ra,8002d4 <wait>
  800858:	87aa                	mv	a5,a0
  80085a:	e385                	bnez	a5,80087a <main+0x122>
  80085c:	00000697          	auipc	a3,0x0
  800860:	4ac68693          	addi	a3,a3,1196 # 800d08 <error_string+0x1b0>
  800864:	00000617          	auipc	a2,0x0
  800868:	42c60613          	addi	a2,a2,1068 # 800c90 <error_string+0x138>
  80086c:	45f1                	li	a1,28
  80086e:	00000517          	auipc	a0,0x0
  800872:	43a50513          	addi	a0,a0,1082 # 800ca8 <error_string+0x150>
  800876:	fb0ff0ef          	jal	ra,800026 <__panic>
    cprintf("waitpid %d ok.\n", pid);
  80087a:	fec42783          	lw	a5,-20(s0)
  80087e:	85be                	mv	a1,a5
  800880:	00000517          	auipc	a0,0x0
  800884:	4b050513          	addi	a0,a0,1200 # 800d30 <error_string+0x1d8>
  800888:	881ff0ef          	jal	ra,800108 <cprintf>

    cprintf("exit pass.\n");
  80088c:	00000517          	auipc	a0,0x0
  800890:	4b450513          	addi	a0,a0,1204 # 800d40 <error_string+0x1e8>
  800894:	875ff0ef          	jal	ra,800108 <cprintf>
    return 0;
  800898:	4781                	li	a5,0
}
  80089a:	853e                	mv	a0,a5
  80089c:	60e2                	ld	ra,24(sp)
  80089e:	6442                	ld	s0,16(sp)
  8008a0:	6105                	addi	sp,sp,32
  8008a2:	8082                	ret
