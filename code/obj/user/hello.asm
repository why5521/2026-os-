
obj/__user_hello.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	202000ef          	jal	ra,800222 <umain>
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
  80003e:	184000ef          	jal	ra,8001c2 <sys_putc>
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
  800088:	222000ef          	jal	ra,8002aa <vprintfmt>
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

00000000008001a8 <sys_getpid>:
sys_kill(int64_t pid) {
    return syscall(SYS_kill, pid);
}

int
sys_getpid(void) {
  8001a8:	1141                	addi	sp,sp,-16
  8001aa:	e406                	sd	ra,8(sp)
  8001ac:	e022                	sd	s0,0(sp)
  8001ae:	0800                	addi	s0,sp,16
    return syscall(SYS_getpid);
  8001b0:	4549                	li	a0,18
  8001b2:	f3dff0ef          	jal	ra,8000ee <syscall>
  8001b6:	87aa                	mv	a5,a0
}
  8001b8:	853e                	mv	a0,a5
  8001ba:	60a2                	ld	ra,8(sp)
  8001bc:	6402                	ld	s0,0(sp)
  8001be:	0141                	addi	sp,sp,16
  8001c0:	8082                	ret

00000000008001c2 <sys_putc>:

int
sys_putc(int64_t c) {
  8001c2:	1101                	addi	sp,sp,-32
  8001c4:	ec06                	sd	ra,24(sp)
  8001c6:	e822                	sd	s0,16(sp)
  8001c8:	1000                	addi	s0,sp,32
  8001ca:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  8001ce:	fe843583          	ld	a1,-24(s0)
  8001d2:	4579                	li	a0,30
  8001d4:	f1bff0ef          	jal	ra,8000ee <syscall>
  8001d8:	87aa                	mv	a5,a0
}
  8001da:	853e                	mv	a0,a5
  8001dc:	60e2                	ld	ra,24(sp)
  8001de:	6442                	ld	s0,16(sp)
  8001e0:	6105                	addi	sp,sp,32
  8001e2:	8082                	ret

00000000008001e4 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8001e4:	1101                	addi	sp,sp,-32
  8001e6:	ec06                	sd	ra,24(sp)
  8001e8:	e822                	sd	s0,16(sp)
  8001ea:	1000                	addi	s0,sp,32
  8001ec:	87aa                	mv	a5,a0
  8001ee:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  8001f2:	fec42783          	lw	a5,-20(s0)
  8001f6:	853e                	mv	a0,a5
  8001f8:	f8fff0ef          	jal	ra,800186 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8001fc:	00000517          	auipc	a0,0x0
  800200:	48c50513          	addi	a0,a0,1164 # 800688 <main+0x40>
  800204:	e97ff0ef          	jal	ra,80009a <cprintf>
    while (1);
  800208:	a001                	j	800208 <exit+0x24>

000000000080020a <getpid>:
kill(int pid) {
    return sys_kill(pid);
}

int
getpid(void) {
  80020a:	1141                	addi	sp,sp,-16
  80020c:	e406                	sd	ra,8(sp)
  80020e:	e022                	sd	s0,0(sp)
  800210:	0800                	addi	s0,sp,16
    return sys_getpid();
  800212:	f97ff0ef          	jal	ra,8001a8 <sys_getpid>
  800216:	87aa                	mv	a5,a0
}
  800218:	853e                	mv	a0,a5
  80021a:	60a2                	ld	ra,8(sp)
  80021c:	6402                	ld	s0,0(sp)
  80021e:	0141                	addi	sp,sp,16
  800220:	8082                	ret

0000000000800222 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800222:	1101                	addi	sp,sp,-32
  800224:	ec06                	sd	ra,24(sp)
  800226:	e822                	sd	s0,16(sp)
  800228:	1000                	addi	s0,sp,32
    int ret = main();
  80022a:	41e000ef          	jal	ra,800648 <main>
  80022e:	87aa                	mv	a5,a0
  800230:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  800234:	fec42783          	lw	a5,-20(s0)
  800238:	853e                	mv	a0,a5
  80023a:	fabff0ef          	jal	ra,8001e4 <exit>

000000000080023e <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  80023e:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800242:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800244:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800248:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80024a:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  80024e:	f022                	sd	s0,32(sp)
  800250:	ec26                	sd	s1,24(sp)
  800252:	e84a                	sd	s2,16(sp)
  800254:	f406                	sd	ra,40(sp)
  800256:	e44e                	sd	s3,8(sp)
  800258:	84aa                	mv	s1,a0
  80025a:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80025c:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800260:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800262:	03067e63          	bgeu	a2,a6,80029e <printnum+0x60>
  800266:	89be                	mv	s3,a5
        while (-- width > 0)
  800268:	00805763          	blez	s0,800276 <printnum+0x38>
  80026c:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80026e:	85ca                	mv	a1,s2
  800270:	854e                	mv	a0,s3
  800272:	9482                	jalr	s1
        while (-- width > 0)
  800274:	fc65                	bnez	s0,80026c <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800276:	1a02                	slli	s4,s4,0x20
  800278:	00000797          	auipc	a5,0x0
  80027c:	42878793          	addi	a5,a5,1064 # 8006a0 <main+0x58>
  800280:	020a5a13          	srli	s4,s4,0x20
  800284:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800286:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800288:	000a4503          	lbu	a0,0(s4)
}
  80028c:	70a2                	ld	ra,40(sp)
  80028e:	69a2                	ld	s3,8(sp)
  800290:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800292:	85ca                	mv	a1,s2
  800294:	87a6                	mv	a5,s1
}
  800296:	6942                	ld	s2,16(sp)
  800298:	64e2                	ld	s1,24(sp)
  80029a:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80029c:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  80029e:	03065633          	divu	a2,a2,a6
  8002a2:	8722                	mv	a4,s0
  8002a4:	f9bff0ef          	jal	ra,80023e <printnum>
  8002a8:	b7f9                	j	800276 <printnum+0x38>

00000000008002aa <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8002aa:	7119                	addi	sp,sp,-128
  8002ac:	f4a6                	sd	s1,104(sp)
  8002ae:	f0ca                	sd	s2,96(sp)
  8002b0:	ecce                	sd	s3,88(sp)
  8002b2:	e8d2                	sd	s4,80(sp)
  8002b4:	e4d6                	sd	s5,72(sp)
  8002b6:	e0da                	sd	s6,64(sp)
  8002b8:	fc5e                	sd	s7,56(sp)
  8002ba:	f06a                	sd	s10,32(sp)
  8002bc:	fc86                	sd	ra,120(sp)
  8002be:	f8a2                	sd	s0,112(sp)
  8002c0:	f862                	sd	s8,48(sp)
  8002c2:	f466                	sd	s9,40(sp)
  8002c4:	ec6e                	sd	s11,24(sp)
  8002c6:	892a                	mv	s2,a0
  8002c8:	84ae                	mv	s1,a1
  8002ca:	8d32                	mv	s10,a2
  8002cc:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002ce:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  8002d2:	5b7d                	li	s6,-1
  8002d4:	00000a97          	auipc	s5,0x0
  8002d8:	400a8a93          	addi	s5,s5,1024 # 8006d4 <main+0x8c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8002dc:	00000b97          	auipc	s7,0x0
  8002e0:	614b8b93          	addi	s7,s7,1556 # 8008f0 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002e4:	000d4503          	lbu	a0,0(s10)
  8002e8:	001d0413          	addi	s0,s10,1
  8002ec:	01350a63          	beq	a0,s3,800300 <vprintfmt+0x56>
            if (ch == '\0') {
  8002f0:	c121                	beqz	a0,800330 <vprintfmt+0x86>
            putch(ch, putdat);
  8002f2:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002f4:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  8002f6:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002f8:	fff44503          	lbu	a0,-1(s0)
  8002fc:	ff351ae3          	bne	a0,s3,8002f0 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  800300:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800304:	02000793          	li	a5,32
        lflag = altflag = 0;
  800308:	4c81                	li	s9,0
  80030a:	4881                	li	a7,0
        width = precision = -1;
  80030c:	5c7d                	li	s8,-1
  80030e:	5dfd                	li	s11,-1
  800310:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800314:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800316:	fdd6059b          	addiw	a1,a2,-35
  80031a:	0ff5f593          	zext.b	a1,a1
  80031e:	00140d13          	addi	s10,s0,1
  800322:	04b56263          	bltu	a0,a1,800366 <vprintfmt+0xbc>
  800326:	058a                	slli	a1,a1,0x2
  800328:	95d6                	add	a1,a1,s5
  80032a:	4194                	lw	a3,0(a1)
  80032c:	96d6                	add	a3,a3,s5
  80032e:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800330:	70e6                	ld	ra,120(sp)
  800332:	7446                	ld	s0,112(sp)
  800334:	74a6                	ld	s1,104(sp)
  800336:	7906                	ld	s2,96(sp)
  800338:	69e6                	ld	s3,88(sp)
  80033a:	6a46                	ld	s4,80(sp)
  80033c:	6aa6                	ld	s5,72(sp)
  80033e:	6b06                	ld	s6,64(sp)
  800340:	7be2                	ld	s7,56(sp)
  800342:	7c42                	ld	s8,48(sp)
  800344:	7ca2                	ld	s9,40(sp)
  800346:	7d02                	ld	s10,32(sp)
  800348:	6de2                	ld	s11,24(sp)
  80034a:	6109                	addi	sp,sp,128
  80034c:	8082                	ret
            padc = '0';
  80034e:	87b2                	mv	a5,a2
            goto reswitch;
  800350:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800354:	846a                	mv	s0,s10
  800356:	00140d13          	addi	s10,s0,1
  80035a:	fdd6059b          	addiw	a1,a2,-35
  80035e:	0ff5f593          	zext.b	a1,a1
  800362:	fcb572e3          	bgeu	a0,a1,800326 <vprintfmt+0x7c>
            putch('%', putdat);
  800366:	85a6                	mv	a1,s1
  800368:	02500513          	li	a0,37
  80036c:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80036e:	fff44783          	lbu	a5,-1(s0)
  800372:	8d22                	mv	s10,s0
  800374:	f73788e3          	beq	a5,s3,8002e4 <vprintfmt+0x3a>
  800378:	ffed4783          	lbu	a5,-2(s10)
  80037c:	1d7d                	addi	s10,s10,-1
  80037e:	ff379de3          	bne	a5,s3,800378 <vprintfmt+0xce>
  800382:	b78d                	j	8002e4 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800384:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  800388:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80038c:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  80038e:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800392:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800396:	02d86463          	bltu	a6,a3,8003be <vprintfmt+0x114>
                ch = *fmt;
  80039a:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  80039e:	002c169b          	slliw	a3,s8,0x2
  8003a2:	0186873b          	addw	a4,a3,s8
  8003a6:	0017171b          	slliw	a4,a4,0x1
  8003aa:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8003ac:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8003b0:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8003b2:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8003b6:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8003ba:	fed870e3          	bgeu	a6,a3,80039a <vprintfmt+0xf0>
            if (width < 0)
  8003be:	f40ddce3          	bgez	s11,800316 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8003c2:	8de2                	mv	s11,s8
  8003c4:	5c7d                	li	s8,-1
  8003c6:	bf81                	j	800316 <vprintfmt+0x6c>
            if (width < 0)
  8003c8:	fffdc693          	not	a3,s11
  8003cc:	96fd                	srai	a3,a3,0x3f
  8003ce:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  8003d2:	00144603          	lbu	a2,1(s0)
  8003d6:	2d81                	sext.w	s11,s11
  8003d8:	846a                	mv	s0,s10
            goto reswitch;
  8003da:	bf35                	j	800316 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  8003dc:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8003e0:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  8003e4:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  8003e6:	846a                	mv	s0,s10
            goto process_precision;
  8003e8:	bfd9                	j	8003be <vprintfmt+0x114>
    if (lflag >= 2) {
  8003ea:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8003ec:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8003f0:	01174463          	blt	a4,a7,8003f8 <vprintfmt+0x14e>
    else if (lflag) {
  8003f4:	1a088e63          	beqz	a7,8005b0 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  8003f8:	000a3603          	ld	a2,0(s4)
  8003fc:	46c1                	li	a3,16
  8003fe:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  800400:	2781                	sext.w	a5,a5
  800402:	876e                	mv	a4,s11
  800404:	85a6                	mv	a1,s1
  800406:	854a                	mv	a0,s2
  800408:	e37ff0ef          	jal	ra,80023e <printnum>
            break;
  80040c:	bde1                	j	8002e4 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  80040e:	000a2503          	lw	a0,0(s4)
  800412:	85a6                	mv	a1,s1
  800414:	0a21                	addi	s4,s4,8
  800416:	9902                	jalr	s2
            break;
  800418:	b5f1                	j	8002e4 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80041a:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80041c:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800420:	01174463          	blt	a4,a7,800428 <vprintfmt+0x17e>
    else if (lflag) {
  800424:	18088163          	beqz	a7,8005a6 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800428:	000a3603          	ld	a2,0(s4)
  80042c:	46a9                	li	a3,10
  80042e:	8a2e                	mv	s4,a1
  800430:	bfc1                	j	800400 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800432:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800436:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800438:	846a                	mv	s0,s10
            goto reswitch;
  80043a:	bdf1                	j	800316 <vprintfmt+0x6c>
            putch(ch, putdat);
  80043c:	85a6                	mv	a1,s1
  80043e:	02500513          	li	a0,37
  800442:	9902                	jalr	s2
            break;
  800444:	b545                	j	8002e4 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800446:	00144603          	lbu	a2,1(s0)
            lflag ++;
  80044a:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  80044c:	846a                	mv	s0,s10
            goto reswitch;
  80044e:	b5e1                	j	800316 <vprintfmt+0x6c>
    if (lflag >= 2) {
  800450:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800452:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800456:	01174463          	blt	a4,a7,80045e <vprintfmt+0x1b4>
    else if (lflag) {
  80045a:	14088163          	beqz	a7,80059c <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  80045e:	000a3603          	ld	a2,0(s4)
  800462:	46a1                	li	a3,8
  800464:	8a2e                	mv	s4,a1
  800466:	bf69                	j	800400 <vprintfmt+0x156>
            putch('0', putdat);
  800468:	03000513          	li	a0,48
  80046c:	85a6                	mv	a1,s1
  80046e:	e03e                	sd	a5,0(sp)
  800470:	9902                	jalr	s2
            putch('x', putdat);
  800472:	85a6                	mv	a1,s1
  800474:	07800513          	li	a0,120
  800478:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80047a:	0a21                	addi	s4,s4,8
            goto number;
  80047c:	6782                	ld	a5,0(sp)
  80047e:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800480:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800484:	bfb5                	j	800400 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800486:	000a3403          	ld	s0,0(s4)
  80048a:	008a0713          	addi	a4,s4,8
  80048e:	e03a                	sd	a4,0(sp)
  800490:	14040263          	beqz	s0,8005d4 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800494:	0fb05763          	blez	s11,800582 <vprintfmt+0x2d8>
  800498:	02d00693          	li	a3,45
  80049c:	0cd79163          	bne	a5,a3,80055e <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004a0:	00044783          	lbu	a5,0(s0)
  8004a4:	0007851b          	sext.w	a0,a5
  8004a8:	cf85                	beqz	a5,8004e0 <vprintfmt+0x236>
  8004aa:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8004ae:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004b2:	000c4563          	bltz	s8,8004bc <vprintfmt+0x212>
  8004b6:	3c7d                	addiw	s8,s8,-1
  8004b8:	036c0263          	beq	s8,s6,8004dc <vprintfmt+0x232>
                    putch('?', putdat);
  8004bc:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8004be:	0e0c8e63          	beqz	s9,8005ba <vprintfmt+0x310>
  8004c2:	3781                	addiw	a5,a5,-32
  8004c4:	0ef47b63          	bgeu	s0,a5,8005ba <vprintfmt+0x310>
                    putch('?', putdat);
  8004c8:	03f00513          	li	a0,63
  8004cc:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004ce:	000a4783          	lbu	a5,0(s4)
  8004d2:	3dfd                	addiw	s11,s11,-1
  8004d4:	0a05                	addi	s4,s4,1
  8004d6:	0007851b          	sext.w	a0,a5
  8004da:	ffe1                	bnez	a5,8004b2 <vprintfmt+0x208>
            for (; width > 0; width --) {
  8004dc:	01b05963          	blez	s11,8004ee <vprintfmt+0x244>
  8004e0:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  8004e2:	85a6                	mv	a1,s1
  8004e4:	02000513          	li	a0,32
  8004e8:	9902                	jalr	s2
            for (; width > 0; width --) {
  8004ea:	fe0d9be3          	bnez	s11,8004e0 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004ee:	6a02                	ld	s4,0(sp)
  8004f0:	bbd5                	j	8002e4 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8004f2:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8004f4:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  8004f8:	01174463          	blt	a4,a7,800500 <vprintfmt+0x256>
    else if (lflag) {
  8004fc:	08088d63          	beqz	a7,800596 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  800500:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800504:	0a044d63          	bltz	s0,8005be <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800508:	8622                	mv	a2,s0
  80050a:	8a66                	mv	s4,s9
  80050c:	46a9                	li	a3,10
  80050e:	bdcd                	j	800400 <vprintfmt+0x156>
            err = va_arg(ap, int);
  800510:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800514:	4761                	li	a4,24
            err = va_arg(ap, int);
  800516:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800518:	41f7d69b          	sraiw	a3,a5,0x1f
  80051c:	8fb5                	xor	a5,a5,a3
  80051e:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800522:	02d74163          	blt	a4,a3,800544 <vprintfmt+0x29a>
  800526:	00369793          	slli	a5,a3,0x3
  80052a:	97de                	add	a5,a5,s7
  80052c:	639c                	ld	a5,0(a5)
  80052e:	cb99                	beqz	a5,800544 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  800530:	86be                	mv	a3,a5
  800532:	00000617          	auipc	a2,0x0
  800536:	19e60613          	addi	a2,a2,414 # 8006d0 <main+0x88>
  80053a:	85a6                	mv	a1,s1
  80053c:	854a                	mv	a0,s2
  80053e:	0ce000ef          	jal	ra,80060c <printfmt>
  800542:	b34d                	j	8002e4 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800544:	00000617          	auipc	a2,0x0
  800548:	17c60613          	addi	a2,a2,380 # 8006c0 <main+0x78>
  80054c:	85a6                	mv	a1,s1
  80054e:	854a                	mv	a0,s2
  800550:	0bc000ef          	jal	ra,80060c <printfmt>
  800554:	bb41                	j	8002e4 <vprintfmt+0x3a>
                p = "(null)";
  800556:	00000417          	auipc	s0,0x0
  80055a:	16240413          	addi	s0,s0,354 # 8006b8 <main+0x70>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80055e:	85e2                	mv	a1,s8
  800560:	8522                	mv	a0,s0
  800562:	e43e                	sd	a5,8(sp)
  800564:	0c8000ef          	jal	ra,80062c <strnlen>
  800568:	40ad8dbb          	subw	s11,s11,a0
  80056c:	01b05b63          	blez	s11,800582 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  800570:	67a2                	ld	a5,8(sp)
  800572:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  800576:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  800578:	85a6                	mv	a1,s1
  80057a:	8552                	mv	a0,s4
  80057c:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80057e:	fe0d9ce3          	bnez	s11,800576 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800582:	00044783          	lbu	a5,0(s0)
  800586:	00140a13          	addi	s4,s0,1
  80058a:	0007851b          	sext.w	a0,a5
  80058e:	d3a5                	beqz	a5,8004ee <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  800590:	05e00413          	li	s0,94
  800594:	bf39                	j	8004b2 <vprintfmt+0x208>
        return va_arg(*ap, int);
  800596:	000a2403          	lw	s0,0(s4)
  80059a:	b7ad                	j	800504 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  80059c:	000a6603          	lwu	a2,0(s4)
  8005a0:	46a1                	li	a3,8
  8005a2:	8a2e                	mv	s4,a1
  8005a4:	bdb1                	j	800400 <vprintfmt+0x156>
  8005a6:	000a6603          	lwu	a2,0(s4)
  8005aa:	46a9                	li	a3,10
  8005ac:	8a2e                	mv	s4,a1
  8005ae:	bd89                	j	800400 <vprintfmt+0x156>
  8005b0:	000a6603          	lwu	a2,0(s4)
  8005b4:	46c1                	li	a3,16
  8005b6:	8a2e                	mv	s4,a1
  8005b8:	b5a1                	j	800400 <vprintfmt+0x156>
                    putch(ch, putdat);
  8005ba:	9902                	jalr	s2
  8005bc:	bf09                	j	8004ce <vprintfmt+0x224>
                putch('-', putdat);
  8005be:	85a6                	mv	a1,s1
  8005c0:	02d00513          	li	a0,45
  8005c4:	e03e                	sd	a5,0(sp)
  8005c6:	9902                	jalr	s2
                num = -(long long)num;
  8005c8:	6782                	ld	a5,0(sp)
  8005ca:	8a66                	mv	s4,s9
  8005cc:	40800633          	neg	a2,s0
  8005d0:	46a9                	li	a3,10
  8005d2:	b53d                	j	800400 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  8005d4:	03b05163          	blez	s11,8005f6 <vprintfmt+0x34c>
  8005d8:	02d00693          	li	a3,45
  8005dc:	f6d79de3          	bne	a5,a3,800556 <vprintfmt+0x2ac>
                p = "(null)";
  8005e0:	00000417          	auipc	s0,0x0
  8005e4:	0d840413          	addi	s0,s0,216 # 8006b8 <main+0x70>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005e8:	02800793          	li	a5,40
  8005ec:	02800513          	li	a0,40
  8005f0:	00140a13          	addi	s4,s0,1
  8005f4:	bd6d                	j	8004ae <vprintfmt+0x204>
  8005f6:	00000a17          	auipc	s4,0x0
  8005fa:	0c3a0a13          	addi	s4,s4,195 # 8006b9 <main+0x71>
  8005fe:	02800513          	li	a0,40
  800602:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800606:	05e00413          	li	s0,94
  80060a:	b565                	j	8004b2 <vprintfmt+0x208>

000000000080060c <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80060c:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80060e:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800612:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800614:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800616:	ec06                	sd	ra,24(sp)
  800618:	f83a                	sd	a4,48(sp)
  80061a:	fc3e                	sd	a5,56(sp)
  80061c:	e0c2                	sd	a6,64(sp)
  80061e:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800620:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800622:	c89ff0ef          	jal	ra,8002aa <vprintfmt>
}
  800626:	60e2                	ld	ra,24(sp)
  800628:	6161                	addi	sp,sp,80
  80062a:	8082                	ret

000000000080062c <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80062c:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80062e:	e589                	bnez	a1,800638 <strnlen+0xc>
  800630:	a811                	j	800644 <strnlen+0x18>
        cnt ++;
  800632:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800634:	00f58863          	beq	a1,a5,800644 <strnlen+0x18>
  800638:	00f50733          	add	a4,a0,a5
  80063c:	00074703          	lbu	a4,0(a4)
  800640:	fb6d                	bnez	a4,800632 <strnlen+0x6>
  800642:	85be                	mv	a1,a5
    }
    return cnt;
}
  800644:	852e                	mv	a0,a1
  800646:	8082                	ret

0000000000800648 <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  800648:	1141                	addi	sp,sp,-16
  80064a:	e406                	sd	ra,8(sp)
  80064c:	e022                	sd	s0,0(sp)
  80064e:	0800                	addi	s0,sp,16
    cprintf("Hello world!!.\n");
  800650:	00000517          	auipc	a0,0x0
  800654:	36850513          	addi	a0,a0,872 # 8009b8 <error_string+0xc8>
  800658:	a43ff0ef          	jal	ra,80009a <cprintf>
    cprintf("I am process %d.\n", getpid());
  80065c:	bafff0ef          	jal	ra,80020a <getpid>
  800660:	87aa                	mv	a5,a0
  800662:	85be                	mv	a1,a5
  800664:	00000517          	auipc	a0,0x0
  800668:	36450513          	addi	a0,a0,868 # 8009c8 <error_string+0xd8>
  80066c:	a2fff0ef          	jal	ra,80009a <cprintf>
    cprintf("hello pass.\n");
  800670:	00000517          	auipc	a0,0x0
  800674:	37050513          	addi	a0,a0,880 # 8009e0 <error_string+0xf0>
  800678:	a23ff0ef          	jal	ra,80009a <cprintf>
    return 0;
  80067c:	4781                	li	a5,0
}
  80067e:	853e                	mv	a0,a5
  800680:	60a2                	ld	ra,8(sp)
  800682:	6402                	ld	s0,0(sp)
  800684:	0141                	addi	sp,sp,16
  800686:	8082                	ret
