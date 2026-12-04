
obj/__user_forktest.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	2b6000ef          	jal	ra,8002d6 <umain>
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
  800068:	00000517          	auipc	a0,0x0
  80006c:	7a050513          	addi	a0,a0,1952 # 800808 <main+0x10c>
  800070:	098000ef          	jal	ra,800108 <cprintf>
    vcprintf(fmt, ap);
  800074:	fe843783          	ld	a5,-24(s0)
  800078:	85be                	mv	a1,a5
  80007a:	fc843503          	ld	a0,-56(s0)
  80007e:	04e000ef          	jal	ra,8000cc <vcprintf>
    cprintf("\n");
  800082:	00000517          	auipc	a0,0x0
  800086:	7a650513          	addi	a0,a0,1958 # 800828 <main+0x12c>
  80008a:	07e000ef          	jal	ra,800108 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  80008e:	5559                	li	a0,-10
  800090:	1ec000ef          	jal	ra,80027c <exit>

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
  8000ac:	1ae000ef          	jal	ra,80025a <sys_putc>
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
  8000f6:	268000ef          	jal	ra,80035e <vprintfmt>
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

000000000080025a <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  80025a:	1101                	addi	sp,sp,-32
  80025c:	ec06                	sd	ra,24(sp)
  80025e:	e822                	sd	s0,16(sp)
  800260:	1000                	addi	s0,sp,32
  800262:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  800266:	fe843583          	ld	a1,-24(s0)
  80026a:	4579                	li	a0,30
  80026c:	ef1ff0ef          	jal	ra,80015c <syscall>
  800270:	87aa                	mv	a5,a0
}
  800272:	853e                	mv	a0,a5
  800274:	60e2                	ld	ra,24(sp)
  800276:	6442                	ld	s0,16(sp)
  800278:	6105                	addi	sp,sp,32
  80027a:	8082                	ret

000000000080027c <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  80027c:	1101                	addi	sp,sp,-32
  80027e:	ec06                	sd	ra,24(sp)
  800280:	e822                	sd	s0,16(sp)
  800282:	1000                	addi	s0,sp,32
  800284:	87aa                	mv	a5,a0
  800286:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  80028a:	fec42783          	lw	a5,-20(s0)
  80028e:	853e                	mv	a0,a5
  800290:	f65ff0ef          	jal	ra,8001f4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800294:	00000517          	auipc	a0,0x0
  800298:	5bc50513          	addi	a0,a0,1468 # 800850 <main+0x154>
  80029c:	e6dff0ef          	jal	ra,800108 <cprintf>
    while (1);
  8002a0:	a001                	j	8002a0 <exit+0x24>

00000000008002a2 <fork>:
}

int
fork(void) {
  8002a2:	1141                	addi	sp,sp,-16
  8002a4:	e406                	sd	ra,8(sp)
  8002a6:	e022                	sd	s0,0(sp)
  8002a8:	0800                	addi	s0,sp,16
    return sys_fork();
  8002aa:	f6dff0ef          	jal	ra,800216 <sys_fork>
  8002ae:	87aa                	mv	a5,a0
}
  8002b0:	853e                	mv	a0,a5
  8002b2:	60a2                	ld	ra,8(sp)
  8002b4:	6402                	ld	s0,0(sp)
  8002b6:	0141                	addi	sp,sp,16
  8002b8:	8082                	ret

00000000008002ba <wait>:

int
wait(void) {
  8002ba:	1141                	addi	sp,sp,-16
  8002bc:	e406                	sd	ra,8(sp)
  8002be:	e022                	sd	s0,0(sp)
  8002c0:	0800                	addi	s0,sp,16
    return sys_wait(0, NULL);
  8002c2:	4581                	li	a1,0
  8002c4:	4501                	li	a0,0
  8002c6:	f6bff0ef          	jal	ra,800230 <sys_wait>
  8002ca:	87aa                	mv	a5,a0
}
  8002cc:	853e                	mv	a0,a5
  8002ce:	60a2                	ld	ra,8(sp)
  8002d0:	6402                	ld	s0,0(sp)
  8002d2:	0141                	addi	sp,sp,16
  8002d4:	8082                	ret

00000000008002d6 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8002d6:	1101                	addi	sp,sp,-32
  8002d8:	ec06                	sd	ra,24(sp)
  8002da:	e822                	sd	s0,16(sp)
  8002dc:	1000                	addi	s0,sp,32
    int ret = main();
  8002de:	41e000ef          	jal	ra,8006fc <main>
  8002e2:	87aa                	mv	a5,a0
  8002e4:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  8002e8:	fec42783          	lw	a5,-20(s0)
  8002ec:	853e                	mv	a0,a5
  8002ee:	f8fff0ef          	jal	ra,80027c <exit>

00000000008002f2 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8002f2:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8002f6:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8002f8:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8002fc:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8002fe:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800302:	f022                	sd	s0,32(sp)
  800304:	ec26                	sd	s1,24(sp)
  800306:	e84a                	sd	s2,16(sp)
  800308:	f406                	sd	ra,40(sp)
  80030a:	e44e                	sd	s3,8(sp)
  80030c:	84aa                	mv	s1,a0
  80030e:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800310:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800314:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800316:	03067e63          	bgeu	a2,a6,800352 <printnum+0x60>
  80031a:	89be                	mv	s3,a5
        while (-- width > 0)
  80031c:	00805763          	blez	s0,80032a <printnum+0x38>
  800320:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800322:	85ca                	mv	a1,s2
  800324:	854e                	mv	a0,s3
  800326:	9482                	jalr	s1
        while (-- width > 0)
  800328:	fc65                	bnez	s0,800320 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80032a:	1a02                	slli	s4,s4,0x20
  80032c:	00000797          	auipc	a5,0x0
  800330:	53c78793          	addi	a5,a5,1340 # 800868 <main+0x16c>
  800334:	020a5a13          	srli	s4,s4,0x20
  800338:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80033a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80033c:	000a4503          	lbu	a0,0(s4)
}
  800340:	70a2                	ld	ra,40(sp)
  800342:	69a2                	ld	s3,8(sp)
  800344:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800346:	85ca                	mv	a1,s2
  800348:	87a6                	mv	a5,s1
}
  80034a:	6942                	ld	s2,16(sp)
  80034c:	64e2                	ld	s1,24(sp)
  80034e:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800350:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800352:	03065633          	divu	a2,a2,a6
  800356:	8722                	mv	a4,s0
  800358:	f9bff0ef          	jal	ra,8002f2 <printnum>
  80035c:	b7f9                	j	80032a <printnum+0x38>

000000000080035e <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  80035e:	7119                	addi	sp,sp,-128
  800360:	f4a6                	sd	s1,104(sp)
  800362:	f0ca                	sd	s2,96(sp)
  800364:	ecce                	sd	s3,88(sp)
  800366:	e8d2                	sd	s4,80(sp)
  800368:	e4d6                	sd	s5,72(sp)
  80036a:	e0da                	sd	s6,64(sp)
  80036c:	fc5e                	sd	s7,56(sp)
  80036e:	f06a                	sd	s10,32(sp)
  800370:	fc86                	sd	ra,120(sp)
  800372:	f8a2                	sd	s0,112(sp)
  800374:	f862                	sd	s8,48(sp)
  800376:	f466                	sd	s9,40(sp)
  800378:	ec6e                	sd	s11,24(sp)
  80037a:	892a                	mv	s2,a0
  80037c:	84ae                	mv	s1,a1
  80037e:	8d32                	mv	s10,a2
  800380:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800382:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  800386:	5b7d                	li	s6,-1
  800388:	00000a97          	auipc	s5,0x0
  80038c:	514a8a93          	addi	s5,s5,1300 # 80089c <main+0x1a0>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800390:	00000b97          	auipc	s7,0x0
  800394:	728b8b93          	addi	s7,s7,1832 # 800ab8 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800398:	000d4503          	lbu	a0,0(s10)
  80039c:	001d0413          	addi	s0,s10,1
  8003a0:	01350a63          	beq	a0,s3,8003b4 <vprintfmt+0x56>
            if (ch == '\0') {
  8003a4:	c121                	beqz	a0,8003e4 <vprintfmt+0x86>
            putch(ch, putdat);
  8003a6:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003a8:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  8003aa:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8003ac:	fff44503          	lbu	a0,-1(s0)
  8003b0:	ff351ae3          	bne	a0,s3,8003a4 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  8003b4:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  8003b8:	02000793          	li	a5,32
        lflag = altflag = 0;
  8003bc:	4c81                	li	s9,0
  8003be:	4881                	li	a7,0
        width = precision = -1;
  8003c0:	5c7d                	li	s8,-1
  8003c2:	5dfd                	li	s11,-1
  8003c4:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  8003c8:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  8003ca:	fdd6059b          	addiw	a1,a2,-35
  8003ce:	0ff5f593          	zext.b	a1,a1
  8003d2:	00140d13          	addi	s10,s0,1
  8003d6:	04b56263          	bltu	a0,a1,80041a <vprintfmt+0xbc>
  8003da:	058a                	slli	a1,a1,0x2
  8003dc:	95d6                	add	a1,a1,s5
  8003de:	4194                	lw	a3,0(a1)
  8003e0:	96d6                	add	a3,a3,s5
  8003e2:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8003e4:	70e6                	ld	ra,120(sp)
  8003e6:	7446                	ld	s0,112(sp)
  8003e8:	74a6                	ld	s1,104(sp)
  8003ea:	7906                	ld	s2,96(sp)
  8003ec:	69e6                	ld	s3,88(sp)
  8003ee:	6a46                	ld	s4,80(sp)
  8003f0:	6aa6                	ld	s5,72(sp)
  8003f2:	6b06                	ld	s6,64(sp)
  8003f4:	7be2                	ld	s7,56(sp)
  8003f6:	7c42                	ld	s8,48(sp)
  8003f8:	7ca2                	ld	s9,40(sp)
  8003fa:	7d02                	ld	s10,32(sp)
  8003fc:	6de2                	ld	s11,24(sp)
  8003fe:	6109                	addi	sp,sp,128
  800400:	8082                	ret
            padc = '0';
  800402:	87b2                	mv	a5,a2
            goto reswitch;
  800404:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800408:	846a                	mv	s0,s10
  80040a:	00140d13          	addi	s10,s0,1
  80040e:	fdd6059b          	addiw	a1,a2,-35
  800412:	0ff5f593          	zext.b	a1,a1
  800416:	fcb572e3          	bgeu	a0,a1,8003da <vprintfmt+0x7c>
            putch('%', putdat);
  80041a:	85a6                	mv	a1,s1
  80041c:	02500513          	li	a0,37
  800420:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800422:	fff44783          	lbu	a5,-1(s0)
  800426:	8d22                	mv	s10,s0
  800428:	f73788e3          	beq	a5,s3,800398 <vprintfmt+0x3a>
  80042c:	ffed4783          	lbu	a5,-2(s10)
  800430:	1d7d                	addi	s10,s10,-1
  800432:	ff379de3          	bne	a5,s3,80042c <vprintfmt+0xce>
  800436:	b78d                	j	800398 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800438:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  80043c:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800440:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  800442:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800446:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  80044a:	02d86463          	bltu	a6,a3,800472 <vprintfmt+0x114>
                ch = *fmt;
  80044e:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  800452:	002c169b          	slliw	a3,s8,0x2
  800456:	0186873b          	addw	a4,a3,s8
  80045a:	0017171b          	slliw	a4,a4,0x1
  80045e:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  800460:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  800464:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800466:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  80046a:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  80046e:	fed870e3          	bgeu	a6,a3,80044e <vprintfmt+0xf0>
            if (width < 0)
  800472:	f40ddce3          	bgez	s11,8003ca <vprintfmt+0x6c>
                width = precision, precision = -1;
  800476:	8de2                	mv	s11,s8
  800478:	5c7d                	li	s8,-1
  80047a:	bf81                	j	8003ca <vprintfmt+0x6c>
            if (width < 0)
  80047c:	fffdc693          	not	a3,s11
  800480:	96fd                	srai	a3,a3,0x3f
  800482:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  800486:	00144603          	lbu	a2,1(s0)
  80048a:	2d81                	sext.w	s11,s11
  80048c:	846a                	mv	s0,s10
            goto reswitch;
  80048e:	bf35                	j	8003ca <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  800490:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800494:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800498:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  80049a:	846a                	mv	s0,s10
            goto process_precision;
  80049c:	bfd9                	j	800472 <vprintfmt+0x114>
    if (lflag >= 2) {
  80049e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8004a0:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8004a4:	01174463          	blt	a4,a7,8004ac <vprintfmt+0x14e>
    else if (lflag) {
  8004a8:	1a088e63          	beqz	a7,800664 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  8004ac:	000a3603          	ld	a2,0(s4)
  8004b0:	46c1                	li	a3,16
  8004b2:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  8004b4:	2781                	sext.w	a5,a5
  8004b6:	876e                	mv	a4,s11
  8004b8:	85a6                	mv	a1,s1
  8004ba:	854a                	mv	a0,s2
  8004bc:	e37ff0ef          	jal	ra,8002f2 <printnum>
            break;
  8004c0:	bde1                	j	800398 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  8004c2:	000a2503          	lw	a0,0(s4)
  8004c6:	85a6                	mv	a1,s1
  8004c8:	0a21                	addi	s4,s4,8
  8004ca:	9902                	jalr	s2
            break;
  8004cc:	b5f1                	j	800398 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8004ce:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8004d0:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8004d4:	01174463          	blt	a4,a7,8004dc <vprintfmt+0x17e>
    else if (lflag) {
  8004d8:	18088163          	beqz	a7,80065a <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  8004dc:	000a3603          	ld	a2,0(s4)
  8004e0:	46a9                	li	a3,10
  8004e2:	8a2e                	mv	s4,a1
  8004e4:	bfc1                	j	8004b4 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  8004e6:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  8004ea:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  8004ec:	846a                	mv	s0,s10
            goto reswitch;
  8004ee:	bdf1                	j	8003ca <vprintfmt+0x6c>
            putch(ch, putdat);
  8004f0:	85a6                	mv	a1,s1
  8004f2:	02500513          	li	a0,37
  8004f6:	9902                	jalr	s2
            break;
  8004f8:	b545                	j	800398 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  8004fa:	00144603          	lbu	a2,1(s0)
            lflag ++;
  8004fe:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  800500:	846a                	mv	s0,s10
            goto reswitch;
  800502:	b5e1                	j	8003ca <vprintfmt+0x6c>
    if (lflag >= 2) {
  800504:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800506:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80050a:	01174463          	blt	a4,a7,800512 <vprintfmt+0x1b4>
    else if (lflag) {
  80050e:	14088163          	beqz	a7,800650 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  800512:	000a3603          	ld	a2,0(s4)
  800516:	46a1                	li	a3,8
  800518:	8a2e                	mv	s4,a1
  80051a:	bf69                	j	8004b4 <vprintfmt+0x156>
            putch('0', putdat);
  80051c:	03000513          	li	a0,48
  800520:	85a6                	mv	a1,s1
  800522:	e03e                	sd	a5,0(sp)
  800524:	9902                	jalr	s2
            putch('x', putdat);
  800526:	85a6                	mv	a1,s1
  800528:	07800513          	li	a0,120
  80052c:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80052e:	0a21                	addi	s4,s4,8
            goto number;
  800530:	6782                	ld	a5,0(sp)
  800532:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800534:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800538:	bfb5                	j	8004b4 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  80053a:	000a3403          	ld	s0,0(s4)
  80053e:	008a0713          	addi	a4,s4,8
  800542:	e03a                	sd	a4,0(sp)
  800544:	14040263          	beqz	s0,800688 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800548:	0fb05763          	blez	s11,800636 <vprintfmt+0x2d8>
  80054c:	02d00693          	li	a3,45
  800550:	0cd79163          	bne	a5,a3,800612 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800554:	00044783          	lbu	a5,0(s0)
  800558:	0007851b          	sext.w	a0,a5
  80055c:	cf85                	beqz	a5,800594 <vprintfmt+0x236>
  80055e:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  800562:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800566:	000c4563          	bltz	s8,800570 <vprintfmt+0x212>
  80056a:	3c7d                	addiw	s8,s8,-1
  80056c:	036c0263          	beq	s8,s6,800590 <vprintfmt+0x232>
                    putch('?', putdat);
  800570:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  800572:	0e0c8e63          	beqz	s9,80066e <vprintfmt+0x310>
  800576:	3781                	addiw	a5,a5,-32
  800578:	0ef47b63          	bgeu	s0,a5,80066e <vprintfmt+0x310>
                    putch('?', putdat);
  80057c:	03f00513          	li	a0,63
  800580:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800582:	000a4783          	lbu	a5,0(s4)
  800586:	3dfd                	addiw	s11,s11,-1
  800588:	0a05                	addi	s4,s4,1
  80058a:	0007851b          	sext.w	a0,a5
  80058e:	ffe1                	bnez	a5,800566 <vprintfmt+0x208>
            for (; width > 0; width --) {
  800590:	01b05963          	blez	s11,8005a2 <vprintfmt+0x244>
  800594:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  800596:	85a6                	mv	a1,s1
  800598:	02000513          	li	a0,32
  80059c:	9902                	jalr	s2
            for (; width > 0; width --) {
  80059e:	fe0d9be3          	bnez	s11,800594 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  8005a2:	6a02                	ld	s4,0(sp)
  8005a4:	bbd5                	j	800398 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8005a6:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8005a8:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  8005ac:	01174463          	blt	a4,a7,8005b4 <vprintfmt+0x256>
    else if (lflag) {
  8005b0:	08088d63          	beqz	a7,80064a <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  8005b4:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8005b8:	0a044d63          	bltz	s0,800672 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  8005bc:	8622                	mv	a2,s0
  8005be:	8a66                	mv	s4,s9
  8005c0:	46a9                	li	a3,10
  8005c2:	bdcd                	j	8004b4 <vprintfmt+0x156>
            err = va_arg(ap, int);
  8005c4:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8005c8:	4761                	li	a4,24
            err = va_arg(ap, int);
  8005ca:	0a21                	addi	s4,s4,8
            if (err < 0) {
  8005cc:	41f7d69b          	sraiw	a3,a5,0x1f
  8005d0:	8fb5                	xor	a5,a5,a3
  8005d2:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8005d6:	02d74163          	blt	a4,a3,8005f8 <vprintfmt+0x29a>
  8005da:	00369793          	slli	a5,a3,0x3
  8005de:	97de                	add	a5,a5,s7
  8005e0:	639c                	ld	a5,0(a5)
  8005e2:	cb99                	beqz	a5,8005f8 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  8005e4:	86be                	mv	a3,a5
  8005e6:	00000617          	auipc	a2,0x0
  8005ea:	2b260613          	addi	a2,a2,690 # 800898 <main+0x19c>
  8005ee:	85a6                	mv	a1,s1
  8005f0:	854a                	mv	a0,s2
  8005f2:	0ce000ef          	jal	ra,8006c0 <printfmt>
  8005f6:	b34d                	j	800398 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  8005f8:	00000617          	auipc	a2,0x0
  8005fc:	29060613          	addi	a2,a2,656 # 800888 <main+0x18c>
  800600:	85a6                	mv	a1,s1
  800602:	854a                	mv	a0,s2
  800604:	0bc000ef          	jal	ra,8006c0 <printfmt>
  800608:	bb41                	j	800398 <vprintfmt+0x3a>
                p = "(null)";
  80060a:	00000417          	auipc	s0,0x0
  80060e:	27640413          	addi	s0,s0,630 # 800880 <main+0x184>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800612:	85e2                	mv	a1,s8
  800614:	8522                	mv	a0,s0
  800616:	e43e                	sd	a5,8(sp)
  800618:	0c8000ef          	jal	ra,8006e0 <strnlen>
  80061c:	40ad8dbb          	subw	s11,s11,a0
  800620:	01b05b63          	blez	s11,800636 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  800624:	67a2                	ld	a5,8(sp)
  800626:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  80062a:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  80062c:	85a6                	mv	a1,s1
  80062e:	8552                	mv	a0,s4
  800630:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800632:	fe0d9ce3          	bnez	s11,80062a <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800636:	00044783          	lbu	a5,0(s0)
  80063a:	00140a13          	addi	s4,s0,1
  80063e:	0007851b          	sext.w	a0,a5
  800642:	d3a5                	beqz	a5,8005a2 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  800644:	05e00413          	li	s0,94
  800648:	bf39                	j	800566 <vprintfmt+0x208>
        return va_arg(*ap, int);
  80064a:	000a2403          	lw	s0,0(s4)
  80064e:	b7ad                	j	8005b8 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  800650:	000a6603          	lwu	a2,0(s4)
  800654:	46a1                	li	a3,8
  800656:	8a2e                	mv	s4,a1
  800658:	bdb1                	j	8004b4 <vprintfmt+0x156>
  80065a:	000a6603          	lwu	a2,0(s4)
  80065e:	46a9                	li	a3,10
  800660:	8a2e                	mv	s4,a1
  800662:	bd89                	j	8004b4 <vprintfmt+0x156>
  800664:	000a6603          	lwu	a2,0(s4)
  800668:	46c1                	li	a3,16
  80066a:	8a2e                	mv	s4,a1
  80066c:	b5a1                	j	8004b4 <vprintfmt+0x156>
                    putch(ch, putdat);
  80066e:	9902                	jalr	s2
  800670:	bf09                	j	800582 <vprintfmt+0x224>
                putch('-', putdat);
  800672:	85a6                	mv	a1,s1
  800674:	02d00513          	li	a0,45
  800678:	e03e                	sd	a5,0(sp)
  80067a:	9902                	jalr	s2
                num = -(long long)num;
  80067c:	6782                	ld	a5,0(sp)
  80067e:	8a66                	mv	s4,s9
  800680:	40800633          	neg	a2,s0
  800684:	46a9                	li	a3,10
  800686:	b53d                	j	8004b4 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800688:	03b05163          	blez	s11,8006aa <vprintfmt+0x34c>
  80068c:	02d00693          	li	a3,45
  800690:	f6d79de3          	bne	a5,a3,80060a <vprintfmt+0x2ac>
                p = "(null)";
  800694:	00000417          	auipc	s0,0x0
  800698:	1ec40413          	addi	s0,s0,492 # 800880 <main+0x184>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80069c:	02800793          	li	a5,40
  8006a0:	02800513          	li	a0,40
  8006a4:	00140a13          	addi	s4,s0,1
  8006a8:	bd6d                	j	800562 <vprintfmt+0x204>
  8006aa:	00000a17          	auipc	s4,0x0
  8006ae:	1d7a0a13          	addi	s4,s4,471 # 800881 <main+0x185>
  8006b2:	02800513          	li	a0,40
  8006b6:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  8006ba:	05e00413          	li	s0,94
  8006be:	b565                	j	800566 <vprintfmt+0x208>

00000000008006c0 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8006c0:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8006c2:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8006c6:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8006c8:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8006ca:	ec06                	sd	ra,24(sp)
  8006cc:	f83a                	sd	a4,48(sp)
  8006ce:	fc3e                	sd	a5,56(sp)
  8006d0:	e0c2                	sd	a6,64(sp)
  8006d2:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8006d4:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8006d6:	c89ff0ef          	jal	ra,80035e <vprintfmt>
}
  8006da:	60e2                	ld	ra,24(sp)
  8006dc:	6161                	addi	sp,sp,80
  8006de:	8082                	ret

00000000008006e0 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8006e0:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8006e2:	e589                	bnez	a1,8006ec <strnlen+0xc>
  8006e4:	a811                	j	8006f8 <strnlen+0x18>
        cnt ++;
  8006e6:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8006e8:	00f58863          	beq	a1,a5,8006f8 <strnlen+0x18>
  8006ec:	00f50733          	add	a4,a0,a5
  8006f0:	00074703          	lbu	a4,0(a4)
  8006f4:	fb6d                	bnez	a4,8006e6 <strnlen+0x6>
  8006f6:	85be                	mv	a1,a5
    }
    return cnt;
}
  8006f8:	852e                	mv	a0,a1
  8006fa:	8082                	ret

00000000008006fc <main>:
#include <stdio.h>

const int max_child = 32;

int
main(void) {
  8006fc:	1101                	addi	sp,sp,-32
  8006fe:	ec06                	sd	ra,24(sp)
  800700:	e822                	sd	s0,16(sp)
  800702:	1000                	addi	s0,sp,32
    int n, pid;
    for (n = 0; n < max_child; n ++) {
  800704:	fe042623          	sw	zero,-20(s0)
  800708:	a8b9                	j	800766 <main+0x6a>
        if ((pid = fork()) == 0) {
  80070a:	b99ff0ef          	jal	ra,8002a2 <fork>
  80070e:	87aa                	mv	a5,a0
  800710:	fef42423          	sw	a5,-24(s0)
  800714:	fe842783          	lw	a5,-24(s0)
  800718:	2781                	sext.w	a5,a5
  80071a:	ef89                	bnez	a5,800734 <main+0x38>
            cprintf("I am child %d\n", n);
  80071c:	fec42783          	lw	a5,-20(s0)
  800720:	85be                	mv	a1,a5
  800722:	00000517          	auipc	a0,0x0
  800726:	45e50513          	addi	a0,a0,1118 # 800b80 <error_string+0xc8>
  80072a:	9dfff0ef          	jal	ra,800108 <cprintf>
            exit(0);
  80072e:	4501                	li	a0,0
  800730:	b4dff0ef          	jal	ra,80027c <exit>
        }
        assert(pid > 0);
  800734:	fe842783          	lw	a5,-24(s0)
  800738:	2781                	sext.w	a5,a5
  80073a:	02f04163          	bgtz	a5,80075c <main+0x60>
  80073e:	00000697          	auipc	a3,0x0
  800742:	45268693          	addi	a3,a3,1106 # 800b90 <error_string+0xd8>
  800746:	00000617          	auipc	a2,0x0
  80074a:	45260613          	addi	a2,a2,1106 # 800b98 <error_string+0xe0>
  80074e:	45b9                	li	a1,14
  800750:	00000517          	auipc	a0,0x0
  800754:	46050513          	addi	a0,a0,1120 # 800bb0 <error_string+0xf8>
  800758:	8cfff0ef          	jal	ra,800026 <__panic>
    for (n = 0; n < max_child; n ++) {
  80075c:	fec42783          	lw	a5,-20(s0)
  800760:	2785                	addiw	a5,a5,1
  800762:	fef42623          	sw	a5,-20(s0)
  800766:	02000713          	li	a4,32
  80076a:	fec42783          	lw	a5,-20(s0)
  80076e:	2781                	sext.w	a5,a5
  800770:	f8e7cde3          	blt	a5,a4,80070a <main+0xe>
    }

    if (n > max_child) {
  800774:	02000713          	li	a4,32
  800778:	fec42783          	lw	a5,-20(s0)
  80077c:	2781                	sext.w	a5,a5
  80077e:	04f75463          	bge	a4,a5,8007c6 <main+0xca>
        panic("fork claimed to work %d times!\n", n);
  800782:	fec42783          	lw	a5,-20(s0)
  800786:	86be                	mv	a3,a5
  800788:	00000617          	auipc	a2,0x0
  80078c:	43860613          	addi	a2,a2,1080 # 800bc0 <error_string+0x108>
  800790:	45c9                	li	a1,18
  800792:	00000517          	auipc	a0,0x0
  800796:	41e50513          	addi	a0,a0,1054 # 800bb0 <error_string+0xf8>
  80079a:	88dff0ef          	jal	ra,800026 <__panic>
    }

    for (; n > 0; n --) {
        if (wait() != 0) {
  80079e:	b1dff0ef          	jal	ra,8002ba <wait>
  8007a2:	87aa                	mv	a5,a0
  8007a4:	cf81                	beqz	a5,8007bc <main+0xc0>
            panic("wait stopped early\n");
  8007a6:	00000617          	auipc	a2,0x0
  8007aa:	43a60613          	addi	a2,a2,1082 # 800be0 <error_string+0x128>
  8007ae:	45dd                	li	a1,23
  8007b0:	00000517          	auipc	a0,0x0
  8007b4:	40050513          	addi	a0,a0,1024 # 800bb0 <error_string+0xf8>
  8007b8:	86fff0ef          	jal	ra,800026 <__panic>
    for (; n > 0; n --) {
  8007bc:	fec42783          	lw	a5,-20(s0)
  8007c0:	37fd                	addiw	a5,a5,-1
  8007c2:	fef42623          	sw	a5,-20(s0)
  8007c6:	fec42783          	lw	a5,-20(s0)
  8007ca:	2781                	sext.w	a5,a5
  8007cc:	fcf049e3          	bgtz	a5,80079e <main+0xa2>
        }
    }

    if (wait() == 0) {
  8007d0:	aebff0ef          	jal	ra,8002ba <wait>
  8007d4:	87aa                	mv	a5,a0
  8007d6:	ef81                	bnez	a5,8007ee <main+0xf2>
        panic("wait got too many\n");
  8007d8:	00000617          	auipc	a2,0x0
  8007dc:	42060613          	addi	a2,a2,1056 # 800bf8 <error_string+0x140>
  8007e0:	45f1                	li	a1,28
  8007e2:	00000517          	auipc	a0,0x0
  8007e6:	3ce50513          	addi	a0,a0,974 # 800bb0 <error_string+0xf8>
  8007ea:	83dff0ef          	jal	ra,800026 <__panic>
    }

    cprintf("forktest pass.\n");
  8007ee:	00000517          	auipc	a0,0x0
  8007f2:	42250513          	addi	a0,a0,1058 # 800c10 <error_string+0x158>
  8007f6:	913ff0ef          	jal	ra,800108 <cprintf>
    return 0;
  8007fa:	4781                	li	a5,0
}
  8007fc:	853e                	mv	a0,a5
  8007fe:	60e2                	ld	ra,24(sp)
  800800:	6442                	ld	s0,16(sp)
  800802:	6105                	addi	sp,sp,32
  800804:	8082                	ret
