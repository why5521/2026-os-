
obj/__user_softint.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	1d0000ef          	jal	ra,8001f0 <umain>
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
  80003e:	16a000ef          	jal	ra,8001a8 <sys_putc>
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
  800088:	1f0000ef          	jal	ra,800278 <vprintfmt>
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

00000000008001a8 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  8001a8:	1101                	addi	sp,sp,-32
  8001aa:	ec06                	sd	ra,24(sp)
  8001ac:	e822                	sd	s0,16(sp)
  8001ae:	1000                	addi	s0,sp,32
  8001b0:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  8001b4:	fe843583          	ld	a1,-24(s0)
  8001b8:	4579                	li	a0,30
  8001ba:	f35ff0ef          	jal	ra,8000ee <syscall>
  8001be:	87aa                	mv	a5,a0
}
  8001c0:	853e                	mv	a0,a5
  8001c2:	60e2                	ld	ra,24(sp)
  8001c4:	6442                	ld	s0,16(sp)
  8001c6:	6105                	addi	sp,sp,32
  8001c8:	8082                	ret

00000000008001ca <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8001ca:	1101                	addi	sp,sp,-32
  8001cc:	ec06                	sd	ra,24(sp)
  8001ce:	e822                	sd	s0,16(sp)
  8001d0:	1000                	addi	s0,sp,32
  8001d2:	87aa                	mv	a5,a0
  8001d4:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  8001d8:	fec42783          	lw	a5,-20(s0)
  8001dc:	853e                	mv	a0,a5
  8001de:	fa9ff0ef          	jal	ra,800186 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8001e2:	00000517          	auipc	a0,0x0
  8001e6:	44650513          	addi	a0,a0,1094 # 800628 <main+0x12>
  8001ea:	eb1ff0ef          	jal	ra,80009a <cprintf>
    while (1);
  8001ee:	a001                	j	8001ee <exit+0x24>

00000000008001f0 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8001f0:	1101                	addi	sp,sp,-32
  8001f2:	ec06                	sd	ra,24(sp)
  8001f4:	e822                	sd	s0,16(sp)
  8001f6:	1000                	addi	s0,sp,32
    int ret = main();
  8001f8:	41e000ef          	jal	ra,800616 <main>
  8001fc:	87aa                	mv	a5,a0
  8001fe:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  800202:	fec42783          	lw	a5,-20(s0)
  800206:	853e                	mv	a0,a5
  800208:	fc3ff0ef          	jal	ra,8001ca <exit>

000000000080020c <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  80020c:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800210:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800212:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800216:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800218:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  80021c:	f022                	sd	s0,32(sp)
  80021e:	ec26                	sd	s1,24(sp)
  800220:	e84a                	sd	s2,16(sp)
  800222:	f406                	sd	ra,40(sp)
  800224:	e44e                	sd	s3,8(sp)
  800226:	84aa                	mv	s1,a0
  800228:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80022a:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  80022e:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800230:	03067e63          	bgeu	a2,a6,80026c <printnum+0x60>
  800234:	89be                	mv	s3,a5
        while (-- width > 0)
  800236:	00805763          	blez	s0,800244 <printnum+0x38>
  80023a:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80023c:	85ca                	mv	a1,s2
  80023e:	854e                	mv	a0,s3
  800240:	9482                	jalr	s1
        while (-- width > 0)
  800242:	fc65                	bnez	s0,80023a <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800244:	1a02                	slli	s4,s4,0x20
  800246:	00000797          	auipc	a5,0x0
  80024a:	3fa78793          	addi	a5,a5,1018 # 800640 <main+0x2a>
  80024e:	020a5a13          	srli	s4,s4,0x20
  800252:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800254:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800256:	000a4503          	lbu	a0,0(s4)
}
  80025a:	70a2                	ld	ra,40(sp)
  80025c:	69a2                	ld	s3,8(sp)
  80025e:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800260:	85ca                	mv	a1,s2
  800262:	87a6                	mv	a5,s1
}
  800264:	6942                	ld	s2,16(sp)
  800266:	64e2                	ld	s1,24(sp)
  800268:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80026a:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  80026c:	03065633          	divu	a2,a2,a6
  800270:	8722                	mv	a4,s0
  800272:	f9bff0ef          	jal	ra,80020c <printnum>
  800276:	b7f9                	j	800244 <printnum+0x38>

0000000000800278 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800278:	7119                	addi	sp,sp,-128
  80027a:	f4a6                	sd	s1,104(sp)
  80027c:	f0ca                	sd	s2,96(sp)
  80027e:	ecce                	sd	s3,88(sp)
  800280:	e8d2                	sd	s4,80(sp)
  800282:	e4d6                	sd	s5,72(sp)
  800284:	e0da                	sd	s6,64(sp)
  800286:	fc5e                	sd	s7,56(sp)
  800288:	f06a                	sd	s10,32(sp)
  80028a:	fc86                	sd	ra,120(sp)
  80028c:	f8a2                	sd	s0,112(sp)
  80028e:	f862                	sd	s8,48(sp)
  800290:	f466                	sd	s9,40(sp)
  800292:	ec6e                	sd	s11,24(sp)
  800294:	892a                	mv	s2,a0
  800296:	84ae                	mv	s1,a1
  800298:	8d32                	mv	s10,a2
  80029a:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80029c:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  8002a0:	5b7d                	li	s6,-1
  8002a2:	00000a97          	auipc	s5,0x0
  8002a6:	3d2a8a93          	addi	s5,s5,978 # 800674 <main+0x5e>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8002aa:	00000b97          	auipc	s7,0x0
  8002ae:	5e6b8b93          	addi	s7,s7,1510 # 800890 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002b2:	000d4503          	lbu	a0,0(s10)
  8002b6:	001d0413          	addi	s0,s10,1
  8002ba:	01350a63          	beq	a0,s3,8002ce <vprintfmt+0x56>
            if (ch == '\0') {
  8002be:	c121                	beqz	a0,8002fe <vprintfmt+0x86>
            putch(ch, putdat);
  8002c0:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002c2:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  8002c4:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8002c6:	fff44503          	lbu	a0,-1(s0)
  8002ca:	ff351ae3          	bne	a0,s3,8002be <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  8002ce:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  8002d2:	02000793          	li	a5,32
        lflag = altflag = 0;
  8002d6:	4c81                	li	s9,0
  8002d8:	4881                	li	a7,0
        width = precision = -1;
  8002da:	5c7d                	li	s8,-1
  8002dc:	5dfd                	li	s11,-1
  8002de:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  8002e2:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  8002e4:	fdd6059b          	addiw	a1,a2,-35
  8002e8:	0ff5f593          	zext.b	a1,a1
  8002ec:	00140d13          	addi	s10,s0,1
  8002f0:	04b56263          	bltu	a0,a1,800334 <vprintfmt+0xbc>
  8002f4:	058a                	slli	a1,a1,0x2
  8002f6:	95d6                	add	a1,a1,s5
  8002f8:	4194                	lw	a3,0(a1)
  8002fa:	96d6                	add	a3,a3,s5
  8002fc:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8002fe:	70e6                	ld	ra,120(sp)
  800300:	7446                	ld	s0,112(sp)
  800302:	74a6                	ld	s1,104(sp)
  800304:	7906                	ld	s2,96(sp)
  800306:	69e6                	ld	s3,88(sp)
  800308:	6a46                	ld	s4,80(sp)
  80030a:	6aa6                	ld	s5,72(sp)
  80030c:	6b06                	ld	s6,64(sp)
  80030e:	7be2                	ld	s7,56(sp)
  800310:	7c42                	ld	s8,48(sp)
  800312:	7ca2                	ld	s9,40(sp)
  800314:	7d02                	ld	s10,32(sp)
  800316:	6de2                	ld	s11,24(sp)
  800318:	6109                	addi	sp,sp,128
  80031a:	8082                	ret
            padc = '0';
  80031c:	87b2                	mv	a5,a2
            goto reswitch;
  80031e:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800322:	846a                	mv	s0,s10
  800324:	00140d13          	addi	s10,s0,1
  800328:	fdd6059b          	addiw	a1,a2,-35
  80032c:	0ff5f593          	zext.b	a1,a1
  800330:	fcb572e3          	bgeu	a0,a1,8002f4 <vprintfmt+0x7c>
            putch('%', putdat);
  800334:	85a6                	mv	a1,s1
  800336:	02500513          	li	a0,37
  80033a:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80033c:	fff44783          	lbu	a5,-1(s0)
  800340:	8d22                	mv	s10,s0
  800342:	f73788e3          	beq	a5,s3,8002b2 <vprintfmt+0x3a>
  800346:	ffed4783          	lbu	a5,-2(s10)
  80034a:	1d7d                	addi	s10,s10,-1
  80034c:	ff379de3          	bne	a5,s3,800346 <vprintfmt+0xce>
  800350:	b78d                	j	8002b2 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  800352:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  800356:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  80035a:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  80035c:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  800360:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800364:	02d86463          	bltu	a6,a3,80038c <vprintfmt+0x114>
                ch = *fmt;
  800368:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  80036c:	002c169b          	slliw	a3,s8,0x2
  800370:	0186873b          	addw	a4,a3,s8
  800374:	0017171b          	slliw	a4,a4,0x1
  800378:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  80037a:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  80037e:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800380:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  800384:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  800388:	fed870e3          	bgeu	a6,a3,800368 <vprintfmt+0xf0>
            if (width < 0)
  80038c:	f40ddce3          	bgez	s11,8002e4 <vprintfmt+0x6c>
                width = precision, precision = -1;
  800390:	8de2                	mv	s11,s8
  800392:	5c7d                	li	s8,-1
  800394:	bf81                	j	8002e4 <vprintfmt+0x6c>
            if (width < 0)
  800396:	fffdc693          	not	a3,s11
  80039a:	96fd                	srai	a3,a3,0x3f
  80039c:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  8003a0:	00144603          	lbu	a2,1(s0)
  8003a4:	2d81                	sext.w	s11,s11
  8003a6:	846a                	mv	s0,s10
            goto reswitch;
  8003a8:	bf35                	j	8002e4 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  8003aa:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8003ae:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  8003b2:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  8003b4:	846a                	mv	s0,s10
            goto process_precision;
  8003b6:	bfd9                	j	80038c <vprintfmt+0x114>
    if (lflag >= 2) {
  8003b8:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8003ba:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8003be:	01174463          	blt	a4,a7,8003c6 <vprintfmt+0x14e>
    else if (lflag) {
  8003c2:	1a088e63          	beqz	a7,80057e <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  8003c6:	000a3603          	ld	a2,0(s4)
  8003ca:	46c1                	li	a3,16
  8003cc:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  8003ce:	2781                	sext.w	a5,a5
  8003d0:	876e                	mv	a4,s11
  8003d2:	85a6                	mv	a1,s1
  8003d4:	854a                	mv	a0,s2
  8003d6:	e37ff0ef          	jal	ra,80020c <printnum>
            break;
  8003da:	bde1                	j	8002b2 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  8003dc:	000a2503          	lw	a0,0(s4)
  8003e0:	85a6                	mv	a1,s1
  8003e2:	0a21                	addi	s4,s4,8
  8003e4:	9902                	jalr	s2
            break;
  8003e6:	b5f1                	j	8002b2 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8003e8:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8003ea:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  8003ee:	01174463          	blt	a4,a7,8003f6 <vprintfmt+0x17e>
    else if (lflag) {
  8003f2:	18088163          	beqz	a7,800574 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  8003f6:	000a3603          	ld	a2,0(s4)
  8003fa:	46a9                	li	a3,10
  8003fc:	8a2e                	mv	s4,a1
  8003fe:	bfc1                	j	8003ce <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  800400:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800404:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800406:	846a                	mv	s0,s10
            goto reswitch;
  800408:	bdf1                	j	8002e4 <vprintfmt+0x6c>
            putch(ch, putdat);
  80040a:	85a6                	mv	a1,s1
  80040c:	02500513          	li	a0,37
  800410:	9902                	jalr	s2
            break;
  800412:	b545                	j	8002b2 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800414:	00144603          	lbu	a2,1(s0)
            lflag ++;
  800418:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  80041a:	846a                	mv	s0,s10
            goto reswitch;
  80041c:	b5e1                	j	8002e4 <vprintfmt+0x6c>
    if (lflag >= 2) {
  80041e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800420:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800424:	01174463          	blt	a4,a7,80042c <vprintfmt+0x1b4>
    else if (lflag) {
  800428:	14088163          	beqz	a7,80056a <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  80042c:	000a3603          	ld	a2,0(s4)
  800430:	46a1                	li	a3,8
  800432:	8a2e                	mv	s4,a1
  800434:	bf69                	j	8003ce <vprintfmt+0x156>
            putch('0', putdat);
  800436:	03000513          	li	a0,48
  80043a:	85a6                	mv	a1,s1
  80043c:	e03e                	sd	a5,0(sp)
  80043e:	9902                	jalr	s2
            putch('x', putdat);
  800440:	85a6                	mv	a1,s1
  800442:	07800513          	li	a0,120
  800446:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800448:	0a21                	addi	s4,s4,8
            goto number;
  80044a:	6782                	ld	a5,0(sp)
  80044c:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80044e:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  800452:	bfb5                	j	8003ce <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  800454:	000a3403          	ld	s0,0(s4)
  800458:	008a0713          	addi	a4,s4,8
  80045c:	e03a                	sd	a4,0(sp)
  80045e:	14040263          	beqz	s0,8005a2 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  800462:	0fb05763          	blez	s11,800550 <vprintfmt+0x2d8>
  800466:	02d00693          	li	a3,45
  80046a:	0cd79163          	bne	a5,a3,80052c <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80046e:	00044783          	lbu	a5,0(s0)
  800472:	0007851b          	sext.w	a0,a5
  800476:	cf85                	beqz	a5,8004ae <vprintfmt+0x236>
  800478:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  80047c:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800480:	000c4563          	bltz	s8,80048a <vprintfmt+0x212>
  800484:	3c7d                	addiw	s8,s8,-1
  800486:	036c0263          	beq	s8,s6,8004aa <vprintfmt+0x232>
                    putch('?', putdat);
  80048a:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  80048c:	0e0c8e63          	beqz	s9,800588 <vprintfmt+0x310>
  800490:	3781                	addiw	a5,a5,-32
  800492:	0ef47b63          	bgeu	s0,a5,800588 <vprintfmt+0x310>
                    putch('?', putdat);
  800496:	03f00513          	li	a0,63
  80049a:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80049c:	000a4783          	lbu	a5,0(s4)
  8004a0:	3dfd                	addiw	s11,s11,-1
  8004a2:	0a05                	addi	s4,s4,1
  8004a4:	0007851b          	sext.w	a0,a5
  8004a8:	ffe1                	bnez	a5,800480 <vprintfmt+0x208>
            for (; width > 0; width --) {
  8004aa:	01b05963          	blez	s11,8004bc <vprintfmt+0x244>
  8004ae:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  8004b0:	85a6                	mv	a1,s1
  8004b2:	02000513          	li	a0,32
  8004b6:	9902                	jalr	s2
            for (; width > 0; width --) {
  8004b8:	fe0d9be3          	bnez	s11,8004ae <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004bc:	6a02                	ld	s4,0(sp)
  8004be:	bbd5                	j	8002b2 <vprintfmt+0x3a>
    if (lflag >= 2) {
  8004c0:	4705                	li	a4,1
            precision = va_arg(ap, int);
  8004c2:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  8004c6:	01174463          	blt	a4,a7,8004ce <vprintfmt+0x256>
    else if (lflag) {
  8004ca:	08088d63          	beqz	a7,800564 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  8004ce:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8004d2:	0a044d63          	bltz	s0,80058c <vprintfmt+0x314>
            num = getint(&ap, lflag);
  8004d6:	8622                	mv	a2,s0
  8004d8:	8a66                	mv	s4,s9
  8004da:	46a9                	li	a3,10
  8004dc:	bdcd                	j	8003ce <vprintfmt+0x156>
            err = va_arg(ap, int);
  8004de:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8004e2:	4761                	li	a4,24
            err = va_arg(ap, int);
  8004e4:	0a21                	addi	s4,s4,8
            if (err < 0) {
  8004e6:	41f7d69b          	sraiw	a3,a5,0x1f
  8004ea:	8fb5                	xor	a5,a5,a3
  8004ec:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8004f0:	02d74163          	blt	a4,a3,800512 <vprintfmt+0x29a>
  8004f4:	00369793          	slli	a5,a3,0x3
  8004f8:	97de                	add	a5,a5,s7
  8004fa:	639c                	ld	a5,0(a5)
  8004fc:	cb99                	beqz	a5,800512 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  8004fe:	86be                	mv	a3,a5
  800500:	00000617          	auipc	a2,0x0
  800504:	17060613          	addi	a2,a2,368 # 800670 <main+0x5a>
  800508:	85a6                	mv	a1,s1
  80050a:	854a                	mv	a0,s2
  80050c:	0ce000ef          	jal	ra,8005da <printfmt>
  800510:	b34d                	j	8002b2 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800512:	00000617          	auipc	a2,0x0
  800516:	14e60613          	addi	a2,a2,334 # 800660 <main+0x4a>
  80051a:	85a6                	mv	a1,s1
  80051c:	854a                	mv	a0,s2
  80051e:	0bc000ef          	jal	ra,8005da <printfmt>
  800522:	bb41                	j	8002b2 <vprintfmt+0x3a>
                p = "(null)";
  800524:	00000417          	auipc	s0,0x0
  800528:	13440413          	addi	s0,s0,308 # 800658 <main+0x42>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80052c:	85e2                	mv	a1,s8
  80052e:	8522                	mv	a0,s0
  800530:	e43e                	sd	a5,8(sp)
  800532:	0c8000ef          	jal	ra,8005fa <strnlen>
  800536:	40ad8dbb          	subw	s11,s11,a0
  80053a:	01b05b63          	blez	s11,800550 <vprintfmt+0x2d8>
                    putch(padc, putdat);
  80053e:	67a2                	ld	a5,8(sp)
  800540:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  800544:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  800546:	85a6                	mv	a1,s1
  800548:	8552                	mv	a0,s4
  80054a:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80054c:	fe0d9ce3          	bnez	s11,800544 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800550:	00044783          	lbu	a5,0(s0)
  800554:	00140a13          	addi	s4,s0,1
  800558:	0007851b          	sext.w	a0,a5
  80055c:	d3a5                	beqz	a5,8004bc <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  80055e:	05e00413          	li	s0,94
  800562:	bf39                	j	800480 <vprintfmt+0x208>
        return va_arg(*ap, int);
  800564:	000a2403          	lw	s0,0(s4)
  800568:	b7ad                	j	8004d2 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  80056a:	000a6603          	lwu	a2,0(s4)
  80056e:	46a1                	li	a3,8
  800570:	8a2e                	mv	s4,a1
  800572:	bdb1                	j	8003ce <vprintfmt+0x156>
  800574:	000a6603          	lwu	a2,0(s4)
  800578:	46a9                	li	a3,10
  80057a:	8a2e                	mv	s4,a1
  80057c:	bd89                	j	8003ce <vprintfmt+0x156>
  80057e:	000a6603          	lwu	a2,0(s4)
  800582:	46c1                	li	a3,16
  800584:	8a2e                	mv	s4,a1
  800586:	b5a1                	j	8003ce <vprintfmt+0x156>
                    putch(ch, putdat);
  800588:	9902                	jalr	s2
  80058a:	bf09                	j	80049c <vprintfmt+0x224>
                putch('-', putdat);
  80058c:	85a6                	mv	a1,s1
  80058e:	02d00513          	li	a0,45
  800592:	e03e                	sd	a5,0(sp)
  800594:	9902                	jalr	s2
                num = -(long long)num;
  800596:	6782                	ld	a5,0(sp)
  800598:	8a66                	mv	s4,s9
  80059a:	40800633          	neg	a2,s0
  80059e:	46a9                	li	a3,10
  8005a0:	b53d                	j	8003ce <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  8005a2:	03b05163          	blez	s11,8005c4 <vprintfmt+0x34c>
  8005a6:	02d00693          	li	a3,45
  8005aa:	f6d79de3          	bne	a5,a3,800524 <vprintfmt+0x2ac>
                p = "(null)";
  8005ae:	00000417          	auipc	s0,0x0
  8005b2:	0aa40413          	addi	s0,s0,170 # 800658 <main+0x42>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005b6:	02800793          	li	a5,40
  8005ba:	02800513          	li	a0,40
  8005be:	00140a13          	addi	s4,s0,1
  8005c2:	bd6d                	j	80047c <vprintfmt+0x204>
  8005c4:	00000a17          	auipc	s4,0x0
  8005c8:	095a0a13          	addi	s4,s4,149 # 800659 <main+0x43>
  8005cc:	02800513          	li	a0,40
  8005d0:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  8005d4:	05e00413          	li	s0,94
  8005d8:	b565                	j	800480 <vprintfmt+0x208>

00000000008005da <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8005da:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8005dc:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8005e0:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8005e2:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8005e4:	ec06                	sd	ra,24(sp)
  8005e6:	f83a                	sd	a4,48(sp)
  8005e8:	fc3e                	sd	a5,56(sp)
  8005ea:	e0c2                	sd	a6,64(sp)
  8005ec:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8005ee:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8005f0:	c89ff0ef          	jal	ra,800278 <vprintfmt>
}
  8005f4:	60e2                	ld	ra,24(sp)
  8005f6:	6161                	addi	sp,sp,80
  8005f8:	8082                	ret

00000000008005fa <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8005fa:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8005fc:	e589                	bnez	a1,800606 <strnlen+0xc>
  8005fe:	a811                	j	800612 <strnlen+0x18>
        cnt ++;
  800600:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800602:	00f58863          	beq	a1,a5,800612 <strnlen+0x18>
  800606:	00f50733          	add	a4,a0,a5
  80060a:	00074703          	lbu	a4,0(a4)
  80060e:	fb6d                	bnez	a4,800600 <strnlen+0x6>
  800610:	85be                	mv	a1,a5
    }
    return cnt;
}
  800612:	852e                	mv	a0,a1
  800614:	8082                	ret

0000000000800616 <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  800616:	1141                	addi	sp,sp,-16
  800618:	e406                	sd	ra,8(sp)
  80061a:	e022                	sd	s0,0(sp)
  80061c:	0800                	addi	s0,sp,16
	// Never mind
    // asm volatile("int $14");
    exit(0);
  80061e:	4501                	li	a0,0
  800620:	babff0ef          	jal	ra,8001ca <exit>
