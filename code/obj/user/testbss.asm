
obj/__user_testbss.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	23e000ef          	jal	ra,80025e <umain>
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
  80006c:	74050513          	addi	a0,a0,1856 # 8007a8 <main+0x124>
  800070:	098000ef          	jal	ra,800108 <cprintf>
    vcprintf(fmt, ap);
  800074:	fe843783          	ld	a5,-24(s0)
  800078:	85be                	mv	a1,a5
  80007a:	fc843503          	ld	a0,-56(s0)
  80007e:	04e000ef          	jal	ra,8000cc <vcprintf>
    cprintf("\n");
  800082:	00000517          	auipc	a0,0x0
  800086:	74650513          	addi	a0,a0,1862 # 8007c8 <main+0x144>
  80008a:	07e000ef          	jal	ra,800108 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  80008e:	5559                	li	a0,-10
  800090:	1a8000ef          	jal	ra,800238 <exit>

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
  8000ac:	16a000ef          	jal	ra,800216 <sys_putc>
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
  8000f6:	1f0000ef          	jal	ra,8002e6 <vprintfmt>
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

0000000000800216 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid);
}

int
sys_putc(int64_t c) {
  800216:	1101                	addi	sp,sp,-32
  800218:	ec06                	sd	ra,24(sp)
  80021a:	e822                	sd	s0,16(sp)
  80021c:	1000                	addi	s0,sp,32
  80021e:	fea43423          	sd	a0,-24(s0)
    return syscall(SYS_putc, c);
  800222:	fe843583          	ld	a1,-24(s0)
  800226:	4579                	li	a0,30
  800228:	f35ff0ef          	jal	ra,80015c <syscall>
  80022c:	87aa                	mv	a5,a0
}
  80022e:	853e                	mv	a0,a5
  800230:	60e2                	ld	ra,24(sp)
  800232:	6442                	ld	s0,16(sp)
  800234:	6105                	addi	sp,sp,32
  800236:	8082                	ret

0000000000800238 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800238:	1101                	addi	sp,sp,-32
  80023a:	ec06                	sd	ra,24(sp)
  80023c:	e822                	sd	s0,16(sp)
  80023e:	1000                	addi	s0,sp,32
  800240:	87aa                	mv	a5,a0
  800242:	fef42623          	sw	a5,-20(s0)
    sys_exit(error_code);
  800246:	fec42783          	lw	a5,-20(s0)
  80024a:	853e                	mv	a0,a5
  80024c:	fa9ff0ef          	jal	ra,8001f4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800250:	00000517          	auipc	a0,0x0
  800254:	5a050513          	addi	a0,a0,1440 # 8007f0 <main+0x16c>
  800258:	eb1ff0ef          	jal	ra,800108 <cprintf>
    while (1);
  80025c:	a001                	j	80025c <exit+0x24>

000000000080025e <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  80025e:	1101                	addi	sp,sp,-32
  800260:	ec06                	sd	ra,24(sp)
  800262:	e822                	sd	s0,16(sp)
  800264:	1000                	addi	s0,sp,32
    int ret = main();
  800266:	41e000ef          	jal	ra,800684 <main>
  80026a:	87aa                	mv	a5,a0
  80026c:	fef42623          	sw	a5,-20(s0)
    exit(ret);
  800270:	fec42783          	lw	a5,-20(s0)
  800274:	853e                	mv	a0,a5
  800276:	fc3ff0ef          	jal	ra,800238 <exit>

000000000080027a <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  80027a:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80027e:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800280:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800284:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800286:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  80028a:	f022                	sd	s0,32(sp)
  80028c:	ec26                	sd	s1,24(sp)
  80028e:	e84a                	sd	s2,16(sp)
  800290:	f406                	sd	ra,40(sp)
  800292:	e44e                	sd	s3,8(sp)
  800294:	84aa                	mv	s1,a0
  800296:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800298:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  80029c:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80029e:	03067e63          	bgeu	a2,a6,8002da <printnum+0x60>
  8002a2:	89be                	mv	s3,a5
        while (-- width > 0)
  8002a4:	00805763          	blez	s0,8002b2 <printnum+0x38>
  8002a8:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8002aa:	85ca                	mv	a1,s2
  8002ac:	854e                	mv	a0,s3
  8002ae:	9482                	jalr	s1
        while (-- width > 0)
  8002b0:	fc65                	bnez	s0,8002a8 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8002b2:	1a02                	slli	s4,s4,0x20
  8002b4:	00000797          	auipc	a5,0x0
  8002b8:	55478793          	addi	a5,a5,1364 # 800808 <main+0x184>
  8002bc:	020a5a13          	srli	s4,s4,0x20
  8002c0:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8002c2:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8002c4:	000a4503          	lbu	a0,0(s4)
}
  8002c8:	70a2                	ld	ra,40(sp)
  8002ca:	69a2                	ld	s3,8(sp)
  8002cc:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8002ce:	85ca                	mv	a1,s2
  8002d0:	87a6                	mv	a5,s1
}
  8002d2:	6942                	ld	s2,16(sp)
  8002d4:	64e2                	ld	s1,24(sp)
  8002d6:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8002d8:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8002da:	03065633          	divu	a2,a2,a6
  8002de:	8722                	mv	a4,s0
  8002e0:	f9bff0ef          	jal	ra,80027a <printnum>
  8002e4:	b7f9                	j	8002b2 <printnum+0x38>

00000000008002e6 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8002e6:	7119                	addi	sp,sp,-128
  8002e8:	f4a6                	sd	s1,104(sp)
  8002ea:	f0ca                	sd	s2,96(sp)
  8002ec:	ecce                	sd	s3,88(sp)
  8002ee:	e8d2                	sd	s4,80(sp)
  8002f0:	e4d6                	sd	s5,72(sp)
  8002f2:	e0da                	sd	s6,64(sp)
  8002f4:	fc5e                	sd	s7,56(sp)
  8002f6:	f06a                	sd	s10,32(sp)
  8002f8:	fc86                	sd	ra,120(sp)
  8002fa:	f8a2                	sd	s0,112(sp)
  8002fc:	f862                	sd	s8,48(sp)
  8002fe:	f466                	sd	s9,40(sp)
  800300:	ec6e                	sd	s11,24(sp)
  800302:	892a                	mv	s2,a0
  800304:	84ae                	mv	s1,a1
  800306:	8d32                	mv	s10,a2
  800308:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80030a:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
  80030e:	5b7d                	li	s6,-1
  800310:	00000a97          	auipc	s5,0x0
  800314:	52ca8a93          	addi	s5,s5,1324 # 80083c <main+0x1b8>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800318:	00000b97          	auipc	s7,0x0
  80031c:	740b8b93          	addi	s7,s7,1856 # 800a58 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800320:	000d4503          	lbu	a0,0(s10)
  800324:	001d0413          	addi	s0,s10,1
  800328:	01350a63          	beq	a0,s3,80033c <vprintfmt+0x56>
            if (ch == '\0') {
  80032c:	c121                	beqz	a0,80036c <vprintfmt+0x86>
            putch(ch, putdat);
  80032e:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800330:	0405                	addi	s0,s0,1
            putch(ch, putdat);
  800332:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800334:	fff44503          	lbu	a0,-1(s0)
  800338:	ff351ae3          	bne	a0,s3,80032c <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
  80033c:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
  800340:	02000793          	li	a5,32
        lflag = altflag = 0;
  800344:	4c81                	li	s9,0
  800346:	4881                	li	a7,0
        width = precision = -1;
  800348:	5c7d                	li	s8,-1
  80034a:	5dfd                	li	s11,-1
  80034c:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
  800350:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
  800352:	fdd6059b          	addiw	a1,a2,-35
  800356:	0ff5f593          	zext.b	a1,a1
  80035a:	00140d13          	addi	s10,s0,1
  80035e:	04b56263          	bltu	a0,a1,8003a2 <vprintfmt+0xbc>
  800362:	058a                	slli	a1,a1,0x2
  800364:	95d6                	add	a1,a1,s5
  800366:	4194                	lw	a3,0(a1)
  800368:	96d6                	add	a3,a3,s5
  80036a:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80036c:	70e6                	ld	ra,120(sp)
  80036e:	7446                	ld	s0,112(sp)
  800370:	74a6                	ld	s1,104(sp)
  800372:	7906                	ld	s2,96(sp)
  800374:	69e6                	ld	s3,88(sp)
  800376:	6a46                	ld	s4,80(sp)
  800378:	6aa6                	ld	s5,72(sp)
  80037a:	6b06                	ld	s6,64(sp)
  80037c:	7be2                	ld	s7,56(sp)
  80037e:	7c42                	ld	s8,48(sp)
  800380:	7ca2                	ld	s9,40(sp)
  800382:	7d02                	ld	s10,32(sp)
  800384:	6de2                	ld	s11,24(sp)
  800386:	6109                	addi	sp,sp,128
  800388:	8082                	ret
            padc = '0';
  80038a:	87b2                	mv	a5,a2
            goto reswitch;
  80038c:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  800390:	846a                	mv	s0,s10
  800392:	00140d13          	addi	s10,s0,1
  800396:	fdd6059b          	addiw	a1,a2,-35
  80039a:	0ff5f593          	zext.b	a1,a1
  80039e:	fcb572e3          	bgeu	a0,a1,800362 <vprintfmt+0x7c>
            putch('%', putdat);
  8003a2:	85a6                	mv	a1,s1
  8003a4:	02500513          	li	a0,37
  8003a8:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8003aa:	fff44783          	lbu	a5,-1(s0)
  8003ae:	8d22                	mv	s10,s0
  8003b0:	f73788e3          	beq	a5,s3,800320 <vprintfmt+0x3a>
  8003b4:	ffed4783          	lbu	a5,-2(s10)
  8003b8:	1d7d                	addi	s10,s10,-1
  8003ba:	ff379de3          	bne	a5,s3,8003b4 <vprintfmt+0xce>
  8003be:	b78d                	j	800320 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
  8003c0:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
  8003c4:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
  8003c8:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
  8003ca:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
  8003ce:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8003d2:	02d86463          	bltu	a6,a3,8003fa <vprintfmt+0x114>
                ch = *fmt;
  8003d6:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
  8003da:	002c169b          	slliw	a3,s8,0x2
  8003de:	0186873b          	addw	a4,a3,s8
  8003e2:	0017171b          	slliw	a4,a4,0x1
  8003e6:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
  8003e8:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
  8003ec:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8003ee:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
  8003f2:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
  8003f6:	fed870e3          	bgeu	a6,a3,8003d6 <vprintfmt+0xf0>
            if (width < 0)
  8003fa:	f40ddce3          	bgez	s11,800352 <vprintfmt+0x6c>
                width = precision, precision = -1;
  8003fe:	8de2                	mv	s11,s8
  800400:	5c7d                	li	s8,-1
  800402:	bf81                	j	800352 <vprintfmt+0x6c>
            if (width < 0)
  800404:	fffdc693          	not	a3,s11
  800408:	96fd                	srai	a3,a3,0x3f
  80040a:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
  80040e:	00144603          	lbu	a2,1(s0)
  800412:	2d81                	sext.w	s11,s11
  800414:	846a                	mv	s0,s10
            goto reswitch;
  800416:	bf35                	j	800352 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
  800418:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80041c:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
  800420:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
  800422:	846a                	mv	s0,s10
            goto process_precision;
  800424:	bfd9                	j	8003fa <vprintfmt+0x114>
    if (lflag >= 2) {
  800426:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800428:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80042c:	01174463          	blt	a4,a7,800434 <vprintfmt+0x14e>
    else if (lflag) {
  800430:	1a088e63          	beqz	a7,8005ec <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
  800434:	000a3603          	ld	a2,0(s4)
  800438:	46c1                	li	a3,16
  80043a:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
  80043c:	2781                	sext.w	a5,a5
  80043e:	876e                	mv	a4,s11
  800440:	85a6                	mv	a1,s1
  800442:	854a                	mv	a0,s2
  800444:	e37ff0ef          	jal	ra,80027a <printnum>
            break;
  800448:	bde1                	j	800320 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
  80044a:	000a2503          	lw	a0,0(s4)
  80044e:	85a6                	mv	a1,s1
  800450:	0a21                	addi	s4,s4,8
  800452:	9902                	jalr	s2
            break;
  800454:	b5f1                	j	800320 <vprintfmt+0x3a>
    if (lflag >= 2) {
  800456:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800458:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  80045c:	01174463          	blt	a4,a7,800464 <vprintfmt+0x17e>
    else if (lflag) {
  800460:	18088163          	beqz	a7,8005e2 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
  800464:	000a3603          	ld	a2,0(s4)
  800468:	46a9                	li	a3,10
  80046a:	8a2e                	mv	s4,a1
  80046c:	bfc1                	j	80043c <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
  80046e:	00144603          	lbu	a2,1(s0)
            altflag = 1;
  800472:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
  800474:	846a                	mv	s0,s10
            goto reswitch;
  800476:	bdf1                	j	800352 <vprintfmt+0x6c>
            putch(ch, putdat);
  800478:	85a6                	mv	a1,s1
  80047a:	02500513          	li	a0,37
  80047e:	9902                	jalr	s2
            break;
  800480:	b545                	j	800320 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
  800482:	00144603          	lbu	a2,1(s0)
            lflag ++;
  800486:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
  800488:	846a                	mv	s0,s10
            goto reswitch;
  80048a:	b5e1                	j	800352 <vprintfmt+0x6c>
    if (lflag >= 2) {
  80048c:	4705                	li	a4,1
            precision = va_arg(ap, int);
  80048e:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
  800492:	01174463          	blt	a4,a7,80049a <vprintfmt+0x1b4>
    else if (lflag) {
  800496:	14088163          	beqz	a7,8005d8 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
  80049a:	000a3603          	ld	a2,0(s4)
  80049e:	46a1                	li	a3,8
  8004a0:	8a2e                	mv	s4,a1
  8004a2:	bf69                	j	80043c <vprintfmt+0x156>
            putch('0', putdat);
  8004a4:	03000513          	li	a0,48
  8004a8:	85a6                	mv	a1,s1
  8004aa:	e03e                	sd	a5,0(sp)
  8004ac:	9902                	jalr	s2
            putch('x', putdat);
  8004ae:	85a6                	mv	a1,s1
  8004b0:	07800513          	li	a0,120
  8004b4:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8004b6:	0a21                	addi	s4,s4,8
            goto number;
  8004b8:	6782                	ld	a5,0(sp)
  8004ba:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8004bc:	ff8a3603          	ld	a2,-8(s4)
            goto number;
  8004c0:	bfb5                	j	80043c <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004c2:	000a3403          	ld	s0,0(s4)
  8004c6:	008a0713          	addi	a4,s4,8
  8004ca:	e03a                	sd	a4,0(sp)
  8004cc:	14040263          	beqz	s0,800610 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
  8004d0:	0fb05763          	blez	s11,8005be <vprintfmt+0x2d8>
  8004d4:	02d00693          	li	a3,45
  8004d8:	0cd79163          	bne	a5,a3,80059a <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004dc:	00044783          	lbu	a5,0(s0)
  8004e0:	0007851b          	sext.w	a0,a5
  8004e4:	cf85                	beqz	a5,80051c <vprintfmt+0x236>
  8004e6:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
  8004ea:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004ee:	000c4563          	bltz	s8,8004f8 <vprintfmt+0x212>
  8004f2:	3c7d                	addiw	s8,s8,-1
  8004f4:	036c0263          	beq	s8,s6,800518 <vprintfmt+0x232>
                    putch('?', putdat);
  8004f8:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8004fa:	0e0c8e63          	beqz	s9,8005f6 <vprintfmt+0x310>
  8004fe:	3781                	addiw	a5,a5,-32
  800500:	0ef47b63          	bgeu	s0,a5,8005f6 <vprintfmt+0x310>
                    putch('?', putdat);
  800504:	03f00513          	li	a0,63
  800508:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80050a:	000a4783          	lbu	a5,0(s4)
  80050e:	3dfd                	addiw	s11,s11,-1
  800510:	0a05                	addi	s4,s4,1
  800512:	0007851b          	sext.w	a0,a5
  800516:	ffe1                	bnez	a5,8004ee <vprintfmt+0x208>
            for (; width > 0; width --) {
  800518:	01b05963          	blez	s11,80052a <vprintfmt+0x244>
  80051c:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
  80051e:	85a6                	mv	a1,s1
  800520:	02000513          	li	a0,32
  800524:	9902                	jalr	s2
            for (; width > 0; width --) {
  800526:	fe0d9be3          	bnez	s11,80051c <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
  80052a:	6a02                	ld	s4,0(sp)
  80052c:	bbd5                	j	800320 <vprintfmt+0x3a>
    if (lflag >= 2) {
  80052e:	4705                	li	a4,1
            precision = va_arg(ap, int);
  800530:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
  800534:	01174463          	blt	a4,a7,80053c <vprintfmt+0x256>
    else if (lflag) {
  800538:	08088d63          	beqz	a7,8005d2 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
  80053c:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800540:	0a044d63          	bltz	s0,8005fa <vprintfmt+0x314>
            num = getint(&ap, lflag);
  800544:	8622                	mv	a2,s0
  800546:	8a66                	mv	s4,s9
  800548:	46a9                	li	a3,10
  80054a:	bdcd                	j	80043c <vprintfmt+0x156>
            err = va_arg(ap, int);
  80054c:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800550:	4761                	li	a4,24
            err = va_arg(ap, int);
  800552:	0a21                	addi	s4,s4,8
            if (err < 0) {
  800554:	41f7d69b          	sraiw	a3,a5,0x1f
  800558:	8fb5                	xor	a5,a5,a3
  80055a:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80055e:	02d74163          	blt	a4,a3,800580 <vprintfmt+0x29a>
  800562:	00369793          	slli	a5,a3,0x3
  800566:	97de                	add	a5,a5,s7
  800568:	639c                	ld	a5,0(a5)
  80056a:	cb99                	beqz	a5,800580 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
  80056c:	86be                	mv	a3,a5
  80056e:	00000617          	auipc	a2,0x0
  800572:	2ca60613          	addi	a2,a2,714 # 800838 <main+0x1b4>
  800576:	85a6                	mv	a1,s1
  800578:	854a                	mv	a0,s2
  80057a:	0ce000ef          	jal	ra,800648 <printfmt>
  80057e:	b34d                	j	800320 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
  800580:	00000617          	auipc	a2,0x0
  800584:	2a860613          	addi	a2,a2,680 # 800828 <main+0x1a4>
  800588:	85a6                	mv	a1,s1
  80058a:	854a                	mv	a0,s2
  80058c:	0bc000ef          	jal	ra,800648 <printfmt>
  800590:	bb41                	j	800320 <vprintfmt+0x3a>
                p = "(null)";
  800592:	00000417          	auipc	s0,0x0
  800596:	28e40413          	addi	s0,s0,654 # 800820 <main+0x19c>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80059a:	85e2                	mv	a1,s8
  80059c:	8522                	mv	a0,s0
  80059e:	e43e                	sd	a5,8(sp)
  8005a0:	0c8000ef          	jal	ra,800668 <strnlen>
  8005a4:	40ad8dbb          	subw	s11,s11,a0
  8005a8:	01b05b63          	blez	s11,8005be <vprintfmt+0x2d8>
                    putch(padc, putdat);
  8005ac:	67a2                	ld	a5,8(sp)
  8005ae:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
  8005b2:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
  8005b4:	85a6                	mv	a1,s1
  8005b6:	8552                	mv	a0,s4
  8005b8:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8005ba:	fe0d9ce3          	bnez	s11,8005b2 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8005be:	00044783          	lbu	a5,0(s0)
  8005c2:	00140a13          	addi	s4,s0,1
  8005c6:	0007851b          	sext.w	a0,a5
  8005ca:	d3a5                	beqz	a5,80052a <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
  8005cc:	05e00413          	li	s0,94
  8005d0:	bf39                	j	8004ee <vprintfmt+0x208>
        return va_arg(*ap, int);
  8005d2:	000a2403          	lw	s0,0(s4)
  8005d6:	b7ad                	j	800540 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
  8005d8:	000a6603          	lwu	a2,0(s4)
  8005dc:	46a1                	li	a3,8
  8005de:	8a2e                	mv	s4,a1
  8005e0:	bdb1                	j	80043c <vprintfmt+0x156>
  8005e2:	000a6603          	lwu	a2,0(s4)
  8005e6:	46a9                	li	a3,10
  8005e8:	8a2e                	mv	s4,a1
  8005ea:	bd89                	j	80043c <vprintfmt+0x156>
  8005ec:	000a6603          	lwu	a2,0(s4)
  8005f0:	46c1                	li	a3,16
  8005f2:	8a2e                	mv	s4,a1
  8005f4:	b5a1                	j	80043c <vprintfmt+0x156>
                    putch(ch, putdat);
  8005f6:	9902                	jalr	s2
  8005f8:	bf09                	j	80050a <vprintfmt+0x224>
                putch('-', putdat);
  8005fa:	85a6                	mv	a1,s1
  8005fc:	02d00513          	li	a0,45
  800600:	e03e                	sd	a5,0(sp)
  800602:	9902                	jalr	s2
                num = -(long long)num;
  800604:	6782                	ld	a5,0(sp)
  800606:	8a66                	mv	s4,s9
  800608:	40800633          	neg	a2,s0
  80060c:	46a9                	li	a3,10
  80060e:	b53d                	j	80043c <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
  800610:	03b05163          	blez	s11,800632 <vprintfmt+0x34c>
  800614:	02d00693          	li	a3,45
  800618:	f6d79de3          	bne	a5,a3,800592 <vprintfmt+0x2ac>
                p = "(null)";
  80061c:	00000417          	auipc	s0,0x0
  800620:	20440413          	addi	s0,s0,516 # 800820 <main+0x19c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800624:	02800793          	li	a5,40
  800628:	02800513          	li	a0,40
  80062c:	00140a13          	addi	s4,s0,1
  800630:	bd6d                	j	8004ea <vprintfmt+0x204>
  800632:	00000a17          	auipc	s4,0x0
  800636:	1efa0a13          	addi	s4,s4,495 # 800821 <main+0x19d>
  80063a:	02800513          	li	a0,40
  80063e:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
  800642:	05e00413          	li	s0,94
  800646:	b565                	j	8004ee <vprintfmt+0x208>

0000000000800648 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800648:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80064a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80064e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800650:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800652:	ec06                	sd	ra,24(sp)
  800654:	f83a                	sd	a4,48(sp)
  800656:	fc3e                	sd	a5,56(sp)
  800658:	e0c2                	sd	a6,64(sp)
  80065a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80065c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80065e:	c89ff0ef          	jal	ra,8002e6 <vprintfmt>
}
  800662:	60e2                	ld	ra,24(sp)
  800664:	6161                	addi	sp,sp,80
  800666:	8082                	ret

0000000000800668 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800668:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80066a:	e589                	bnez	a1,800674 <strnlen+0xc>
  80066c:	a811                	j	800680 <strnlen+0x18>
        cnt ++;
  80066e:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800670:	00f58863          	beq	a1,a5,800680 <strnlen+0x18>
  800674:	00f50733          	add	a4,a0,a5
  800678:	00074703          	lbu	a4,0(a4)
  80067c:	fb6d                	bnez	a4,80066e <strnlen+0x6>
  80067e:	85be                	mv	a1,a5
    }
    return cnt;
}
  800680:	852e                	mv	a0,a1
  800682:	8082                	ret

0000000000800684 <main>:
#define ARRAYSIZE (1024*1024)

uint32_t bigarray[ARRAYSIZE];

int
main(void) {
  800684:	1101                	addi	sp,sp,-32
  800686:	ec06                	sd	ra,24(sp)
  800688:	e822                	sd	s0,16(sp)
  80068a:	1000                	addi	s0,sp,32
    cprintf("Making sure bss works right...\n");
  80068c:	00000517          	auipc	a0,0x0
  800690:	49450513          	addi	a0,a0,1172 # 800b20 <error_string+0xc8>
  800694:	a75ff0ef          	jal	ra,800108 <cprintf>
    int i;
    for (i = 0; i < ARRAYSIZE; i ++) {
  800698:	fe042623          	sw	zero,-20(s0)
  80069c:	a835                	j	8006d8 <main+0x54>
        if (bigarray[i] != 0) {
  80069e:	00001717          	auipc	a4,0x1
  8006a2:	96270713          	addi	a4,a4,-1694 # 801000 <bigarray>
  8006a6:	fec42783          	lw	a5,-20(s0)
  8006aa:	078a                	slli	a5,a5,0x2
  8006ac:	97ba                	add	a5,a5,a4
  8006ae:	439c                	lw	a5,0(a5)
  8006b0:	cf99                	beqz	a5,8006ce <main+0x4a>
            panic("bigarray[%d] isn't cleared!\n", i);
  8006b2:	fec42783          	lw	a5,-20(s0)
  8006b6:	86be                	mv	a3,a5
  8006b8:	00000617          	auipc	a2,0x0
  8006bc:	48860613          	addi	a2,a2,1160 # 800b40 <error_string+0xe8>
  8006c0:	45b9                	li	a1,14
  8006c2:	00000517          	auipc	a0,0x0
  8006c6:	49e50513          	addi	a0,a0,1182 # 800b60 <error_string+0x108>
  8006ca:	95dff0ef          	jal	ra,800026 <__panic>
    for (i = 0; i < ARRAYSIZE; i ++) {
  8006ce:	fec42783          	lw	a5,-20(s0)
  8006d2:	2785                	addiw	a5,a5,1
  8006d4:	fef42623          	sw	a5,-20(s0)
  8006d8:	fec42783          	lw	a5,-20(s0)
  8006dc:	0007871b          	sext.w	a4,a5
  8006e0:	001007b7          	lui	a5,0x100
  8006e4:	faf74de3          	blt	a4,a5,80069e <main+0x1a>
        }
    }
    for (i = 0; i < ARRAYSIZE; i ++) {
  8006e8:	fe042623          	sw	zero,-20(s0)
  8006ec:	a00d                	j	80070e <main+0x8a>
        bigarray[i] = i;
  8006ee:	fec42703          	lw	a4,-20(s0)
  8006f2:	00001697          	auipc	a3,0x1
  8006f6:	90e68693          	addi	a3,a3,-1778 # 801000 <bigarray>
  8006fa:	fec42783          	lw	a5,-20(s0)
  8006fe:	078a                	slli	a5,a5,0x2
  800700:	97b6                	add	a5,a5,a3
  800702:	c398                	sw	a4,0(a5)
    for (i = 0; i < ARRAYSIZE; i ++) {
  800704:	fec42783          	lw	a5,-20(s0)
  800708:	2785                	addiw	a5,a5,1
  80070a:	fef42623          	sw	a5,-20(s0)
  80070e:	fec42783          	lw	a5,-20(s0)
  800712:	0007871b          	sext.w	a4,a5
  800716:	001007b7          	lui	a5,0x100
  80071a:	fcf74ae3          	blt	a4,a5,8006ee <main+0x6a>
    }
    for (i = 0; i < ARRAYSIZE; i ++) {
  80071e:	fe042623          	sw	zero,-20(s0)
  800722:	a089                	j	800764 <main+0xe0>
        if (bigarray[i] != i) {
  800724:	00001717          	auipc	a4,0x1
  800728:	8dc70713          	addi	a4,a4,-1828 # 801000 <bigarray>
  80072c:	fec42783          	lw	a5,-20(s0)
  800730:	078a                	slli	a5,a5,0x2
  800732:	97ba                	add	a5,a5,a4
  800734:	4398                	lw	a4,0(a5)
  800736:	fec42783          	lw	a5,-20(s0)
  80073a:	02f70063          	beq	a4,a5,80075a <main+0xd6>
            panic("bigarray[%d] didn't hold its value!\n", i);
  80073e:	fec42783          	lw	a5,-20(s0)
  800742:	86be                	mv	a3,a5
  800744:	00000617          	auipc	a2,0x0
  800748:	42c60613          	addi	a2,a2,1068 # 800b70 <error_string+0x118>
  80074c:	45d9                	li	a1,22
  80074e:	00000517          	auipc	a0,0x0
  800752:	41250513          	addi	a0,a0,1042 # 800b60 <error_string+0x108>
  800756:	8d1ff0ef          	jal	ra,800026 <__panic>
    for (i = 0; i < ARRAYSIZE; i ++) {
  80075a:	fec42783          	lw	a5,-20(s0)
  80075e:	2785                	addiw	a5,a5,1
  800760:	fef42623          	sw	a5,-20(s0)
  800764:	fec42783          	lw	a5,-20(s0)
  800768:	0007871b          	sext.w	a4,a5
  80076c:	001007b7          	lui	a5,0x100
  800770:	faf74ae3          	blt	a4,a5,800724 <main+0xa0>
        }
    }

    cprintf("Yes, good.  Now doing a wild write off the end...\n");
  800774:	00000517          	auipc	a0,0x0
  800778:	42450513          	addi	a0,a0,1060 # 800b98 <error_string+0x140>
  80077c:	98dff0ef          	jal	ra,800108 <cprintf>
    cprintf("testbss may pass.\n");
  800780:	00000517          	auipc	a0,0x0
  800784:	45050513          	addi	a0,a0,1104 # 800bd0 <error_string+0x178>
  800788:	981ff0ef          	jal	ra,800108 <cprintf>

    bigarray[ARRAYSIZE + 1024] = 0;
  80078c:	00001717          	auipc	a4,0x1
  800790:	87470713          	addi	a4,a4,-1932 # 801000 <bigarray>
  800794:	004017b7          	lui	a5,0x401
  800798:	97ba                	add	a5,a5,a4
  80079a:	0007a023          	sw	zero,0(a5) # 401000 <_start-0x3ff020>
    // asm volatile ("int $0x14");
    exit(0);
  80079e:	4501                	li	a0,0
  8007a0:	a99ff0ef          	jal	ra,800238 <exit>
