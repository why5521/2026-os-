
obj/__user_forktree.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	264000ef          	jal	ra,800284 <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800026:	1101                	addi	sp,sp,-32
  800028:	ec06                	sd	ra,24(sp)
  80002a:	e822                	sd	s0,16(sp)
  80002c:	1000                	addi	s0,sp,32
  80002e:	87aa                	mv	a5,a0
  800030:	feb43023          	sd	a1,-32(s0)
  800034:	fef42623          	sw	a5,-20(s0)
    sys_putc(c);
  800038:	fec42783          	lw	a5,-20(s0)
  80003c:	853e                	mv	a0,a5
  80003e:	1b8000ef          	jal	ra,8001f6 <sys_putc>
    (*cnt) ++;
  800042:	fe043783          	ld	a5,-32(s0)
  800046:	439c                	lw	a5,0(a5)
  800048:	2785                	addiw	a5,a5,1
  80004a:	0007871b          	sext.w	a4,a5
  80004e:	fe043783          	ld	a5,-32(s0)
  800052:	c398                	sw	a4,0(a5)
}
  800054:	0001                	nop
  800056:	60e2                	ld	ra,24(sp)
  800058:	6442                	ld	s0,16(sp)
  80005a:	6105                	addi	sp,sp,32
  80005c:	8082                	ret

000000000080005e <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int
vcprintf(const char *fmt, va_list ap) {
  80005e:	7179                	addi	sp,sp,-48
  800060:	f406                	sd	ra,40(sp)
  800062:	f022                	sd	s0,32(sp)
  800064:	1800                	addi	s0,sp,48
  800066:	fca43c23          	sd	a0,-40(s0)
  80006a:	fcb43823          	sd	a1,-48(s0)
    int cnt = 0;
  80006e:	fe042623          	sw	zero,-20(s0)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800072:	fec40793          	addi	a5,s0,-20
  800076:	fd043683          	ld	a3,-48(s0)
  80007a:	fd843603          	ld	a2,-40(s0)
  80007e:	85be                	mv	a1,a5
  800080:	00000517          	auipc	a0,0x0
  800084:	fa650513          	addi	a0,a0,-90 # 800026 <cputch>
  800088:	29e000ef          	jal	ra,800326 <vprintfmt>
    return cnt;
  80008c:	fec42783          	lw	a5,-20(s0)
}
  800090:	853e                	mv	a0,a5
  800092:	70a2                	ld	ra,40(sp)
  800094:	7402                	ld	s0,32(sp)
  800096:	6145                	addi	sp,sp,48
  800098:	8082                	ret

000000000080009a <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  80009a:	7159                	addi	sp,sp,-112
  80009c:	f406                	sd	ra,40(sp)
  80009e:	f022                	sd	s0,32(sp)
  8000a0:	1800                	addi	s0,sp,48
  8000a2:	fca43c23          	sd	a0,-40(s0)
  8000a6:	e40c                	sd	a1,8(s0)
  8000a8:	e810                	sd	a2,16(s0)
  8000aa:	ec14                	sd	a3,24(s0)
  8000ac:	f018                	sd	a4,32(s0)
  8000ae:	f41c                	sd	a5,40(s0)
  8000b0:	03043823          	sd	a6,48(s0)
  8000b4:	03143c23          	sd	a7,56(s0)
    va_list ap;

    va_start(ap, fmt);
  8000b8:	04040793          	addi	a5,s0,64
  8000bc:	fcf43823          	sd	a5,-48(s0)
  8000c0:	fd043783          	ld	a5,-48(s0)
  8000c4:	fc878793          	addi	a5,a5,-56
  8000c8:	fef43023          	sd	a5,-32(s0)
    int cnt = vcprintf(fmt, ap);
  8000cc:	fe043783          	ld	a5,-32(s0)
  8000d0:	85be                	mv	a1,a5
  8000d2:	fd843503          	ld	a0,-40(s0)
  8000d6:	f89ff0ef          	jal	ra,80005e <vcprintf>
  8000da:	87aa                	mv	a5,a0
  8000dc:	fef42623          	sw	a5,-20(s0)
    va_end(ap);

    return cnt;
  8000e0:	fec42783          	lw	a5,-20(s0)
}
  8000e4:	853e                	mv	a0,a5
  8000e6:	70a2                	ld	ra,40(sp)
  8000e8:	7402                	ld	s0,32(sp)
  8000ea:	6165                	addi	sp,sp,112
  8000ec:	8082                	ret

00000000008000ee <syscall>:
#include <syscall.h>

#define MAX_ARGS            5

static inline int
syscall(int64_t num, ...) {
  8000ee:	7135                	addi	sp,sp,-160
  8000f0:	eca2                	sd	s0,88(sp)
  8000f2:	1080                	addi	s0,sp,96
  8000f4:	faa43423          	sd	a0,-88(s0)
  8000f8:	e40c                	sd	a1,8(s0)
  8000fa:	e810                	sd	a2,16(s0)
  8000fc:	ec14                	sd	a3,24(s0)
  8000fe:	f018                	sd	a4,32(s0)
  800100:	f41c                	sd	a5,40(s0)
  800102:	03043823          	sd	a6,48(s0)
  800106:	03143c23          	sd	a7,56(s0)
    va_list ap;
    va_start(ap, num);
  80010a:	04040793          	addi	a5,s0,64
  80010e:	faf43023          	sd	a5,-96(s0)
  800112:	fa043783          	ld	a5,-96(s0)
  800116:	fc878793          	addi	a5,a5,-56
  80011a:	fef43023          	sd	a5,-32(s0)
    uint64_t a[MAX_ARGS];
    int i, ret;
    for (i = 0; i < MAX_ARGS; i ++) {
  80011e:	fe042623          	sw	zero,-20(s0)
  800122:	a02d                	j	80014c <syscall+0x5e>
        a[i] = va_arg(ap, uint64_t);
  800124:	fe043783          	ld	a5,-32(s0)
  800128:	00878713          	addi	a4,a5,8
  80012c:	fee43023          	sd	a4,-32(s0)
  800130:	6398                	ld	a4,0(a5)
  800132:	fec42783          	lw	a5,-20(s0)
  800136:	078e                	slli	a5,a5,0x3
  800138:	ff040693          	addi	a3,s0,-16
  80013c:	97b6                	add	a5,a5,a3
  80013e:	fce7b423          	sd	a4,-56(a5)
    for (i = 0; i < MAX_ARGS; i ++) {
  800142:	fec42783          	lw	a5,-20(s0)
  800146:	2785                	addiw	a5,a5,1
  800148:	fef42623          	sw	a5,-20(s0)
  80014c:	fec42783          	lw	a5,-20(s0)
  800150:	0007871b          	sext.w	a4,a5
  800154:	4791                	li	a5,4
  800156:	fce7d7e3          	bge	a5,a4,800124 <syscall+0x36>
    }
    va_end(ap);

    asm volatile (
  80015a:	fa843503          	ld	a0,-88(s0)
  80015e:	fb843583          	ld	a1,-72(s0)
  800162:	fc043603          	ld	a2,-64(s0)
  800166:	fc843683          	ld	a3,-56(s0)
  80016a:	fd043703          	ld	a4,-48(s0)
  80016e:	fd843783          	ld	a5,-40(s0)
  800172:	00000073          	ecall
  800176:	faa43a23          	sd	a0,-76(s0)
        "ecall\n"
        "sd a0, %0"
        : "=m" (ret)
        : "m"(num), "m"(a[0]), "m"(a[1]), "m"(a[2]), "m"(a[3]), "m"(a[4])
        :"memory");
    return ret;
  80017a:	fb442783          	lw	a5,-76(s0)
}
  80017e:	853e                	mv	a0,a5
  800180:	6466                	ld	s0,88(sp)
  800182:	610d                	addi	sp,sp,160
  800184:	8082                	ret

0000000000800186 <sys_exit>:

int
sys_exit(int64_t error_code) {
  800186:	1101                	addi	sp,sp,-32
  800188:	ec06                	sd	ra,24(sp)
  80018a:	e822                	sd	s0,16(sp)
  80018c:	1000                	addi	s0,sp,32
  80018e:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_exit, error_code);
  800192:	fe843583          	ld	a1,-24(s0)
  800196:	4505                	li	a0,1
  800198:	f57ff0ef          	jal	ra,8000ee <syscall>
  80019c:	87aa                	mv	a5,a0
}
  80019e:	853e                	mv	a0,a5
  8001a0:	60e2                	ld	ra,24(sp)
  8001a2:	6442                	ld	s0,16(sp)
  8001a4:	6105                	addi	sp,sp,32
  8001a6:	8082                	ret

00000000008001a8 <sys_fork>:

int
sys_fork(void) {
  8001a8:	1141                	addi	sp,sp,-16
  8001aa:	e406                	sd	ra,8(sp)
  8001ac:	e022                	sd	s0,0(sp)
  8001ae:	0800                	addi	s0,sp,16
    return syscall(SYS_fork);
  8001b0:	4509                	li	a0,2
  8001b2:	f3dff0ef          	jal	ra,8000ee <syscall>
  8001b6:	87aa                	mv	a5,a0
}
  8001b8:	853e                	mv	a0,a5
  8001ba:	60a2                	ld	ra,8(sp)
  8001bc:	6402                	ld	s0,0(sp)
  8001be:	0141                	addi	sp,sp,16
  8001c0:	8082                	ret

00000000008001c2 <sys_yield>:
sys_wait(int64_t pid, int *store) {
    return syscall(SYS_wait, pid, store);
}

int
sys_yield(void) {
  8001c2:	1141                	addi	sp,sp,-16
  8001c4:	e406                	sd	ra,8(sp)
  8001c6:	e022                	sd	s0,0(sp)
  8001c8:	0800                	addi	s0,sp,16
    return syscall(SYS_yield);
  8001ca:	4529                	li	a0,10
  8001cc:	f23ff0ef          	jal	ra,8000ee <syscall>
  8001d0:	87aa                	mv	a5,a0
}
  8001d2:	853e                	mv	a0,a5
  8001d4:	60a2                	ld	ra,8(sp)
  8001d6:	6402                	ld	s0,0(sp)
  8001d8:	0141                	addi	sp,sp,16
  8001da:	8082                	ret

00000000008001dc <sys_getpid>:
sys_kill(int64_t pid) {
    return syscall(SYS_kill, pid);
}

int
sys_getpid(void) {
  8001dc:	1141                	addi	sp,sp,-16
  8001de:	e406                	sd	ra,8(sp)
  8001e0:	e022                	sd	s0,0(sp)
  8001e2:	0800                	addi	s0,sp,16
    return syscall(SYS_getpid);
  8001e4:	4549                	li	a0,18
  8001e6:	f09ff0ef          	jal	ra,8000ee <syscall>
  8001ea:	87aa                	mv	a5,a0
}
  8001ec:	853e                	mv	a0,a5
  8001ee:	60a2                	ld	ra,8(sp)
  8001f0:	6402                	ld	s0,0(sp)
  8001f2:	0141                	addi	sp,sp,16
  8001f4:	8082                	ret

00000000008001f6 <sys_putc>:

int
sys_putc(int64_t c) {
  8001f6:	1101                	addi	sp,sp,-32
  8001f8:	ec06                	sd	ra,24(sp)
  8001fa:	e822                	sd	s0,16(sp)
  8001fc:	1000                	addi	s0,sp,32
  8001fe:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  800202:	fe843583          	ld	a1,-24(s0)
  800206:	4579                	li	a0,30
  800208:	ee7ff0ef          	jal	ra,8000ee <syscall>
  80020c:	87aa                	mv	a5,a0
}
  80020e:	853e                	mv	a0,a5
  800210:	60e2                	ld	ra,24(sp)
  800212:	6442                	ld	s0,16(sp)
  800214:	6105                	addi	sp,sp,32
  800216:	8082                	ret

0000000000800218 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800218:	1101                	addi	sp,sp,-32
  80021a:	ec06                	sd	ra,24(sp)
  80021c:	e822                	sd	s0,16(sp)
  80021e:	1000                	addi	s0,sp,32
  800220:	87aa                	mv	a5,a0
  800222:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  800226:	fec42783          	lw	a5,-20(s0)
  80022a:	853e                	mv	a0,a5
  80022c:	f5bff0ef          	jal	ra,800186 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800230:	00000517          	auipc	a0,0x0
  800234:	5c850513          	addi	a0,a0,1480 # 8007f8 <main+0x26>
  800238:	e63ff0ef          	jal	ra,80009a <cprintf>
    while (1);
  80023c:	a001                	j	80023c <exit+0x24>

000000000080023e <fork>:
}

int
fork(void) {
  80023e:	1141                	addi	sp,sp,-16
  800240:	e406                	sd	ra,8(sp)
  800242:	e022                	sd	s0,0(sp)
  800244:	0800                	addi	s0,sp,16
    return sys_fork();
  800246:	f63ff0ef          	jal	ra,8001a8 <sys_fork>
  80024a:	87aa                	mv	a5,a0
}
  80024c:	853e                	mv	a0,a5
  80024e:	60a2                	ld	ra,8(sp)
  800250:	6402                	ld	s0,0(sp)
  800252:	0141                	addi	sp,sp,16
  800254:	8082                	ret

0000000000800256 <yield>:
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
}

void
yield(void) {
  800256:	1141                	addi	sp,sp,-16
  800258:	e406                	sd	ra,8(sp)
  80025a:	e022                	sd	s0,0(sp)
  80025c:	0800                	addi	s0,sp,16
    sys_yield();
  80025e:	f65ff0ef          	jal	ra,8001c2 <sys_yield>
}
  800262:	0001                	nop
  800264:	60a2                	ld	ra,8(sp)
  800266:	6402                	ld	s0,0(sp)
  800268:	0141                	addi	sp,sp,16
  80026a:	8082                	ret

000000000080026c <getpid>:
kill(int pid) {
    return sys_kill(pid);
}

int
getpid(void) {
  80026c:	1141                	addi	sp,sp,-16
  80026e:	e406                	sd	ra,8(sp)
  800270:	e022                	sd	s0,0(sp)
  800272:	0800                	addi	s0,sp,16
    return sys_getpid();
  800274:	f69ff0ef          	jal	ra,8001dc <sys_getpid>
  800278:	87aa                	mv	a5,a0
}
  80027a:	853e                	mv	a0,a5
  80027c:	60a2                	ld	ra,8(sp)
  80027e:	6402                	ld	s0,0(sp)
  800280:	0141                	addi	sp,sp,16
  800282:	8082                	ret

0000000000800284 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800284:	1101                	addi	sp,sp,-32
  800286:	ec06                	sd	ra,24(sp)
  800288:	e822                	sd	s0,16(sp)
  80028a:	1000                	addi	s0,sp,32
    int ret = main();
  80028c:	546000ef          	jal	ra,8007d2 <main>
  800290:	87aa                	mv	a5,a0
  800292:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  800296:	fec42783          	lw	a5,-20(s0)
  80029a:	853e                	mv	a0,a5
  80029c:	f7dff0ef          	jal	ra,800218 <exit>

00000000008002a0 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8002a0:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8002a4:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8002a6:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8002aa:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8002ac:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8002b0:	f022                	sd	s0,32(sp)
  8002b2:	ec26                	sd	s1,24(sp)
  8002b4:	e84a                	sd	s2,16(sp)
  8002b6:	f406                	sd	ra,40(sp)
  8002b8:	e44e                	sd	s3,8(sp)
  8002ba:	84aa                	mv	s1,a0
  8002bc:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8002be:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  8002c2:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8002c4:	03067e63          	bgeu	a2,a6,800300 <printnum+0x60>
  8002c8:	89be                	mv	s3,a5
        while (-- width > 0)
  8002ca:	00805763          	blez	s0,8002d8 <printnum+0x38>
  8002ce:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8002d0:	85ca                	mv	a1,s2
  8002d2:	854e                	mv	a0,s3
  8002d4:	9482                	jalr	s1
        while (-- width > 0)
  8002d6:	fc65                	bnez	s0,8002ce <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8002d8:	1a02                	slli	s4,s4,0x20
  8002da:	00000797          	auipc	a5,0x0
  8002de:	53678793          	addi	a5,a5,1334 # 800810 <main+0x3e>
  8002e2:	020a5a13          	srli	s4,s4,0x20
  8002e6:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8002e8:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8002ea:	000a4503          	lbu	a0,0(s4)
}
  8002ee:	70a2                	ld	ra,40(sp)
  8002f0:	69a2                	ld	s3,8(sp)
  8002f2:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8002f4:	85ca                	mv	a1,s2
  8002f6:	87a6                	mv	a5,s1
}
  8002f8:	6942                	ld	s2,16(sp)
  8002fa:	64e2                	ld	s1,24(sp)
  8002fc:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8002fe:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800300:	03065633          	divu	a2,a2,a6
  800304:	8722                	mv	a4,s0
  800306:	f9bff0ef          	jal	ra,8002a0 <printnum>
  80030a:	b7f9                	j	8002d8 <printnum+0x38>

000000000080030c <sprintputch>:
 * @ch:         the character will be printed
 * @b:          the buffer to place the character @ch
 * */
static void
sprintputch(int ch, struct sprintbuf *b) {
    b->cnt ++;
  80030c:	499c                	lw	a5,16(a1)
    if (b->buf < b->ebuf) {
  80030e:	6198                	ld	a4,0(a1)
  800310:	6594                	ld	a3,8(a1)
    b->cnt ++;
  800312:	2785                	addiw	a5,a5,1
  800314:	c99c                	sw	a5,16(a1)
    if (b->buf < b->ebuf) {
  800316:	00d77763          	bgeu	a4,a3,800324 <sprintputch+0x18>
        *b->buf ++ = ch;
  80031a:	00170793          	addi	a5,a4,1
  80031e:	e19c                	sd	a5,0(a1)
  800320:	00a70023          	sb	a0,0(a4)
    }
}
  800324:	8082                	ret

0000000000800326 <vprintfmt>:
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800326:	7119                	addi	sp,sp,-128
  800328:	f4a6                	sd	s1,104(sp)
  80032a:	f0ca                	sd	s2,96(sp)
  80032c:	ecce                	sd	s3,88(sp)
  80032e:	e8d2                	sd	s4,80(sp)
  800330:	e4d6                	sd	s5,72(sp)
  800332:	e0da                	sd	s6,64(sp)
  800334:	fc5e                	sd	s7,56(sp)
  800336:	f06a                	sd	s10,32(sp)
  800338:	fc86                	sd	ra,120(sp)
  80033a:	f8a2                	sd	s0,112(sp)
  80033c:	f862                	sd	s8,48(sp)
  80033e:	f466                	sd	s9,40(sp)
  800340:	ec6e                	sd	s11,24(sp)
  800342:	892a                	mv	s2,a0
  800344:	84ae                	mv	s1,a1
  800346:	8d32                	mv	s10,a2
  800348:	8a36                	mv	s4,a3
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80034a:	02500993          	li	s3,37
        width = precision = -1;
  80034e:	5b7d                	li	s6,-1
  800350:	00000a97          	auipc	s5,0x0
  800354:	4f4a8a93          	addi	s5,s5,1268 # 800844 <main+0x72>
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800358:	00000b97          	auipc	s7,0x0
  80035c:	708b8b93          	addi	s7,s7,1800 # 800a60 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800360:	000d4503          	lbu	a0,0(s10)
  800364:	001d0413          	addi	s0,s10,1
  800368:	01350a63          	beq	a0,s3,80037c <vprintfmt+0x56>
            if (ch == '\0') {
  80036c:	c121                	beqz	a0,8003ac <vprintfmt+0x86>
            putch(ch, putdat);
  80036e:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800370:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800372:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800374:	fff44503          	lbu	a0,-1(s0)
  800378:	ff351ae3          	bne	a0,s3,80036c <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  80037c:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800380:	02000793          	li	a5,32
        lflag = altflag = 0;
  800384:	4c81                	li	s9,0
  800386:	4881                	li	a7,0
        width = precision = -1;
  800388:	5c7d                	li	s8,-1
  80038a:	5dfd                	li	s11,-1
  80038c:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800390:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800392:	fdd6059b          	addiw	a1,a2,-35
  800396:	0ff5f593          	zext.b	a1,a1
  80039a:	00140d13          	addi	s10,s0,1
  80039e:	04b56263          	bltu	a0,a1,8003e2 <vprintfmt+0xbc>
  8003a2:	058a                	slli	a1,a1,0x2
  8003a4:	95d6                	add	a1,a1,s5
  8003a6:	4194                	lw	a3,0(a1)
  8003a8:	96d6                	add	a3,a3,s5
  8003aa:	8682                	jr	a3
}
  8003ac:	70e6                	ld	ra,120(sp)
  8003ae:	7446                	ld	s0,112(sp)
  8003b0:	74a6                	ld	s1,104(sp)
  8003b2:	7906                	ld	s2,96(sp)
  8003b4:	69e6                	ld	s3,88(sp)
  8003b6:	6a46                	ld	s4,80(sp)
  8003b8:	6aa6                	ld	s5,72(sp)
  8003ba:	6b06                	ld	s6,64(sp)
  8003bc:	7be2                	ld	s7,56(sp)
  8003be:	7c42                	ld	s8,48(sp)
  8003c0:	7ca2                	ld	s9,40(sp)
  8003c2:	7d02                	ld	s10,32(sp)
  8003c4:	6de2                	ld	s11,24(sp)
  8003c6:	6109                	addi	sp,sp,128
  8003c8:	8082                	ret
            padc = '0';
  8003ca:	87b2                	mv	a5,a2
            goto reswitch;
  8003cc:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8003d0:	846a                	mv	s0,s10
  8003d2:	00140d13          	addi	s10,s0,1
  8003d6:	fdd6059b          	addiw	a1,a2,-35
  8003da:	0ff5f593          	zext.b	a1,a1
  8003de:	fcb572e3          	bgeu	a0,a1,8003a2 <vprintfmt+0x7c>
            putch('%', putdat);
  8003e2:	85a6                	mv	a1,s1
  8003e4:	02500513          	li	a0,37
  8003e8:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8003ea:	fff44783          	lbu	a5,-1(s0)
  8003ee:	8d22                	mv	s10,s0
  8003f0:	f73788e3          	beq	a5,s3,800360 <vprintfmt+0x3a>
  8003f4:	ffed4783          	lbu	a5,-2(s10)
  8003f8:	1d7d                	addi	s10,s10,-1
  8003fa:	ff379de3          	bne	a5,s3,8003f4 <vprintfmt+0xce>
  8003fe:	b78d                	j	800360 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800400:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  800404:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800408:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  80040a:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  80040e:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800412:	02d86463          	bltu	a6,a3,80043a <vprintfmt+0x114>
                ch = *fmt;
  800416:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  80041a:	002c169b          	slliw	a3,s8,0x2
  80041e:	0186873b          	addw	a4,a3,s8
  800422:	0017171b          	slliw	a4,a4,0x1
  800426:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  800428:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  80042c:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  80042e:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  800432:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800436:	fed870e3          	bgeu	a6,a3,800416 <vprintfmt+0xf0>
            if (width < 0)
  80043a:	f40ddce3          	bgez	s11,800392 <vprintfmt+0x6c>
                width = precision, precision = -1;
  80043e:	8de2                	mv	s11,s8
  800440:	5c7d                	li	s8,-1
  800442:	bf81                	j	800392 <vprintfmt+0x6c>
            if (width < 0)
  800444:	fffdc693          	not	a3,s11
  800448:	96fd                	srai	a3,a3,0x3f
  80044a:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  80044e:	00144603          	lbu	a2,1(s0)
  800452:	2d81                	sext.w	s11,s11
  800454:	846a                	mv	s0,s10
            goto reswitch;
  800456:	bf35                	j	800392 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  800458:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80045c:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800460:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800462:	846a                	mv	s0,s10
            goto process_precision;
  800464:	bfd9                	j	80043a <vprintfmt+0x114>
    if (lflag >= 2) {
  800466:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800468:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80046c:	01174463          	blt	a4,a7,800474 <vprintfmt+0x14e>
    else if (lflag) {
  800470:	1a088e63          	beqz	a7,80062c <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  800474:	000a3603          	ld	a2,0(s4)
  800478:	46c1                	li	a3,16
  80047a:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  80047c:	2781                	sext.w	a5,a5
  80047e:	876e                	mv	a4,s11
  800480:	85a6                	mv	a1,s1
  800482:	854a                	mv	a0,s2
  800484:	e1dff0ef          	jal	ra,8002a0 <printnum>
            break;
  800488:	bde1                	j	800360 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  80048a:	000a2503          	lw	a0,0(s4)
  80048e:	85a6                	mv	a1,s1
  800490:	0a21                	addi	s4,s4,8
  800492:	9902                	jalr	s2
            break;
  800494:	b5f1                	j	800360 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800496:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800498:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80049c:	01174463          	blt	a4,a7,8004a4 <vprintfmt+0x17e>
    else if (lflag) {
  8004a0:	18088163          	beqz	a7,800622 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  8004a4:	000a3603          	ld	a2,0(s4)
  8004a8:	46a9                	li	a3,10
  8004aa:	8a2e                	mv	s4,a1
  8004ac:	bfc1                	j	80047c <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  8004ae:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  8004b2:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  8004b4:	846a                	mv	s0,s10
            goto reswitch;
  8004b6:	bdf1                	j	800392 <vprintfmt+0x6c>
            putch(ch, putdat);
  8004b8:	85a6                	mv	a1,s1
  8004ba:	02500513          	li	a0,37
  8004be:	9902                	jalr	s2
            break;
  8004c0:	b545                	j	800360 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  8004c2:	00144603          	lbu	a2,1(s0)
            lflag ++;
  8004c6:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  8004c8:	846a                	mv	s0,s10
            goto reswitch;
  8004ca:	b5e1                	j	800392 <vprintfmt+0x6c>
    if (lflag >= 2) {
  8004cc:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8004ce:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8004d2:	01174463          	blt	a4,a7,8004da <vprintfmt+0x1b4>
    else if (lflag) {
  8004d6:	14088163          	beqz	a7,800618 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  8004da:	000a3603          	ld	a2,0(s4)
  8004de:	46a1                	li	a3,8
  8004e0:	8a2e                	mv	s4,a1
  8004e2:	bf69                	j	80047c <vprintfmt+0x156>
            putch('0', putdat);
  8004e4:	03000513          	li	a0,48
  8004e8:	85a6                	mv	a1,s1
  8004ea:	e03e                	sd	a5,0(sp)
  8004ec:	9902                	jalr	s2
            putch('x', putdat);
  8004ee:	85a6                	mv	a1,s1
  8004f0:	07800513          	li	a0,120
  8004f4:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8004f6:	0a21                	addi	s4,s4,8
            goto number;
  8004f8:	6782                	ld	a5,0(sp)
  8004fa:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8004fc:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800500:	bfb5                	j	80047c <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800502:	000a3403          	ld	s0,0(s4)
  800506:	008a0713          	addi	a4,s4,8
  80050a:	e03a                	sd	a4,0(sp)
  80050c:	14040263          	beqz	s0,800650 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800510:	0fb05763          	blez	s11,8005fe <vprintfmt+0x2d8>
  800514:	02d00693          	li	a3,45
  800518:	0cd79163          	bne	a5,a3,8005da <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80051c:	00044783          	lbu	a5,0(s0)
  800520:	0007851b          	sext.w	a0,a5
  800524:	cf85                	beqz	a5,80055c <vprintfmt+0x236>
  800526:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  80052a:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80052e:	000c4563          	bltz	s8,800538 <vprintfmt+0x212>
  800532:	3c7d                	addiw	s8,s8,-1
  800534:	036c0263          	beq	s8,s6,800558 <vprintfmt+0x232>
                    putch('?', putdat);
  800538:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  80053a:	0e0c8e63          	beqz	s9,800636 <vprintfmt+0x310>
  80053e:	3781                	addiw	a5,a5,-32
  800540:	0ef47b63          	bgeu	s0,a5,800636 <vprintfmt+0x310>
                    putch('?', putdat);
  800544:	03f00513          	li	a0,63
  800548:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80054a:	000a4783          	lbu	a5,0(s4)
  80054e:	3dfd                	addiw	s11,s11,-1
  800550:	0a05                	addi	s4,s4,1
  800552:	0007851b          	sext.w	a0,a5
  800556:	ffe1                	bnez	a5,80052e <vprintfmt+0x208>
            for (; width > 0; width --) {
  800558:	01b05963          	blez	s11,80056a <vprintfmt+0x244>
  80055c:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  80055e:	85a6                	mv	a1,s1
  800560:	02000513          	li	a0,32
  800564:	9902                	jalr	s2
            for (; width > 0; width --) {
  800566:	fe0d9be3          	bnez	s11,80055c <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  80056a:	6a02                	ld	s4,0(sp)
  80056c:	bbd5                	j	800360 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80056e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800570:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  800574:	01174463          	blt	a4,a7,80057c <vprintfmt+0x256>
    else if (lflag) {
  800578:	08088d63          	beqz	a7,800612 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  80057c:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800580:	0a044d63          	bltz	s0,80063a <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800584:	8622                	mv	a2,s0
  800586:	8a66                	mv	s4,s9
  800588:	46a9                	li	a3,10
  80058a:	bdcd                	j	80047c <vprintfmt+0x156>
            err = va_arg(ap, int);
  80058c:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800590:	4761                	li	a4,24
            err = va_arg(ap, int);
  800592:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800594:	41f7d69b          	sraiw	a3,a5,0x1f
  800598:	8fb5                	xor	a5,a5,a3
  80059a:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80059e:	02d74163          	blt	a4,a3,8005c0 <vprintfmt+0x29a>
  8005a2:	00369793          	slli	a5,a3,0x3
  8005a6:	97de                	add	a5,a5,s7
  8005a8:	639c                	ld	a5,0(a5)
  8005aa:	cb99                	beqz	a5,8005c0 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  8005ac:	86be                	mv	a3,a5
  8005ae:	00000617          	auipc	a2,0x0
  8005b2:	29260613          	addi	a2,a2,658 # 800840 <main+0x6e>
  8005b6:	85a6                	mv	a1,s1
  8005b8:	854a                	mv	a0,s2
  8005ba:	0ce000ef          	jal	ra,800688 <printfmt>
  8005be:	b34d                	j	800360 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  8005c0:	00000617          	auipc	a2,0x0
  8005c4:	27060613          	addi	a2,a2,624 # 800830 <main+0x5e>
  8005c8:	85a6                	mv	a1,s1
  8005ca:	854a                	mv	a0,s2
  8005cc:	0bc000ef          	jal	ra,800688 <printfmt>
  8005d0:	bb41                	j	800360 <vprintfmt+0x3a>
                p = "(null)";
  8005d2:	00000417          	auipc	s0,0x0
  8005d6:	25640413          	addi	s0,s0,598 # 800828 <main+0x56>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8005da:	85e2                	mv	a1,s8
  8005dc:	8522                	mv	a0,s0
  8005de:	e43e                	sd	a5,8(sp)
  8005e0:	128000ef          	jal	ra,800708 <strnlen>
  8005e4:	40ad8dbb          	subw	s11,s11,a0
  8005e8:	01b05b63          	blez	s11,8005fe <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8005ec:	67a2                	ld	a5,8(sp)
  8005ee:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8005f2:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8005f4:	85a6                	mv	a1,s1
  8005f6:	8552                	mv	a0,s4
  8005f8:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8005fa:	fe0d9ce3          	bnez	s11,8005f2 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005fe:	00044783          	lbu	a5,0(s0)
  800602:	00140a13          	addi	s4,s0,1
  800606:	0007851b          	sext.w	a0,a5
  80060a:	d3a5                	beqz	a5,80056a <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  80060c:	05e00413          	li	s0,94
  800610:	bf39                	j	80052e <vprintfmt+0x208>
        return va_arg(*ap, int);
  800612:	000a2403          	lw	s0,0(s4)
  800616:	b7ad                	j	800580 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  800618:	000a6603          	lwu	a2,0(s4)
  80061c:	46a1                	li	a3,8
  80061e:	8a2e                	mv	s4,a1
  800620:	bdb1                	j	80047c <vprintfmt+0x156>
  800622:	000a6603          	lwu	a2,0(s4)
  800626:	46a9                	li	a3,10
  800628:	8a2e                	mv	s4,a1
  80062a:	bd89                	j	80047c <vprintfmt+0x156>
  80062c:	000a6603          	lwu	a2,0(s4)
  800630:	46c1                	li	a3,16
  800632:	8a2e                	mv	s4,a1
  800634:	b5a1                	j	80047c <vprintfmt+0x156>
                    putch(ch, putdat);
  800636:	9902                	jalr	s2
  800638:	bf09                	j	80054a <vprintfmt+0x224>
                putch('-', putdat);
  80063a:	85a6                	mv	a1,s1
  80063c:	02d00513          	li	a0,45
  800640:	e03e                	sd	a5,0(sp)
  800642:	9902                	jalr	s2
                num = -(long long)num;
  800644:	6782                	ld	a5,0(sp)
  800646:	8a66                	mv	s4,s9
  800648:	40800633          	neg	a2,s0
  80064c:	46a9                	li	a3,10
  80064e:	b53d                	j	80047c <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800650:	03b05163          	blez	s11,800672 <vprintfmt+0x34c>
  800654:	02d00693          	li	a3,45
  800658:	f6d79de3          	bne	a5,a3,8005d2 <vprintfmt+0x2ac>
                p = "(null)";
  80065c:	00000417          	auipc	s0,0x0
  800660:	1cc40413          	addi	s0,s0,460 # 800828 <main+0x56>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800664:	02800793          	li	a5,40
  800668:	02800513          	li	a0,40
  80066c:	00140a13          	addi	s4,s0,1
  800670:	bd6d                	j	80052a <vprintfmt+0x204>
  800672:	00000a17          	auipc	s4,0x0
  800676:	1b7a0a13          	addi	s4,s4,439 # 800829 <main+0x57>
  80067a:	02800513          	li	a0,40
  80067e:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800682:	05e00413          	li	s0,94
  800686:	b565                	j	80052e <vprintfmt+0x208>

0000000000800688 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800688:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80068a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80068e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800690:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800692:	ec06                	sd	ra,24(sp)
  800694:	f83a                	sd	a4,48(sp)
  800696:	fc3e                	sd	a5,56(sp)
  800698:	e0c2                	sd	a6,64(sp)
  80069a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80069c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80069e:	c89ff0ef          	jal	ra,800326 <vprintfmt>
}
  8006a2:	60e2                	ld	ra,24(sp)
  8006a4:	6161                	addi	sp,sp,80
  8006a6:	8082                	ret

00000000008006a8 <snprintf>:
 * @str:        the buffer to place the result into
 * @size:       the size of buffer, including the trailing null space
 * @fmt:        the format string to use
 * */
int
snprintf(char *str, size_t size, const char *fmt, ...) {
  8006a8:	711d                	addi	sp,sp,-96
 * Call this function if you are already dealing with a va_list.
 * Or you probably want snprintf() instead.
 * */
int
vsnprintf(char *str, size_t size, const char *fmt, va_list ap) {
    struct sprintbuf b = {str, str + size - 1, 0};
  8006aa:	15fd                	addi	a1,a1,-1
    va_start(ap, fmt);
  8006ac:	03810313          	addi	t1,sp,56
    struct sprintbuf b = {str, str + size - 1, 0};
  8006b0:	95aa                	add	a1,a1,a0
snprintf(char *str, size_t size, const char *fmt, ...) {
  8006b2:	f406                	sd	ra,40(sp)
  8006b4:	fc36                	sd	a3,56(sp)
  8006b6:	e0ba                	sd	a4,64(sp)
  8006b8:	e4be                	sd	a5,72(sp)
  8006ba:	e8c2                	sd	a6,80(sp)
  8006bc:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  8006be:	e01a                	sd	t1,0(sp)
    struct sprintbuf b = {str, str + size - 1, 0};
  8006c0:	e42a                	sd	a0,8(sp)
  8006c2:	e82e                	sd	a1,16(sp)
  8006c4:	cc02                	sw	zero,24(sp)
    if (str == NULL || b.buf > b.ebuf) {
  8006c6:	c115                	beqz	a0,8006ea <snprintf+0x42>
  8006c8:	02a5e163          	bltu	a1,a0,8006ea <snprintf+0x42>
        return -E_INVAL;
    }
    // print the string to the buffer
    vprintfmt((void*)sprintputch, &b, fmt, ap);
  8006cc:	00000517          	auipc	a0,0x0
  8006d0:	c4050513          	addi	a0,a0,-960 # 80030c <sprintputch>
  8006d4:	869a                	mv	a3,t1
  8006d6:	002c                	addi	a1,sp,8
  8006d8:	c4fff0ef          	jal	ra,800326 <vprintfmt>
    // null terminate the buffer
    *b.buf = '\0';
  8006dc:	67a2                	ld	a5,8(sp)
  8006de:	00078023          	sb	zero,0(a5)
    return b.cnt;
  8006e2:	4562                	lw	a0,24(sp)
}
  8006e4:	70a2                	ld	ra,40(sp)
  8006e6:	6125                	addi	sp,sp,96
  8006e8:	8082                	ret
        return -E_INVAL;
  8006ea:	5575                	li	a0,-3
  8006ec:	bfe5                	j	8006e4 <snprintf+0x3c>

00000000008006ee <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
  8006ee:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
  8006f2:	872a                	mv	a4,a0
    size_t cnt = 0;
  8006f4:	4501                	li	a0,0
    while (*s ++ != '\0') {
  8006f6:	cb81                	beqz	a5,800706 <strlen+0x18>
        cnt ++;
  8006f8:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
  8006fa:	00a707b3          	add	a5,a4,a0
  8006fe:	0007c783          	lbu	a5,0(a5)
  800702:	fbfd                	bnez	a5,8006f8 <strlen+0xa>
  800704:	8082                	ret
    }
    return cnt;
}
  800706:	8082                	ret

0000000000800708 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800708:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80070a:	e589                	bnez	a1,800714 <strnlen+0xc>
  80070c:	a811                	j	800720 <strnlen+0x18>
        cnt ++;
  80070e:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800710:	00f58863          	beq	a1,a5,800720 <strnlen+0x18>
  800714:	00f50733          	add	a4,a0,a5
  800718:	00074703          	lbu	a4,0(a4)
  80071c:	fb6d                	bnez	a4,80070e <strnlen+0x6>
  80071e:	85be                	mv	a1,a5
    }
    return cnt;
}
  800720:	852e                	mv	a0,a1
  800722:	8082                	ret

0000000000800724 <forkchild>:
#define DEPTH 4

void forktree(const char *cur);

void
forkchild(const char *cur, char branch) {
  800724:	7179                	addi	sp,sp,-48
  800726:	f406                	sd	ra,40(sp)
  800728:	f022                	sd	s0,32(sp)
  80072a:	1800                	addi	s0,sp,48
  80072c:	fca43c23          	sd	a0,-40(s0)
  800730:	87ae                	mv	a5,a1
  800732:	fcf40ba3          	sb	a5,-41(s0)
    char nxt[DEPTH + 1];

    if (strlen(cur) >= DEPTH)
  800736:	fd843503          	ld	a0,-40(s0)
  80073a:	fb5ff0ef          	jal	ra,8006ee <strlen>
  80073e:	872a                	mv	a4,a0
  800740:	478d                	li	a5,3
  800742:	04e7e063          	bltu	a5,a4,800782 <forkchild+0x5e>
        return;

    snprintf(nxt, DEPTH + 1, "%s%c", cur, branch);
  800746:	fd744783          	lbu	a5,-41(s0)
  80074a:	0007871b          	sext.w	a4,a5
  80074e:	fe840793          	addi	a5,s0,-24
  800752:	fd843683          	ld	a3,-40(s0)
  800756:	00000617          	auipc	a2,0x0
  80075a:	3d260613          	addi	a2,a2,978 # 800b28 <error_string+0xc8>
  80075e:	4595                	li	a1,5
  800760:	853e                	mv	a0,a5
  800762:	f47ff0ef          	jal	ra,8006a8 <snprintf>
    if (fork() == 0) {
  800766:	ad9ff0ef          	jal	ra,80023e <fork>
  80076a:	87aa                	mv	a5,a0
  80076c:	ef81                	bnez	a5,800784 <forkchild+0x60>
        forktree(nxt);
  80076e:	fe840793          	addi	a5,s0,-24
  800772:	853e                	mv	a0,a5
  800774:	018000ef          	jal	ra,80078c <forktree>
        yield();
  800778:	adfff0ef          	jal	ra,800256 <yield>
        exit(0);
  80077c:	4501                	li	a0,0
  80077e:	a9bff0ef          	jal	ra,800218 <exit>
        return;
  800782:	0001                	nop
    }
}
  800784:	70a2                	ld	ra,40(sp)
  800786:	7402                	ld	s0,32(sp)
  800788:	6145                	addi	sp,sp,48
  80078a:	8082                	ret

000000000080078c <forktree>:

void
forktree(const char *cur) {
  80078c:	1101                	addi	sp,sp,-32
  80078e:	ec06                	sd	ra,24(sp)
  800790:	e822                	sd	s0,16(sp)
  800792:	1000                	addi	s0,sp,32
  800794:	fea43423          	sd	a0,-24(s0)
    cprintf("%04x: I am '%s'\n", getpid(), cur);
  800798:	ad5ff0ef          	jal	ra,80026c <getpid>
  80079c:	87aa                	mv	a5,a0
  80079e:	fe843603          	ld	a2,-24(s0)
  8007a2:	85be                	mv	a1,a5
  8007a4:	00000517          	auipc	a0,0x0
  8007a8:	38c50513          	addi	a0,a0,908 # 800b30 <error_string+0xd0>
  8007ac:	8efff0ef          	jal	ra,80009a <cprintf>

    forkchild(cur, '0');
  8007b0:	03000593          	li	a1,48
  8007b4:	fe843503          	ld	a0,-24(s0)
  8007b8:	f6dff0ef          	jal	ra,800724 <forkchild>
    forkchild(cur, '1');
  8007bc:	03100593          	li	a1,49
  8007c0:	fe843503          	ld	a0,-24(s0)
  8007c4:	f61ff0ef          	jal	ra,800724 <forkchild>
}
  8007c8:	0001                	nop
  8007ca:	60e2                	ld	ra,24(sp)
  8007cc:	6442                	ld	s0,16(sp)
  8007ce:	6105                	addi	sp,sp,32
  8007d0:	8082                	ret

00000000008007d2 <main>:

int
main(void) {
  8007d2:	1141                	addi	sp,sp,-16
  8007d4:	e406                	sd	ra,8(sp)
  8007d6:	e022                	sd	s0,0(sp)
  8007d8:	0800                	addi	s0,sp,16
    forktree("");
  8007da:	00000517          	auipc	a0,0x0
  8007de:	36e50513          	addi	a0,a0,878 # 800b48 <error_string+0xe8>
  8007e2:	fabff0ef          	jal	ra,80078c <forktree>
    return 0;
  8007e6:	4781                	li	a5,0
}
  8007e8:	853e                	mv	a0,a5
  8007ea:	60a2                	ld	ra,8(sp)
  8007ec:	6402                	ld	s0,0(sp)
  8007ee:	0141                	addi	sp,sp,16
  8007f0:	8082                	ret
