
obj/__user_badarg.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	2f6000ef          	jal	ra,800316 <umain>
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
  80006c:	80850513          	addi	a0,a0,-2040 # 800870 <main+0x134>
  800070:	098000ef          	jal	ra,800108 <cprintf>
    vcprintf(fmt, ap);
  800074:	fe843783          	ld	a5,-24(s0)
  800078:	85be                	mv	a1,a5
  80007a:	fc843503          	ld	a0,-56(s0)
  80007e:	04e000ef          	jal	ra,8000cc <vcprintf>
    cprintf("\n");
  800082:	00001517          	auipc	a0,0x1
  800086:	80e50513          	addi	a0,a0,-2034 # 800890 <main+0x154>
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
  8000f6:	2a8000ef          	jal	ra,80039e <vprintfmt>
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
  8002b2:	60a50513          	addi	a0,a0,1546 # 8008b8 <main+0x17c>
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

00000000008002d4 <waitpid>:
wait(void) {
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
  8002d4:	1101                	addi	sp,sp,-32
  8002d6:	ec06                	sd	ra,24(sp)
  8002d8:	e822                	sd	s0,16(sp)
  8002da:	1000                	addi	s0,sp,32
  8002dc:	87aa                	mv	a5,a0
  8002de:	feb43023          	sd	a1,-32(s0)
  8002e2:	fef42623          	sw	a5,-20(s0)
    return sys_wait(pid, store);
  8002e6:	fec42783          	lw	a5,-20(s0)
  8002ea:	fe043583          	ld	a1,-32(s0)
  8002ee:	853e                	mv	a0,a5
  8002f0:	f41ff0ef          	jal	ra,800230 <sys_wait>
  8002f4:	87aa                	mv	a5,a0
}
  8002f6:	853e                	mv	a0,a5
  8002f8:	60e2                	ld	ra,24(sp)
  8002fa:	6442                	ld	s0,16(sp)
  8002fc:	6105                	addi	sp,sp,32
  8002fe:	8082                	ret

0000000000800300 <yield>:

void
yield(void) {
  800300:	1141                	addi	sp,sp,-16
  800302:	e406                	sd	ra,8(sp)
  800304:	e022                	sd	s0,0(sp)
  800306:	0800                	addi	s0,sp,16
    sys_yield();
  800308:	f53ff0ef          	jal	ra,80025a <sys_yield>
}
  80030c:	0001                	nop
  80030e:	60a2                	ld	ra,8(sp)
  800310:	6402                	ld	s0,0(sp)
  800312:	0141                	addi	sp,sp,16
  800314:	8082                	ret

0000000000800316 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800316:	1101                	addi	sp,sp,-32
  800318:	ec06                	sd	ra,24(sp)
  80031a:	e822                	sd	s0,16(sp)
  80031c:	1000                	addi	s0,sp,32
    int ret = main();
  80031e:	41e000ef          	jal	ra,80073c <main>
  800322:	87aa                	mv	a5,a0
  800324:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  800328:	fec42783          	lw	a5,-20(s0)
  80032c:	853e                	mv	a0,a5
  80032e:	f69ff0ef          	jal	ra,800296 <exit>

0000000000800332 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800332:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800336:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800338:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80033c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80033e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800342:	f022                	sd	s0,32(sp)
  800344:	ec26                	sd	s1,24(sp)
  800346:	e84a                	sd	s2,16(sp)
  800348:	f406                	sd	ra,40(sp)
  80034a:	e44e                	sd	s3,8(sp)
  80034c:	84aa                	mv	s1,a0
  80034e:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800350:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800354:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800356:	03067e63          	bgeu	a2,a6,800392 <printnum+0x60>
  80035a:	89be                	mv	s3,a5
        while (-- width > 0)
  80035c:	00805763          	blez	s0,80036a <printnum+0x38>
  800360:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800362:	85ca                	mv	a1,s2
  800364:	854e                	mv	a0,s3
  800366:	9482                	jalr	s1
        while (-- width > 0)
  800368:	fc65                	bnez	s0,800360 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80036a:	1a02                	slli	s4,s4,0x20
  80036c:	00000797          	auipc	a5,0x0
  800370:	56478793          	addi	a5,a5,1380 # 8008d0 <main+0x194>
  800374:	020a5a13          	srli	s4,s4,0x20
  800378:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80037a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80037c:	000a4503          	lbu	a0,0(s4)
}
  800380:	70a2                	ld	ra,40(sp)
  800382:	69a2                	ld	s3,8(sp)
  800384:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800386:	85ca                	mv	a1,s2
  800388:	87a6                	mv	a5,s1
}
  80038a:	6942                	ld	s2,16(sp)
  80038c:	64e2                	ld	s1,24(sp)
  80038e:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800390:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800392:	03065633          	divu	a2,a2,a6
  800396:	8722                	mv	a4,s0
  800398:	f9bff0ef          	jal	ra,800332 <printnum>
  80039c:	b7f9                	j	80036a <printnum+0x38>

000000000080039e <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  80039e:	7119                	addi	sp,sp,-128
  8003a0:	f4a6                	sd	s1,104(sp)
  8003a2:	f0ca                	sd	s2,96(sp)
  8003a4:	ecce                	sd	s3,88(sp)
  8003a6:	e8d2                	sd	s4,80(sp)
  8003a8:	e4d6                	sd	s5,72(sp)
  8003aa:	e0da                	sd	s6,64(sp)
  8003ac:	fc5e                	sd	s7,56(sp)
  8003ae:	f06a                	sd	s10,32(sp)
  8003b0:	fc86                	sd	ra,120(sp)
  8003b2:	f8a2                	sd	s0,112(sp)
  8003b4:	f862                	sd	s8,48(sp)
  8003b6:	f466                	sd	s9,40(sp)
  8003b8:	ec6e                	sd	s11,24(sp)
  8003ba:	892a                	mv	s2,a0
  8003bc:	84ae                	mv	s1,a1
  8003be:	8d32                	mv	s10,a2
  8003c0:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003c2:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  8003c6:	5b7d                	li	s6,-1
  8003c8:	00000a97          	auipc	s5,0x0
  8003cc:	53ca8a93          	addi	s5,s5,1340 # 800904 <main+0x1c8>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003d0:	00000b97          	auipc	s7,0x0
  8003d4:	750b8b93          	addi	s7,s7,1872 # 800b20 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003d8:	000d4503          	lbu	a0,0(s10)
  8003dc:	001d0413          	addi	s0,s10,1
  8003e0:	01350a63          	beq	a0,s3,8003f4 <vprintfmt+0x56>
            if (ch == '\0') {
  8003e4:	c121                	beqz	a0,800424 <vprintfmt+0x86>
            putch(ch, putdat);
  8003e6:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003e8:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  8003ea:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003ec:	fff44503          	lbu	a0,-1(s0)
  8003f0:	ff351ae3          	bne	a0,s3,8003e4 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  8003f4:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  8003f8:	02000793          	li	a5,32
        lflag = altflag = 0;
  8003fc:	4c81                	li	s9,0
  8003fe:	4881                	li	a7,0
        width = precision = -1;
  800400:	5c7d                	li	s8,-1
  800402:	5dfd                	li	s11,-1
  800404:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800408:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  80040a:	fdd6059b          	addiw	a1,a2,-35
  80040e:	0ff5f593          	zext.b	a1,a1
  800412:	00140d13          	addi	s10,s0,1
  800416:	04b56263          	bltu	a0,a1,80045a <vprintfmt+0xbc>
  80041a:	058a                	slli	a1,a1,0x2
  80041c:	95d6                	add	a1,a1,s5
  80041e:	4194                	lw	a3,0(a1)
  800420:	96d6                	add	a3,a3,s5
  800422:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800424:	70e6                	ld	ra,120(sp)
  800426:	7446                	ld	s0,112(sp)
  800428:	74a6                	ld	s1,104(sp)
  80042a:	7906                	ld	s2,96(sp)
  80042c:	69e6                	ld	s3,88(sp)
  80042e:	6a46                	ld	s4,80(sp)
  800430:	6aa6                	ld	s5,72(sp)
  800432:	6b06                	ld	s6,64(sp)
  800434:	7be2                	ld	s7,56(sp)
  800436:	7c42                	ld	s8,48(sp)
  800438:	7ca2                	ld	s9,40(sp)
  80043a:	7d02                	ld	s10,32(sp)
  80043c:	6de2                	ld	s11,24(sp)
  80043e:	6109                	addi	sp,sp,128
  800440:	8082                	ret
            padc = '0';
  800442:	87b2                	mv	a5,a2
            goto reswitch;
  800444:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800448:	846a                	mv	s0,s10
  80044a:	00140d13          	addi	s10,s0,1
  80044e:	fdd6059b          	addiw	a1,a2,-35
  800452:	0ff5f593          	zext.b	a1,a1
  800456:	fcb572e3          	bgeu	a0,a1,80041a <vprintfmt+0x7c>
            putch('%', putdat);
  80045a:	85a6                	mv	a1,s1
  80045c:	02500513          	li	a0,37
  800460:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800462:	fff44783          	lbu	a5,-1(s0)
  800466:	8d22                	mv	s10,s0
  800468:	f73788e3          	beq	a5,s3,8003d8 <vprintfmt+0x3a>
  80046c:	ffed4783          	lbu	a5,-2(s10)
  800470:	1d7d                	addi	s10,s10,-1
  800472:	ff379de3          	bne	a5,s3,80046c <vprintfmt+0xce>
  800476:	b78d                	j	8003d8 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800478:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  80047c:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800480:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  800482:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800486:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  80048a:	02d86463          	bltu	a6,a3,8004b2 <vprintfmt+0x114>
                ch = *fmt;
  80048e:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  800492:	002c169b          	slliw	a3,s8,0x2
  800496:	0186873b          	addw	a4,a3,s8
  80049a:	0017171b          	slliw	a4,a4,0x1
  80049e:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8004a0:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8004a4:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8004a6:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8004aa:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8004ae:	fed870e3          	bgeu	a6,a3,80048e <vprintfmt+0xf0>
            if (width < 0)
  8004b2:	f40ddce3          	bgez	s11,80040a <vprintfmt+0x6c>
                width = precision, precision = -1;
  8004b6:	8de2                	mv	s11,s8
  8004b8:	5c7d                	li	s8,-1
  8004ba:	bf81                	j	80040a <vprintfmt+0x6c>
            if (width < 0)
  8004bc:	fffdc693          	not	a3,s11
  8004c0:	96fd                	srai	a3,a3,0x3f
  8004c2:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  8004c6:	00144603          	lbu	a2,1(s0)
  8004ca:	2d81                	sext.w	s11,s11
  8004cc:	846a                	mv	s0,s10
            goto reswitch;
  8004ce:	bf35                	j	80040a <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  8004d0:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8004d4:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  8004d8:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  8004da:	846a                	mv	s0,s10
            goto process_precision;
  8004dc:	bfd9                	j	8004b2 <vprintfmt+0x114>
    if (lflag >= 2) {
  8004de:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8004e0:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8004e4:	01174463          	blt	a4,a7,8004ec <vprintfmt+0x14e>
    else if (lflag) {
  8004e8:	1a088e63          	beqz	a7,8006a4 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  8004ec:	000a3603          	ld	a2,0(s4)
  8004f0:	46c1                	li	a3,16
  8004f2:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  8004f4:	2781                	sext.w	a5,a5
  8004f6:	876e                	mv	a4,s11
  8004f8:	85a6                	mv	a1,s1
  8004fa:	854a                	mv	a0,s2
  8004fc:	e37ff0ef          	jal	ra,800332 <printnum>
            break;
  800500:	bde1                	j	8003d8 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  800502:	000a2503          	lw	a0,0(s4)
  800506:	85a6                	mv	a1,s1
  800508:	0a21                	addi	s4,s4,8
  80050a:	9902                	jalr	s2
            break;
  80050c:	b5f1                	j	8003d8 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80050e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800510:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800514:	01174463          	blt	a4,a7,80051c <vprintfmt+0x17e>
    else if (lflag) {
  800518:	18088163          	beqz	a7,80069a <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  80051c:	000a3603          	ld	a2,0(s4)
  800520:	46a9                	li	a3,10
  800522:	8a2e                	mv	s4,a1
  800524:	bfc1                	j	8004f4 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800526:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  80052a:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  80052c:	846a                	mv	s0,s10
            goto reswitch;
  80052e:	bdf1                	j	80040a <vprintfmt+0x6c>
            putch(ch, putdat);
  800530:	85a6                	mv	a1,s1
  800532:	02500513          	li	a0,37
  800536:	9902                	jalr	s2
            break;
  800538:	b545                	j	8003d8 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  80053a:	00144603          	lbu	a2,1(s0)
            lflag ++;
  80053e:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  800540:	846a                	mv	s0,s10
            goto reswitch;
  800542:	b5e1                	j	80040a <vprintfmt+0x6c>
    if (lflag >= 2) {
  800544:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800546:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80054a:	01174463          	blt	a4,a7,800552 <vprintfmt+0x1b4>
    else if (lflag) {
  80054e:	14088163          	beqz	a7,800690 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  800552:	000a3603          	ld	a2,0(s4)
  800556:	46a1                	li	a3,8
  800558:	8a2e                	mv	s4,a1
  80055a:	bf69                	j	8004f4 <vprintfmt+0x156>
            putch('0', putdat);
  80055c:	03000513          	li	a0,48
  800560:	85a6                	mv	a1,s1
  800562:	e03e                	sd	a5,0(sp)
  800564:	9902                	jalr	s2
            putch('x', putdat);
  800566:	85a6                	mv	a1,s1
  800568:	07800513          	li	a0,120
  80056c:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80056e:	0a21                	addi	s4,s4,8
            goto number;
  800570:	6782                	ld	a5,0(sp)
  800572:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800574:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800578:	bfb5                	j	8004f4 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  80057a:	000a3403          	ld	s0,0(s4)
  80057e:	008a0713          	addi	a4,s4,8
  800582:	e03a                	sd	a4,0(sp)
  800584:	14040263          	beqz	s0,8006c8 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800588:	0fb05763          	blez	s11,800676 <vprintfmt+0x2d8>
  80058c:	02d00693          	li	a3,45
  800590:	0cd79163          	bne	a5,a3,800652 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800594:	00044783          	lbu	a5,0(s0)
  800598:	0007851b          	sext.w	a0,a5
  80059c:	cf85                	beqz	a5,8005d4 <vprintfmt+0x236>
  80059e:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8005a2:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005a6:	000c4563          	bltz	s8,8005b0 <vprintfmt+0x212>
  8005aa:	3c7d                	addiw	s8,s8,-1
  8005ac:	036c0263          	beq	s8,s6,8005d0 <vprintfmt+0x232>
                    putch('?', putdat);
  8005b0:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8005b2:	0e0c8e63          	beqz	s9,8006ae <vprintfmt+0x310>
  8005b6:	3781                	addiw	a5,a5,-32
  8005b8:	0ef47b63          	bgeu	s0,a5,8006ae <vprintfmt+0x310>
                    putch('?', putdat);
  8005bc:	03f00513          	li	a0,63
  8005c0:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005c2:	000a4783          	lbu	a5,0(s4)
  8005c6:	3dfd                	addiw	s11,s11,-1
  8005c8:	0a05                	addi	s4,s4,1
  8005ca:	0007851b          	sext.w	a0,a5
  8005ce:	ffe1                	bnez	a5,8005a6 <vprintfmt+0x208>
            for (; width > 0; width --) {
  8005d0:	01b05963          	blez	s11,8005e2 <vprintfmt+0x244>
  8005d4:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  8005d6:	85a6                	mv	a1,s1
  8005d8:	02000513          	li	a0,32
  8005dc:	9902                	jalr	s2
            for (; width > 0; width --) {
  8005de:	fe0d9be3          	bnez	s11,8005d4 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  8005e2:	6a02                	ld	s4,0(sp)
  8005e4:	bbd5                	j	8003d8 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8005e6:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8005e8:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  8005ec:	01174463          	blt	a4,a7,8005f4 <vprintfmt+0x256>
    else if (lflag) {
  8005f0:	08088d63          	beqz	a7,80068a <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  8005f4:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8005f8:	0a044d63          	bltz	s0,8006b2 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  8005fc:	8622                	mv	a2,s0
  8005fe:	8a66                	mv	s4,s9
  800600:	46a9                	li	a3,10
  800602:	bdcd                	j	8004f4 <vprintfmt+0x156>
            err = va_arg(ap, int);
  800604:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800608:	4761                	li	a4,24
            err = va_arg(ap, int);
  80060a:	0a21                	addi	s4,s4,8
            if (err < 0) {
  80060c:	41f7d69b          	sraiw	a3,a5,0x1f
  800610:	8fb5                	xor	a5,a5,a3
  800612:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800616:	02d74163          	blt	a4,a3,800638 <vprintfmt+0x29a>
  80061a:	00369793          	slli	a5,a3,0x3
  80061e:	97de                	add	a5,a5,s7
  800620:	639c                	ld	a5,0(a5)
  800622:	cb99                	beqz	a5,800638 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  800624:	86be                	mv	a3,a5
  800626:	00000617          	auipc	a2,0x0
  80062a:	2da60613          	addi	a2,a2,730 # 800900 <main+0x1c4>
  80062e:	85a6                	mv	a1,s1
  800630:	854a                	mv	a0,s2
  800632:	0ce000ef          	jal	ra,800700 <printfmt>
  800636:	b34d                	j	8003d8 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800638:	00000617          	auipc	a2,0x0
  80063c:	2b860613          	addi	a2,a2,696 # 8008f0 <main+0x1b4>
  800640:	85a6                	mv	a1,s1
  800642:	854a                	mv	a0,s2
  800644:	0bc000ef          	jal	ra,800700 <printfmt>
  800648:	bb41                	j	8003d8 <vprintfmt+0x3a>
                p = "(null)";
  80064a:	00000417          	auipc	s0,0x0
  80064e:	29e40413          	addi	s0,s0,670 # 8008e8 <main+0x1ac>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800652:	85e2                	mv	a1,s8
  800654:	8522                	mv	a0,s0
  800656:	e43e                	sd	a5,8(sp)
  800658:	0c8000ef          	jal	ra,800720 <strnlen>
  80065c:	40ad8dbb          	subw	s11,s11,a0
  800660:	01b05b63          	blez	s11,800676 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  800664:	67a2                	ld	a5,8(sp)
  800666:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  80066a:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  80066c:	85a6                	mv	a1,s1
  80066e:	8552                	mv	a0,s4
  800670:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800672:	fe0d9ce3          	bnez	s11,80066a <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800676:	00044783          	lbu	a5,0(s0)
  80067a:	00140a13          	addi	s4,s0,1
  80067e:	0007851b          	sext.w	a0,a5
  800682:	d3a5                	beqz	a5,8005e2 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  800684:	05e00413          	li	s0,94
  800688:	bf39                	j	8005a6 <vprintfmt+0x208>
        return va_arg(*ap, int);
  80068a:	000a2403          	lw	s0,0(s4)
  80068e:	b7ad                	j	8005f8 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  800690:	000a6603          	lwu	a2,0(s4)
  800694:	46a1                	li	a3,8
  800696:	8a2e                	mv	s4,a1
  800698:	bdb1                	j	8004f4 <vprintfmt+0x156>
  80069a:	000a6603          	lwu	a2,0(s4)
  80069e:	46a9                	li	a3,10
  8006a0:	8a2e                	mv	s4,a1
  8006a2:	bd89                	j	8004f4 <vprintfmt+0x156>
  8006a4:	000a6603          	lwu	a2,0(s4)
  8006a8:	46c1                	li	a3,16
  8006aa:	8a2e                	mv	s4,a1
  8006ac:	b5a1                	j	8004f4 <vprintfmt+0x156>
                    putch(ch, putdat);
  8006ae:	9902                	jalr	s2
  8006b0:	bf09                	j	8005c2 <vprintfmt+0x224>
                putch('-', putdat);
  8006b2:	85a6                	mv	a1,s1
  8006b4:	02d00513          	li	a0,45
  8006b8:	e03e                	sd	a5,0(sp)
  8006ba:	9902                	jalr	s2
                num = -(long long)num;
  8006bc:	6782                	ld	a5,0(sp)
  8006be:	8a66                	mv	s4,s9
  8006c0:	40800633          	neg	a2,s0
  8006c4:	46a9                	li	a3,10
  8006c6:	b53d                	j	8004f4 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  8006c8:	03b05163          	blez	s11,8006ea <vprintfmt+0x34c>
  8006cc:	02d00693          	li	a3,45
  8006d0:	f6d79de3          	bne	a5,a3,80064a <vprintfmt+0x2ac>
                p = "(null)";
  8006d4:	00000417          	auipc	s0,0x0
  8006d8:	21440413          	addi	s0,s0,532 # 8008e8 <main+0x1ac>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8006dc:	02800793          	li	a5,40
  8006e0:	02800513          	li	a0,40
  8006e4:	00140a13          	addi	s4,s0,1
  8006e8:	bd6d                	j	8005a2 <vprintfmt+0x204>
  8006ea:	00000a17          	auipc	s4,0x0
  8006ee:	1ffa0a13          	addi	s4,s4,511 # 8008e9 <main+0x1ad>
  8006f2:	02800513          	li	a0,40
  8006f6:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  8006fa:	05e00413          	li	s0,94
  8006fe:	b565                	j	8005a6 <vprintfmt+0x208>

0000000000800700 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800700:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800702:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800706:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800708:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80070a:	ec06                	sd	ra,24(sp)
  80070c:	f83a                	sd	a4,48(sp)
  80070e:	fc3e                	sd	a5,56(sp)
  800710:	e0c2                	sd	a6,64(sp)
  800712:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800714:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800716:	c89ff0ef          	jal	ra,80039e <vprintfmt>
}
  80071a:	60e2                	ld	ra,24(sp)
  80071c:	6161                	addi	sp,sp,80
  80071e:	8082                	ret

0000000000800720 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800720:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800722:	e589                	bnez	a1,80072c <strnlen+0xc>
  800724:	a811                	j	800738 <strnlen+0x18>
        cnt ++;
  800726:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800728:	00f58863          	beq	a1,a5,800738 <strnlen+0x18>
  80072c:	00f50733          	add	a4,a0,a5
  800730:	00074703          	lbu	a4,0(a4)
  800734:	fb6d                	bnez	a4,800726 <strnlen+0x6>
  800736:	85be                	mv	a1,a5
    }
    return cnt;
}
  800738:	852e                	mv	a0,a1
  80073a:	8082                	ret

000000000080073c <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  80073c:	1101                	addi	sp,sp,-32
  80073e:	ec06                	sd	ra,24(sp)
  800740:	e822                	sd	s0,16(sp)
  800742:	1000                	addi	s0,sp,32
    int pid, exit_code;
    if ((pid = fork()) == 0) {
  800744:	b79ff0ef          	jal	ra,8002bc <fork>
  800748:	87aa                	mv	a5,a0
  80074a:	fef42423          	sw	a5,-24(s0)
  80074e:	fe842783          	lw	a5,-24(s0)
  800752:	2781                	sext.w	a5,a5
  800754:	ef8d                	bnez	a5,80078e <main+0x52>
        cprintf("fork ok.\n");
  800756:	00000517          	auipc	a0,0x0
  80075a:	49250513          	addi	a0,a0,1170 # 800be8 <error_string+0xc8>
  80075e:	9abff0ef          	jal	ra,800108 <cprintf>
        int i;
        for (i = 0; i < 10; i ++) {
  800762:	fe042623          	sw	zero,-20(s0)
  800766:	a801                	j	800776 <main+0x3a>
            yield();
  800768:	b99ff0ef          	jal	ra,800300 <yield>
        for (i = 0; i < 10; i ++) {
  80076c:	fec42783          	lw	a5,-20(s0)
  800770:	2785                	addiw	a5,a5,1
  800772:	fef42623          	sw	a5,-20(s0)
  800776:	fec42783          	lw	a5,-20(s0)
  80077a:	0007871b          	sext.w	a4,a5
  80077e:	47a5                	li	a5,9
  800780:	fee7d4e3          	bge	a5,a4,800768 <main+0x2c>
        }
        exit(0xbeaf);
  800784:	67b1                	lui	a5,0xc
  800786:	eaf78513          	addi	a0,a5,-337 # beaf <_start-0x7f4171>
  80078a:	b0dff0ef          	jal	ra,800296 <exit>
    }
    assert(pid > 0);
  80078e:	fe842783          	lw	a5,-24(s0)
  800792:	2781                	sext.w	a5,a5
  800794:	02f04163          	bgtz	a5,8007b6 <main+0x7a>
  800798:	00000697          	auipc	a3,0x0
  80079c:	46068693          	addi	a3,a3,1120 # 800bf8 <error_string+0xd8>
  8007a0:	00000617          	auipc	a2,0x0
  8007a4:	46060613          	addi	a2,a2,1120 # 800c00 <error_string+0xe0>
  8007a8:	45bd                	li	a1,15
  8007aa:	00000517          	auipc	a0,0x0
  8007ae:	46e50513          	addi	a0,a0,1134 # 800c18 <error_string+0xf8>
  8007b2:	875ff0ef          	jal	ra,800026 <__panic>
    assert(waitpid(-1, NULL) != 0);
  8007b6:	4581                	li	a1,0
  8007b8:	557d                	li	a0,-1
  8007ba:	b1bff0ef          	jal	ra,8002d4 <waitpid>
  8007be:	87aa                	mv	a5,a0
  8007c0:	e385                	bnez	a5,8007e0 <main+0xa4>
  8007c2:	00000697          	auipc	a3,0x0
  8007c6:	46668693          	addi	a3,a3,1126 # 800c28 <error_string+0x108>
  8007ca:	00000617          	auipc	a2,0x0
  8007ce:	43660613          	addi	a2,a2,1078 # 800c00 <error_string+0xe0>
  8007d2:	45c1                	li	a1,16
  8007d4:	00000517          	auipc	a0,0x0
  8007d8:	44450513          	addi	a0,a0,1092 # 800c18 <error_string+0xf8>
  8007dc:	84bff0ef          	jal	ra,800026 <__panic>
    assert(waitpid(pid, (void *)0xC0000000) != 0);
  8007e0:	fe842703          	lw	a4,-24(s0)
  8007e4:	478d                	li	a5,3
  8007e6:	01e79593          	slli	a1,a5,0x1e
  8007ea:	853a                	mv	a0,a4
  8007ec:	ae9ff0ef          	jal	ra,8002d4 <waitpid>
  8007f0:	87aa                	mv	a5,a0
  8007f2:	e385                	bnez	a5,800812 <main+0xd6>
  8007f4:	00000697          	auipc	a3,0x0
  8007f8:	44c68693          	addi	a3,a3,1100 # 800c40 <error_string+0x120>
  8007fc:	00000617          	auipc	a2,0x0
  800800:	40460613          	addi	a2,a2,1028 # 800c00 <error_string+0xe0>
  800804:	45c5                	li	a1,17
  800806:	00000517          	auipc	a0,0x0
  80080a:	41250513          	addi	a0,a0,1042 # 800c18 <error_string+0xf8>
  80080e:	819ff0ef          	jal	ra,800026 <__panic>
    assert(waitpid(pid, &exit_code) == 0 && exit_code == 0xbeaf);
  800812:	fe440713          	addi	a4,s0,-28
  800816:	fe842783          	lw	a5,-24(s0)
  80081a:	85ba                	mv	a1,a4
  80081c:	853e                	mv	a0,a5
  80081e:	ab7ff0ef          	jal	ra,8002d4 <waitpid>
  800822:	87aa                	mv	a5,a0
  800824:	eb89                	bnez	a5,800836 <main+0xfa>
  800826:	fe442783          	lw	a5,-28(s0)
  80082a:	873e                	mv	a4,a5
  80082c:	67b1                	lui	a5,0xc
  80082e:	eaf78793          	addi	a5,a5,-337 # beaf <_start-0x7f4171>
  800832:	02f70163          	beq	a4,a5,800854 <main+0x118>
  800836:	00000697          	auipc	a3,0x0
  80083a:	43268693          	addi	a3,a3,1074 # 800c68 <error_string+0x148>
  80083e:	00000617          	auipc	a2,0x0
  800842:	3c260613          	addi	a2,a2,962 # 800c00 <error_string+0xe0>
  800846:	45c9                	li	a1,18
  800848:	00000517          	auipc	a0,0x0
  80084c:	3d050513          	addi	a0,a0,976 # 800c18 <error_string+0xf8>
  800850:	fd6ff0ef          	jal	ra,800026 <__panic>
    cprintf("badarg pass.\n");
  800854:	00000517          	auipc	a0,0x0
  800858:	44c50513          	addi	a0,a0,1100 # 800ca0 <error_string+0x180>
  80085c:	8adff0ef          	jal	ra,800108 <cprintf>
    return 0;
  800860:	4781                	li	a5,0
}
  800862:	853e                	mv	a0,a5
  800864:	60e2                	ld	ra,24(sp)
  800866:	6442                	ld	s0,16(sp)
  800868:	6105                	addi	sp,sp,32
  80086a:	8082                	ret
