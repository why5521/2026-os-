
obj/__user_yield.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	232000ef          	jal	ra,800252 <umain>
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
  80003e:	19e000ef          	jal	ra,8001dc <sys_putc>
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
  800088:	252000ef          	jal	ra,8002da <vprintfmt>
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

00000000008001a8 <sys_yield>:
sys_wait(int64_t pid, int *store) {
    return syscall(SYS_wait, pid, store);
}

int
sys_yield(void) {
  8001a8:	1141                	addi	sp,sp,-16
  8001aa:	e406                	sd	ra,8(sp)
  8001ac:	e022                	sd	s0,0(sp)
  8001ae:	0800                	addi	s0,sp,16
    return syscall(SYS_yield);
  8001b0:	4529                	li	a0,10
  8001b2:	f3dff0ef          	jal	ra,8000ee <syscall>
  8001b6:	87aa                	mv	a5,a0
}
  8001b8:	853e                	mv	a0,a5
  8001ba:	60a2                	ld	ra,8(sp)
  8001bc:	6402                	ld	s0,0(sp)
  8001be:	0141                	addi	sp,sp,16
  8001c0:	8082                	ret

00000000008001c2 <sys_getpid>:
sys_kill(int64_t pid) {
    return syscall(SYS_kill, pid);
}

int
sys_getpid(void) {
  8001c2:	1141                	addi	sp,sp,-16
  8001c4:	e406                	sd	ra,8(sp)
  8001c6:	e022                	sd	s0,0(sp)
  8001c8:	0800                	addi	s0,sp,16
    return syscall(SYS_getpid);
  8001ca:	4549                	li	a0,18
  8001cc:	f23ff0ef          	jal	ra,8000ee <syscall>
  8001d0:	87aa                	mv	a5,a0
}
  8001d2:	853e                	mv	a0,a5
  8001d4:	60a2                	ld	ra,8(sp)
  8001d6:	6402                	ld	s0,0(sp)
  8001d8:	0141                	addi	sp,sp,16
  8001da:	8082                	ret

00000000008001dc <sys_putc>:

int
sys_putc(int64_t c) {
  8001dc:	1101                	addi	sp,sp,-32
  8001de:	ec06                	sd	ra,24(sp)
  8001e0:	e822                	sd	s0,16(sp)
  8001e2:	1000                	addi	s0,sp,32
  8001e4:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  8001e8:	fe843583          	ld	a1,-24(s0)
  8001ec:	4579                	li	a0,30
  8001ee:	f01ff0ef          	jal	ra,8000ee <syscall>
  8001f2:	87aa                	mv	a5,a0
}
  8001f4:	853e                	mv	a0,a5
  8001f6:	60e2                	ld	ra,24(sp)
  8001f8:	6442                	ld	s0,16(sp)
  8001fa:	6105                	addi	sp,sp,32
  8001fc:	8082                	ret

00000000008001fe <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8001fe:	1101                	addi	sp,sp,-32
  800200:	ec06                	sd	ra,24(sp)
  800202:	e822                	sd	s0,16(sp)
  800204:	1000                	addi	s0,sp,32
  800206:	87aa                	mv	a5,a0
  800208:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  80020c:	fec42783          	lw	a5,-20(s0)
  800210:	853e                	mv	a0,a5
  800212:	f75ff0ef          	jal	ra,800186 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800216:	00000517          	auipc	a0,0x0
  80021a:	4ea50513          	addi	a0,a0,1258 # 800700 <main+0x88>
  80021e:	e7dff0ef          	jal	ra,80009a <cprintf>
    while (1);
  800222:	a001                	j	800222 <exit+0x24>

0000000000800224 <yield>:
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
}

void
yield(void) {
  800224:	1141                	addi	sp,sp,-16
  800226:	e406                	sd	ra,8(sp)
  800228:	e022                	sd	s0,0(sp)
  80022a:	0800                	addi	s0,sp,16
    sys_yield();
  80022c:	f7dff0ef          	jal	ra,8001a8 <sys_yield>
}
  800230:	0001                	nop
  800232:	60a2                	ld	ra,8(sp)
  800234:	6402                	ld	s0,0(sp)
  800236:	0141                	addi	sp,sp,16
  800238:	8082                	ret

000000000080023a <getpid>:
kill(int pid) {
    return sys_kill(pid);
}

int
getpid(void) {
  80023a:	1141                	addi	sp,sp,-16
  80023c:	e406                	sd	ra,8(sp)
  80023e:	e022                	sd	s0,0(sp)
  800240:	0800                	addi	s0,sp,16
    return sys_getpid();
  800242:	f81ff0ef          	jal	ra,8001c2 <sys_getpid>
  800246:	87aa                	mv	a5,a0
}
  800248:	853e                	mv	a0,a5
  80024a:	60a2                	ld	ra,8(sp)
  80024c:	6402                	ld	s0,0(sp)
  80024e:	0141                	addi	sp,sp,16
  800250:	8082                	ret

0000000000800252 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800252:	1101                	addi	sp,sp,-32
  800254:	ec06                	sd	ra,24(sp)
  800256:	e822                	sd	s0,16(sp)
  800258:	1000                	addi	s0,sp,32
    int ret = main();
  80025a:	41e000ef          	jal	ra,800678 <main>
  80025e:	87aa                	mv	a5,a0
  800260:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  800264:	fec42783          	lw	a5,-20(s0)
  800268:	853e                	mv	a0,a5
  80026a:	f95ff0ef          	jal	ra,8001fe <exit>

000000000080026e <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  80026e:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800272:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800274:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800278:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80027a:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  80027e:	f022                	sd	s0,32(sp)
  800280:	ec26                	sd	s1,24(sp)
  800282:	e84a                	sd	s2,16(sp)
  800284:	f406                	sd	ra,40(sp)
  800286:	e44e                	sd	s3,8(sp)
  800288:	84aa                	mv	s1,a0
  80028a:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80028c:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800290:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800292:	03067e63          	bgeu	a2,a6,8002ce <printnum+0x60>
  800296:	89be                	mv	s3,a5
        while (-- width > 0)
  800298:	00805763          	blez	s0,8002a6 <printnum+0x38>
  80029c:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80029e:	85ca                	mv	a1,s2
  8002a0:	854e                	mv	a0,s3
  8002a2:	9482                	jalr	s1
        while (-- width > 0)
  8002a4:	fc65                	bnez	s0,80029c <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8002a6:	1a02                	slli	s4,s4,0x20
  8002a8:	00000797          	auipc	a5,0x0
  8002ac:	47078793          	addi	a5,a5,1136 # 800718 <main+0xa0>
  8002b0:	020a5a13          	srli	s4,s4,0x20
  8002b4:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8002b6:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8002b8:	000a4503          	lbu	a0,0(s4)
}
  8002bc:	70a2                	ld	ra,40(sp)
  8002be:	69a2                	ld	s3,8(sp)
  8002c0:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8002c2:	85ca                	mv	a1,s2
  8002c4:	87a6                	mv	a5,s1
}
  8002c6:	6942                	ld	s2,16(sp)
  8002c8:	64e2                	ld	s1,24(sp)
  8002ca:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8002cc:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8002ce:	03065633          	divu	a2,a2,a6
  8002d2:	8722                	mv	a4,s0
  8002d4:	f9bff0ef          	jal	ra,80026e <printnum>
  8002d8:	b7f9                	j	8002a6 <printnum+0x38>

00000000008002da <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8002da:	7119                	addi	sp,sp,-128
  8002dc:	f4a6                	sd	s1,104(sp)
  8002de:	f0ca                	sd	s2,96(sp)
  8002e0:	ecce                	sd	s3,88(sp)
  8002e2:	e8d2                	sd	s4,80(sp)
  8002e4:	e4d6                	sd	s5,72(sp)
  8002e6:	e0da                	sd	s6,64(sp)
  8002e8:	fc5e                	sd	s7,56(sp)
  8002ea:	f06a                	sd	s10,32(sp)
  8002ec:	fc86                	sd	ra,120(sp)
  8002ee:	f8a2                	sd	s0,112(sp)
  8002f0:	f862                	sd	s8,48(sp)
  8002f2:	f466                	sd	s9,40(sp)
  8002f4:	ec6e                	sd	s11,24(sp)
  8002f6:	892a                	mv	s2,a0
  8002f8:	84ae                	mv	s1,a1
  8002fa:	8d32                	mv	s10,a2
  8002fc:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002fe:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  800302:	5b7d                	li	s6,-1
  800304:	00000a97          	auipc	s5,0x0
  800308:	448a8a93          	addi	s5,s5,1096 # 80074c <main+0xd4>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80030c:	00000b97          	auipc	s7,0x0
  800310:	65cb8b93          	addi	s7,s7,1628 # 800968 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800314:	000d4503          	lbu	a0,0(s10)
  800318:	001d0413          	addi	s0,s10,1
  80031c:	01350a63          	beq	a0,s3,800330 <vprintfmt+0x56>
            if (ch == '\0') {
  800320:	c121                	beqz	a0,800360 <vprintfmt+0x86>
            putch(ch, putdat);
  800322:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800324:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800326:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800328:	fff44503          	lbu	a0,-1(s0)
  80032c:	ff351ae3          	bne	a0,s3,800320 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  800330:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800334:	02000793          	li	a5,32
        lflag = altflag = 0;
  800338:	4c81                	li	s9,0
  80033a:	4881                	li	a7,0
        width = precision = -1;
  80033c:	5c7d                	li	s8,-1
  80033e:	5dfd                	li	s11,-1
  800340:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800344:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800346:	fdd6059b          	addiw	a1,a2,-35
  80034a:	0ff5f593          	zext.b	a1,a1
  80034e:	00140d13          	addi	s10,s0,1
  800352:	04b56263          	bltu	a0,a1,800396 <vprintfmt+0xbc>
  800356:	058a                	slli	a1,a1,0x2
  800358:	95d6                	add	a1,a1,s5
  80035a:	4194                	lw	a3,0(a1)
  80035c:	96d6                	add	a3,a3,s5
  80035e:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800360:	70e6                	ld	ra,120(sp)
  800362:	7446                	ld	s0,112(sp)
  800364:	74a6                	ld	s1,104(sp)
  800366:	7906                	ld	s2,96(sp)
  800368:	69e6                	ld	s3,88(sp)
  80036a:	6a46                	ld	s4,80(sp)
  80036c:	6aa6                	ld	s5,72(sp)
  80036e:	6b06                	ld	s6,64(sp)
  800370:	7be2                	ld	s7,56(sp)
  800372:	7c42                	ld	s8,48(sp)
  800374:	7ca2                	ld	s9,40(sp)
  800376:	7d02                	ld	s10,32(sp)
  800378:	6de2                	ld	s11,24(sp)
  80037a:	6109                	addi	sp,sp,128
  80037c:	8082                	ret
            padc = '0';
  80037e:	87b2                	mv	a5,a2
            goto reswitch;
  800380:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800384:	846a                	mv	s0,s10
  800386:	00140d13          	addi	s10,s0,1
  80038a:	fdd6059b          	addiw	a1,a2,-35
  80038e:	0ff5f593          	zext.b	a1,a1
  800392:	fcb572e3          	bgeu	a0,a1,800356 <vprintfmt+0x7c>
            putch('%', putdat);
  800396:	85a6                	mv	a1,s1
  800398:	02500513          	li	a0,37
  80039c:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80039e:	fff44783          	lbu	a5,-1(s0)
  8003a2:	8d22                	mv	s10,s0
  8003a4:	f73788e3          	beq	a5,s3,800314 <vprintfmt+0x3a>
  8003a8:	ffed4783          	lbu	a5,-2(s10)
  8003ac:	1d7d                	addi	s10,s10,-1
  8003ae:	ff379de3          	bne	a5,s3,8003a8 <vprintfmt+0xce>
  8003b2:	b78d                	j	800314 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  8003b4:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  8003b8:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8003bc:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  8003be:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8003c2:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8003c6:	02d86463          	bltu	a6,a3,8003ee <vprintfmt+0x114>
                ch = *fmt;
  8003ca:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  8003ce:	002c169b          	slliw	a3,s8,0x2
  8003d2:	0186873b          	addw	a4,a3,s8
  8003d6:	0017171b          	slliw	a4,a4,0x1
  8003da:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8003dc:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8003e0:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8003e2:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8003e6:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8003ea:	fed870e3          	bgeu	a6,a3,8003ca <vprintfmt+0xf0>
            if (width < 0)
  8003ee:	f40ddce3          	bgez	s11,800346 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8003f2:	8de2                	mv	s11,s8
  8003f4:	5c7d                	li	s8,-1
  8003f6:	bf81                	j	800346 <vprintfmt+0x6c>
            if (width < 0)
  8003f8:	fffdc693          	not	a3,s11
  8003fc:	96fd                	srai	a3,a3,0x3f
  8003fe:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  800402:	00144603          	lbu	a2,1(s0)
  800406:	2d81                	sext.w	s11,s11
  800408:	846a                	mv	s0,s10
            goto reswitch;
  80040a:	bf35                	j	800346 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  80040c:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800410:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800414:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800416:	846a                	mv	s0,s10
            goto process_precision;
  800418:	bfd9                	j	8003ee <vprintfmt+0x114>
    if (lflag >= 2) {
  80041a:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80041c:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800420:	01174463          	blt	a4,a7,800428 <vprintfmt+0x14e>
    else if (lflag) {
  800424:	1a088e63          	beqz	a7,8005e0 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  800428:	000a3603          	ld	a2,0(s4)
  80042c:	46c1                	li	a3,16
  80042e:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  800430:	2781                	sext.w	a5,a5
  800432:	876e                	mv	a4,s11
  800434:	85a6                	mv	a1,s1
  800436:	854a                	mv	a0,s2
  800438:	e37ff0ef          	jal	ra,80026e <printnum>
            break;
  80043c:	bde1                	j	800314 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  80043e:	000a2503          	lw	a0,0(s4)
  800442:	85a6                	mv	a1,s1
  800444:	0a21                	addi	s4,s4,8
  800446:	9902                	jalr	s2
            break;
  800448:	b5f1                	j	800314 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80044a:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80044c:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800450:	01174463          	blt	a4,a7,800458 <vprintfmt+0x17e>
    else if (lflag) {
  800454:	18088163          	beqz	a7,8005d6 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800458:	000a3603          	ld	a2,0(s4)
  80045c:	46a9                	li	a3,10
  80045e:	8a2e                	mv	s4,a1
  800460:	bfc1                	j	800430 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800462:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800466:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800468:	846a                	mv	s0,s10
            goto reswitch;
  80046a:	bdf1                	j	800346 <vprintfmt+0x6c>
            putch(ch, putdat);
  80046c:	85a6                	mv	a1,s1
  80046e:	02500513          	li	a0,37
  800472:	9902                	jalr	s2
            break;
  800474:	b545                	j	800314 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800476:	00144603          	lbu	a2,1(s0)
            lflag ++;
  80047a:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  80047c:	846a                	mv	s0,s10
            goto reswitch;
  80047e:	b5e1                	j	800346 <vprintfmt+0x6c>
    if (lflag >= 2) {
  800480:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800482:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800486:	01174463          	blt	a4,a7,80048e <vprintfmt+0x1b4>
    else if (lflag) {
  80048a:	14088163          	beqz	a7,8005cc <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  80048e:	000a3603          	ld	a2,0(s4)
  800492:	46a1                	li	a3,8
  800494:	8a2e                	mv	s4,a1
  800496:	bf69                	j	800430 <vprintfmt+0x156>
            putch('0', putdat);
  800498:	03000513          	li	a0,48
  80049c:	85a6                	mv	a1,s1
  80049e:	e03e                	sd	a5,0(sp)
  8004a0:	9902                	jalr	s2
            putch('x', putdat);
  8004a2:	85a6                	mv	a1,s1
  8004a4:	07800513          	li	a0,120
  8004a8:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8004aa:	0a21                	addi	s4,s4,8
            goto number;
  8004ac:	6782                	ld	a5,0(sp)
  8004ae:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8004b0:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  8004b4:	bfb5                	j	800430 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004b6:	000a3403          	ld	s0,0(s4)
  8004ba:	008a0713          	addi	a4,s4,8
  8004be:	e03a                	sd	a4,0(sp)
  8004c0:	14040263          	beqz	s0,800604 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  8004c4:	0fb05763          	blez	s11,8005b2 <vprintfmt+0x2d8>
  8004c8:	02d00693          	li	a3,45
  8004cc:	0cd79163          	bne	a5,a3,80058e <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004d0:	00044783          	lbu	a5,0(s0)
  8004d4:	0007851b          	sext.w	a0,a5
  8004d8:	cf85                	beqz	a5,800510 <vprintfmt+0x236>
  8004da:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8004de:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004e2:	000c4563          	bltz	s8,8004ec <vprintfmt+0x212>
  8004e6:	3c7d                	addiw	s8,s8,-1
  8004e8:	036c0263          	beq	s8,s6,80050c <vprintfmt+0x232>
                    putch('?', putdat);
  8004ec:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8004ee:	0e0c8e63          	beqz	s9,8005ea <vprintfmt+0x310>
  8004f2:	3781                	addiw	a5,a5,-32
  8004f4:	0ef47b63          	bgeu	s0,a5,8005ea <vprintfmt+0x310>
                    putch('?', putdat);
  8004f8:	03f00513          	li	a0,63
  8004fc:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004fe:	000a4783          	lbu	a5,0(s4)
  800502:	3dfd                	addiw	s11,s11,-1
  800504:	0a05                	addi	s4,s4,1
  800506:	0007851b          	sext.w	a0,a5
  80050a:	ffe1                	bnez	a5,8004e2 <vprintfmt+0x208>
            for (; width > 0; width --) {
  80050c:	01b05963          	blez	s11,80051e <vprintfmt+0x244>
  800510:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  800512:	85a6                	mv	a1,s1
  800514:	02000513          	li	a0,32
  800518:	9902                	jalr	s2
            for (; width > 0; width --) {
  80051a:	fe0d9be3          	bnez	s11,800510 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  80051e:	6a02                	ld	s4,0(sp)
  800520:	bbd5                	j	800314 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800522:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800524:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  800528:	01174463          	blt	a4,a7,800530 <vprintfmt+0x256>
    else if (lflag) {
  80052c:	08088d63          	beqz	a7,8005c6 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  800530:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800534:	0a044d63          	bltz	s0,8005ee <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800538:	8622                	mv	a2,s0
  80053a:	8a66                	mv	s4,s9
  80053c:	46a9                	li	a3,10
  80053e:	bdcd                	j	800430 <vprintfmt+0x156>
            err = va_arg(ap, int);
  800540:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800544:	4761                	li	a4,24
            err = va_arg(ap, int);
  800546:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800548:	41f7d69b          	sraiw	a3,a5,0x1f
  80054c:	8fb5                	xor	a5,a5,a3
  80054e:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800552:	02d74163          	blt	a4,a3,800574 <vprintfmt+0x29a>
  800556:	00369793          	slli	a5,a3,0x3
  80055a:	97de                	add	a5,a5,s7
  80055c:	639c                	ld	a5,0(a5)
  80055e:	cb99                	beqz	a5,800574 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  800560:	86be                	mv	a3,a5
  800562:	00000617          	auipc	a2,0x0
  800566:	1e660613          	addi	a2,a2,486 # 800748 <main+0xd0>
  80056a:	85a6                	mv	a1,s1
  80056c:	854a                	mv	a0,s2
  80056e:	0ce000ef          	jal	ra,80063c <printfmt>
  800572:	b34d                	j	800314 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800574:	00000617          	auipc	a2,0x0
  800578:	1c460613          	addi	a2,a2,452 # 800738 <main+0xc0>
  80057c:	85a6                	mv	a1,s1
  80057e:	854a                	mv	a0,s2
  800580:	0bc000ef          	jal	ra,80063c <printfmt>
  800584:	bb41                	j	800314 <vprintfmt+0x3a>
                p = "(null)";
  800586:	00000417          	auipc	s0,0x0
  80058a:	1aa40413          	addi	s0,s0,426 # 800730 <main+0xb8>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80058e:	85e2                	mv	a1,s8
  800590:	8522                	mv	a0,s0
  800592:	e43e                	sd	a5,8(sp)
  800594:	0c8000ef          	jal	ra,80065c <strnlen>
  800598:	40ad8dbb          	subw	s11,s11,a0
  80059c:	01b05b63          	blez	s11,8005b2 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8005a0:	67a2                	ld	a5,8(sp)
  8005a2:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8005a6:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8005a8:	85a6                	mv	a1,s1
  8005aa:	8552                	mv	a0,s4
  8005ac:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8005ae:	fe0d9ce3          	bnez	s11,8005a6 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005b2:	00044783          	lbu	a5,0(s0)
  8005b6:	00140a13          	addi	s4,s0,1
  8005ba:	0007851b          	sext.w	a0,a5
  8005be:	d3a5                	beqz	a5,80051e <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8005c0:	05e00413          	li	s0,94
  8005c4:	bf39                	j	8004e2 <vprintfmt+0x208>
        return va_arg(*ap, int);
  8005c6:	000a2403          	lw	s0,0(s4)
  8005ca:	b7ad                	j	800534 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  8005cc:	000a6603          	lwu	a2,0(s4)
  8005d0:	46a1                	li	a3,8
  8005d2:	8a2e                	mv	s4,a1
  8005d4:	bdb1                	j	800430 <vprintfmt+0x156>
  8005d6:	000a6603          	lwu	a2,0(s4)
  8005da:	46a9                	li	a3,10
  8005dc:	8a2e                	mv	s4,a1
  8005de:	bd89                	j	800430 <vprintfmt+0x156>
  8005e0:	000a6603          	lwu	a2,0(s4)
  8005e4:	46c1                	li	a3,16
  8005e6:	8a2e                	mv	s4,a1
  8005e8:	b5a1                	j	800430 <vprintfmt+0x156>
                    putch(ch, putdat);
  8005ea:	9902                	jalr	s2
  8005ec:	bf09                	j	8004fe <vprintfmt+0x224>
                putch('-', putdat);
  8005ee:	85a6                	mv	a1,s1
  8005f0:	02d00513          	li	a0,45
  8005f4:	e03e                	sd	a5,0(sp)
  8005f6:	9902                	jalr	s2
                num = -(long long)num;
  8005f8:	6782                	ld	a5,0(sp)
  8005fa:	8a66                	mv	s4,s9
  8005fc:	40800633          	neg	a2,s0
  800600:	46a9                	li	a3,10
  800602:	b53d                	j	800430 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800604:	03b05163          	blez	s11,800626 <vprintfmt+0x34c>
  800608:	02d00693          	li	a3,45
  80060c:	f6d79de3          	bne	a5,a3,800586 <vprintfmt+0x2ac>
                p = "(null)";
  800610:	00000417          	auipc	s0,0x0
  800614:	12040413          	addi	s0,s0,288 # 800730 <main+0xb8>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800618:	02800793          	li	a5,40
  80061c:	02800513          	li	a0,40
  800620:	00140a13          	addi	s4,s0,1
  800624:	bd6d                	j	8004de <vprintfmt+0x204>
  800626:	00000a17          	auipc	s4,0x0
  80062a:	10ba0a13          	addi	s4,s4,267 # 800731 <main+0xb9>
  80062e:	02800513          	li	a0,40
  800632:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800636:	05e00413          	li	s0,94
  80063a:	b565                	j	8004e2 <vprintfmt+0x208>

000000000080063c <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80063c:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80063e:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800642:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800644:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800646:	ec06                	sd	ra,24(sp)
  800648:	f83a                	sd	a4,48(sp)
  80064a:	fc3e                	sd	a5,56(sp)
  80064c:	e0c2                	sd	a6,64(sp)
  80064e:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800650:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800652:	c89ff0ef          	jal	ra,8002da <vprintfmt>
}
  800656:	60e2                	ld	ra,24(sp)
  800658:	6161                	addi	sp,sp,80
  80065a:	8082                	ret

000000000080065c <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80065c:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80065e:	e589                	bnez	a1,800668 <strnlen+0xc>
  800660:	a811                	j	800674 <strnlen+0x18>
        cnt ++;
  800662:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800664:	00f58863          	beq	a1,a5,800674 <strnlen+0x18>
  800668:	00f50733          	add	a4,a0,a5
  80066c:	00074703          	lbu	a4,0(a4)
  800670:	fb6d                	bnez	a4,800662 <strnlen+0x6>
  800672:	85be                	mv	a1,a5
    }
    return cnt;
}
  800674:	852e                	mv	a0,a1
  800676:	8082                	ret

0000000000800678 <main>:
#include <ulib.h>
#include <stdio.h>

int
main(void) {
  800678:	1101                	addi	sp,sp,-32
  80067a:	ec06                	sd	ra,24(sp)
  80067c:	e822                	sd	s0,16(sp)
  80067e:	1000                	addi	s0,sp,32
    int i;
    cprintf("Hello, I am process %d.\n", getpid());
  800680:	bbbff0ef          	jal	ra,80023a <getpid>
  800684:	87aa                	mv	a5,a0
  800686:	85be                	mv	a1,a5
  800688:	00000517          	auipc	a0,0x0
  80068c:	3a850513          	addi	a0,a0,936 # 800a30 <error_string+0xc8>
  800690:	a0bff0ef          	jal	ra,80009a <cprintf>
    for (i = 0; i < 5; i ++) {
  800694:	fe042623          	sw	zero,-20(s0)
  800698:	a035                	j	8006c4 <main+0x4c>
        yield();
  80069a:	b8bff0ef          	jal	ra,800224 <yield>
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  80069e:	b9dff0ef          	jal	ra,80023a <getpid>
  8006a2:	87aa                	mv	a5,a0
  8006a4:	873e                	mv	a4,a5
  8006a6:	fec42783          	lw	a5,-20(s0)
  8006aa:	863e                	mv	a2,a5
  8006ac:	85ba                	mv	a1,a4
  8006ae:	00000517          	auipc	a0,0x0
  8006b2:	3a250513          	addi	a0,a0,930 # 800a50 <error_string+0xe8>
  8006b6:	9e5ff0ef          	jal	ra,80009a <cprintf>
    for (i = 0; i < 5; i ++) {
  8006ba:	fec42783          	lw	a5,-20(s0)
  8006be:	2785                	addiw	a5,a5,1
  8006c0:	fef42623          	sw	a5,-20(s0)
  8006c4:	fec42783          	lw	a5,-20(s0)
  8006c8:	0007871b          	sext.w	a4,a5
  8006cc:	4791                	li	a5,4
  8006ce:	fce7d6e3          	bge	a5,a4,80069a <main+0x22>
    }
    cprintf("All done in process %d.\n", getpid());
  8006d2:	b69ff0ef          	jal	ra,80023a <getpid>
  8006d6:	87aa                	mv	a5,a0
  8006d8:	85be                	mv	a1,a5
  8006da:	00000517          	auipc	a0,0x0
  8006de:	39e50513          	addi	a0,a0,926 # 800a78 <error_string+0x110>
  8006e2:	9b9ff0ef          	jal	ra,80009a <cprintf>
    cprintf("yield pass.\n");
  8006e6:	00000517          	auipc	a0,0x0
  8006ea:	3b250513          	addi	a0,a0,946 # 800a98 <error_string+0x130>
  8006ee:	9adff0ef          	jal	ra,80009a <cprintf>
    return 0;
  8006f2:	4781                	li	a5,0
}
  8006f4:	853e                	mv	a0,a5
  8006f6:	60e2                	ld	ra,24(sp)
  8006f8:	6442                	ld	s0,16(sp)
  8006fa:	6105                	addi	sp,sp,32
  8006fc:	8082                	ret
