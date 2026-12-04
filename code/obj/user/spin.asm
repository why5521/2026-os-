
obj/__user_spin.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	33c000ef          	jal	ra,80035c <umain>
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
  80006c:	82050513          	addi	a0,a0,-2016 # 800888 <main+0x106>
  800070:	098000ef          	jal	ra,800108 <cprintf>
    vcprintf(fmt, ap);
  800074:	fe843783          	ld	a5,-24(s0)
  800078:	85be                	mv	a1,a5
  80007a:	fc843503          	ld	a0,-56(s0)
  80007e:	04e000ef          	jal	ra,8000cc <vcprintf>
    cprintf("\n");
  800082:	00001517          	auipc	a0,0x1
  800086:	82650513          	addi	a0,a0,-2010 # 8008a8 <main+0x126>
  80008a:	07e000ef          	jal	ra,800108 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  80008e:	5559                	li	a0,-10
  800090:	228000ef          	jal	ra,8002b8 <exit>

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
  8000ac:	1ea000ef          	jal	ra,800296 <sys_putc>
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
  8000f6:	2ee000ef          	jal	ra,8003e4 <vprintfmt>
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

0000000000800274 <sys_kill>:

int
sys_kill(int64_t pid) {
  800274:	1101                	addi	sp,sp,-32
  800276:	ec06                	sd	ra,24(sp)
  800278:	e822                	sd	s0,16(sp)
  80027a:	1000                	addi	s0,sp,32
  80027c:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_kill, pid);
  800280:	fe843583          	ld	a1,-24(s0)
  800284:	4531                	li	a0,12
  800286:	ed7ff0ef          	jal	ra,80015c <syscall>
  80028a:	87aa                	mv	a5,a0
}
  80028c:	853e                	mv	a0,a5
  80028e:	60e2                	ld	ra,24(sp)
  800290:	6442                	ld	s0,16(sp)
  800292:	6105                	addi	sp,sp,32
  800294:	8082                	ret

0000000000800296 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  800296:	1101                	addi	sp,sp,-32
  800298:	ec06                	sd	ra,24(sp)
  80029a:	e822                	sd	s0,16(sp)
  80029c:	1000                	addi	s0,sp,32
  80029e:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  8002a2:	fe843583          	ld	a1,-24(s0)
  8002a6:	4579                	li	a0,30
  8002a8:	eb5ff0ef          	jal	ra,80015c <syscall>
  8002ac:	87aa                	mv	a5,a0
}
  8002ae:	853e                	mv	a0,a5
  8002b0:	60e2                	ld	ra,24(sp)
  8002b2:	6442                	ld	s0,16(sp)
  8002b4:	6105                	addi	sp,sp,32
  8002b6:	8082                	ret

00000000008002b8 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8002b8:	1101                	addi	sp,sp,-32
  8002ba:	ec06                	sd	ra,24(sp)
  8002bc:	e822                	sd	s0,16(sp)
  8002be:	1000                	addi	s0,sp,32
  8002c0:	87aa                	mv	a5,a0
  8002c2:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  8002c6:	fec42783          	lw	a5,-20(s0)
  8002ca:	853e                	mv	a0,a5
  8002cc:	f29ff0ef          	jal	ra,8001f4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8002d0:	00000517          	auipc	a0,0x0
  8002d4:	60050513          	addi	a0,a0,1536 # 8008d0 <main+0x14e>
  8002d8:	e31ff0ef          	jal	ra,800108 <cprintf>
    while (1);
  8002dc:	a001                	j	8002dc <exit+0x24>

00000000008002de <fork>:
}

int
fork(void) {
  8002de:	1141                	addi	sp,sp,-16
  8002e0:	e406                	sd	ra,8(sp)
  8002e2:	e022                	sd	s0,0(sp)
  8002e4:	0800                	addi	s0,sp,16
    return sys_fork();
  8002e6:	f31ff0ef          	jal	ra,800216 <sys_fork>
  8002ea:	87aa                	mv	a5,a0
}
  8002ec:	853e                	mv	a0,a5
  8002ee:	60a2                	ld	ra,8(sp)
  8002f0:	6402                	ld	s0,0(sp)
  8002f2:	0141                	addi	sp,sp,16
  8002f4:	8082                	ret

00000000008002f6 <waitpid>:
wait(void) {
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
  8002f6:	1101                	addi	sp,sp,-32
  8002f8:	ec06                	sd	ra,24(sp)
  8002fa:	e822                	sd	s0,16(sp)
  8002fc:	1000                	addi	s0,sp,32
  8002fe:	87aa                	mv	a5,a0
  800300:	feb43023          	sd	a1,-32(s0)
  800304:	fef42623          	sw	a5,-20(s0)
    return sys_wait(pid, store);
  800308:	fec42783          	lw	a5,-20(s0)
  80030c:	fe043583          	ld	a1,-32(s0)
  800310:	853e                	mv	a0,a5
  800312:	f1fff0ef          	jal	ra,800230 <sys_wait>
  800316:	87aa                	mv	a5,a0
}
  800318:	853e                	mv	a0,a5
  80031a:	60e2                	ld	ra,24(sp)
  80031c:	6442                	ld	s0,16(sp)
  80031e:	6105                	addi	sp,sp,32
  800320:	8082                	ret

0000000000800322 <yield>:

void
yield(void) {
  800322:	1141                	addi	sp,sp,-16
  800324:	e406                	sd	ra,8(sp)
  800326:	e022                	sd	s0,0(sp)
  800328:	0800                	addi	s0,sp,16
    sys_yield();
  80032a:	f31ff0ef          	jal	ra,80025a <sys_yield>
}
  80032e:	0001                	nop
  800330:	60a2                	ld	ra,8(sp)
  800332:	6402                	ld	s0,0(sp)
  800334:	0141                	addi	sp,sp,16
  800336:	8082                	ret

0000000000800338 <kill>:

int
kill(int pid) {
  800338:	1101                	addi	sp,sp,-32
  80033a:	ec06                	sd	ra,24(sp)
  80033c:	e822                	sd	s0,16(sp)
  80033e:	1000                	addi	s0,sp,32
  800340:	87aa                	mv	a5,a0
  800342:	fef42623          	sw	a5,-20(s0)
    return sys_kill(pid);
  800346:	fec42783          	lw	a5,-20(s0)
  80034a:	853e                	mv	a0,a5
  80034c:	f29ff0ef          	jal	ra,800274 <sys_kill>
  800350:	87aa                	mv	a5,a0
}
  800352:	853e                	mv	a0,a5
  800354:	60e2                	ld	ra,24(sp)
  800356:	6442                	ld	s0,16(sp)
  800358:	6105                	addi	sp,sp,32
  80035a:	8082                	ret

000000000080035c <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  80035c:	1101                	addi	sp,sp,-32
  80035e:	ec06                	sd	ra,24(sp)
  800360:	e822                	sd	s0,16(sp)
  800362:	1000                	addi	s0,sp,32
    int ret = main();
  800364:	41e000ef          	jal	ra,800782 <main>
  800368:	87aa                	mv	a5,a0
  80036a:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  80036e:	fec42783          	lw	a5,-20(s0)
  800372:	853e                	mv	a0,a5
  800374:	f45ff0ef          	jal	ra,8002b8 <exit>

0000000000800378 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800378:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80037c:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  80037e:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800382:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800384:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800388:	f022                	sd	s0,32(sp)
  80038a:	ec26                	sd	s1,24(sp)
  80038c:	e84a                	sd	s2,16(sp)
  80038e:	f406                	sd	ra,40(sp)
  800390:	e44e                	sd	s3,8(sp)
  800392:	84aa                	mv	s1,a0
  800394:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800396:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  80039a:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80039c:	03067e63          	bgeu	a2,a6,8003d8 <printnum+0x60>
  8003a0:	89be                	mv	s3,a5
        while (-- width > 0)
  8003a2:	00805763          	blez	s0,8003b0 <printnum+0x38>
  8003a6:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8003a8:	85ca                	mv	a1,s2
  8003aa:	854e                	mv	a0,s3
  8003ac:	9482                	jalr	s1
        while (-- width > 0)
  8003ae:	fc65                	bnez	s0,8003a6 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8003b0:	1a02                	slli	s4,s4,0x20
  8003b2:	00000797          	auipc	a5,0x0
  8003b6:	53678793          	addi	a5,a5,1334 # 8008e8 <main+0x166>
  8003ba:	020a5a13          	srli	s4,s4,0x20
  8003be:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8003c0:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8003c2:	000a4503          	lbu	a0,0(s4)
}
  8003c6:	70a2                	ld	ra,40(sp)
  8003c8:	69a2                	ld	s3,8(sp)
  8003ca:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8003cc:	85ca                	mv	a1,s2
  8003ce:	87a6                	mv	a5,s1
}
  8003d0:	6942                	ld	s2,16(sp)
  8003d2:	64e2                	ld	s1,24(sp)
  8003d4:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8003d6:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8003d8:	03065633          	divu	a2,a2,a6
  8003dc:	8722                	mv	a4,s0
  8003de:	f9bff0ef          	jal	ra,800378 <printnum>
  8003e2:	b7f9                	j	8003b0 <printnum+0x38>

00000000008003e4 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8003e4:	7119                	addi	sp,sp,-128
  8003e6:	f4a6                	sd	s1,104(sp)
  8003e8:	f0ca                	sd	s2,96(sp)
  8003ea:	ecce                	sd	s3,88(sp)
  8003ec:	e8d2                	sd	s4,80(sp)
  8003ee:	e4d6                	sd	s5,72(sp)
  8003f0:	e0da                	sd	s6,64(sp)
  8003f2:	fc5e                	sd	s7,56(sp)
  8003f4:	f06a                	sd	s10,32(sp)
  8003f6:	fc86                	sd	ra,120(sp)
  8003f8:	f8a2                	sd	s0,112(sp)
  8003fa:	f862                	sd	s8,48(sp)
  8003fc:	f466                	sd	s9,40(sp)
  8003fe:	ec6e                	sd	s11,24(sp)
  800400:	892a                	mv	s2,a0
  800402:	84ae                	mv	s1,a1
  800404:	8d32                	mv	s10,a2
  800406:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800408:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  80040c:	5b7d                	li	s6,-1
  80040e:	00000a97          	auipc	s5,0x0
  800412:	50ea8a93          	addi	s5,s5,1294 # 80091c <main+0x19a>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800416:	00000b97          	auipc	s7,0x0
  80041a:	722b8b93          	addi	s7,s7,1826 # 800b38 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80041e:	000d4503          	lbu	a0,0(s10)
  800422:	001d0413          	addi	s0,s10,1
  800426:	01350a63          	beq	a0,s3,80043a <vprintfmt+0x56>
            if (ch == '\0') {
  80042a:	c121                	beqz	a0,80046a <vprintfmt+0x86>
            putch(ch, putdat);
  80042c:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80042e:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800430:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800432:	fff44503          	lbu	a0,-1(s0)
  800436:	ff351ae3          	bne	a0,s3,80042a <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  80043a:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  80043e:	02000793          	li	a5,32
        lflag = altflag = 0;
  800442:	4c81                	li	s9,0
  800444:	4881                	li	a7,0
        width = precision = -1;
  800446:	5c7d                	li	s8,-1
  800448:	5dfd                	li	s11,-1
  80044a:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  80044e:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800450:	fdd6059b          	addiw	a1,a2,-35
  800454:	0ff5f593          	zext.b	a1,a1
  800458:	00140d13          	addi	s10,s0,1
  80045c:	04b56263          	bltu	a0,a1,8004a0 <vprintfmt+0xbc>
  800460:	058a                	slli	a1,a1,0x2
  800462:	95d6                	add	a1,a1,s5
  800464:	4194                	lw	a3,0(a1)
  800466:	96d6                	add	a3,a3,s5
  800468:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80046a:	70e6                	ld	ra,120(sp)
  80046c:	7446                	ld	s0,112(sp)
  80046e:	74a6                	ld	s1,104(sp)
  800470:	7906                	ld	s2,96(sp)
  800472:	69e6                	ld	s3,88(sp)
  800474:	6a46                	ld	s4,80(sp)
  800476:	6aa6                	ld	s5,72(sp)
  800478:	6b06                	ld	s6,64(sp)
  80047a:	7be2                	ld	s7,56(sp)
  80047c:	7c42                	ld	s8,48(sp)
  80047e:	7ca2                	ld	s9,40(sp)
  800480:	7d02                	ld	s10,32(sp)
  800482:	6de2                	ld	s11,24(sp)
  800484:	6109                	addi	sp,sp,128
  800486:	8082                	ret
            padc = '0';
  800488:	87b2                	mv	a5,a2
            goto reswitch;
  80048a:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80048e:	846a                	mv	s0,s10
  800490:	00140d13          	addi	s10,s0,1
  800494:	fdd6059b          	addiw	a1,a2,-35
  800498:	0ff5f593          	zext.b	a1,a1
  80049c:	fcb572e3          	bgeu	a0,a1,800460 <vprintfmt+0x7c>
            putch('%', putdat);
  8004a0:	85a6                	mv	a1,s1
  8004a2:	02500513          	li	a0,37
  8004a6:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8004a8:	fff44783          	lbu	a5,-1(s0)
  8004ac:	8d22                	mv	s10,s0
  8004ae:	f73788e3          	beq	a5,s3,80041e <vprintfmt+0x3a>
  8004b2:	ffed4783          	lbu	a5,-2(s10)
  8004b6:	1d7d                	addi	s10,s10,-1
  8004b8:	ff379de3          	bne	a5,s3,8004b2 <vprintfmt+0xce>
  8004bc:	b78d                	j	80041e <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  8004be:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  8004c2:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8004c6:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  8004c8:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8004cc:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8004d0:	02d86463          	bltu	a6,a3,8004f8 <vprintfmt+0x114>
                ch = *fmt;
  8004d4:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  8004d8:	002c169b          	slliw	a3,s8,0x2
  8004dc:	0186873b          	addw	a4,a3,s8
  8004e0:	0017171b          	slliw	a4,a4,0x1
  8004e4:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8004e6:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8004ea:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8004ec:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8004f0:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8004f4:	fed870e3          	bgeu	a6,a3,8004d4 <vprintfmt+0xf0>
            if (width < 0)
  8004f8:	f40ddce3          	bgez	s11,800450 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8004fc:	8de2                	mv	s11,s8
  8004fe:	5c7d                	li	s8,-1
  800500:	bf81                	j	800450 <vprintfmt+0x6c>
            if (width < 0)
  800502:	fffdc693          	not	a3,s11
  800506:	96fd                	srai	a3,a3,0x3f
  800508:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  80050c:	00144603          	lbu	a2,1(s0)
  800510:	2d81                	sext.w	s11,s11
  800512:	846a                	mv	s0,s10
            goto reswitch;
  800514:	bf35                	j	800450 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  800516:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80051a:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  80051e:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800520:	846a                	mv	s0,s10
            goto process_precision;
  800522:	bfd9                	j	8004f8 <vprintfmt+0x114>
    if (lflag >= 2) {
  800524:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800526:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80052a:	01174463          	blt	a4,a7,800532 <vprintfmt+0x14e>
    else if (lflag) {
  80052e:	1a088e63          	beqz	a7,8006ea <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  800532:	000a3603          	ld	a2,0(s4)
  800536:	46c1                	li	a3,16
  800538:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  80053a:	2781                	sext.w	a5,a5
  80053c:	876e                	mv	a4,s11
  80053e:	85a6                	mv	a1,s1
  800540:	854a                	mv	a0,s2
  800542:	e37ff0ef          	jal	ra,800378 <printnum>
            break;
  800546:	bde1                	j	80041e <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  800548:	000a2503          	lw	a0,0(s4)
  80054c:	85a6                	mv	a1,s1
  80054e:	0a21                	addi	s4,s4,8
  800550:	9902                	jalr	s2
            break;
  800552:	b5f1                	j	80041e <vprintfmt+0x3a>
    if (lflag >= 2) {
  800554:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800556:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80055a:	01174463          	blt	a4,a7,800562 <vprintfmt+0x17e>
    else if (lflag) {
  80055e:	18088163          	beqz	a7,8006e0 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800562:	000a3603          	ld	a2,0(s4)
  800566:	46a9                	li	a3,10
  800568:	8a2e                	mv	s4,a1
  80056a:	bfc1                	j	80053a <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  80056c:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800570:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800572:	846a                	mv	s0,s10
            goto reswitch;
  800574:	bdf1                	j	800450 <vprintfmt+0x6c>
            putch(ch, putdat);
  800576:	85a6                	mv	a1,s1
  800578:	02500513          	li	a0,37
  80057c:	9902                	jalr	s2
            break;
  80057e:	b545                	j	80041e <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800580:	00144603          	lbu	a2,1(s0)
            lflag ++;
  800584:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  800586:	846a                	mv	s0,s10
            goto reswitch;
  800588:	b5e1                	j	800450 <vprintfmt+0x6c>
    if (lflag >= 2) {
  80058a:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80058c:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800590:	01174463          	blt	a4,a7,800598 <vprintfmt+0x1b4>
    else if (lflag) {
  800594:	14088163          	beqz	a7,8006d6 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  800598:	000a3603          	ld	a2,0(s4)
  80059c:	46a1                	li	a3,8
  80059e:	8a2e                	mv	s4,a1
  8005a0:	bf69                	j	80053a <vprintfmt+0x156>
            putch('0', putdat);
  8005a2:	03000513          	li	a0,48
  8005a6:	85a6                	mv	a1,s1
  8005a8:	e03e                	sd	a5,0(sp)
  8005aa:	9902                	jalr	s2
            putch('x', putdat);
  8005ac:	85a6                	mv	a1,s1
  8005ae:	07800513          	li	a0,120
  8005b2:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8005b4:	0a21                	addi	s4,s4,8
            goto number;
  8005b6:	6782                	ld	a5,0(sp)
  8005b8:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8005ba:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  8005be:	bfb5                	j	80053a <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  8005c0:	000a3403          	ld	s0,0(s4)
  8005c4:	008a0713          	addi	a4,s4,8
  8005c8:	e03a                	sd	a4,0(sp)
  8005ca:	14040263          	beqz	s0,80070e <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  8005ce:	0fb05763          	blez	s11,8006bc <vprintfmt+0x2d8>
  8005d2:	02d00693          	li	a3,45
  8005d6:	0cd79163          	bne	a5,a3,800698 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005da:	00044783          	lbu	a5,0(s0)
  8005de:	0007851b          	sext.w	a0,a5
  8005e2:	cf85                	beqz	a5,80061a <vprintfmt+0x236>
  8005e4:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8005e8:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005ec:	000c4563          	bltz	s8,8005f6 <vprintfmt+0x212>
  8005f0:	3c7d                	addiw	s8,s8,-1
  8005f2:	036c0263          	beq	s8,s6,800616 <vprintfmt+0x232>
                    putch('?', putdat);
  8005f6:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8005f8:	0e0c8e63          	beqz	s9,8006f4 <vprintfmt+0x310>
  8005fc:	3781                	addiw	a5,a5,-32
  8005fe:	0ef47b63          	bgeu	s0,a5,8006f4 <vprintfmt+0x310>
                    putch('?', putdat);
  800602:	03f00513          	li	a0,63
  800606:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800608:	000a4783          	lbu	a5,0(s4)
  80060c:	3dfd                	addiw	s11,s11,-1
  80060e:	0a05                	addi	s4,s4,1
  800610:	0007851b          	sext.w	a0,a5
  800614:	ffe1                	bnez	a5,8005ec <vprintfmt+0x208>
            for (; width > 0; width --) {
  800616:	01b05963          	blez	s11,800628 <vprintfmt+0x244>
  80061a:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  80061c:	85a6                	mv	a1,s1
  80061e:	02000513          	li	a0,32
  800622:	9902                	jalr	s2
            for (; width > 0; width --) {
  800624:	fe0d9be3          	bnez	s11,80061a <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  800628:	6a02                	ld	s4,0(sp)
  80062a:	bbd5                	j	80041e <vprintfmt+0x3a>
    if (lflag >= 2) {
  80062c:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80062e:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  800632:	01174463          	blt	a4,a7,80063a <vprintfmt+0x256>
    else if (lflag) {
  800636:	08088d63          	beqz	a7,8006d0 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  80063a:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80063e:	0a044d63          	bltz	s0,8006f8 <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800642:	8622                	mv	a2,s0
  800644:	8a66                	mv	s4,s9
  800646:	46a9                	li	a3,10
  800648:	bdcd                	j	80053a <vprintfmt+0x156>
            err = va_arg(ap, int);
  80064a:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80064e:	4761                	li	a4,24
            err = va_arg(ap, int);
  800650:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800652:	41f7d69b          	sraiw	a3,a5,0x1f
  800656:	8fb5                	xor	a5,a5,a3
  800658:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80065c:	02d74163          	blt	a4,a3,80067e <vprintfmt+0x29a>
  800660:	00369793          	slli	a5,a3,0x3
  800664:	97de                	add	a5,a5,s7
  800666:	639c                	ld	a5,0(a5)
  800668:	cb99                	beqz	a5,80067e <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  80066a:	86be                	mv	a3,a5
  80066c:	00000617          	auipc	a2,0x0
  800670:	2ac60613          	addi	a2,a2,684 # 800918 <main+0x196>
  800674:	85a6                	mv	a1,s1
  800676:	854a                	mv	a0,s2
  800678:	0ce000ef          	jal	ra,800746 <printfmt>
  80067c:	b34d                	j	80041e <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  80067e:	00000617          	auipc	a2,0x0
  800682:	28a60613          	addi	a2,a2,650 # 800908 <main+0x186>
  800686:	85a6                	mv	a1,s1
  800688:	854a                	mv	a0,s2
  80068a:	0bc000ef          	jal	ra,800746 <printfmt>
  80068e:	bb41                	j	80041e <vprintfmt+0x3a>
                p = "(null)";
  800690:	00000417          	auipc	s0,0x0
  800694:	27040413          	addi	s0,s0,624 # 800900 <main+0x17e>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800698:	85e2                	mv	a1,s8
  80069a:	8522                	mv	a0,s0
  80069c:	e43e                	sd	a5,8(sp)
  80069e:	0c8000ef          	jal	ra,800766 <strnlen>
  8006a2:	40ad8dbb          	subw	s11,s11,a0
  8006a6:	01b05b63          	blez	s11,8006bc <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8006aa:	67a2                	ld	a5,8(sp)
  8006ac:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8006b0:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8006b2:	85a6                	mv	a1,s1
  8006b4:	8552                	mv	a0,s4
  8006b6:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8006b8:	fe0d9ce3          	bnez	s11,8006b0 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8006bc:	00044783          	lbu	a5,0(s0)
  8006c0:	00140a13          	addi	s4,s0,1
  8006c4:	0007851b          	sext.w	a0,a5
  8006c8:	d3a5                	beqz	a5,800628 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8006ca:	05e00413          	li	s0,94
  8006ce:	bf39                	j	8005ec <vprintfmt+0x208>
        return va_arg(*ap, int);
  8006d0:	000a2403          	lw	s0,0(s4)
  8006d4:	b7ad                	j	80063e <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  8006d6:	000a6603          	lwu	a2,0(s4)
  8006da:	46a1                	li	a3,8
  8006dc:	8a2e                	mv	s4,a1
  8006de:	bdb1                	j	80053a <vprintfmt+0x156>
  8006e0:	000a6603          	lwu	a2,0(s4)
  8006e4:	46a9                	li	a3,10
  8006e6:	8a2e                	mv	s4,a1
  8006e8:	bd89                	j	80053a <vprintfmt+0x156>
  8006ea:	000a6603          	lwu	a2,0(s4)
  8006ee:	46c1                	li	a3,16
  8006f0:	8a2e                	mv	s4,a1
  8006f2:	b5a1                	j	80053a <vprintfmt+0x156>
                    putch(ch, putdat);
  8006f4:	9902                	jalr	s2
  8006f6:	bf09                	j	800608 <vprintfmt+0x224>
                putch('-', putdat);
  8006f8:	85a6                	mv	a1,s1
  8006fa:	02d00513          	li	a0,45
  8006fe:	e03e                	sd	a5,0(sp)
  800700:	9902                	jalr	s2
                num = -(long long)num;
  800702:	6782                	ld	a5,0(sp)
  800704:	8a66                	mv	s4,s9
  800706:	40800633          	neg	a2,s0
  80070a:	46a9                	li	a3,10
  80070c:	b53d                	j	80053a <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  80070e:	03b05163          	blez	s11,800730 <vprintfmt+0x34c>
  800712:	02d00693          	li	a3,45
  800716:	f6d79de3          	bne	a5,a3,800690 <vprintfmt+0x2ac>
                p = "(null)";
  80071a:	00000417          	auipc	s0,0x0
  80071e:	1e640413          	addi	s0,s0,486 # 800900 <main+0x17e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800722:	02800793          	li	a5,40
  800726:	02800513          	li	a0,40
  80072a:	00140a13          	addi	s4,s0,1
  80072e:	bd6d                	j	8005e8 <vprintfmt+0x204>
  800730:	00000a17          	auipc	s4,0x0
  800734:	1d1a0a13          	addi	s4,s4,465 # 800901 <main+0x17f>
  800738:	02800513          	li	a0,40
  80073c:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800740:	05e00413          	li	s0,94
  800744:	b565                	j	8005ec <vprintfmt+0x208>

0000000000800746 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800746:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800748:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80074c:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80074e:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800750:	ec06                	sd	ra,24(sp)
  800752:	f83a                	sd	a4,48(sp)
  800754:	fc3e                	sd	a5,56(sp)
  800756:	e0c2                	sd	a6,64(sp)
  800758:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80075a:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80075c:	c89ff0ef          	jal	ra,8003e4 <vprintfmt>
}
  800760:	60e2                	ld	ra,24(sp)
  800762:	6161                	addi	sp,sp,80
  800764:	8082                	ret

0000000000800766 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800766:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800768:	e589                	bnez	a1,800772 <strnlen+0xc>
  80076a:	a811                	j	80077e <strnlen+0x18>
        cnt ++;
  80076c:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  80076e:	00f58863          	beq	a1,a5,80077e <strnlen+0x18>
  800772:	00f50733          	add	a4,a0,a5
  800776:	00074703          	lbu	a4,0(a4)
  80077a:	fb6d                	bnez	a4,80076c <strnlen+0x6>
  80077c:	85be                	mv	a1,a5
    }
    return cnt;
}
  80077e:	852e                	mv	a0,a1
  800780:	8082                	ret

0000000000800782 <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  800782:	1101                	addi	sp,sp,-32
  800784:	ec06                	sd	ra,24(sp)
  800786:	e822                	sd	s0,16(sp)
  800788:	1000                	addi	s0,sp,32
    int pid, ret;
    cprintf("I am the parent. Forking the child...\n");
  80078a:	00000517          	auipc	a0,0x0
  80078e:	47650513          	addi	a0,a0,1142 # 800c00 <error_string+0xc8>
  800792:	977ff0ef          	jal	ra,800108 <cprintf>
    if ((pid = fork()) == 0) {
  800796:	b49ff0ef          	jal	ra,8002de <fork>
  80079a:	87aa                	mv	a5,a0
  80079c:	fef42623          	sw	a5,-20(s0)
  8007a0:	fec42783          	lw	a5,-20(s0)
  8007a4:	2781                	sext.w	a5,a5
  8007a6:	eb81                	bnez	a5,8007b6 <main+0x34>
        cprintf("I am the child. spinning ...\n");
  8007a8:	00000517          	auipc	a0,0x0
  8007ac:	48050513          	addi	a0,a0,1152 # 800c28 <error_string+0xf0>
  8007b0:	959ff0ef          	jal	ra,800108 <cprintf>
        while (1);
  8007b4:	a001                	j	8007b4 <main+0x32>
    }
    cprintf("I am the parent. Running the child...\n");
  8007b6:	00000517          	auipc	a0,0x0
  8007ba:	49250513          	addi	a0,a0,1170 # 800c48 <error_string+0x110>
  8007be:	94bff0ef          	jal	ra,800108 <cprintf>

    yield();
  8007c2:	b61ff0ef          	jal	ra,800322 <yield>
    yield();
  8007c6:	b5dff0ef          	jal	ra,800322 <yield>
    yield();
  8007ca:	b59ff0ef          	jal	ra,800322 <yield>

    cprintf("I am the parent.  Killing the child...\n");
  8007ce:	00000517          	auipc	a0,0x0
  8007d2:	4a250513          	addi	a0,a0,1186 # 800c70 <error_string+0x138>
  8007d6:	933ff0ef          	jal	ra,800108 <cprintf>

    assert((ret = kill(pid)) == 0);
  8007da:	fec42783          	lw	a5,-20(s0)
  8007de:	853e                	mv	a0,a5
  8007e0:	b59ff0ef          	jal	ra,800338 <kill>
  8007e4:	87aa                	mv	a5,a0
  8007e6:	fef42423          	sw	a5,-24(s0)
  8007ea:	fe842783          	lw	a5,-24(s0)
  8007ee:	2781                	sext.w	a5,a5
  8007f0:	c385                	beqz	a5,800810 <main+0x8e>
  8007f2:	00000697          	auipc	a3,0x0
  8007f6:	4a668693          	addi	a3,a3,1190 # 800c98 <error_string+0x160>
  8007fa:	00000617          	auipc	a2,0x0
  8007fe:	4b660613          	addi	a2,a2,1206 # 800cb0 <error_string+0x178>
  800802:	45d1                	li	a1,20
  800804:	00000517          	auipc	a0,0x0
  800808:	4c450513          	addi	a0,a0,1220 # 800cc8 <error_string+0x190>
  80080c:	81bff0ef          	jal	ra,800026 <__panic>
    cprintf("kill returns %d\n", ret);
  800810:	fe842783          	lw	a5,-24(s0)
  800814:	85be                	mv	a1,a5
  800816:	00000517          	auipc	a0,0x0
  80081a:	4c250513          	addi	a0,a0,1218 # 800cd8 <error_string+0x1a0>
  80081e:	8ebff0ef          	jal	ra,800108 <cprintf>

    assert((ret = waitpid(pid, NULL)) == 0);
  800822:	fec42783          	lw	a5,-20(s0)
  800826:	4581                	li	a1,0
  800828:	853e                	mv	a0,a5
  80082a:	acdff0ef          	jal	ra,8002f6 <waitpid>
  80082e:	87aa                	mv	a5,a0
  800830:	fef42423          	sw	a5,-24(s0)
  800834:	fe842783          	lw	a5,-24(s0)
  800838:	2781                	sext.w	a5,a5
  80083a:	c385                	beqz	a5,80085a <main+0xd8>
  80083c:	00000697          	auipc	a3,0x0
  800840:	4b468693          	addi	a3,a3,1204 # 800cf0 <error_string+0x1b8>
  800844:	00000617          	auipc	a2,0x0
  800848:	46c60613          	addi	a2,a2,1132 # 800cb0 <error_string+0x178>
  80084c:	45dd                	li	a1,23
  80084e:	00000517          	auipc	a0,0x0
  800852:	47a50513          	addi	a0,a0,1146 # 800cc8 <error_string+0x190>
  800856:	fd0ff0ef          	jal	ra,800026 <__panic>
    cprintf("wait returns %d\n", ret);
  80085a:	fe842783          	lw	a5,-24(s0)
  80085e:	85be                	mv	a1,a5
  800860:	00000517          	auipc	a0,0x0
  800864:	4b050513          	addi	a0,a0,1200 # 800d10 <error_string+0x1d8>
  800868:	8a1ff0ef          	jal	ra,800108 <cprintf>

    cprintf("spin may pass.\n");
  80086c:	00000517          	auipc	a0,0x0
  800870:	4bc50513          	addi	a0,a0,1212 # 800d28 <error_string+0x1f0>
  800874:	895ff0ef          	jal	ra,800108 <cprintf>
    return 0;
  800878:	4781                	li	a5,0
}
  80087a:	853e                	mv	a0,a5
  80087c:	60e2                	ld	ra,24(sp)
  80087e:	6442                	ld	s0,16(sp)
  800880:	6105                	addi	sp,sp,32
  800882:	8082                	ret
