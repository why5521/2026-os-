
obj/__user_waitkill.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	36e000ef          	jal	ra,80038e <umain>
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
  80006c:	8f850513          	addi	a0,a0,-1800 # 800960 <main+0x104>
  800070:	098000ef          	jal	ra,800108 <cprintf>
    vcprintf(fmt, ap);
  800074:	fe843783          	ld	a5,-24(s0)
  800078:	85be                	mv	a1,a5
  80007a:	fc843503          	ld	a0,-56(s0)
  80007e:	04e000ef          	jal	ra,8000cc <vcprintf>
    cprintf("\n");
  800082:	00001517          	auipc	a0,0x1
  800086:	8fe50513          	addi	a0,a0,-1794 # 800980 <main+0x124>
  80008a:	07e000ef          	jal	ra,800108 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  80008e:	5559                	li	a0,-10
  800090:	242000ef          	jal	ra,8002d2 <exit>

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
  8000ac:	204000ef          	jal	ra,8002b0 <sys_putc>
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
  8000f6:	320000ef          	jal	ra,800416 <vprintfmt>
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

0000000000800296 <sys_getpid>:

int
sys_getpid(void) {
  800296:	1141                	addi	sp,sp,-16
  800298:	e406                	sd	ra,8(sp)
  80029a:	e022                	sd	s0,0(sp)
  80029c:	0800                	addi	s0,sp,16
    return syscall(SYS_getpid);
  80029e:	4549                	li	a0,18
  8002a0:	ebdff0ef          	jal	ra,80015c <syscall>
  8002a4:	87aa                	mv	a5,a0
}
  8002a6:	853e                	mv	a0,a5
  8002a8:	60a2                	ld	ra,8(sp)
  8002aa:	6402                	ld	s0,0(sp)
  8002ac:	0141                	addi	sp,sp,16
  8002ae:	8082                	ret

00000000008002b0 <sys_putc>:

int
sys_putc(int64_t c) {
  8002b0:	1101                	addi	sp,sp,-32
  8002b2:	ec06                	sd	ra,24(sp)
  8002b4:	e822                	sd	s0,16(sp)
  8002b6:	1000                	addi	s0,sp,32
  8002b8:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  8002bc:	fe843583          	ld	a1,-24(s0)
  8002c0:	4579                	li	a0,30
  8002c2:	e9bff0ef          	jal	ra,80015c <syscall>
  8002c6:	87aa                	mv	a5,a0
}
  8002c8:	853e                	mv	a0,a5
  8002ca:	60e2                	ld	ra,24(sp)
  8002cc:	6442                	ld	s0,16(sp)
  8002ce:	6105                	addi	sp,sp,32
  8002d0:	8082                	ret

00000000008002d2 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8002d2:	1101                	addi	sp,sp,-32
  8002d4:	ec06                	sd	ra,24(sp)
  8002d6:	e822                	sd	s0,16(sp)
  8002d8:	1000                	addi	s0,sp,32
  8002da:	87aa                	mv	a5,a0
  8002dc:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  8002e0:	fec42783          	lw	a5,-20(s0)
  8002e4:	853e                	mv	a0,a5
  8002e6:	f0fff0ef          	jal	ra,8001f4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8002ea:	00000517          	auipc	a0,0x0
  8002ee:	6be50513          	addi	a0,a0,1726 # 8009a8 <main+0x14c>
  8002f2:	e17ff0ef          	jal	ra,800108 <cprintf>
    while (1);
  8002f6:	a001                	j	8002f6 <exit+0x24>

00000000008002f8 <fork>:
}

int
fork(void) {
  8002f8:	1141                	addi	sp,sp,-16
  8002fa:	e406                	sd	ra,8(sp)
  8002fc:	e022                	sd	s0,0(sp)
  8002fe:	0800                	addi	s0,sp,16
    return sys_fork();
  800300:	f17ff0ef          	jal	ra,800216 <sys_fork>
  800304:	87aa                	mv	a5,a0
}
  800306:	853e                	mv	a0,a5
  800308:	60a2                	ld	ra,8(sp)
  80030a:	6402                	ld	s0,0(sp)
  80030c:	0141                	addi	sp,sp,16
  80030e:	8082                	ret

0000000000800310 <waitpid>:
wait(void) {
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
  800310:	1101                	addi	sp,sp,-32
  800312:	ec06                	sd	ra,24(sp)
  800314:	e822                	sd	s0,16(sp)
  800316:	1000                	addi	s0,sp,32
  800318:	87aa                	mv	a5,a0
  80031a:	feb43023          	sd	a1,-32(s0)
  80031e:	fef42623          	sw	a5,-20(s0)
    return sys_wait(pid, store);
  800322:	fec42783          	lw	a5,-20(s0)
  800326:	fe043583          	ld	a1,-32(s0)
  80032a:	853e                	mv	a0,a5
  80032c:	f05ff0ef          	jal	ra,800230 <sys_wait>
  800330:	87aa                	mv	a5,a0
}
  800332:	853e                	mv	a0,a5
  800334:	60e2                	ld	ra,24(sp)
  800336:	6442                	ld	s0,16(sp)
  800338:	6105                	addi	sp,sp,32
  80033a:	8082                	ret

000000000080033c <yield>:

void
yield(void) {
  80033c:	1141                	addi	sp,sp,-16
  80033e:	e406                	sd	ra,8(sp)
  800340:	e022                	sd	s0,0(sp)
  800342:	0800                	addi	s0,sp,16
    sys_yield();
  800344:	f17ff0ef          	jal	ra,80025a <sys_yield>
}
  800348:	0001                	nop
  80034a:	60a2                	ld	ra,8(sp)
  80034c:	6402                	ld	s0,0(sp)
  80034e:	0141                	addi	sp,sp,16
  800350:	8082                	ret

0000000000800352 <kill>:

int
kill(int pid) {
  800352:	1101                	addi	sp,sp,-32
  800354:	ec06                	sd	ra,24(sp)
  800356:	e822                	sd	s0,16(sp)
  800358:	1000                	addi	s0,sp,32
  80035a:	87aa                	mv	a5,a0
  80035c:	fef42623          	sw	a5,-20(s0)
    return sys_kill(pid);
  800360:	fec42783          	lw	a5,-20(s0)
  800364:	853e                	mv	a0,a5
  800366:	f0fff0ef          	jal	ra,800274 <sys_kill>
  80036a:	87aa                	mv	a5,a0
}
  80036c:	853e                	mv	a0,a5
  80036e:	60e2                	ld	ra,24(sp)
  800370:	6442                	ld	s0,16(sp)
  800372:	6105                	addi	sp,sp,32
  800374:	8082                	ret

0000000000800376 <getpid>:

int
getpid(void) {
  800376:	1141                	addi	sp,sp,-16
  800378:	e406                	sd	ra,8(sp)
  80037a:	e022                	sd	s0,0(sp)
  80037c:	0800                	addi	s0,sp,16
    return sys_getpid();
  80037e:	f19ff0ef          	jal	ra,800296 <sys_getpid>
  800382:	87aa                	mv	a5,a0
}
  800384:	853e                	mv	a0,a5
  800386:	60a2                	ld	ra,8(sp)
  800388:	6402                	ld	s0,0(sp)
  80038a:	0141                	addi	sp,sp,16
  80038c:	8082                	ret

000000000080038e <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  80038e:	1101                	addi	sp,sp,-32
  800390:	ec06                	sd	ra,24(sp)
  800392:	e822                	sd	s0,16(sp)
  800394:	1000                	addi	s0,sp,32
    int ret = main();
  800396:	4c6000ef          	jal	ra,80085c <main>
  80039a:	87aa                	mv	a5,a0
  80039c:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  8003a0:	fec42783          	lw	a5,-20(s0)
  8003a4:	853e                	mv	a0,a5
  8003a6:	f2dff0ef          	jal	ra,8002d2 <exit>

00000000008003aa <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8003aa:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8003ae:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8003b0:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8003b4:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8003b6:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8003ba:	f022                	sd	s0,32(sp)
  8003bc:	ec26                	sd	s1,24(sp)
  8003be:	e84a                	sd	s2,16(sp)
  8003c0:	f406                	sd	ra,40(sp)
  8003c2:	e44e                	sd	s3,8(sp)
  8003c4:	84aa                	mv	s1,a0
  8003c6:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8003c8:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  8003cc:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8003ce:	03067e63          	bgeu	a2,a6,80040a <printnum+0x60>
  8003d2:	89be                	mv	s3,a5
        while (-- width > 0)
  8003d4:	00805763          	blez	s0,8003e2 <printnum+0x38>
  8003d8:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8003da:	85ca                	mv	a1,s2
  8003dc:	854e                	mv	a0,s3
  8003de:	9482                	jalr	s1
        while (-- width > 0)
  8003e0:	fc65                	bnez	s0,8003d8 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8003e2:	1a02                	slli	s4,s4,0x20
  8003e4:	00000797          	auipc	a5,0x0
  8003e8:	5dc78793          	addi	a5,a5,1500 # 8009c0 <main+0x164>
  8003ec:	020a5a13          	srli	s4,s4,0x20
  8003f0:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8003f2:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8003f4:	000a4503          	lbu	a0,0(s4)
}
  8003f8:	70a2                	ld	ra,40(sp)
  8003fa:	69a2                	ld	s3,8(sp)
  8003fc:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8003fe:	85ca                	mv	a1,s2
  800400:	87a6                	mv	a5,s1
}
  800402:	6942                	ld	s2,16(sp)
  800404:	64e2                	ld	s1,24(sp)
  800406:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800408:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  80040a:	03065633          	divu	a2,a2,a6
  80040e:	8722                	mv	a4,s0
  800410:	f9bff0ef          	jal	ra,8003aa <printnum>
  800414:	b7f9                	j	8003e2 <printnum+0x38>

0000000000800416 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800416:	7119                	addi	sp,sp,-128
  800418:	f4a6                	sd	s1,104(sp)
  80041a:	f0ca                	sd	s2,96(sp)
  80041c:	ecce                	sd	s3,88(sp)
  80041e:	e8d2                	sd	s4,80(sp)
  800420:	e4d6                	sd	s5,72(sp)
  800422:	e0da                	sd	s6,64(sp)
  800424:	fc5e                	sd	s7,56(sp)
  800426:	f06a                	sd	s10,32(sp)
  800428:	fc86                	sd	ra,120(sp)
  80042a:	f8a2                	sd	s0,112(sp)
  80042c:	f862                	sd	s8,48(sp)
  80042e:	f466                	sd	s9,40(sp)
  800430:	ec6e                	sd	s11,24(sp)
  800432:	892a                	mv	s2,a0
  800434:	84ae                	mv	s1,a1
  800436:	8d32                	mv	s10,a2
  800438:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80043a:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  80043e:	5b7d                	li	s6,-1
  800440:	00000a97          	auipc	s5,0x0
  800444:	5b4a8a93          	addi	s5,s5,1460 # 8009f4 <main+0x198>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800448:	00000b97          	auipc	s7,0x0
  80044c:	7c8b8b93          	addi	s7,s7,1992 # 800c10 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800450:	000d4503          	lbu	a0,0(s10)
  800454:	001d0413          	addi	s0,s10,1
  800458:	01350a63          	beq	a0,s3,80046c <vprintfmt+0x56>
            if (ch == '\0') {
  80045c:	c121                	beqz	a0,80049c <vprintfmt+0x86>
            putch(ch, putdat);
  80045e:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800460:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800462:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800464:	fff44503          	lbu	a0,-1(s0)
  800468:	ff351ae3          	bne	a0,s3,80045c <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  80046c:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800470:	02000793          	li	a5,32
        lflag = altflag = 0;
  800474:	4c81                	li	s9,0
  800476:	4881                	li	a7,0
        width = precision = -1;
  800478:	5c7d                	li	s8,-1
  80047a:	5dfd                	li	s11,-1
  80047c:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800480:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800482:	fdd6059b          	addiw	a1,a2,-35
  800486:	0ff5f593          	zext.b	a1,a1
  80048a:	00140d13          	addi	s10,s0,1
  80048e:	04b56263          	bltu	a0,a1,8004d2 <vprintfmt+0xbc>
  800492:	058a                	slli	a1,a1,0x2
  800494:	95d6                	add	a1,a1,s5
  800496:	4194                	lw	a3,0(a1)
  800498:	96d6                	add	a3,a3,s5
  80049a:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80049c:	70e6                	ld	ra,120(sp)
  80049e:	7446                	ld	s0,112(sp)
  8004a0:	74a6                	ld	s1,104(sp)
  8004a2:	7906                	ld	s2,96(sp)
  8004a4:	69e6                	ld	s3,88(sp)
  8004a6:	6a46                	ld	s4,80(sp)
  8004a8:	6aa6                	ld	s5,72(sp)
  8004aa:	6b06                	ld	s6,64(sp)
  8004ac:	7be2                	ld	s7,56(sp)
  8004ae:	7c42                	ld	s8,48(sp)
  8004b0:	7ca2                	ld	s9,40(sp)
  8004b2:	7d02                	ld	s10,32(sp)
  8004b4:	6de2                	ld	s11,24(sp)
  8004b6:	6109                	addi	sp,sp,128
  8004b8:	8082                	ret
            padc = '0';
  8004ba:	87b2                	mv	a5,a2
            goto reswitch;
  8004bc:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8004c0:	846a                	mv	s0,s10
  8004c2:	00140d13          	addi	s10,s0,1
  8004c6:	fdd6059b          	addiw	a1,a2,-35
  8004ca:	0ff5f593          	zext.b	a1,a1
  8004ce:	fcb572e3          	bgeu	a0,a1,800492 <vprintfmt+0x7c>
            putch('%', putdat);
  8004d2:	85a6                	mv	a1,s1
  8004d4:	02500513          	li	a0,37
  8004d8:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8004da:	fff44783          	lbu	a5,-1(s0)
  8004de:	8d22                	mv	s10,s0
  8004e0:	f73788e3          	beq	a5,s3,800450 <vprintfmt+0x3a>
  8004e4:	ffed4783          	lbu	a5,-2(s10)
  8004e8:	1d7d                	addi	s10,s10,-1
  8004ea:	ff379de3          	bne	a5,s3,8004e4 <vprintfmt+0xce>
  8004ee:	b78d                	j	800450 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  8004f0:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  8004f4:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8004f8:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  8004fa:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8004fe:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800502:	02d86463          	bltu	a6,a3,80052a <vprintfmt+0x114>
                ch = *fmt;
  800506:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  80050a:	002c169b          	slliw	a3,s8,0x2
  80050e:	0186873b          	addw	a4,a3,s8
  800512:	0017171b          	slliw	a4,a4,0x1
  800516:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  800518:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  80051c:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  80051e:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  800522:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800526:	fed870e3          	bgeu	a6,a3,800506 <vprintfmt+0xf0>
            if (width < 0)
  80052a:	f40ddce3          	bgez	s11,800482 <vprintfmt+0x6c>
                width = precision, precision = -1;
  80052e:	8de2                	mv	s11,s8
  800530:	5c7d                	li	s8,-1
  800532:	bf81                	j	800482 <vprintfmt+0x6c>
            if (width < 0)
  800534:	fffdc693          	not	a3,s11
  800538:	96fd                	srai	a3,a3,0x3f
  80053a:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  80053e:	00144603          	lbu	a2,1(s0)
  800542:	2d81                	sext.w	s11,s11
  800544:	846a                	mv	s0,s10
            goto reswitch;
  800546:	bf35                	j	800482 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  800548:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80054c:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800550:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800552:	846a                	mv	s0,s10
            goto process_precision;
  800554:	bfd9                	j	80052a <vprintfmt+0x114>
    if (lflag >= 2) {
  800556:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800558:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80055c:	01174463          	blt	a4,a7,800564 <vprintfmt+0x14e>
    else if (lflag) {
  800560:	1a088e63          	beqz	a7,80071c <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  800564:	000a3603          	ld	a2,0(s4)
  800568:	46c1                	li	a3,16
  80056a:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  80056c:	2781                	sext.w	a5,a5
  80056e:	876e                	mv	a4,s11
  800570:	85a6                	mv	a1,s1
  800572:	854a                	mv	a0,s2
  800574:	e37ff0ef          	jal	ra,8003aa <printnum>
            break;
  800578:	bde1                	j	800450 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  80057a:	000a2503          	lw	a0,0(s4)
  80057e:	85a6                	mv	a1,s1
  800580:	0a21                	addi	s4,s4,8
  800582:	9902                	jalr	s2
            break;
  800584:	b5f1                	j	800450 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800586:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800588:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80058c:	01174463          	blt	a4,a7,800594 <vprintfmt+0x17e>
    else if (lflag) {
  800590:	18088163          	beqz	a7,800712 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800594:	000a3603          	ld	a2,0(s4)
  800598:	46a9                	li	a3,10
  80059a:	8a2e                	mv	s4,a1
  80059c:	bfc1                	j	80056c <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  80059e:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  8005a2:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  8005a4:	846a                	mv	s0,s10
            goto reswitch;
  8005a6:	bdf1                	j	800482 <vprintfmt+0x6c>
            putch(ch, putdat);
  8005a8:	85a6                	mv	a1,s1
  8005aa:	02500513          	li	a0,37
  8005ae:	9902                	jalr	s2
            break;
  8005b0:	b545                	j	800450 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  8005b2:	00144603          	lbu	a2,1(s0)
            lflag ++;
  8005b6:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  8005b8:	846a                	mv	s0,s10
            goto reswitch;
  8005ba:	b5e1                	j	800482 <vprintfmt+0x6c>
    if (lflag >= 2) {
  8005bc:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8005be:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8005c2:	01174463          	blt	a4,a7,8005ca <vprintfmt+0x1b4>
    else if (lflag) {
  8005c6:	14088163          	beqz	a7,800708 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  8005ca:	000a3603          	ld	a2,0(s4)
  8005ce:	46a1                	li	a3,8
  8005d0:	8a2e                	mv	s4,a1
  8005d2:	bf69                	j	80056c <vprintfmt+0x156>
            putch('0', putdat);
  8005d4:	03000513          	li	a0,48
  8005d8:	85a6                	mv	a1,s1
  8005da:	e03e                	sd	a5,0(sp)
  8005dc:	9902                	jalr	s2
            putch('x', putdat);
  8005de:	85a6                	mv	a1,s1
  8005e0:	07800513          	li	a0,120
  8005e4:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8005e6:	0a21                	addi	s4,s4,8
            goto number;
  8005e8:	6782                	ld	a5,0(sp)
  8005ea:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8005ec:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  8005f0:	bfb5                	j	80056c <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  8005f2:	000a3403          	ld	s0,0(s4)
  8005f6:	008a0713          	addi	a4,s4,8
  8005fa:	e03a                	sd	a4,0(sp)
  8005fc:	14040263          	beqz	s0,800740 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800600:	0fb05763          	blez	s11,8006ee <vprintfmt+0x2d8>
  800604:	02d00693          	li	a3,45
  800608:	0cd79163          	bne	a5,a3,8006ca <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80060c:	00044783          	lbu	a5,0(s0)
  800610:	0007851b          	sext.w	a0,a5
  800614:	cf85                	beqz	a5,80064c <vprintfmt+0x236>
  800616:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  80061a:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80061e:	000c4563          	bltz	s8,800628 <vprintfmt+0x212>
  800622:	3c7d                	addiw	s8,s8,-1
  800624:	036c0263          	beq	s8,s6,800648 <vprintfmt+0x232>
                    putch('?', putdat);
  800628:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  80062a:	0e0c8e63          	beqz	s9,800726 <vprintfmt+0x310>
  80062e:	3781                	addiw	a5,a5,-32
  800630:	0ef47b63          	bgeu	s0,a5,800726 <vprintfmt+0x310>
                    putch('?', putdat);
  800634:	03f00513          	li	a0,63
  800638:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80063a:	000a4783          	lbu	a5,0(s4)
  80063e:	3dfd                	addiw	s11,s11,-1
  800640:	0a05                	addi	s4,s4,1
  800642:	0007851b          	sext.w	a0,a5
  800646:	ffe1                	bnez	a5,80061e <vprintfmt+0x208>
            for (; width > 0; width --) {
  800648:	01b05963          	blez	s11,80065a <vprintfmt+0x244>
  80064c:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  80064e:	85a6                	mv	a1,s1
  800650:	02000513          	li	a0,32
  800654:	9902                	jalr	s2
            for (; width > 0; width --) {
  800656:	fe0d9be3          	bnez	s11,80064c <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  80065a:	6a02                	ld	s4,0(sp)
  80065c:	bbd5                	j	800450 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80065e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800660:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  800664:	01174463          	blt	a4,a7,80066c <vprintfmt+0x256>
    else if (lflag) {
  800668:	08088d63          	beqz	a7,800702 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  80066c:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800670:	0a044d63          	bltz	s0,80072a <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800674:	8622                	mv	a2,s0
  800676:	8a66                	mv	s4,s9
  800678:	46a9                	li	a3,10
  80067a:	bdcd                	j	80056c <vprintfmt+0x156>
            err = va_arg(ap, int);
  80067c:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800680:	4761                	li	a4,24
            err = va_arg(ap, int);
  800682:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800684:	41f7d69b          	sraiw	a3,a5,0x1f
  800688:	8fb5                	xor	a5,a5,a3
  80068a:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80068e:	02d74163          	blt	a4,a3,8006b0 <vprintfmt+0x29a>
  800692:	00369793          	slli	a5,a3,0x3
  800696:	97de                	add	a5,a5,s7
  800698:	639c                	ld	a5,0(a5)
  80069a:	cb99                	beqz	a5,8006b0 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  80069c:	86be                	mv	a3,a5
  80069e:	00000617          	auipc	a2,0x0
  8006a2:	35260613          	addi	a2,a2,850 # 8009f0 <main+0x194>
  8006a6:	85a6                	mv	a1,s1
  8006a8:	854a                	mv	a0,s2
  8006aa:	0ce000ef          	jal	ra,800778 <printfmt>
  8006ae:	b34d                	j	800450 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  8006b0:	00000617          	auipc	a2,0x0
  8006b4:	33060613          	addi	a2,a2,816 # 8009e0 <main+0x184>
  8006b8:	85a6                	mv	a1,s1
  8006ba:	854a                	mv	a0,s2
  8006bc:	0bc000ef          	jal	ra,800778 <printfmt>
  8006c0:	bb41                	j	800450 <vprintfmt+0x3a>
                p = "(null)";
  8006c2:	00000417          	auipc	s0,0x0
  8006c6:	31640413          	addi	s0,s0,790 # 8009d8 <main+0x17c>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8006ca:	85e2                	mv	a1,s8
  8006cc:	8522                	mv	a0,s0
  8006ce:	e43e                	sd	a5,8(sp)
  8006d0:	0c8000ef          	jal	ra,800798 <strnlen>
  8006d4:	40ad8dbb          	subw	s11,s11,a0
  8006d8:	01b05b63          	blez	s11,8006ee <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8006dc:	67a2                	ld	a5,8(sp)
  8006de:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8006e2:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8006e4:	85a6                	mv	a1,s1
  8006e6:	8552                	mv	a0,s4
  8006e8:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8006ea:	fe0d9ce3          	bnez	s11,8006e2 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8006ee:	00044783          	lbu	a5,0(s0)
  8006f2:	00140a13          	addi	s4,s0,1
  8006f6:	0007851b          	sext.w	a0,a5
  8006fa:	d3a5                	beqz	a5,80065a <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8006fc:	05e00413          	li	s0,94
  800700:	bf39                	j	80061e <vprintfmt+0x208>
        return va_arg(*ap, int);
  800702:	000a2403          	lw	s0,0(s4)
  800706:	b7ad                	j	800670 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  800708:	000a6603          	lwu	a2,0(s4)
  80070c:	46a1                	li	a3,8
  80070e:	8a2e                	mv	s4,a1
  800710:	bdb1                	j	80056c <vprintfmt+0x156>
  800712:	000a6603          	lwu	a2,0(s4)
  800716:	46a9                	li	a3,10
  800718:	8a2e                	mv	s4,a1
  80071a:	bd89                	j	80056c <vprintfmt+0x156>
  80071c:	000a6603          	lwu	a2,0(s4)
  800720:	46c1                	li	a3,16
  800722:	8a2e                	mv	s4,a1
  800724:	b5a1                	j	80056c <vprintfmt+0x156>
                    putch(ch, putdat);
  800726:	9902                	jalr	s2
  800728:	bf09                	j	80063a <vprintfmt+0x224>
                putch('-', putdat);
  80072a:	85a6                	mv	a1,s1
  80072c:	02d00513          	li	a0,45
  800730:	e03e                	sd	a5,0(sp)
  800732:	9902                	jalr	s2
                num = -(long long)num;
  800734:	6782                	ld	a5,0(sp)
  800736:	8a66                	mv	s4,s9
  800738:	40800633          	neg	a2,s0
  80073c:	46a9                	li	a3,10
  80073e:	b53d                	j	80056c <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800740:	03b05163          	blez	s11,800762 <vprintfmt+0x34c>
  800744:	02d00693          	li	a3,45
  800748:	f6d79de3          	bne	a5,a3,8006c2 <vprintfmt+0x2ac>
                p = "(null)";
  80074c:	00000417          	auipc	s0,0x0
  800750:	28c40413          	addi	s0,s0,652 # 8009d8 <main+0x17c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800754:	02800793          	li	a5,40
  800758:	02800513          	li	a0,40
  80075c:	00140a13          	addi	s4,s0,1
  800760:	bd6d                	j	80061a <vprintfmt+0x204>
  800762:	00000a17          	auipc	s4,0x0
  800766:	277a0a13          	addi	s4,s4,631 # 8009d9 <main+0x17d>
  80076a:	02800513          	li	a0,40
  80076e:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800772:	05e00413          	li	s0,94
  800776:	b565                	j	80061e <vprintfmt+0x208>

0000000000800778 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800778:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80077a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80077e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800780:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800782:	ec06                	sd	ra,24(sp)
  800784:	f83a                	sd	a4,48(sp)
  800786:	fc3e                	sd	a5,56(sp)
  800788:	e0c2                	sd	a6,64(sp)
  80078a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80078c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80078e:	c89ff0ef          	jal	ra,800416 <vprintfmt>
}
  800792:	60e2                	ld	ra,24(sp)
  800794:	6161                	addi	sp,sp,80
  800796:	8082                	ret

0000000000800798 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800798:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80079a:	e589                	bnez	a1,8007a4 <strnlen+0xc>
  80079c:	a811                	j	8007b0 <strnlen+0x18>
        cnt ++;
  80079e:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8007a0:	00f58863          	beq	a1,a5,8007b0 <strnlen+0x18>
  8007a4:	00f50733          	add	a4,a0,a5
  8007a8:	00074703          	lbu	a4,0(a4)
  8007ac:	fb6d                	bnez	a4,80079e <strnlen+0x6>
  8007ae:	85be                	mv	a1,a5
    }
    return cnt;
}
  8007b0:	852e                	mv	a0,a1
  8007b2:	8082                	ret

00000000008007b4 <do_yield>:
#include <ulib.h>
#include <stdio.h>

void
do_yield(void) {
  8007b4:	1141                	addi	sp,sp,-16
  8007b6:	e406                	sd	ra,8(sp)
  8007b8:	e022                	sd	s0,0(sp)
  8007ba:	0800                	addi	s0,sp,16
    yield();
  8007bc:	b81ff0ef          	jal	ra,80033c <yield>
    yield();
  8007c0:	b7dff0ef          	jal	ra,80033c <yield>
    yield();
  8007c4:	b79ff0ef          	jal	ra,80033c <yield>
    yield();
  8007c8:	b75ff0ef          	jal	ra,80033c <yield>
    yield();
  8007cc:	b71ff0ef          	jal	ra,80033c <yield>
    yield();
  8007d0:	b6dff0ef          	jal	ra,80033c <yield>
}
  8007d4:	0001                	nop
  8007d6:	60a2                	ld	ra,8(sp)
  8007d8:	6402                	ld	s0,0(sp)
  8007da:	0141                	addi	sp,sp,16
  8007dc:	8082                	ret

00000000008007de <loop>:

int parent, pid1, pid2;

void
loop(void) {
  8007de:	1141                	addi	sp,sp,-16
  8007e0:	e406                	sd	ra,8(sp)
  8007e2:	e022                	sd	s0,0(sp)
  8007e4:	0800                	addi	s0,sp,16
    cprintf("child 1.\n");
  8007e6:	00000517          	auipc	a0,0x0
  8007ea:	4f250513          	addi	a0,a0,1266 # 800cd8 <error_string+0xc8>
  8007ee:	91bff0ef          	jal	ra,800108 <cprintf>
    while (1);
  8007f2:	a001                	j	8007f2 <loop+0x14>

00000000008007f4 <work>:
}

void
work(void) {
  8007f4:	1141                	addi	sp,sp,-16
  8007f6:	e406                	sd	ra,8(sp)
  8007f8:	e022                	sd	s0,0(sp)
  8007fa:	0800                	addi	s0,sp,16
    cprintf("child 2.\n");
  8007fc:	00000517          	auipc	a0,0x0
  800800:	4ec50513          	addi	a0,a0,1260 # 800ce8 <error_string+0xd8>
  800804:	905ff0ef          	jal	ra,800108 <cprintf>
    do_yield();
  800808:	fadff0ef          	jal	ra,8007b4 <do_yield>
    if (kill(parent) == 0) {
  80080c:	00000797          	auipc	a5,0x0
  800810:	7f478793          	addi	a5,a5,2036 # 801000 <parent>
  800814:	439c                	lw	a5,0(a5)
  800816:	853e                	mv	a0,a5
  800818:	b3bff0ef          	jal	ra,800352 <kill>
  80081c:	87aa                	mv	a5,a0
  80081e:	ef85                	bnez	a5,800856 <work+0x62>
        cprintf("kill parent ok.\n");
  800820:	00000517          	auipc	a0,0x0
  800824:	4d850513          	addi	a0,a0,1240 # 800cf8 <error_string+0xe8>
  800828:	8e1ff0ef          	jal	ra,800108 <cprintf>
        do_yield();
  80082c:	f89ff0ef          	jal	ra,8007b4 <do_yield>
        if (kill(pid1) == 0) {
  800830:	00000797          	auipc	a5,0x0
  800834:	7d478793          	addi	a5,a5,2004 # 801004 <pid1>
  800838:	439c                	lw	a5,0(a5)
  80083a:	853e                	mv	a0,a5
  80083c:	b17ff0ef          	jal	ra,800352 <kill>
  800840:	87aa                	mv	a5,a0
  800842:	eb91                	bnez	a5,800856 <work+0x62>
            cprintf("kill child1 ok.\n");
  800844:	00000517          	auipc	a0,0x0
  800848:	4cc50513          	addi	a0,a0,1228 # 800d10 <error_string+0x100>
  80084c:	8bdff0ef          	jal	ra,800108 <cprintf>
            exit(0);
  800850:	4501                	li	a0,0
  800852:	a81ff0ef          	jal	ra,8002d2 <exit>
        }
    }
    exit(-1);
  800856:	557d                	li	a0,-1
  800858:	a7bff0ef          	jal	ra,8002d2 <exit>

000000000080085c <main>:
}

int
main(void) {
  80085c:	1141                	addi	sp,sp,-16
  80085e:	e406                	sd	ra,8(sp)
  800860:	e022                	sd	s0,0(sp)
  800862:	0800                	addi	s0,sp,16
    parent = getpid();
  800864:	b13ff0ef          	jal	ra,800376 <getpid>
  800868:	87aa                	mv	a5,a0
  80086a:	873e                	mv	a4,a5
  80086c:	00000797          	auipc	a5,0x0
  800870:	79478793          	addi	a5,a5,1940 # 801000 <parent>
  800874:	c398                	sw	a4,0(a5)
    if ((pid1 = fork()) == 0) {
  800876:	a83ff0ef          	jal	ra,8002f8 <fork>
  80087a:	87aa                	mv	a5,a0
  80087c:	873e                	mv	a4,a5
  80087e:	00000797          	auipc	a5,0x0
  800882:	78678793          	addi	a5,a5,1926 # 801004 <pid1>
  800886:	c398                	sw	a4,0(a5)
  800888:	00000797          	auipc	a5,0x0
  80088c:	77c78793          	addi	a5,a5,1916 # 801004 <pid1>
  800890:	439c                	lw	a5,0(a5)
  800892:	e399                	bnez	a5,800898 <main+0x3c>
        loop();
  800894:	f4bff0ef          	jal	ra,8007de <loop>
    }

    assert(pid1 > 0);
  800898:	00000797          	auipc	a5,0x0
  80089c:	76c78793          	addi	a5,a5,1900 # 801004 <pid1>
  8008a0:	439c                	lw	a5,0(a5)
  8008a2:	02f04263          	bgtz	a5,8008c6 <main+0x6a>
  8008a6:	00000697          	auipc	a3,0x0
  8008aa:	48268693          	addi	a3,a3,1154 # 800d28 <error_string+0x118>
  8008ae:	00000617          	auipc	a2,0x0
  8008b2:	48a60613          	addi	a2,a2,1162 # 800d38 <error_string+0x128>
  8008b6:	02c00593          	li	a1,44
  8008ba:	00000517          	auipc	a0,0x0
  8008be:	49650513          	addi	a0,a0,1174 # 800d50 <error_string+0x140>
  8008c2:	f64ff0ef          	jal	ra,800026 <__panic>

    if ((pid2 = fork()) == 0) {
  8008c6:	a33ff0ef          	jal	ra,8002f8 <fork>
  8008ca:	87aa                	mv	a5,a0
  8008cc:	873e                	mv	a4,a5
  8008ce:	00000797          	auipc	a5,0x0
  8008d2:	73a78793          	addi	a5,a5,1850 # 801008 <pid2>
  8008d6:	c398                	sw	a4,0(a5)
  8008d8:	00000797          	auipc	a5,0x0
  8008dc:	73078793          	addi	a5,a5,1840 # 801008 <pid2>
  8008e0:	439c                	lw	a5,0(a5)
  8008e2:	e399                	bnez	a5,8008e8 <main+0x8c>
        work();
  8008e4:	f11ff0ef          	jal	ra,8007f4 <work>
    }
    if (pid2 > 0) {
  8008e8:	00000797          	auipc	a5,0x0
  8008ec:	72078793          	addi	a5,a5,1824 # 801008 <pid2>
  8008f0:	439c                	lw	a5,0(a5)
  8008f2:	04f05363          	blez	a5,800938 <main+0xdc>
        cprintf("wait child 1.\n");
  8008f6:	00000517          	auipc	a0,0x0
  8008fa:	46a50513          	addi	a0,a0,1130 # 800d60 <error_string+0x150>
  8008fe:	80bff0ef          	jal	ra,800108 <cprintf>
        waitpid(pid1, NULL);
  800902:	00000797          	auipc	a5,0x0
  800906:	70278793          	addi	a5,a5,1794 # 801004 <pid1>
  80090a:	439c                	lw	a5,0(a5)
  80090c:	4581                	li	a1,0
  80090e:	853e                	mv	a0,a5
  800910:	a01ff0ef          	jal	ra,800310 <waitpid>
        panic("waitpid %d returns\n", pid1);
  800914:	00000797          	auipc	a5,0x0
  800918:	6f078793          	addi	a5,a5,1776 # 801004 <pid1>
  80091c:	439c                	lw	a5,0(a5)
  80091e:	86be                	mv	a3,a5
  800920:	00000617          	auipc	a2,0x0
  800924:	45060613          	addi	a2,a2,1104 # 800d70 <error_string+0x160>
  800928:	03400593          	li	a1,52
  80092c:	00000517          	auipc	a0,0x0
  800930:	42450513          	addi	a0,a0,1060 # 800d50 <error_string+0x140>
  800934:	ef2ff0ef          	jal	ra,800026 <__panic>
    }
    else {
        kill(pid1);
  800938:	00000797          	auipc	a5,0x0
  80093c:	6cc78793          	addi	a5,a5,1740 # 801004 <pid1>
  800940:	439c                	lw	a5,0(a5)
  800942:	853e                	mv	a0,a5
  800944:	a0fff0ef          	jal	ra,800352 <kill>
    }
    panic("FAIL: T.T\n");
  800948:	00000617          	auipc	a2,0x0
  80094c:	44060613          	addi	a2,a2,1088 # 800d88 <error_string+0x178>
  800950:	03900593          	li	a1,57
  800954:	00000517          	auipc	a0,0x0
  800958:	3fc50513          	addi	a0,a0,1020 # 800d50 <error_string+0x140>
  80095c:	ecaff0ef          	jal	ra,800026 <__panic>
