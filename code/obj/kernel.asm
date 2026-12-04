
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	0000b297          	auipc	t0,0xb
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc020b000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	0000b297          	auipc	t0,0xb
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc020b008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)
    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c020a2b7          	lui	t0,0xc020a
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c020a137          	lui	sp,0xc020a

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 跳转到 kern_init
    lui t0, %hi(kern_init)
ffffffffc0200040:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc0200044:	04a28293          	addi	t0,t0,74 # ffffffffc020004a <kern_init>
    jr t0
ffffffffc0200048:	8282                	jr	t0

ffffffffc020004a <kern_init>:
void grade_backtrace(void);

int kern_init(void)
{
    extern char edata[], end[];
    memset(edata, 0, end - edata);
ffffffffc020004a:	00098517          	auipc	a0,0x98
ffffffffc020004e:	69e50513          	addi	a0,a0,1694 # ffffffffc02986e8 <buf>
ffffffffc0200052:	0009d617          	auipc	a2,0x9d
ffffffffc0200056:	b4260613          	addi	a2,a2,-1214 # ffffffffc029cb94 <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	594050ef          	jal	ra,ffffffffc02055f6 <memset>
    dtb_init();
ffffffffc0200066:	558000ef          	jal	ra,ffffffffc02005be <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	4e2000ef          	jal	ra,ffffffffc020054c <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00005597          	auipc	a1,0x5
ffffffffc0200072:	5b258593          	addi	a1,a1,1458 # ffffffffc0205620 <etext>
ffffffffc0200076:	00005517          	auipc	a0,0x5
ffffffffc020007a:	5ca50513          	addi	a0,a0,1482 # ffffffffc0205640 <etext+0x20>
ffffffffc020007e:	116000ef          	jal	ra,ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	15a000ef          	jal	ra,ffffffffc02001dc <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	40e020ef          	jal	ra,ffffffffc0202494 <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0f1000ef          	jal	ra,ffffffffc020097a <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0ef000ef          	jal	ra,ffffffffc020097c <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	227030ef          	jal	ra,ffffffffc0203ab8 <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	4cd040ef          	jal	ra,ffffffffc0204d62 <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	460000ef          	jal	ra,ffffffffc02004fa <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	0d1000ef          	jal	ra,ffffffffc020096e <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	671040ef          	jal	ra,ffffffffc0204f12 <cpu_idle>

ffffffffc02000a6 <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000a6:	715d                	addi	sp,sp,-80
ffffffffc02000a8:	e486                	sd	ra,72(sp)
ffffffffc02000aa:	e0a6                	sd	s1,64(sp)
ffffffffc02000ac:	fc4a                	sd	s2,56(sp)
ffffffffc02000ae:	f84e                	sd	s3,48(sp)
ffffffffc02000b0:	f452                	sd	s4,40(sp)
ffffffffc02000b2:	f056                	sd	s5,32(sp)
ffffffffc02000b4:	ec5a                	sd	s6,24(sp)
ffffffffc02000b6:	e85e                	sd	s7,16(sp)
    if (prompt != NULL) {
ffffffffc02000b8:	c901                	beqz	a0,ffffffffc02000c8 <readline+0x22>
ffffffffc02000ba:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000bc:	00005517          	auipc	a0,0x5
ffffffffc02000c0:	58c50513          	addi	a0,a0,1420 # ffffffffc0205648 <etext+0x28>
ffffffffc02000c4:	0d0000ef          	jal	ra,ffffffffc0200194 <cprintf>
readline(const char *prompt) {
ffffffffc02000c8:	4481                	li	s1,0
    while (1) {
        c = getchar();
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ca:	497d                	li	s2,31
            cputchar(c);
            buf[i ++] = c;
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000cc:	49a1                	li	s3,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000ce:	4aa9                	li	s5,10
ffffffffc02000d0:	4b35                	li	s6,13
            buf[i ++] = c;
ffffffffc02000d2:	00098b97          	auipc	s7,0x98
ffffffffc02000d6:	616b8b93          	addi	s7,s7,1558 # ffffffffc02986e8 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000da:	3fe00a13          	li	s4,1022
        c = getchar();
ffffffffc02000de:	0ee000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000e2:	00054a63          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000e6:	00a95a63          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc02000ea:	029a5263          	bge	s4,s1,ffffffffc020010e <readline+0x68>
        c = getchar();
ffffffffc02000ee:	0de000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000f2:	fe055ae3          	bgez	a0,ffffffffc02000e6 <readline+0x40>
            return NULL;
ffffffffc02000f6:	4501                	li	a0,0
ffffffffc02000f8:	a091                	j	ffffffffc020013c <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc02000fa:	03351463          	bne	a0,s3,ffffffffc0200122 <readline+0x7c>
ffffffffc02000fe:	e8a9                	bnez	s1,ffffffffc0200150 <readline+0xaa>
        c = getchar();
ffffffffc0200100:	0cc000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc0200104:	fe0549e3          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0200108:	fea959e3          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc020010c:	4481                	li	s1,0
            cputchar(c);
ffffffffc020010e:	e42a                	sd	a0,8(sp)
ffffffffc0200110:	0ba000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i ++] = c;
ffffffffc0200114:	6522                	ld	a0,8(sp)
ffffffffc0200116:	009b87b3          	add	a5,s7,s1
ffffffffc020011a:	2485                	addiw	s1,s1,1
ffffffffc020011c:	00a78023          	sb	a0,0(a5)
ffffffffc0200120:	bf7d                	j	ffffffffc02000de <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0200122:	01550463          	beq	a0,s5,ffffffffc020012a <readline+0x84>
ffffffffc0200126:	fb651ce3          	bne	a0,s6,ffffffffc02000de <readline+0x38>
            cputchar(c);
ffffffffc020012a:	0a0000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i] = '\0';
ffffffffc020012e:	00098517          	auipc	a0,0x98
ffffffffc0200132:	5ba50513          	addi	a0,a0,1466 # ffffffffc02986e8 <buf>
ffffffffc0200136:	94aa                	add	s1,s1,a0
ffffffffc0200138:	00048023          	sb	zero,0(s1)
            return buf;
        }
    }
}
ffffffffc020013c:	60a6                	ld	ra,72(sp)
ffffffffc020013e:	6486                	ld	s1,64(sp)
ffffffffc0200140:	7962                	ld	s2,56(sp)
ffffffffc0200142:	79c2                	ld	s3,48(sp)
ffffffffc0200144:	7a22                	ld	s4,40(sp)
ffffffffc0200146:	7a82                	ld	s5,32(sp)
ffffffffc0200148:	6b62                	ld	s6,24(sp)
ffffffffc020014a:	6bc2                	ld	s7,16(sp)
ffffffffc020014c:	6161                	addi	sp,sp,80
ffffffffc020014e:	8082                	ret
            cputchar(c);
ffffffffc0200150:	4521                	li	a0,8
ffffffffc0200152:	078000ef          	jal	ra,ffffffffc02001ca <cputchar>
            i --;
ffffffffc0200156:	34fd                	addiw	s1,s1,-1
ffffffffc0200158:	b759                	j	ffffffffc02000de <readline+0x38>

ffffffffc020015a <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020015a:	1141                	addi	sp,sp,-16
ffffffffc020015c:	e022                	sd	s0,0(sp)
ffffffffc020015e:	e406                	sd	ra,8(sp)
ffffffffc0200160:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200162:	3ec000ef          	jal	ra,ffffffffc020054e <cons_putc>
    (*cnt)++;
ffffffffc0200166:	401c                	lw	a5,0(s0)
}
ffffffffc0200168:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020016a:	2785                	addiw	a5,a5,1
ffffffffc020016c:	c01c                	sw	a5,0(s0)
}
ffffffffc020016e:	6402                	ld	s0,0(sp)
ffffffffc0200170:	0141                	addi	sp,sp,16
ffffffffc0200172:	8082                	ret

ffffffffc0200174 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200174:	1101                	addi	sp,sp,-32
ffffffffc0200176:	862a                	mv	a2,a0
ffffffffc0200178:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020017a:	00000517          	auipc	a0,0x0
ffffffffc020017e:	fe050513          	addi	a0,a0,-32 # ffffffffc020015a <cputch>
ffffffffc0200182:	006c                	addi	a1,sp,12
{
ffffffffc0200184:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc0200186:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc0200188:	04a050ef          	jal	ra,ffffffffc02051d2 <vprintfmt>
    return cnt;
}
ffffffffc020018c:	60e2                	ld	ra,24(sp)
ffffffffc020018e:	4532                	lw	a0,12(sp)
ffffffffc0200190:	6105                	addi	sp,sp,32
ffffffffc0200192:	8082                	ret

ffffffffc0200194 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc0200194:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc0200196:	02810313          	addi	t1,sp,40 # ffffffffc020a028 <boot_page_table_sv39+0x28>
{
ffffffffc020019a:	8e2a                	mv	t3,a0
ffffffffc020019c:	f42e                	sd	a1,40(sp)
ffffffffc020019e:	f832                	sd	a2,48(sp)
ffffffffc02001a0:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001a2:	00000517          	auipc	a0,0x0
ffffffffc02001a6:	fb850513          	addi	a0,a0,-72 # ffffffffc020015a <cputch>
ffffffffc02001aa:	004c                	addi	a1,sp,4
ffffffffc02001ac:	869a                	mv	a3,t1
ffffffffc02001ae:	8672                	mv	a2,t3
{
ffffffffc02001b0:	ec06                	sd	ra,24(sp)
ffffffffc02001b2:	e0ba                	sd	a4,64(sp)
ffffffffc02001b4:	e4be                	sd	a5,72(sp)
ffffffffc02001b6:	e8c2                	sd	a6,80(sp)
ffffffffc02001b8:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc02001ba:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc02001bc:	c202                	sw	zero,4(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001be:	014050ef          	jal	ra,ffffffffc02051d2 <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001c2:	60e2                	ld	ra,24(sp)
ffffffffc02001c4:	4512                	lw	a0,4(sp)
ffffffffc02001c6:	6125                	addi	sp,sp,96
ffffffffc02001c8:	8082                	ret

ffffffffc02001ca <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001ca:	a651                	j	ffffffffc020054e <cons_putc>

ffffffffc02001cc <getchar>:
    return cnt;
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001cc:	1141                	addi	sp,sp,-16
ffffffffc02001ce:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc02001d0:	3b2000ef          	jal	ra,ffffffffc0200582 <cons_getc>
ffffffffc02001d4:	dd75                	beqz	a0,ffffffffc02001d0 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001d6:	60a2                	ld	ra,8(sp)
ffffffffc02001d8:	0141                	addi	sp,sp,16
ffffffffc02001da:	8082                	ret

ffffffffc02001dc <print_kerninfo>:
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void)
{
ffffffffc02001dc:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001de:	00005517          	auipc	a0,0x5
ffffffffc02001e2:	47250513          	addi	a0,a0,1138 # ffffffffc0205650 <etext+0x30>
{
ffffffffc02001e6:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e8:	fadff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ec:	00000597          	auipc	a1,0x0
ffffffffc02001f0:	e5e58593          	addi	a1,a1,-418 # ffffffffc020004a <kern_init>
ffffffffc02001f4:	00005517          	auipc	a0,0x5
ffffffffc02001f8:	47c50513          	addi	a0,a0,1148 # ffffffffc0205670 <etext+0x50>
ffffffffc02001fc:	f99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200200:	00005597          	auipc	a1,0x5
ffffffffc0200204:	42058593          	addi	a1,a1,1056 # ffffffffc0205620 <etext>
ffffffffc0200208:	00005517          	auipc	a0,0x5
ffffffffc020020c:	48850513          	addi	a0,a0,1160 # ffffffffc0205690 <etext+0x70>
ffffffffc0200210:	f85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200214:	00098597          	auipc	a1,0x98
ffffffffc0200218:	4d458593          	addi	a1,a1,1236 # ffffffffc02986e8 <buf>
ffffffffc020021c:	00005517          	auipc	a0,0x5
ffffffffc0200220:	49450513          	addi	a0,a0,1172 # ffffffffc02056b0 <etext+0x90>
ffffffffc0200224:	f71ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200228:	0009d597          	auipc	a1,0x9d
ffffffffc020022c:	96c58593          	addi	a1,a1,-1684 # ffffffffc029cb94 <end>
ffffffffc0200230:	00005517          	auipc	a0,0x5
ffffffffc0200234:	4a050513          	addi	a0,a0,1184 # ffffffffc02056d0 <etext+0xb0>
ffffffffc0200238:	f5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023c:	0009d597          	auipc	a1,0x9d
ffffffffc0200240:	d5758593          	addi	a1,a1,-681 # ffffffffc029cf93 <end+0x3ff>
ffffffffc0200244:	00000797          	auipc	a5,0x0
ffffffffc0200248:	e0678793          	addi	a5,a5,-506 # ffffffffc020004a <kern_init>
ffffffffc020024c:	40f587b3          	sub	a5,a1,a5
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200250:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc0200254:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200256:	3ff5f593          	andi	a1,a1,1023
ffffffffc020025a:	95be                	add	a1,a1,a5
ffffffffc020025c:	85a9                	srai	a1,a1,0xa
ffffffffc020025e:	00005517          	auipc	a0,0x5
ffffffffc0200262:	49250513          	addi	a0,a0,1170 # ffffffffc02056f0 <etext+0xd0>
}
ffffffffc0200266:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200268:	b735                	j	ffffffffc0200194 <cprintf>

ffffffffc020026a <print_stackframe>:
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void)
{
ffffffffc020026a:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc020026c:	00005617          	auipc	a2,0x5
ffffffffc0200270:	4b460613          	addi	a2,a2,1204 # ffffffffc0205720 <etext+0x100>
ffffffffc0200274:	04f00593          	li	a1,79
ffffffffc0200278:	00005517          	auipc	a0,0x5
ffffffffc020027c:	4c050513          	addi	a0,a0,1216 # ffffffffc0205738 <etext+0x118>
{
ffffffffc0200280:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc0200282:	1cc000ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200286 <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int mon_help(int argc, char **argv, struct trapframe *tf)
{
ffffffffc0200286:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i++)
    {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200288:	00005617          	auipc	a2,0x5
ffffffffc020028c:	4c860613          	addi	a2,a2,1224 # ffffffffc0205750 <etext+0x130>
ffffffffc0200290:	00005597          	auipc	a1,0x5
ffffffffc0200294:	4e058593          	addi	a1,a1,1248 # ffffffffc0205770 <etext+0x150>
ffffffffc0200298:	00005517          	auipc	a0,0x5
ffffffffc020029c:	4e050513          	addi	a0,a0,1248 # ffffffffc0205778 <etext+0x158>
{
ffffffffc02002a0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a2:	ef3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002a6:	00005617          	auipc	a2,0x5
ffffffffc02002aa:	4e260613          	addi	a2,a2,1250 # ffffffffc0205788 <etext+0x168>
ffffffffc02002ae:	00005597          	auipc	a1,0x5
ffffffffc02002b2:	50258593          	addi	a1,a1,1282 # ffffffffc02057b0 <etext+0x190>
ffffffffc02002b6:	00005517          	auipc	a0,0x5
ffffffffc02002ba:	4c250513          	addi	a0,a0,1218 # ffffffffc0205778 <etext+0x158>
ffffffffc02002be:	ed7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002c2:	00005617          	auipc	a2,0x5
ffffffffc02002c6:	4fe60613          	addi	a2,a2,1278 # ffffffffc02057c0 <etext+0x1a0>
ffffffffc02002ca:	00005597          	auipc	a1,0x5
ffffffffc02002ce:	51658593          	addi	a1,a1,1302 # ffffffffc02057e0 <etext+0x1c0>
ffffffffc02002d2:	00005517          	auipc	a0,0x5
ffffffffc02002d6:	4a650513          	addi	a0,a0,1190 # ffffffffc0205778 <etext+0x158>
ffffffffc02002da:	ebbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    return 0;
}
ffffffffc02002de:	60a2                	ld	ra,8(sp)
ffffffffc02002e0:	4501                	li	a0,0
ffffffffc02002e2:	0141                	addi	sp,sp,16
ffffffffc02002e4:	8082                	ret

ffffffffc02002e6 <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int mon_kerninfo(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002e6:	1141                	addi	sp,sp,-16
ffffffffc02002e8:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002ea:	ef3ff0ef          	jal	ra,ffffffffc02001dc <print_kerninfo>
    return 0;
}
ffffffffc02002ee:	60a2                	ld	ra,8(sp)
ffffffffc02002f0:	4501                	li	a0,0
ffffffffc02002f2:	0141                	addi	sp,sp,16
ffffffffc02002f4:	8082                	ret

ffffffffc02002f6 <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int mon_backtrace(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002f6:	1141                	addi	sp,sp,-16
ffffffffc02002f8:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc02002fa:	f71ff0ef          	jal	ra,ffffffffc020026a <print_stackframe>
    return 0;
}
ffffffffc02002fe:	60a2                	ld	ra,8(sp)
ffffffffc0200300:	4501                	li	a0,0
ffffffffc0200302:	0141                	addi	sp,sp,16
ffffffffc0200304:	8082                	ret

ffffffffc0200306 <kmonitor>:
{
ffffffffc0200306:	7115                	addi	sp,sp,-224
ffffffffc0200308:	ed5e                	sd	s7,152(sp)
ffffffffc020030a:	8baa                	mv	s7,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020030c:	00005517          	auipc	a0,0x5
ffffffffc0200310:	4e450513          	addi	a0,a0,1252 # ffffffffc02057f0 <etext+0x1d0>
{
ffffffffc0200314:	ed86                	sd	ra,216(sp)
ffffffffc0200316:	e9a2                	sd	s0,208(sp)
ffffffffc0200318:	e5a6                	sd	s1,200(sp)
ffffffffc020031a:	e1ca                	sd	s2,192(sp)
ffffffffc020031c:	fd4e                	sd	s3,184(sp)
ffffffffc020031e:	f952                	sd	s4,176(sp)
ffffffffc0200320:	f556                	sd	s5,168(sp)
ffffffffc0200322:	f15a                	sd	s6,160(sp)
ffffffffc0200324:	e962                	sd	s8,144(sp)
ffffffffc0200326:	e566                	sd	s9,136(sp)
ffffffffc0200328:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020032a:	e6bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc020032e:	00005517          	auipc	a0,0x5
ffffffffc0200332:	4ea50513          	addi	a0,a0,1258 # ffffffffc0205818 <etext+0x1f8>
ffffffffc0200336:	e5fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (tf != NULL)
ffffffffc020033a:	000b8563          	beqz	s7,ffffffffc0200344 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033e:	855e                	mv	a0,s7
ffffffffc0200340:	025000ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
ffffffffc0200344:	00005c17          	auipc	s8,0x5
ffffffffc0200348:	544c0c13          	addi	s8,s8,1348 # ffffffffc0205888 <commands>
        if ((buf = readline("K> ")) != NULL)
ffffffffc020034c:	00005917          	auipc	s2,0x5
ffffffffc0200350:	4f490913          	addi	s2,s2,1268 # ffffffffc0205840 <etext+0x220>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200354:	00005497          	auipc	s1,0x5
ffffffffc0200358:	4f448493          	addi	s1,s1,1268 # ffffffffc0205848 <etext+0x228>
        if (argc == MAXARGS - 1)
ffffffffc020035c:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020035e:	00005b17          	auipc	s6,0x5
ffffffffc0200362:	4f2b0b13          	addi	s6,s6,1266 # ffffffffc0205850 <etext+0x230>
        argv[argc++] = buf;
ffffffffc0200366:	00005a17          	auipc	s4,0x5
ffffffffc020036a:	40aa0a13          	addi	s4,s4,1034 # ffffffffc0205770 <etext+0x150>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020036e:	4a8d                	li	s5,3
        if ((buf = readline("K> ")) != NULL)
ffffffffc0200370:	854a                	mv	a0,s2
ffffffffc0200372:	d35ff0ef          	jal	ra,ffffffffc02000a6 <readline>
ffffffffc0200376:	842a                	mv	s0,a0
ffffffffc0200378:	dd65                	beqz	a0,ffffffffc0200370 <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020037a:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc020037e:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200380:	e1bd                	bnez	a1,ffffffffc02003e6 <kmonitor+0xe0>
    if (argc == 0)
ffffffffc0200382:	fe0c87e3          	beqz	s9,ffffffffc0200370 <kmonitor+0x6a>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200386:	6582                	ld	a1,0(sp)
ffffffffc0200388:	00005d17          	auipc	s10,0x5
ffffffffc020038c:	500d0d13          	addi	s10,s10,1280 # ffffffffc0205888 <commands>
        argv[argc++] = buf;
ffffffffc0200390:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200392:	4401                	li	s0,0
ffffffffc0200394:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200396:	206050ef          	jal	ra,ffffffffc020559c <strcmp>
ffffffffc020039a:	c919                	beqz	a0,ffffffffc02003b0 <kmonitor+0xaa>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020039c:	2405                	addiw	s0,s0,1
ffffffffc020039e:	0b540063          	beq	s0,s5,ffffffffc020043e <kmonitor+0x138>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003a2:	000d3503          	ld	a0,0(s10)
ffffffffc02003a6:	6582                	ld	a1,0(sp)
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc02003a8:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003aa:	1f2050ef          	jal	ra,ffffffffc020559c <strcmp>
ffffffffc02003ae:	f57d                	bnez	a0,ffffffffc020039c <kmonitor+0x96>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc02003b0:	00141793          	slli	a5,s0,0x1
ffffffffc02003b4:	97a2                	add	a5,a5,s0
ffffffffc02003b6:	078e                	slli	a5,a5,0x3
ffffffffc02003b8:	97e2                	add	a5,a5,s8
ffffffffc02003ba:	6b9c                	ld	a5,16(a5)
ffffffffc02003bc:	865e                	mv	a2,s7
ffffffffc02003be:	002c                	addi	a1,sp,8
ffffffffc02003c0:	fffc851b          	addiw	a0,s9,-1
ffffffffc02003c4:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0)
ffffffffc02003c6:	fa0555e3          	bgez	a0,ffffffffc0200370 <kmonitor+0x6a>
}
ffffffffc02003ca:	60ee                	ld	ra,216(sp)
ffffffffc02003cc:	644e                	ld	s0,208(sp)
ffffffffc02003ce:	64ae                	ld	s1,200(sp)
ffffffffc02003d0:	690e                	ld	s2,192(sp)
ffffffffc02003d2:	79ea                	ld	s3,184(sp)
ffffffffc02003d4:	7a4a                	ld	s4,176(sp)
ffffffffc02003d6:	7aaa                	ld	s5,168(sp)
ffffffffc02003d8:	7b0a                	ld	s6,160(sp)
ffffffffc02003da:	6bea                	ld	s7,152(sp)
ffffffffc02003dc:	6c4a                	ld	s8,144(sp)
ffffffffc02003de:	6caa                	ld	s9,136(sp)
ffffffffc02003e0:	6d0a                	ld	s10,128(sp)
ffffffffc02003e2:	612d                	addi	sp,sp,224
ffffffffc02003e4:	8082                	ret
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003e6:	8526                	mv	a0,s1
ffffffffc02003e8:	1f8050ef          	jal	ra,ffffffffc02055e0 <strchr>
ffffffffc02003ec:	c901                	beqz	a0,ffffffffc02003fc <kmonitor+0xf6>
ffffffffc02003ee:	00144583          	lbu	a1,1(s0)
            *buf++ = '\0';
ffffffffc02003f2:	00040023          	sb	zero,0(s0)
ffffffffc02003f6:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003f8:	d5c9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc02003fa:	b7f5                	j	ffffffffc02003e6 <kmonitor+0xe0>
        if (*buf == '\0')
ffffffffc02003fc:	00044783          	lbu	a5,0(s0)
ffffffffc0200400:	d3c9                	beqz	a5,ffffffffc0200382 <kmonitor+0x7c>
        if (argc == MAXARGS - 1)
ffffffffc0200402:	033c8963          	beq	s9,s3,ffffffffc0200434 <kmonitor+0x12e>
        argv[argc++] = buf;
ffffffffc0200406:	003c9793          	slli	a5,s9,0x3
ffffffffc020040a:	0118                	addi	a4,sp,128
ffffffffc020040c:	97ba                	add	a5,a5,a4
ffffffffc020040e:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200412:	00044583          	lbu	a1,0(s0)
        argv[argc++] = buf;
ffffffffc0200416:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200418:	e591                	bnez	a1,ffffffffc0200424 <kmonitor+0x11e>
ffffffffc020041a:	b7b5                	j	ffffffffc0200386 <kmonitor+0x80>
ffffffffc020041c:	00144583          	lbu	a1,1(s0)
            buf++;
ffffffffc0200420:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200422:	d1a5                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200424:	8526                	mv	a0,s1
ffffffffc0200426:	1ba050ef          	jal	ra,ffffffffc02055e0 <strchr>
ffffffffc020042a:	d96d                	beqz	a0,ffffffffc020041c <kmonitor+0x116>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020042c:	00044583          	lbu	a1,0(s0)
ffffffffc0200430:	d9a9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200432:	bf55                	j	ffffffffc02003e6 <kmonitor+0xe0>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc0200434:	45c1                	li	a1,16
ffffffffc0200436:	855a                	mv	a0,s6
ffffffffc0200438:	d5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc020043c:	b7e9                	j	ffffffffc0200406 <kmonitor+0x100>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc020043e:	6582                	ld	a1,0(sp)
ffffffffc0200440:	00005517          	auipc	a0,0x5
ffffffffc0200444:	43050513          	addi	a0,a0,1072 # ffffffffc0205870 <etext+0x250>
ffffffffc0200448:	d4dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return 0;
ffffffffc020044c:	b715                	j	ffffffffc0200370 <kmonitor+0x6a>

ffffffffc020044e <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void __panic(const char *file, int line, const char *fmt, ...)
{
    if (is_panic)
ffffffffc020044e:	0009c317          	auipc	t1,0x9c
ffffffffc0200452:	6c230313          	addi	t1,t1,1730 # ffffffffc029cb10 <is_panic>
ffffffffc0200456:	00033e03          	ld	t3,0(t1)
{
ffffffffc020045a:	715d                	addi	sp,sp,-80
ffffffffc020045c:	ec06                	sd	ra,24(sp)
ffffffffc020045e:	e822                	sd	s0,16(sp)
ffffffffc0200460:	f436                	sd	a3,40(sp)
ffffffffc0200462:	f83a                	sd	a4,48(sp)
ffffffffc0200464:	fc3e                	sd	a5,56(sp)
ffffffffc0200466:	e0c2                	sd	a6,64(sp)
ffffffffc0200468:	e4c6                	sd	a7,72(sp)
    if (is_panic)
ffffffffc020046a:	020e1a63          	bnez	t3,ffffffffc020049e <__panic+0x50>
    {
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc020046e:	4785                	li	a5,1
ffffffffc0200470:	00f33023          	sd	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc0200474:	8432                	mv	s0,a2
ffffffffc0200476:	103c                	addi	a5,sp,40
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200478:	862e                	mv	a2,a1
ffffffffc020047a:	85aa                	mv	a1,a0
ffffffffc020047c:	00005517          	auipc	a0,0x5
ffffffffc0200480:	45450513          	addi	a0,a0,1108 # ffffffffc02058d0 <commands+0x48>
    va_start(ap, fmt);
ffffffffc0200484:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200486:	d0fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc020048a:	65a2                	ld	a1,8(sp)
ffffffffc020048c:	8522                	mv	a0,s0
ffffffffc020048e:	ce7ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc0200492:	00006517          	auipc	a0,0x6
ffffffffc0200496:	4e650513          	addi	a0,a0,1254 # ffffffffc0206978 <default_pmm_manager+0x5a8>
ffffffffc020049a:	cfbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc020049e:	4501                	li	a0,0
ffffffffc02004a0:	4581                	li	a1,0
ffffffffc02004a2:	4601                	li	a2,0
ffffffffc02004a4:	48a1                	li	a7,8
ffffffffc02004a6:	00000073          	ecall
    va_end(ap);

panic_dead:
    // No debug monitor here
    sbi_shutdown();
    intr_disable();
ffffffffc02004aa:	4ca000ef          	jal	ra,ffffffffc0200974 <intr_disable>
    while (1)
    {
        kmonitor(NULL);
ffffffffc02004ae:	4501                	li	a0,0
ffffffffc02004b0:	e57ff0ef          	jal	ra,ffffffffc0200306 <kmonitor>
    while (1)
ffffffffc02004b4:	bfed                	j	ffffffffc02004ae <__panic+0x60>

ffffffffc02004b6 <__warn>:
    }
}

/* __warn - like panic, but don't */
void __warn(const char *file, int line, const char *fmt, ...)
{
ffffffffc02004b6:	715d                	addi	sp,sp,-80
ffffffffc02004b8:	832e                	mv	t1,a1
ffffffffc02004ba:	e822                	sd	s0,16(sp)
    va_list ap;
    va_start(ap, fmt);
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004bc:	85aa                	mv	a1,a0
{
ffffffffc02004be:	8432                	mv	s0,a2
ffffffffc02004c0:	fc3e                	sd	a5,56(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c2:	861a                	mv	a2,t1
    va_start(ap, fmt);
ffffffffc02004c4:	103c                	addi	a5,sp,40
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c6:	00005517          	auipc	a0,0x5
ffffffffc02004ca:	42a50513          	addi	a0,a0,1066 # ffffffffc02058f0 <commands+0x68>
{
ffffffffc02004ce:	ec06                	sd	ra,24(sp)
ffffffffc02004d0:	f436                	sd	a3,40(sp)
ffffffffc02004d2:	f83a                	sd	a4,48(sp)
ffffffffc02004d4:	e0c2                	sd	a6,64(sp)
ffffffffc02004d6:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc02004d8:	e43e                	sd	a5,8(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004da:	cbbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc02004de:	65a2                	ld	a1,8(sp)
ffffffffc02004e0:	8522                	mv	a0,s0
ffffffffc02004e2:	c93ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc02004e6:	00006517          	auipc	a0,0x6
ffffffffc02004ea:	49250513          	addi	a0,a0,1170 # ffffffffc0206978 <default_pmm_manager+0x5a8>
ffffffffc02004ee:	ca7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    va_end(ap);
}
ffffffffc02004f2:	60e2                	ld	ra,24(sp)
ffffffffc02004f4:	6442                	ld	s0,16(sp)
ffffffffc02004f6:	6161                	addi	sp,sp,80
ffffffffc02004f8:	8082                	ret

ffffffffc02004fa <clock_init>:
 * and then enable IRQ_TIMER.
 * */
void clock_init(void) {
    // divided by 500 when using Spike(2MHz)
    // divided by 100 when using QEMU(10MHz)
    timebase = 1e7 / 100;
ffffffffc02004fa:	67e1                	lui	a5,0x18
ffffffffc02004fc:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_waitkill_out_size+0xe7b8>
ffffffffc0200500:	0009c717          	auipc	a4,0x9c
ffffffffc0200504:	62f73023          	sd	a5,1568(a4) # ffffffffc029cb20 <timebase>
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200508:	c0102573          	rdtime	a0
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc020050c:	4581                	li	a1,0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc020050e:	953e                	add	a0,a0,a5
ffffffffc0200510:	4601                	li	a2,0
ffffffffc0200512:	4881                	li	a7,0
ffffffffc0200514:	00000073          	ecall
    set_csr(sie, MIP_STIP);
ffffffffc0200518:	02000793          	li	a5,32
ffffffffc020051c:	1047a7f3          	csrrs	a5,sie,a5
    cprintf("++ setup timer interrupts\n");
ffffffffc0200520:	00005517          	auipc	a0,0x5
ffffffffc0200524:	3f050513          	addi	a0,a0,1008 # ffffffffc0205910 <commands+0x88>
    ticks = 0;
ffffffffc0200528:	0009c797          	auipc	a5,0x9c
ffffffffc020052c:	5e07b823          	sd	zero,1520(a5) # ffffffffc029cb18 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200530:	b195                	j	ffffffffc0200194 <cprintf>

ffffffffc0200532 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200532:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200536:	0009c797          	auipc	a5,0x9c
ffffffffc020053a:	5ea7b783          	ld	a5,1514(a5) # ffffffffc029cb20 <timebase>
ffffffffc020053e:	953e                	add	a0,a0,a5
ffffffffc0200540:	4581                	li	a1,0
ffffffffc0200542:	4601                	li	a2,0
ffffffffc0200544:	4881                	li	a7,0
ffffffffc0200546:	00000073          	ecall
ffffffffc020054a:	8082                	ret

ffffffffc020054c <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc020054c:	8082                	ret

ffffffffc020054e <cons_putc>:
#include <riscv.h>
#include <assert.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020054e:	100027f3          	csrr	a5,sstatus
ffffffffc0200552:	8b89                	andi	a5,a5,2
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc0200554:	0ff57513          	zext.b	a0,a0
ffffffffc0200558:	e799                	bnez	a5,ffffffffc0200566 <cons_putc+0x18>
ffffffffc020055a:	4581                	li	a1,0
ffffffffc020055c:	4601                	li	a2,0
ffffffffc020055e:	4885                	li	a7,1
ffffffffc0200560:	00000073          	ecall
    return 0;
}

static inline void __intr_restore(bool flag)
{
    if (flag)
ffffffffc0200564:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc0200566:	1101                	addi	sp,sp,-32
ffffffffc0200568:	ec06                	sd	ra,24(sp)
ffffffffc020056a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020056c:	408000ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0200570:	6522                	ld	a0,8(sp)
ffffffffc0200572:	4581                	li	a1,0
ffffffffc0200574:	4601                	li	a2,0
ffffffffc0200576:	4885                	li	a7,1
ffffffffc0200578:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc020057c:	60e2                	ld	ra,24(sp)
ffffffffc020057e:	6105                	addi	sp,sp,32
    {
        intr_enable();
ffffffffc0200580:	a6fd                	j	ffffffffc020096e <intr_enable>

ffffffffc0200582 <cons_getc>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0200582:	100027f3          	csrr	a5,sstatus
ffffffffc0200586:	8b89                	andi	a5,a5,2
ffffffffc0200588:	eb89                	bnez	a5,ffffffffc020059a <cons_getc+0x18>
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc020058a:	4501                	li	a0,0
ffffffffc020058c:	4581                	li	a1,0
ffffffffc020058e:	4601                	li	a2,0
ffffffffc0200590:	4889                	li	a7,2
ffffffffc0200592:	00000073          	ecall
ffffffffc0200596:	2501                	sext.w	a0,a0
    {
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    return c;
}
ffffffffc0200598:	8082                	ret
int cons_getc(void) {
ffffffffc020059a:	1101                	addi	sp,sp,-32
ffffffffc020059c:	ec06                	sd	ra,24(sp)
        intr_disable();
ffffffffc020059e:	3d6000ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02005a2:	4501                	li	a0,0
ffffffffc02005a4:	4581                	li	a1,0
ffffffffc02005a6:	4601                	li	a2,0
ffffffffc02005a8:	4889                	li	a7,2
ffffffffc02005aa:	00000073          	ecall
ffffffffc02005ae:	2501                	sext.w	a0,a0
ffffffffc02005b0:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc02005b2:	3bc000ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc02005b6:	60e2                	ld	ra,24(sp)
ffffffffc02005b8:	6522                	ld	a0,8(sp)
ffffffffc02005ba:	6105                	addi	sp,sp,32
ffffffffc02005bc:	8082                	ret

ffffffffc02005be <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc02005be:	7119                	addi	sp,sp,-128
    cprintf("DTB Init\n");
ffffffffc02005c0:	00005517          	auipc	a0,0x5
ffffffffc02005c4:	37050513          	addi	a0,a0,880 # ffffffffc0205930 <commands+0xa8>
void dtb_init(void) {
ffffffffc02005c8:	fc86                	sd	ra,120(sp)
ffffffffc02005ca:	f8a2                	sd	s0,112(sp)
ffffffffc02005cc:	e8d2                	sd	s4,80(sp)
ffffffffc02005ce:	f4a6                	sd	s1,104(sp)
ffffffffc02005d0:	f0ca                	sd	s2,96(sp)
ffffffffc02005d2:	ecce                	sd	s3,88(sp)
ffffffffc02005d4:	e4d6                	sd	s5,72(sp)
ffffffffc02005d6:	e0da                	sd	s6,64(sp)
ffffffffc02005d8:	fc5e                	sd	s7,56(sp)
ffffffffc02005da:	f862                	sd	s8,48(sp)
ffffffffc02005dc:	f466                	sd	s9,40(sp)
ffffffffc02005de:	f06a                	sd	s10,32(sp)
ffffffffc02005e0:	ec6e                	sd	s11,24(sp)
    cprintf("DTB Init\n");
ffffffffc02005e2:	bb3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005e6:	0000b597          	auipc	a1,0xb
ffffffffc02005ea:	a1a5b583          	ld	a1,-1510(a1) # ffffffffc020b000 <boot_hartid>
ffffffffc02005ee:	00005517          	auipc	a0,0x5
ffffffffc02005f2:	35250513          	addi	a0,a0,850 # ffffffffc0205940 <commands+0xb8>
ffffffffc02005f6:	b9fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005fa:	0000b417          	auipc	s0,0xb
ffffffffc02005fe:	a0e40413          	addi	s0,s0,-1522 # ffffffffc020b008 <boot_dtb>
ffffffffc0200602:	600c                	ld	a1,0(s0)
ffffffffc0200604:	00005517          	auipc	a0,0x5
ffffffffc0200608:	34c50513          	addi	a0,a0,844 # ffffffffc0205950 <commands+0xc8>
ffffffffc020060c:	b89ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc0200610:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc0200614:	00005517          	auipc	a0,0x5
ffffffffc0200618:	35450513          	addi	a0,a0,852 # ffffffffc0205968 <commands+0xe0>
    if (boot_dtb == 0) {
ffffffffc020061c:	120a0463          	beqz	s4,ffffffffc0200744 <dtb_init+0x186>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc0200620:	57f5                	li	a5,-3
ffffffffc0200622:	07fa                	slli	a5,a5,0x1e
ffffffffc0200624:	00fa0733          	add	a4,s4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc0200628:	431c                	lw	a5,0(a4)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020062a:	00ff0637          	lui	a2,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020062e:	6b41                	lui	s6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200630:	0087d59b          	srliw	a1,a5,0x8
ffffffffc0200634:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200638:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020063c:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200640:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200644:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200646:	8ec9                	or	a3,a3,a0
ffffffffc0200648:	0087979b          	slliw	a5,a5,0x8
ffffffffc020064c:	1b7d                	addi	s6,s6,-1
ffffffffc020064e:	0167f7b3          	and	a5,a5,s6
ffffffffc0200652:	8dd5                	or	a1,a1,a3
ffffffffc0200654:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc0200656:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020065a:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc020065c:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfe43359>
ffffffffc0200660:	10f59163          	bne	a1,a5,ffffffffc0200762 <dtb_init+0x1a4>
        return;
    }
    
    // 提取内存信息
    uint64_t mem_base, mem_size;
    if (extract_memory_info(dtb_vaddr, header, &mem_base, &mem_size) == 0) {
ffffffffc0200664:	471c                	lw	a5,8(a4)
ffffffffc0200666:	4754                	lw	a3,12(a4)
    int in_memory_node = 0;
ffffffffc0200668:	4c81                	li	s9,0
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020066a:	0087d59b          	srliw	a1,a5,0x8
ffffffffc020066e:	0086d51b          	srliw	a0,a3,0x8
ffffffffc0200672:	0186941b          	slliw	s0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200676:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020067a:	01879a1b          	slliw	s4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020067e:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200682:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200686:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020068a:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020068e:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200692:	8d71                	and	a0,a0,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200694:	01146433          	or	s0,s0,a7
ffffffffc0200698:	0086969b          	slliw	a3,a3,0x8
ffffffffc020069c:	010a6a33          	or	s4,s4,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006a0:	8e6d                	and	a2,a2,a1
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006a2:	0087979b          	slliw	a5,a5,0x8
ffffffffc02006a6:	8c49                	or	s0,s0,a0
ffffffffc02006a8:	0166f6b3          	and	a3,a3,s6
ffffffffc02006ac:	00ca6a33          	or	s4,s4,a2
ffffffffc02006b0:	0167f7b3          	and	a5,a5,s6
ffffffffc02006b4:	8c55                	or	s0,s0,a3
ffffffffc02006b6:	00fa6a33          	or	s4,s4,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006ba:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006bc:	1a02                	slli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006be:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006c0:	020a5a13          	srli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006c4:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006c6:	9a3a                	add	s4,s4,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006c8:	00ff0c37          	lui	s8,0xff0
        switch (token) {
ffffffffc02006cc:	4b8d                	li	s7,3
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006ce:	00005917          	auipc	s2,0x5
ffffffffc02006d2:	2ea90913          	addi	s2,s2,746 # ffffffffc02059b8 <commands+0x130>
ffffffffc02006d6:	49bd                	li	s3,15
        switch (token) {
ffffffffc02006d8:	4d91                	li	s11,4
ffffffffc02006da:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02006dc:	00005497          	auipc	s1,0x5
ffffffffc02006e0:	2d448493          	addi	s1,s1,724 # ffffffffc02059b0 <commands+0x128>
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006e4:	000a2703          	lw	a4,0(s4)
ffffffffc02006e8:	004a0a93          	addi	s5,s4,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ec:	0087569b          	srliw	a3,a4,0x8
ffffffffc02006f0:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006f4:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006f8:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006fc:	0107571b          	srliw	a4,a4,0x10
ffffffffc0200700:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200702:	0186f6b3          	and	a3,a3,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200706:	0087171b          	slliw	a4,a4,0x8
ffffffffc020070a:	8fd5                	or	a5,a5,a3
ffffffffc020070c:	00eb7733          	and	a4,s6,a4
ffffffffc0200710:	8fd9                	or	a5,a5,a4
ffffffffc0200712:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc0200714:	09778c63          	beq	a5,s7,ffffffffc02007ac <dtb_init+0x1ee>
ffffffffc0200718:	00fbea63          	bltu	s7,a5,ffffffffc020072c <dtb_init+0x16e>
ffffffffc020071c:	07a78663          	beq	a5,s10,ffffffffc0200788 <dtb_init+0x1ca>
ffffffffc0200720:	4709                	li	a4,2
ffffffffc0200722:	00e79763          	bne	a5,a4,ffffffffc0200730 <dtb_init+0x172>
ffffffffc0200726:	4c81                	li	s9,0
ffffffffc0200728:	8a56                	mv	s4,s5
ffffffffc020072a:	bf6d                	j	ffffffffc02006e4 <dtb_init+0x126>
ffffffffc020072c:	ffb78ee3          	beq	a5,s11,ffffffffc0200728 <dtb_init+0x16a>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc0200730:	00005517          	auipc	a0,0x5
ffffffffc0200734:	30050513          	addi	a0,a0,768 # ffffffffc0205a30 <commands+0x1a8>
ffffffffc0200738:	a5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc020073c:	00005517          	auipc	a0,0x5
ffffffffc0200740:	32c50513          	addi	a0,a0,812 # ffffffffc0205a68 <commands+0x1e0>
}
ffffffffc0200744:	7446                	ld	s0,112(sp)
ffffffffc0200746:	70e6                	ld	ra,120(sp)
ffffffffc0200748:	74a6                	ld	s1,104(sp)
ffffffffc020074a:	7906                	ld	s2,96(sp)
ffffffffc020074c:	69e6                	ld	s3,88(sp)
ffffffffc020074e:	6a46                	ld	s4,80(sp)
ffffffffc0200750:	6aa6                	ld	s5,72(sp)
ffffffffc0200752:	6b06                	ld	s6,64(sp)
ffffffffc0200754:	7be2                	ld	s7,56(sp)
ffffffffc0200756:	7c42                	ld	s8,48(sp)
ffffffffc0200758:	7ca2                	ld	s9,40(sp)
ffffffffc020075a:	7d02                	ld	s10,32(sp)
ffffffffc020075c:	6de2                	ld	s11,24(sp)
ffffffffc020075e:	6109                	addi	sp,sp,128
    cprintf("DTB init completed\n");
ffffffffc0200760:	bc15                	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200762:	7446                	ld	s0,112(sp)
ffffffffc0200764:	70e6                	ld	ra,120(sp)
ffffffffc0200766:	74a6                	ld	s1,104(sp)
ffffffffc0200768:	7906                	ld	s2,96(sp)
ffffffffc020076a:	69e6                	ld	s3,88(sp)
ffffffffc020076c:	6a46                	ld	s4,80(sp)
ffffffffc020076e:	6aa6                	ld	s5,72(sp)
ffffffffc0200770:	6b06                	ld	s6,64(sp)
ffffffffc0200772:	7be2                	ld	s7,56(sp)
ffffffffc0200774:	7c42                	ld	s8,48(sp)
ffffffffc0200776:	7ca2                	ld	s9,40(sp)
ffffffffc0200778:	7d02                	ld	s10,32(sp)
ffffffffc020077a:	6de2                	ld	s11,24(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc020077c:	00005517          	auipc	a0,0x5
ffffffffc0200780:	20c50513          	addi	a0,a0,524 # ffffffffc0205988 <commands+0x100>
}
ffffffffc0200784:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200786:	b439                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc0200788:	8556                	mv	a0,s5
ffffffffc020078a:	5cb040ef          	jal	ra,ffffffffc0205554 <strlen>
ffffffffc020078e:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200790:	4619                	li	a2,6
ffffffffc0200792:	85a6                	mv	a1,s1
ffffffffc0200794:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc0200796:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200798:	623040ef          	jal	ra,ffffffffc02055ba <strncmp>
ffffffffc020079c:	e111                	bnez	a0,ffffffffc02007a0 <dtb_init+0x1e2>
                    in_memory_node = 1;
ffffffffc020079e:	4c85                	li	s9,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc02007a0:	0a91                	addi	s5,s5,4
ffffffffc02007a2:	9ad2                	add	s5,s5,s4
ffffffffc02007a4:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007a8:	8a56                	mv	s4,s5
ffffffffc02007aa:	bf2d                	j	ffffffffc02006e4 <dtb_init+0x126>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007ac:	004a2783          	lw	a5,4(s4)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007b0:	00ca0693          	addi	a3,s4,12
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007b4:	0087d71b          	srliw	a4,a5,0x8
ffffffffc02007b8:	01879a9b          	slliw	s5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007bc:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007c0:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007c4:	0107d79b          	srliw	a5,a5,0x10
ffffffffc02007c8:	00caeab3          	or	s5,s5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007cc:	01877733          	and	a4,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007d0:	0087979b          	slliw	a5,a5,0x8
ffffffffc02007d4:	00eaeab3          	or	s5,s5,a4
ffffffffc02007d8:	00fb77b3          	and	a5,s6,a5
ffffffffc02007dc:	00faeab3          	or	s5,s5,a5
ffffffffc02007e0:	2a81                	sext.w	s5,s5
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007e2:	000c9c63          	bnez	s9,ffffffffc02007fa <dtb_init+0x23c>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc02007e6:	1a82                	slli	s5,s5,0x20
ffffffffc02007e8:	00368793          	addi	a5,a3,3
ffffffffc02007ec:	020ada93          	srli	s5,s5,0x20
ffffffffc02007f0:	9abe                	add	s5,s5,a5
ffffffffc02007f2:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007f6:	8a56                	mv	s4,s5
ffffffffc02007f8:	b5f5                	j	ffffffffc02006e4 <dtb_init+0x126>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007fa:	008a2783          	lw	a5,8(s4)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007fe:	85ca                	mv	a1,s2
ffffffffc0200800:	e436                	sd	a3,8(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200802:	0087d51b          	srliw	a0,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200806:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020080a:	0187971b          	slliw	a4,a5,0x18
ffffffffc020080e:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200812:	0107d79b          	srliw	a5,a5,0x10
ffffffffc0200816:	8f51                	or	a4,a4,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200818:	01857533          	and	a0,a0,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020081c:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200820:	8d59                	or	a0,a0,a4
ffffffffc0200822:	00fb77b3          	and	a5,s6,a5
ffffffffc0200826:	8d5d                	or	a0,a0,a5
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc0200828:	1502                	slli	a0,a0,0x20
ffffffffc020082a:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc020082c:	9522                	add	a0,a0,s0
ffffffffc020082e:	56f040ef          	jal	ra,ffffffffc020559c <strcmp>
ffffffffc0200832:	66a2                	ld	a3,8(sp)
ffffffffc0200834:	f94d                	bnez	a0,ffffffffc02007e6 <dtb_init+0x228>
ffffffffc0200836:	fb59f8e3          	bgeu	s3,s5,ffffffffc02007e6 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc020083a:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc020083e:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200842:	00005517          	auipc	a0,0x5
ffffffffc0200846:	17e50513          	addi	a0,a0,382 # ffffffffc02059c0 <commands+0x138>
           fdt32_to_cpu(x >> 32);
ffffffffc020084a:	4207d613          	srai	a2,a5,0x20
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020084e:	0087d31b          	srliw	t1,a5,0x8
           fdt32_to_cpu(x >> 32);
ffffffffc0200852:	42075593          	srai	a1,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200856:	0187de1b          	srliw	t3,a5,0x18
ffffffffc020085a:	0186581b          	srliw	a6,a2,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020085e:	0187941b          	slliw	s0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200862:	0107d89b          	srliw	a7,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200866:	0187d693          	srli	a3,a5,0x18
ffffffffc020086a:	01861f1b          	slliw	t5,a2,0x18
ffffffffc020086e:	0087579b          	srliw	a5,a4,0x8
ffffffffc0200872:	0103131b          	slliw	t1,t1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200876:	0106561b          	srliw	a2,a2,0x10
ffffffffc020087a:	010f6f33          	or	t5,t5,a6
ffffffffc020087e:	0187529b          	srliw	t0,a4,0x18
ffffffffc0200882:	0185df9b          	srliw	t6,a1,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200886:	01837333          	and	t1,t1,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020088a:	01c46433          	or	s0,s0,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020088e:	0186f6b3          	and	a3,a3,s8
ffffffffc0200892:	01859e1b          	slliw	t3,a1,0x18
ffffffffc0200896:	01871e9b          	slliw	t4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020089a:	0107581b          	srliw	a6,a4,0x10
ffffffffc020089e:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008a2:	8361                	srli	a4,a4,0x18
ffffffffc02008a4:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008a8:	0105d59b          	srliw	a1,a1,0x10
ffffffffc02008ac:	01e6e6b3          	or	a3,a3,t5
ffffffffc02008b0:	00cb7633          	and	a2,s6,a2
ffffffffc02008b4:	0088181b          	slliw	a6,a6,0x8
ffffffffc02008b8:	0085959b          	slliw	a1,a1,0x8
ffffffffc02008bc:	00646433          	or	s0,s0,t1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008c0:	0187f7b3          	and	a5,a5,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008c4:	01fe6333          	or	t1,t3,t6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008c8:	01877c33          	and	s8,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008cc:	0088989b          	slliw	a7,a7,0x8
ffffffffc02008d0:	011b78b3          	and	a7,s6,a7
ffffffffc02008d4:	005eeeb3          	or	t4,t4,t0
ffffffffc02008d8:	00c6e733          	or	a4,a3,a2
ffffffffc02008dc:	006c6c33          	or	s8,s8,t1
ffffffffc02008e0:	010b76b3          	and	a3,s6,a6
ffffffffc02008e4:	00bb7b33          	and	s6,s6,a1
ffffffffc02008e8:	01d7e7b3          	or	a5,a5,t4
ffffffffc02008ec:	016c6b33          	or	s6,s8,s6
ffffffffc02008f0:	01146433          	or	s0,s0,a7
ffffffffc02008f4:	8fd5                	or	a5,a5,a3
           fdt32_to_cpu(x >> 32);
ffffffffc02008f6:	1702                	slli	a4,a4,0x20
ffffffffc02008f8:	1b02                	slli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008fa:	1782                	slli	a5,a5,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02008fc:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008fe:	1402                	slli	s0,s0,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc0200900:	020b5b13          	srli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc0200904:	0167eb33          	or	s6,a5,s6
ffffffffc0200908:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc020090a:	88bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc020090e:	85a2                	mv	a1,s0
ffffffffc0200910:	00005517          	auipc	a0,0x5
ffffffffc0200914:	0d050513          	addi	a0,a0,208 # ffffffffc02059e0 <commands+0x158>
ffffffffc0200918:	87dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc020091c:	014b5613          	srli	a2,s6,0x14
ffffffffc0200920:	85da                	mv	a1,s6
ffffffffc0200922:	00005517          	auipc	a0,0x5
ffffffffc0200926:	0d650513          	addi	a0,a0,214 # ffffffffc02059f8 <commands+0x170>
ffffffffc020092a:	86bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc020092e:	008b05b3          	add	a1,s6,s0
ffffffffc0200932:	15fd                	addi	a1,a1,-1
ffffffffc0200934:	00005517          	auipc	a0,0x5
ffffffffc0200938:	0e450513          	addi	a0,a0,228 # ffffffffc0205a18 <commands+0x190>
ffffffffc020093c:	859ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc0200940:	00005517          	auipc	a0,0x5
ffffffffc0200944:	12850513          	addi	a0,a0,296 # ffffffffc0205a68 <commands+0x1e0>
        memory_base = mem_base;
ffffffffc0200948:	0009c797          	auipc	a5,0x9c
ffffffffc020094c:	1e87b023          	sd	s0,480(a5) # ffffffffc029cb28 <memory_base>
        memory_size = mem_size;
ffffffffc0200950:	0009c797          	auipc	a5,0x9c
ffffffffc0200954:	1f67b023          	sd	s6,480(a5) # ffffffffc029cb30 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200958:	b3f5                	j	ffffffffc0200744 <dtb_init+0x186>

ffffffffc020095a <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc020095a:	0009c517          	auipc	a0,0x9c
ffffffffc020095e:	1ce53503          	ld	a0,462(a0) # ffffffffc029cb28 <memory_base>
ffffffffc0200962:	8082                	ret

ffffffffc0200964 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc0200964:	0009c517          	auipc	a0,0x9c
ffffffffc0200968:	1cc53503          	ld	a0,460(a0) # ffffffffc029cb30 <memory_size>
ffffffffc020096c:	8082                	ret

ffffffffc020096e <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc020096e:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc0200972:	8082                	ret

ffffffffc0200974 <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200974:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200978:	8082                	ret

ffffffffc020097a <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc020097a:	8082                	ret

ffffffffc020097c <idt_init>:
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc020097c:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc0200980:	00000797          	auipc	a5,0x0
ffffffffc0200984:	56878793          	addi	a5,a5,1384 # ffffffffc0200ee8 <__alltraps>
ffffffffc0200988:	10579073          	csrw	stvec,a5
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
ffffffffc020098c:	000407b7          	lui	a5,0x40
ffffffffc0200990:	1007a7f3          	csrrs	a5,sstatus,a5
}
ffffffffc0200994:	8082                	ret

ffffffffc0200996 <print_regs>:
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200996:	610c                	ld	a1,0(a0)
{
ffffffffc0200998:	1141                	addi	sp,sp,-16
ffffffffc020099a:	e022                	sd	s0,0(sp)
ffffffffc020099c:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc020099e:	00005517          	auipc	a0,0x5
ffffffffc02009a2:	0e250513          	addi	a0,a0,226 # ffffffffc0205a80 <commands+0x1f8>
{
ffffffffc02009a6:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009a8:	fecff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc02009ac:	640c                	ld	a1,8(s0)
ffffffffc02009ae:	00005517          	auipc	a0,0x5
ffffffffc02009b2:	0ea50513          	addi	a0,a0,234 # ffffffffc0205a98 <commands+0x210>
ffffffffc02009b6:	fdeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc02009ba:	680c                	ld	a1,16(s0)
ffffffffc02009bc:	00005517          	auipc	a0,0x5
ffffffffc02009c0:	0f450513          	addi	a0,a0,244 # ffffffffc0205ab0 <commands+0x228>
ffffffffc02009c4:	fd0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc02009c8:	6c0c                	ld	a1,24(s0)
ffffffffc02009ca:	00005517          	auipc	a0,0x5
ffffffffc02009ce:	0fe50513          	addi	a0,a0,254 # ffffffffc0205ac8 <commands+0x240>
ffffffffc02009d2:	fc2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc02009d6:	700c                	ld	a1,32(s0)
ffffffffc02009d8:	00005517          	auipc	a0,0x5
ffffffffc02009dc:	10850513          	addi	a0,a0,264 # ffffffffc0205ae0 <commands+0x258>
ffffffffc02009e0:	fb4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc02009e4:	740c                	ld	a1,40(s0)
ffffffffc02009e6:	00005517          	auipc	a0,0x5
ffffffffc02009ea:	11250513          	addi	a0,a0,274 # ffffffffc0205af8 <commands+0x270>
ffffffffc02009ee:	fa6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009f2:	780c                	ld	a1,48(s0)
ffffffffc02009f4:	00005517          	auipc	a0,0x5
ffffffffc02009f8:	11c50513          	addi	a0,a0,284 # ffffffffc0205b10 <commands+0x288>
ffffffffc02009fc:	f98ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc0200a00:	7c0c                	ld	a1,56(s0)
ffffffffc0200a02:	00005517          	auipc	a0,0x5
ffffffffc0200a06:	12650513          	addi	a0,a0,294 # ffffffffc0205b28 <commands+0x2a0>
ffffffffc0200a0a:	f8aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc0200a0e:	602c                	ld	a1,64(s0)
ffffffffc0200a10:	00005517          	auipc	a0,0x5
ffffffffc0200a14:	13050513          	addi	a0,a0,304 # ffffffffc0205b40 <commands+0x2b8>
ffffffffc0200a18:	f7cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc0200a1c:	642c                	ld	a1,72(s0)
ffffffffc0200a1e:	00005517          	auipc	a0,0x5
ffffffffc0200a22:	13a50513          	addi	a0,a0,314 # ffffffffc0205b58 <commands+0x2d0>
ffffffffc0200a26:	f6eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc0200a2a:	682c                	ld	a1,80(s0)
ffffffffc0200a2c:	00005517          	auipc	a0,0x5
ffffffffc0200a30:	14450513          	addi	a0,a0,324 # ffffffffc0205b70 <commands+0x2e8>
ffffffffc0200a34:	f60ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc0200a38:	6c2c                	ld	a1,88(s0)
ffffffffc0200a3a:	00005517          	auipc	a0,0x5
ffffffffc0200a3e:	14e50513          	addi	a0,a0,334 # ffffffffc0205b88 <commands+0x300>
ffffffffc0200a42:	f52ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a46:	702c                	ld	a1,96(s0)
ffffffffc0200a48:	00005517          	auipc	a0,0x5
ffffffffc0200a4c:	15850513          	addi	a0,a0,344 # ffffffffc0205ba0 <commands+0x318>
ffffffffc0200a50:	f44ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a54:	742c                	ld	a1,104(s0)
ffffffffc0200a56:	00005517          	auipc	a0,0x5
ffffffffc0200a5a:	16250513          	addi	a0,a0,354 # ffffffffc0205bb8 <commands+0x330>
ffffffffc0200a5e:	f36ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a62:	782c                	ld	a1,112(s0)
ffffffffc0200a64:	00005517          	auipc	a0,0x5
ffffffffc0200a68:	16c50513          	addi	a0,a0,364 # ffffffffc0205bd0 <commands+0x348>
ffffffffc0200a6c:	f28ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a70:	7c2c                	ld	a1,120(s0)
ffffffffc0200a72:	00005517          	auipc	a0,0x5
ffffffffc0200a76:	17650513          	addi	a0,a0,374 # ffffffffc0205be8 <commands+0x360>
ffffffffc0200a7a:	f1aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a7e:	604c                	ld	a1,128(s0)
ffffffffc0200a80:	00005517          	auipc	a0,0x5
ffffffffc0200a84:	18050513          	addi	a0,a0,384 # ffffffffc0205c00 <commands+0x378>
ffffffffc0200a88:	f0cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a8c:	644c                	ld	a1,136(s0)
ffffffffc0200a8e:	00005517          	auipc	a0,0x5
ffffffffc0200a92:	18a50513          	addi	a0,a0,394 # ffffffffc0205c18 <commands+0x390>
ffffffffc0200a96:	efeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a9a:	684c                	ld	a1,144(s0)
ffffffffc0200a9c:	00005517          	auipc	a0,0x5
ffffffffc0200aa0:	19450513          	addi	a0,a0,404 # ffffffffc0205c30 <commands+0x3a8>
ffffffffc0200aa4:	ef0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200aa8:	6c4c                	ld	a1,152(s0)
ffffffffc0200aaa:	00005517          	auipc	a0,0x5
ffffffffc0200aae:	19e50513          	addi	a0,a0,414 # ffffffffc0205c48 <commands+0x3c0>
ffffffffc0200ab2:	ee2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200ab6:	704c                	ld	a1,160(s0)
ffffffffc0200ab8:	00005517          	auipc	a0,0x5
ffffffffc0200abc:	1a850513          	addi	a0,a0,424 # ffffffffc0205c60 <commands+0x3d8>
ffffffffc0200ac0:	ed4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200ac4:	744c                	ld	a1,168(s0)
ffffffffc0200ac6:	00005517          	auipc	a0,0x5
ffffffffc0200aca:	1b250513          	addi	a0,a0,434 # ffffffffc0205c78 <commands+0x3f0>
ffffffffc0200ace:	ec6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200ad2:	784c                	ld	a1,176(s0)
ffffffffc0200ad4:	00005517          	auipc	a0,0x5
ffffffffc0200ad8:	1bc50513          	addi	a0,a0,444 # ffffffffc0205c90 <commands+0x408>
ffffffffc0200adc:	eb8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200ae0:	7c4c                	ld	a1,184(s0)
ffffffffc0200ae2:	00005517          	auipc	a0,0x5
ffffffffc0200ae6:	1c650513          	addi	a0,a0,454 # ffffffffc0205ca8 <commands+0x420>
ffffffffc0200aea:	eaaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aee:	606c                	ld	a1,192(s0)
ffffffffc0200af0:	00005517          	auipc	a0,0x5
ffffffffc0200af4:	1d050513          	addi	a0,a0,464 # ffffffffc0205cc0 <commands+0x438>
ffffffffc0200af8:	e9cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200afc:	646c                	ld	a1,200(s0)
ffffffffc0200afe:	00005517          	auipc	a0,0x5
ffffffffc0200b02:	1da50513          	addi	a0,a0,474 # ffffffffc0205cd8 <commands+0x450>
ffffffffc0200b06:	e8eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200b0a:	686c                	ld	a1,208(s0)
ffffffffc0200b0c:	00005517          	auipc	a0,0x5
ffffffffc0200b10:	1e450513          	addi	a0,a0,484 # ffffffffc0205cf0 <commands+0x468>
ffffffffc0200b14:	e80ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200b18:	6c6c                	ld	a1,216(s0)
ffffffffc0200b1a:	00005517          	auipc	a0,0x5
ffffffffc0200b1e:	1ee50513          	addi	a0,a0,494 # ffffffffc0205d08 <commands+0x480>
ffffffffc0200b22:	e72ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200b26:	706c                	ld	a1,224(s0)
ffffffffc0200b28:	00005517          	auipc	a0,0x5
ffffffffc0200b2c:	1f850513          	addi	a0,a0,504 # ffffffffc0205d20 <commands+0x498>
ffffffffc0200b30:	e64ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200b34:	746c                	ld	a1,232(s0)
ffffffffc0200b36:	00005517          	auipc	a0,0x5
ffffffffc0200b3a:	20250513          	addi	a0,a0,514 # ffffffffc0205d38 <commands+0x4b0>
ffffffffc0200b3e:	e56ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200b42:	786c                	ld	a1,240(s0)
ffffffffc0200b44:	00005517          	auipc	a0,0x5
ffffffffc0200b48:	20c50513          	addi	a0,a0,524 # ffffffffc0205d50 <commands+0x4c8>
ffffffffc0200b4c:	e48ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b50:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b52:	6402                	ld	s0,0(sp)
ffffffffc0200b54:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b56:	00005517          	auipc	a0,0x5
ffffffffc0200b5a:	21250513          	addi	a0,a0,530 # ffffffffc0205d68 <commands+0x4e0>
}
ffffffffc0200b5e:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b60:	e34ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b64 <print_trapframe>:
{
ffffffffc0200b64:	1141                	addi	sp,sp,-16
ffffffffc0200b66:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b68:	85aa                	mv	a1,a0
{
ffffffffc0200b6a:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b6c:	00005517          	auipc	a0,0x5
ffffffffc0200b70:	21450513          	addi	a0,a0,532 # ffffffffc0205d80 <commands+0x4f8>
{
ffffffffc0200b74:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b76:	e1eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b7a:	8522                	mv	a0,s0
ffffffffc0200b7c:	e1bff0ef          	jal	ra,ffffffffc0200996 <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b80:	10043583          	ld	a1,256(s0)
ffffffffc0200b84:	00005517          	auipc	a0,0x5
ffffffffc0200b88:	21450513          	addi	a0,a0,532 # ffffffffc0205d98 <commands+0x510>
ffffffffc0200b8c:	e08ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b90:	10843583          	ld	a1,264(s0)
ffffffffc0200b94:	00005517          	auipc	a0,0x5
ffffffffc0200b98:	21c50513          	addi	a0,a0,540 # ffffffffc0205db0 <commands+0x528>
ffffffffc0200b9c:	df8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200ba0:	11043583          	ld	a1,272(s0)
ffffffffc0200ba4:	00005517          	auipc	a0,0x5
ffffffffc0200ba8:	22450513          	addi	a0,a0,548 # ffffffffc0205dc8 <commands+0x540>
ffffffffc0200bac:	de8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb0:	11843583          	ld	a1,280(s0)
}
ffffffffc0200bb4:	6402                	ld	s0,0(sp)
ffffffffc0200bb6:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb8:	00005517          	auipc	a0,0x5
ffffffffc0200bbc:	22050513          	addi	a0,a0,544 # ffffffffc0205dd8 <commands+0x550>
}
ffffffffc0200bc0:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bc2:	dd2ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200bc6 <interrupt_handler>:
 * interrupt_handler - 中断处理函数。
 * scause 最高位为 1，去掉最高位后得到真正的中断原因。
 */
void interrupt_handler(struct trapframe *tf)
{
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200bc6:	11853783          	ld	a5,280(a0)

    switch (cause)
ffffffffc0200bca:	4715                	li	a4,5
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200bcc:	0786                	slli	a5,a5,0x1
ffffffffc0200bce:	8385                	srli	a5,a5,0x1
    switch (cause)
ffffffffc0200bd0:	00e78963          	beq	a5,a4,ffffffffc0200be2 <interrupt_handler+0x1c>
ffffffffc0200bd4:	4725                	li	a4,9
ffffffffc0200bd6:	02e78f63          	beq	a5,a4,ffffffffc0200c14 <interrupt_handler+0x4e>
ffffffffc0200bda:	4705                	li	a4,1
ffffffffc0200bdc:	02e78663          	beq	a5,a4,ffffffffc0200c08 <interrupt_handler+0x42>
        break;
    case IRQ_S_EXT:
        cprintf("supervisor external interrupt\n");
        break;
    default:
        print_trapframe(tf);
ffffffffc0200be0:	b751                	j	ffffffffc0200b64 <print_trapframe>
{
ffffffffc0200be2:	1141                	addi	sp,sp,-16
ffffffffc0200be4:	e406                	sd	ra,8(sp)
        clock_set_next_event();
ffffffffc0200be6:	94dff0ef          	jal	ra,ffffffffc0200532 <clock_set_next_event>
        if (++ticks % TICK_NUM == 0)
ffffffffc0200bea:	0009c697          	auipc	a3,0x9c
ffffffffc0200bee:	f2e68693          	addi	a3,a3,-210 # ffffffffc029cb18 <ticks>
ffffffffc0200bf2:	629c                	ld	a5,0(a3)
ffffffffc0200bf4:	06400713          	li	a4,100
ffffffffc0200bf8:	0785                	addi	a5,a5,1
ffffffffc0200bfa:	02e7f733          	remu	a4,a5,a4
ffffffffc0200bfe:	e29c                	sd	a5,0(a3)
ffffffffc0200c00:	c305                	beqz	a4,ffffffffc0200c20 <interrupt_handler+0x5a>
        break;
    }
}
ffffffffc0200c02:	60a2                	ld	ra,8(sp)
ffffffffc0200c04:	0141                	addi	sp,sp,16
ffffffffc0200c06:	8082                	ret
        cprintf("supervisor software interrupt\n");
ffffffffc0200c08:	00005517          	auipc	a0,0x5
ffffffffc0200c0c:	1f850513          	addi	a0,a0,504 # ffffffffc0205e00 <commands+0x578>
ffffffffc0200c10:	d84ff06f          	j	ffffffffc0200194 <cprintf>
        cprintf("supervisor external interrupt\n");
ffffffffc0200c14:	00005517          	auipc	a0,0x5
ffffffffc0200c18:	20c50513          	addi	a0,a0,524 # ffffffffc0205e20 <commands+0x598>
ffffffffc0200c1c:	d78ff06f          	j	ffffffffc0200194 <cprintf>
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200c20:	06400593          	li	a1,100
ffffffffc0200c24:	00005517          	auipc	a0,0x5
ffffffffc0200c28:	1cc50513          	addi	a0,a0,460 # ffffffffc0205df0 <commands+0x568>
ffffffffc0200c2c:	d68ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
            current->need_resched = 1;
ffffffffc0200c30:	0009c797          	auipc	a5,0x9c
ffffffffc0200c34:	f487b783          	ld	a5,-184(a5) # ffffffffc029cb78 <current>
ffffffffc0200c38:	4705                	li	a4,1
ffffffffc0200c3a:	ef98                	sd	a4,24(a5)
ffffffffc0200c3c:	b7d9                	j	ffffffffc0200c02 <interrupt_handler+0x3c>

ffffffffc0200c3e <exception_handler>:
 * 用户态通过 ecall 发起系统调用，这里推进 sepc 后交给 syscall 分发；
 * 用户态的其他异常（非法指令、访问违例、缺页等）直接终止该进程。
 */
void exception_handler(struct trapframe *tf)
{
    switch (tf->cause)
ffffffffc0200c3e:	11853783          	ld	a5,280(a0)
{
ffffffffc0200c42:	1101                	addi	sp,sp,-32
ffffffffc0200c44:	e822                	sd	s0,16(sp)
ffffffffc0200c46:	ec06                	sd	ra,24(sp)
ffffffffc0200c48:	e426                	sd	s1,8(sp)
ffffffffc0200c4a:	e04a                	sd	s2,0(sp)
ffffffffc0200c4c:	473d                	li	a4,15
ffffffffc0200c4e:	842a                	mv	s0,a0
ffffffffc0200c50:	0cf76863          	bltu	a4,a5,ffffffffc0200d20 <exception_handler+0xe2>
ffffffffc0200c54:	00005717          	auipc	a4,0x5
ffffffffc0200c58:	37870713          	addi	a4,a4,888 # ffffffffc0205fcc <commands+0x744>
ffffffffc0200c5c:	078a                	slli	a5,a5,0x2
ffffffffc0200c5e:	97ba                	add	a5,a5,a4
ffffffffc0200c60:	439c                	lw	a5,0(a5)
ffffffffc0200c62:	97ba                	add	a5,a5,a4
ffffffffc0200c64:	8782                	jr	a5
    case CAUSE_FETCH_ACCESS:
    case CAUSE_MISALIGNED_LOAD:
    case CAUSE_LOAD_ACCESS:
    case CAUSE_MISALIGNED_STORE:
    case CAUSE_STORE_ACCESS:
        print_trapframe(tf);
ffffffffc0200c66:	effff0ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200c6a:	10043783          	ld	a5,256(s0)
ffffffffc0200c6e:	1007f793          	andi	a5,a5,256
        if (trap_in_kernel(tf))
ffffffffc0200c72:	1a079963          	bnez	a5,ffffffffc0200e24 <exception_handler+0x1e6>
        {
            panic("Unexpected exception in kernel mode, cause = %d.\n", (int)tf->cause);
        }
        cprintf("user process %d is killed by exception %d.\n", current->pid, (int)tf->cause);
ffffffffc0200c76:	0009c497          	auipc	s1,0x9c
ffffffffc0200c7a:	f0248493          	addi	s1,s1,-254 # ffffffffc029cb78 <current>
ffffffffc0200c7e:	609c                	ld	a5,0(s1)
ffffffffc0200c80:	11842603          	lw	a2,280(s0)
ffffffffc0200c84:	00005517          	auipc	a0,0x5
ffffffffc0200c88:	27c50513          	addi	a0,a0,636 # ffffffffc0205f00 <commands+0x678>
ffffffffc0200c8c:	43cc                	lw	a1,4(a5)
ffffffffc0200c8e:	d06ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        current->flags |= PF_EXITING;
ffffffffc0200c92:	6098                	ld	a4,0(s1)
ffffffffc0200c94:	0b072783          	lw	a5,176(a4)
ffffffffc0200c98:	0017e793          	ori	a5,a5,1
ffffffffc0200c9c:	0af72823          	sw	a5,176(a4)
            panic("Unhandled exception in kernel mode, cause = %d.\n", (int)tf->cause);
        }
        current->flags |= PF_EXITING;
        break;
    }
}
ffffffffc0200ca0:	60e2                	ld	ra,24(sp)
ffffffffc0200ca2:	6442                	ld	s0,16(sp)
ffffffffc0200ca4:	64a2                	ld	s1,8(sp)
ffffffffc0200ca6:	6902                	ld	s2,0(sp)
ffffffffc0200ca8:	6105                	addi	sp,sp,32
ffffffffc0200caa:	8082                	ret
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200cac:	10053783          	ld	a5,256(a0)
ffffffffc0200cb0:	1007f793          	andi	a5,a5,256
        if (!trap_in_kernel(tf) && current->mm != NULL)
ffffffffc0200cb4:	10079763          	bnez	a5,ffffffffc0200dc2 <exception_handler+0x184>
ffffffffc0200cb8:	0009c497          	auipc	s1,0x9c
ffffffffc0200cbc:	ec048493          	addi	s1,s1,-320 # ffffffffc029cb78 <current>
ffffffffc0200cc0:	609c                	ld	a5,0(s1)
ffffffffc0200cc2:	7788                	ld	a0,40(a5)
ffffffffc0200cc4:	0e050f63          	beqz	a0,ffffffffc0200dc2 <exception_handler+0x184>
            uintptr_t addr = tf->tval;
ffffffffc0200cc8:	11043903          	ld	s2,272(s0)
            struct vma_struct *vma = find_vma(current->mm, addr);
ffffffffc0200ccc:	85ca                	mv	a1,s2
ffffffffc0200cce:	1e1020ef          	jal	ra,ffffffffc02036ae <find_vma>
            if (vma != NULL && addr >= vma->vm_start)
ffffffffc0200cd2:	0e050863          	beqz	a0,ffffffffc0200dc2 <exception_handler+0x184>
ffffffffc0200cd6:	651c                	ld	a5,8(a0)
ffffffffc0200cd8:	0ef96563          	bltu	s2,a5,ffffffffc0200dc2 <exception_handler+0x184>
                if (pgdir_alloc_page(current->mm->pgdir, ROUNDDOWN(addr, PGSIZE),
ffffffffc0200cdc:	609c                	ld	a5,0(s1)
ffffffffc0200cde:	777d                	lui	a4,0xfffff
ffffffffc0200ce0:	00e97933          	and	s2,s2,a4
ffffffffc0200ce4:	779c                	ld	a5,40(a5)
ffffffffc0200ce6:	4679                	li	a2,30
ffffffffc0200ce8:	85ca                	mv	a1,s2
ffffffffc0200cea:	6f88                	ld	a0,24(a5)
ffffffffc0200cec:	3f0020ef          	jal	ra,ffffffffc02030dc <pgdir_alloc_page>
ffffffffc0200cf0:	c969                	beqz	a0,ffffffffc0200dc2 <exception_handler+0x184>
                    clear_parent_pte_u(current->mm->pgdir, ROUNDDOWN(addr, PGSIZE));
ffffffffc0200cf2:	609c                	ld	a5,0(s1)
}
ffffffffc0200cf4:	6442                	ld	s0,16(sp)
ffffffffc0200cf6:	60e2                	ld	ra,24(sp)
                    clear_parent_pte_u(current->mm->pgdir, ROUNDDOWN(addr, PGSIZE));
ffffffffc0200cf8:	779c                	ld	a5,40(a5)
}
ffffffffc0200cfa:	64a2                	ld	s1,8(sp)
                    clear_parent_pte_u(current->mm->pgdir, ROUNDDOWN(addr, PGSIZE));
ffffffffc0200cfc:	85ca                	mv	a1,s2
ffffffffc0200cfe:	6f88                	ld	a0,24(a5)
}
ffffffffc0200d00:	6902                	ld	s2,0(sp)
ffffffffc0200d02:	6105                	addi	sp,sp,32
                    clear_parent_pte_u(current->mm->pgdir, ROUNDDOWN(addr, PGSIZE));
ffffffffc0200d04:	49a0206f          	j	ffffffffc020319e <clear_parent_pte_u>
        tf->epc += 4;
ffffffffc0200d08:	10853783          	ld	a5,264(a0)
}
ffffffffc0200d0c:	6442                	ld	s0,16(sp)
ffffffffc0200d0e:	60e2                	ld	ra,24(sp)
ffffffffc0200d10:	64a2                	ld	s1,8(sp)
ffffffffc0200d12:	6902                	ld	s2,0(sp)
        tf->epc += 4;
ffffffffc0200d14:	0791                	addi	a5,a5,4
ffffffffc0200d16:	10f53423          	sd	a5,264(a0)
}
ffffffffc0200d1a:	6105                	addi	sp,sp,32
        syscall();
ffffffffc0200d1c:	3de0406f          	j	ffffffffc02050fa <syscall>
        print_trapframe(tf);
ffffffffc0200d20:	8522                	mv	a0,s0
ffffffffc0200d22:	e43ff0ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d26:	10043783          	ld	a5,256(s0)
ffffffffc0200d2a:	1007f793          	andi	a5,a5,256
        if (trap_in_kernel(tf))
ffffffffc0200d2e:	10079963          	bnez	a5,ffffffffc0200e40 <exception_handler+0x202>
        current->flags |= PF_EXITING;
ffffffffc0200d32:	0009c717          	auipc	a4,0x9c
ffffffffc0200d36:	e4673703          	ld	a4,-442(a4) # ffffffffc029cb78 <current>
ffffffffc0200d3a:	0b072783          	lw	a5,176(a4)
}
ffffffffc0200d3e:	60e2                	ld	ra,24(sp)
ffffffffc0200d40:	6442                	ld	s0,16(sp)
        current->flags |= PF_EXITING;
ffffffffc0200d42:	0017e793          	ori	a5,a5,1
ffffffffc0200d46:	0af72823          	sw	a5,176(a4)
}
ffffffffc0200d4a:	64a2                	ld	s1,8(sp)
ffffffffc0200d4c:	6902                	ld	s2,0(sp)
ffffffffc0200d4e:	6105                	addi	sp,sp,32
ffffffffc0200d50:	8082                	ret
        print_trapframe(tf);
ffffffffc0200d52:	e13ff0ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
        cprintf("Breakpoint caught at 0x%016lx\n", tf->epc);
ffffffffc0200d56:	10843583          	ld	a1,264(s0)
ffffffffc0200d5a:	00005517          	auipc	a0,0x5
ffffffffc0200d5e:	14e50513          	addi	a0,a0,334 # ffffffffc0205ea8 <commands+0x620>
ffffffffc0200d62:	c32ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d66:	10043783          	ld	a5,256(s0)
ffffffffc0200d6a:	1007f793          	andi	a5,a5,256
        if (trap_in_kernel(tf))
ffffffffc0200d6e:	d3f1                	beqz	a5,ffffffffc0200d32 <exception_handler+0xf4>
            tf->epc += get_inst_len(tf->epc);
ffffffffc0200d70:	10843783          	ld	a5,264(s0)
    if ((inst & 0x3) != 0x3)
ffffffffc0200d74:	460d                	li	a2,3
    return 4;
ffffffffc0200d76:	4691                	li	a3,4
    if ((inst & 0x3) != 0x3)
ffffffffc0200d78:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d7c:	8b0d                	andi	a4,a4,3
ffffffffc0200d7e:	00c70363          	beq	a4,a2,ffffffffc0200d84 <exception_handler+0x146>
        return 2;
ffffffffc0200d82:	4689                	li	a3,2
            tf->epc += get_inst_len(tf->epc);
ffffffffc0200d84:	97b6                	add	a5,a5,a3
ffffffffc0200d86:	10f43423          	sd	a5,264(s0)
ffffffffc0200d8a:	bf19                	j	ffffffffc0200ca0 <exception_handler+0x62>
        print_trapframe(tf);
ffffffffc0200d8c:	dd9ff0ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
        cprintf("Illegal instruction caught at 0x%016lx\n", tf->epc);
ffffffffc0200d90:	10843583          	ld	a1,264(s0)
ffffffffc0200d94:	00005517          	auipc	a0,0x5
ffffffffc0200d98:	0ac50513          	addi	a0,a0,172 # ffffffffc0205e40 <commands+0x5b8>
ffffffffc0200d9c:	bf8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200da0:	10043783          	ld	a5,256(s0)
ffffffffc0200da4:	1007f793          	andi	a5,a5,256
        if (trap_in_kernel(tf))
ffffffffc0200da8:	d7c9                	beqz	a5,ffffffffc0200d32 <exception_handler+0xf4>
            panic("Illegal instruction in kernel mode.\n");
ffffffffc0200daa:	00005617          	auipc	a2,0x5
ffffffffc0200dae:	0be60613          	addi	a2,a2,190 # ffffffffc0205e68 <commands+0x5e0>
ffffffffc0200db2:	0a400593          	li	a1,164
ffffffffc0200db6:	00005517          	auipc	a0,0x5
ffffffffc0200dba:	0da50513          	addi	a0,a0,218 # ffffffffc0205e90 <commands+0x608>
ffffffffc0200dbe:	e90ff0ef          	jal	ra,ffffffffc020044e <__panic>
        print_trapframe(tf);
ffffffffc0200dc2:	8522                	mv	a0,s0
ffffffffc0200dc4:	da1ff0ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200dc8:	10043783          	ld	a5,256(s0)
ffffffffc0200dcc:	1007f793          	andi	a5,a5,256
        if (trap_in_kernel(tf))
ffffffffc0200dd0:	ef85                	bnez	a5,ffffffffc0200e08 <exception_handler+0x1ca>
        cprintf("user process %d is killed by page fault at 0x%016lx.\n", current->pid, tf->tval);
ffffffffc0200dd2:	0009c497          	auipc	s1,0x9c
ffffffffc0200dd6:	da648493          	addi	s1,s1,-602 # ffffffffc029cb78 <current>
ffffffffc0200dda:	609c                	ld	a5,0(s1)
ffffffffc0200ddc:	11043603          	ld	a2,272(s0)
ffffffffc0200de0:	00005517          	auipc	a0,0x5
ffffffffc0200de4:	18050513          	addi	a0,a0,384 # ffffffffc0205f60 <commands+0x6d8>
ffffffffc0200de8:	43cc                	lw	a1,4(a5)
ffffffffc0200dea:	baaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        current->flags |= PF_EXITING;
ffffffffc0200dee:	6098                	ld	a4,0(s1)
}
ffffffffc0200df0:	60e2                	ld	ra,24(sp)
ffffffffc0200df2:	6442                	ld	s0,16(sp)
        current->flags |= PF_EXITING;
ffffffffc0200df4:	0b072783          	lw	a5,176(a4)
}
ffffffffc0200df8:	64a2                	ld	s1,8(sp)
ffffffffc0200dfa:	6902                	ld	s2,0(sp)
        current->flags |= PF_EXITING;
ffffffffc0200dfc:	0017e793          	ori	a5,a5,1
ffffffffc0200e00:	0af72823          	sw	a5,176(a4)
}
ffffffffc0200e04:	6105                	addi	sp,sp,32
ffffffffc0200e06:	8082                	ret
            panic("Page fault in kernel mode, addr = 0x%016lx.\n", tf->tval);
ffffffffc0200e08:	11043683          	ld	a3,272(s0)
ffffffffc0200e0c:	00005617          	auipc	a2,0x5
ffffffffc0200e10:	12460613          	addi	a2,a2,292 # ffffffffc0205f30 <commands+0x6a8>
ffffffffc0200e14:	0d800593          	li	a1,216
ffffffffc0200e18:	00005517          	auipc	a0,0x5
ffffffffc0200e1c:	07850513          	addi	a0,a0,120 # ffffffffc0205e90 <commands+0x608>
ffffffffc0200e20:	e2eff0ef          	jal	ra,ffffffffc020044e <__panic>
            panic("Unexpected exception in kernel mode, cause = %d.\n", (int)tf->cause);
ffffffffc0200e24:	11842683          	lw	a3,280(s0)
ffffffffc0200e28:	00005617          	auipc	a2,0x5
ffffffffc0200e2c:	0a060613          	addi	a2,a2,160 # ffffffffc0205ec8 <commands+0x640>
ffffffffc0200e30:	0bd00593          	li	a1,189
ffffffffc0200e34:	00005517          	auipc	a0,0x5
ffffffffc0200e38:	05c50513          	addi	a0,a0,92 # ffffffffc0205e90 <commands+0x608>
ffffffffc0200e3c:	e12ff0ef          	jal	ra,ffffffffc020044e <__panic>
            panic("Unhandled exception in kernel mode, cause = %d.\n", (int)tf->cause);
ffffffffc0200e40:	11842683          	lw	a3,280(s0)
ffffffffc0200e44:	00005617          	auipc	a2,0x5
ffffffffc0200e48:	15460613          	addi	a2,a2,340 # ffffffffc0205f98 <commands+0x710>
ffffffffc0200e4c:	0e100593          	li	a1,225
ffffffffc0200e50:	00005517          	auipc	a0,0x5
ffffffffc0200e54:	04050513          	addi	a0,a0,64 # ffffffffc0205e90 <commands+0x608>
ffffffffc0200e58:	df6ff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200e5c <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200e5c:	1101                	addi	sp,sp,-32
ffffffffc0200e5e:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200e60:	0009c417          	auipc	s0,0x9c
ffffffffc0200e64:	d1840413          	addi	s0,s0,-744 # ffffffffc029cb78 <current>
ffffffffc0200e68:	6018                	ld	a4,0(s0)
{
ffffffffc0200e6a:	ec06                	sd	ra,24(sp)
ffffffffc0200e6c:	e426                	sd	s1,8(sp)
ffffffffc0200e6e:	e04a                	sd	s2,0(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e70:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200e74:	cf1d                	beqz	a4,ffffffffc0200eb2 <trap+0x56>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200e76:	10053483          	ld	s1,256(a0)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200e7a:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200e7e:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200e80:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e84:	0206c463          	bltz	a3,ffffffffc0200eac <trap+0x50>
        exception_handler(tf);
ffffffffc0200e88:	db7ff0ef          	jal	ra,ffffffffc0200c3e <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200e8c:	601c                	ld	a5,0(s0)
ffffffffc0200e8e:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200e92:	e499                	bnez	s1,ffffffffc0200ea0 <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200e94:	0b07a703          	lw	a4,176(a5)
ffffffffc0200e98:	8b05                	andi	a4,a4,1
ffffffffc0200e9a:	e329                	bnez	a4,ffffffffc0200edc <trap+0x80>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200e9c:	6f9c                	ld	a5,24(a5)
ffffffffc0200e9e:	eb85                	bnez	a5,ffffffffc0200ece <trap+0x72>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200ea0:	60e2                	ld	ra,24(sp)
ffffffffc0200ea2:	6442                	ld	s0,16(sp)
ffffffffc0200ea4:	64a2                	ld	s1,8(sp)
ffffffffc0200ea6:	6902                	ld	s2,0(sp)
ffffffffc0200ea8:	6105                	addi	sp,sp,32
ffffffffc0200eaa:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200eac:	d1bff0ef          	jal	ra,ffffffffc0200bc6 <interrupt_handler>
ffffffffc0200eb0:	bff1                	j	ffffffffc0200e8c <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200eb2:	0006c863          	bltz	a3,ffffffffc0200ec2 <trap+0x66>
}
ffffffffc0200eb6:	6442                	ld	s0,16(sp)
ffffffffc0200eb8:	60e2                	ld	ra,24(sp)
ffffffffc0200eba:	64a2                	ld	s1,8(sp)
ffffffffc0200ebc:	6902                	ld	s2,0(sp)
ffffffffc0200ebe:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200ec0:	bbbd                	j	ffffffffc0200c3e <exception_handler>
}
ffffffffc0200ec2:	6442                	ld	s0,16(sp)
ffffffffc0200ec4:	60e2                	ld	ra,24(sp)
ffffffffc0200ec6:	64a2                	ld	s1,8(sp)
ffffffffc0200ec8:	6902                	ld	s2,0(sp)
ffffffffc0200eca:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200ecc:	b9ed                	j	ffffffffc0200bc6 <interrupt_handler>
}
ffffffffc0200ece:	6442                	ld	s0,16(sp)
ffffffffc0200ed0:	60e2                	ld	ra,24(sp)
ffffffffc0200ed2:	64a2                	ld	s1,8(sp)
ffffffffc0200ed4:	6902                	ld	s2,0(sp)
ffffffffc0200ed6:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200ed8:	13e0406f          	j	ffffffffc0205016 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200edc:	555d                	li	a0,-9
ffffffffc0200ede:	4a0030ef          	jal	ra,ffffffffc020437e <do_exit>
            if (current->need_resched)
ffffffffc0200ee2:	601c                	ld	a5,0(s0)
ffffffffc0200ee4:	bf65                	j	ffffffffc0200e9c <trap+0x40>
	...

ffffffffc0200ee8 <__alltraps>:
    LOAD sp, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200ee8:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200eec:	00011463          	bnez	sp,ffffffffc0200ef4 <__alltraps+0xc>
ffffffffc0200ef0:	14002173          	csrr	sp,sscratch
ffffffffc0200ef4:	712d                	addi	sp,sp,-288
ffffffffc0200ef6:	e002                	sd	zero,0(sp)
ffffffffc0200ef8:	e406                	sd	ra,8(sp)
ffffffffc0200efa:	ec0e                	sd	gp,24(sp)
ffffffffc0200efc:	f012                	sd	tp,32(sp)
ffffffffc0200efe:	f416                	sd	t0,40(sp)
ffffffffc0200f00:	f81a                	sd	t1,48(sp)
ffffffffc0200f02:	fc1e                	sd	t2,56(sp)
ffffffffc0200f04:	e0a2                	sd	s0,64(sp)
ffffffffc0200f06:	e4a6                	sd	s1,72(sp)
ffffffffc0200f08:	e8aa                	sd	a0,80(sp)
ffffffffc0200f0a:	ecae                	sd	a1,88(sp)
ffffffffc0200f0c:	f0b2                	sd	a2,96(sp)
ffffffffc0200f0e:	f4b6                	sd	a3,104(sp)
ffffffffc0200f10:	f8ba                	sd	a4,112(sp)
ffffffffc0200f12:	fcbe                	sd	a5,120(sp)
ffffffffc0200f14:	e142                	sd	a6,128(sp)
ffffffffc0200f16:	e546                	sd	a7,136(sp)
ffffffffc0200f18:	e94a                	sd	s2,144(sp)
ffffffffc0200f1a:	ed4e                	sd	s3,152(sp)
ffffffffc0200f1c:	f152                	sd	s4,160(sp)
ffffffffc0200f1e:	f556                	sd	s5,168(sp)
ffffffffc0200f20:	f95a                	sd	s6,176(sp)
ffffffffc0200f22:	fd5e                	sd	s7,184(sp)
ffffffffc0200f24:	e1e2                	sd	s8,192(sp)
ffffffffc0200f26:	e5e6                	sd	s9,200(sp)
ffffffffc0200f28:	e9ea                	sd	s10,208(sp)
ffffffffc0200f2a:	edee                	sd	s11,216(sp)
ffffffffc0200f2c:	f1f2                	sd	t3,224(sp)
ffffffffc0200f2e:	f5f6                	sd	t4,232(sp)
ffffffffc0200f30:	f9fa                	sd	t5,240(sp)
ffffffffc0200f32:	fdfe                	sd	t6,248(sp)
ffffffffc0200f34:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200f38:	100024f3          	csrr	s1,sstatus
ffffffffc0200f3c:	14102973          	csrr	s2,sepc
ffffffffc0200f40:	143029f3          	csrr	s3,stval
ffffffffc0200f44:	14202a73          	csrr	s4,scause
ffffffffc0200f48:	e822                	sd	s0,16(sp)
ffffffffc0200f4a:	e226                	sd	s1,256(sp)
ffffffffc0200f4c:	e64a                	sd	s2,264(sp)
ffffffffc0200f4e:	ea4e                	sd	s3,272(sp)
ffffffffc0200f50:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中实现的代码
    # 把当前 Trap frame 作为第一个参数传给 trap(struct trapframe *)
    mv a0, sp
ffffffffc0200f52:	850a                	mv	a0,sp
    call trap
ffffffffc0200f54:	f09ff0ef          	jal	ra,ffffffffc0200e5c <trap>

ffffffffc0200f58 <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200f58:	6492                	ld	s1,256(sp)
ffffffffc0200f5a:	10049073          	csrw	sstatus,s1
ffffffffc0200f5e:	6932                	ld	s2,264(sp)
ffffffffc0200f60:	14191073          	csrw	sepc,s2
ffffffffc0200f64:	1004f493          	andi	s1,s1,256
ffffffffc0200f68:	e481                	bnez	s1,ffffffffc0200f70 <__trapret+0x18>
ffffffffc0200f6a:	1204                	addi	s1,sp,288
ffffffffc0200f6c:	14049073          	csrw	sscratch,s1
ffffffffc0200f70:	60a2                	ld	ra,8(sp)
ffffffffc0200f72:	61e2                	ld	gp,24(sp)
ffffffffc0200f74:	7202                	ld	tp,32(sp)
ffffffffc0200f76:	72a2                	ld	t0,40(sp)
ffffffffc0200f78:	7342                	ld	t1,48(sp)
ffffffffc0200f7a:	73e2                	ld	t2,56(sp)
ffffffffc0200f7c:	6406                	ld	s0,64(sp)
ffffffffc0200f7e:	64a6                	ld	s1,72(sp)
ffffffffc0200f80:	6546                	ld	a0,80(sp)
ffffffffc0200f82:	65e6                	ld	a1,88(sp)
ffffffffc0200f84:	7606                	ld	a2,96(sp)
ffffffffc0200f86:	76a6                	ld	a3,104(sp)
ffffffffc0200f88:	7746                	ld	a4,112(sp)
ffffffffc0200f8a:	77e6                	ld	a5,120(sp)
ffffffffc0200f8c:	680a                	ld	a6,128(sp)
ffffffffc0200f8e:	68aa                	ld	a7,136(sp)
ffffffffc0200f90:	694a                	ld	s2,144(sp)
ffffffffc0200f92:	69ea                	ld	s3,152(sp)
ffffffffc0200f94:	7a0a                	ld	s4,160(sp)
ffffffffc0200f96:	7aaa                	ld	s5,168(sp)
ffffffffc0200f98:	7b4a                	ld	s6,176(sp)
ffffffffc0200f9a:	7bea                	ld	s7,184(sp)
ffffffffc0200f9c:	6c0e                	ld	s8,192(sp)
ffffffffc0200f9e:	6cae                	ld	s9,200(sp)
ffffffffc0200fa0:	6d4e                	ld	s10,208(sp)
ffffffffc0200fa2:	6dee                	ld	s11,216(sp)
ffffffffc0200fa4:	7e0e                	ld	t3,224(sp)
ffffffffc0200fa6:	7eae                	ld	t4,232(sp)
ffffffffc0200fa8:	7f4e                	ld	t5,240(sp)
ffffffffc0200faa:	7fee                	ld	t6,248(sp)
ffffffffc0200fac:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200fae:	10200073          	sret

ffffffffc0200fb2 <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200fb2:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200fb4:	b755                	j	ffffffffc0200f58 <__trapret>

ffffffffc0200fb6 <best_fit_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200fb6:	00098797          	auipc	a5,0x98
ffffffffc0200fba:	b3278793          	addi	a5,a5,-1230 # ffffffffc0298ae8 <default_free_area>
ffffffffc0200fbe:	e79c                	sd	a5,8(a5)
ffffffffc0200fc0:	e39c                	sd	a5,0(a5)
#define nr_free (default_free_area.nr_free)

static void
best_fit_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200fc2:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200fc6:	8082                	ret

ffffffffc0200fc8 <best_fit_nr_free_pages>:
}

static size_t
best_fit_nr_free_pages(void) {
    return nr_free;
}
ffffffffc0200fc8:	00098517          	auipc	a0,0x98
ffffffffc0200fcc:	b3056503          	lwu	a0,-1232(a0) # ffffffffc0298af8 <default_free_area+0x10>
ffffffffc0200fd0:	8082                	ret

ffffffffc0200fd2 <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0200fd2:	715d                	addi	sp,sp,-80
ffffffffc0200fd4:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200fd6:	00098417          	auipc	s0,0x98
ffffffffc0200fda:	b1240413          	addi	s0,s0,-1262 # ffffffffc0298ae8 <default_free_area>
ffffffffc0200fde:	641c                	ld	a5,8(s0)
ffffffffc0200fe0:	e486                	sd	ra,72(sp)
ffffffffc0200fe2:	fc26                	sd	s1,56(sp)
ffffffffc0200fe4:	f84a                	sd	s2,48(sp)
ffffffffc0200fe6:	f44e                	sd	s3,40(sp)
ffffffffc0200fe8:	f052                	sd	s4,32(sp)
ffffffffc0200fea:	ec56                	sd	s5,24(sp)
ffffffffc0200fec:	e85a                	sd	s6,16(sp)
ffffffffc0200fee:	e45e                	sd	s7,8(sp)
ffffffffc0200ff0:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0200ff2:	2a878d63          	beq	a5,s0,ffffffffc02012ac <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc0200ff6:	4481                	li	s1,0
ffffffffc0200ff8:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200ffa:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200ffe:	8b09                	andi	a4,a4,2
ffffffffc0201000:	2a070a63          	beqz	a4,ffffffffc02012b4 <default_check+0x2e2>
        count++, total += p->property;
ffffffffc0201004:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201008:	679c                	ld	a5,8(a5)
ffffffffc020100a:	2905                	addiw	s2,s2,1
ffffffffc020100c:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc020100e:	fe8796e3          	bne	a5,s0,ffffffffc0200ffa <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0201012:	89a6                	mv	s3,s1
ffffffffc0201014:	6c7000ef          	jal	ra,ffffffffc0201eda <nr_free_pages>
ffffffffc0201018:	6f351e63          	bne	a0,s3,ffffffffc0201714 <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc020101c:	4505                	li	a0,1
ffffffffc020101e:	63f000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0201022:	8aaa                	mv	s5,a0
ffffffffc0201024:	42050863          	beqz	a0,ffffffffc0201454 <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201028:	4505                	li	a0,1
ffffffffc020102a:	633000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc020102e:	89aa                	mv	s3,a0
ffffffffc0201030:	70050263          	beqz	a0,ffffffffc0201734 <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201034:	4505                	li	a0,1
ffffffffc0201036:	627000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc020103a:	8a2a                	mv	s4,a0
ffffffffc020103c:	48050c63          	beqz	a0,ffffffffc02014d4 <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0201040:	293a8a63          	beq	s5,s3,ffffffffc02012d4 <default_check+0x302>
ffffffffc0201044:	28aa8863          	beq	s5,a0,ffffffffc02012d4 <default_check+0x302>
ffffffffc0201048:	28a98663          	beq	s3,a0,ffffffffc02012d4 <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc020104c:	000aa783          	lw	a5,0(s5)
ffffffffc0201050:	2a079263          	bnez	a5,ffffffffc02012f4 <default_check+0x322>
ffffffffc0201054:	0009a783          	lw	a5,0(s3)
ffffffffc0201058:	28079e63          	bnez	a5,ffffffffc02012f4 <default_check+0x322>
ffffffffc020105c:	411c                	lw	a5,0(a0)
ffffffffc020105e:	28079b63          	bnez	a5,ffffffffc02012f4 <default_check+0x322>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc0201062:	0009c797          	auipc	a5,0x9c
ffffffffc0201066:	afe7b783          	ld	a5,-1282(a5) # ffffffffc029cb60 <pages>
ffffffffc020106a:	40fa8733          	sub	a4,s5,a5
ffffffffc020106e:	00006617          	auipc	a2,0x6
ffffffffc0201072:	5da63603          	ld	a2,1498(a2) # ffffffffc0207648 <nbase>
ffffffffc0201076:	8719                	srai	a4,a4,0x6
ffffffffc0201078:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc020107a:	0009c697          	auipc	a3,0x9c
ffffffffc020107e:	ade6b683          	ld	a3,-1314(a3) # ffffffffc029cb58 <npage>
ffffffffc0201082:	06b2                	slli	a3,a3,0xc
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc0201084:	0732                	slli	a4,a4,0xc
ffffffffc0201086:	28d77763          	bgeu	a4,a3,ffffffffc0201314 <default_check+0x342>
    return page - pages + nbase;
ffffffffc020108a:	40f98733          	sub	a4,s3,a5
ffffffffc020108e:	8719                	srai	a4,a4,0x6
ffffffffc0201090:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0201092:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201094:	4cd77063          	bgeu	a4,a3,ffffffffc0201554 <default_check+0x582>
    return page - pages + nbase;
ffffffffc0201098:	40f507b3          	sub	a5,a0,a5
ffffffffc020109c:	8799                	srai	a5,a5,0x6
ffffffffc020109e:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc02010a0:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc02010a2:	30d7f963          	bgeu	a5,a3,ffffffffc02013b4 <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc02010a6:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc02010a8:	00043c03          	ld	s8,0(s0)
ffffffffc02010ac:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc02010b0:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc02010b4:	e400                	sd	s0,8(s0)
ffffffffc02010b6:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc02010b8:	00098797          	auipc	a5,0x98
ffffffffc02010bc:	a407a023          	sw	zero,-1472(a5) # ffffffffc0298af8 <default_free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc02010c0:	59d000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc02010c4:	2c051863          	bnez	a0,ffffffffc0201394 <default_check+0x3c2>
    free_page(p0);
ffffffffc02010c8:	4585                	li	a1,1
ffffffffc02010ca:	8556                	mv	a0,s5
ffffffffc02010cc:	5cf000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    free_page(p1);
ffffffffc02010d0:	4585                	li	a1,1
ffffffffc02010d2:	854e                	mv	a0,s3
ffffffffc02010d4:	5c7000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    free_page(p2);
ffffffffc02010d8:	4585                	li	a1,1
ffffffffc02010da:	8552                	mv	a0,s4
ffffffffc02010dc:	5bf000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    assert(nr_free == 3);
ffffffffc02010e0:	4818                	lw	a4,16(s0)
ffffffffc02010e2:	478d                	li	a5,3
ffffffffc02010e4:	28f71863          	bne	a4,a5,ffffffffc0201374 <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02010e8:	4505                	li	a0,1
ffffffffc02010ea:	573000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc02010ee:	89aa                	mv	s3,a0
ffffffffc02010f0:	26050263          	beqz	a0,ffffffffc0201354 <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02010f4:	4505                	li	a0,1
ffffffffc02010f6:	567000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc02010fa:	8aaa                	mv	s5,a0
ffffffffc02010fc:	3a050c63          	beqz	a0,ffffffffc02014b4 <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201100:	4505                	li	a0,1
ffffffffc0201102:	55b000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0201106:	8a2a                	mv	s4,a0
ffffffffc0201108:	38050663          	beqz	a0,ffffffffc0201494 <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc020110c:	4505                	li	a0,1
ffffffffc020110e:	54f000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0201112:	36051163          	bnez	a0,ffffffffc0201474 <default_check+0x4a2>
    free_page(p0);
ffffffffc0201116:	4585                	li	a1,1
ffffffffc0201118:	854e                	mv	a0,s3
ffffffffc020111a:	581000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    assert(!list_empty(&free_list));
ffffffffc020111e:	641c                	ld	a5,8(s0)
ffffffffc0201120:	20878a63          	beq	a5,s0,ffffffffc0201334 <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc0201124:	4505                	li	a0,1
ffffffffc0201126:	537000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc020112a:	30a99563          	bne	s3,a0,ffffffffc0201434 <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc020112e:	4505                	li	a0,1
ffffffffc0201130:	52d000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0201134:	2e051063          	bnez	a0,ffffffffc0201414 <default_check+0x442>
    assert(nr_free == 0);
ffffffffc0201138:	481c                	lw	a5,16(s0)
ffffffffc020113a:	2a079d63          	bnez	a5,ffffffffc02013f4 <default_check+0x422>
    free_page(p);
ffffffffc020113e:	854e                	mv	a0,s3
ffffffffc0201140:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc0201142:	01843023          	sd	s8,0(s0)
ffffffffc0201146:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc020114a:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc020114e:	54d000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    free_page(p1);
ffffffffc0201152:	4585                	li	a1,1
ffffffffc0201154:	8556                	mv	a0,s5
ffffffffc0201156:	545000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    free_page(p2);
ffffffffc020115a:	4585                	li	a1,1
ffffffffc020115c:	8552                	mv	a0,s4
ffffffffc020115e:	53d000ef          	jal	ra,ffffffffc0201e9a <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc0201162:	4515                	li	a0,5
ffffffffc0201164:	4f9000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0201168:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc020116a:	26050563          	beqz	a0,ffffffffc02013d4 <default_check+0x402>
ffffffffc020116e:	651c                	ld	a5,8(a0)
ffffffffc0201170:	8385                	srli	a5,a5,0x1
ffffffffc0201172:	8b85                	andi	a5,a5,1
    assert(!PageProperty(p0));
ffffffffc0201174:	54079063          	bnez	a5,ffffffffc02016b4 <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc0201178:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc020117a:	00043b03          	ld	s6,0(s0)
ffffffffc020117e:	00843a83          	ld	s5,8(s0)
ffffffffc0201182:	e000                	sd	s0,0(s0)
ffffffffc0201184:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc0201186:	4d7000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc020118a:	50051563          	bnez	a0,ffffffffc0201694 <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc020118e:	08098a13          	addi	s4,s3,128
ffffffffc0201192:	8552                	mv	a0,s4
ffffffffc0201194:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc0201196:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc020119a:	00098797          	auipc	a5,0x98
ffffffffc020119e:	9407af23          	sw	zero,-1698(a5) # ffffffffc0298af8 <default_free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc02011a2:	4f9000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc02011a6:	4511                	li	a0,4
ffffffffc02011a8:	4b5000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc02011ac:	4c051463          	bnez	a0,ffffffffc0201674 <default_check+0x6a2>
ffffffffc02011b0:	0889b783          	ld	a5,136(s3)
ffffffffc02011b4:	8385                	srli	a5,a5,0x1
ffffffffc02011b6:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc02011b8:	48078e63          	beqz	a5,ffffffffc0201654 <default_check+0x682>
ffffffffc02011bc:	0909a703          	lw	a4,144(s3)
ffffffffc02011c0:	478d                	li	a5,3
ffffffffc02011c2:	48f71963          	bne	a4,a5,ffffffffc0201654 <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc02011c6:	450d                	li	a0,3
ffffffffc02011c8:	495000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc02011cc:	8c2a                	mv	s8,a0
ffffffffc02011ce:	46050363          	beqz	a0,ffffffffc0201634 <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc02011d2:	4505                	li	a0,1
ffffffffc02011d4:	489000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc02011d8:	42051e63          	bnez	a0,ffffffffc0201614 <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc02011dc:	418a1c63          	bne	s4,s8,ffffffffc02015f4 <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc02011e0:	4585                	li	a1,1
ffffffffc02011e2:	854e                	mv	a0,s3
ffffffffc02011e4:	4b7000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    free_pages(p1, 3);
ffffffffc02011e8:	458d                	li	a1,3
ffffffffc02011ea:	8552                	mv	a0,s4
ffffffffc02011ec:	4af000ef          	jal	ra,ffffffffc0201e9a <free_pages>
ffffffffc02011f0:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc02011f4:	04098c13          	addi	s8,s3,64
ffffffffc02011f8:	8385                	srli	a5,a5,0x1
ffffffffc02011fa:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc02011fc:	3c078c63          	beqz	a5,ffffffffc02015d4 <default_check+0x602>
ffffffffc0201200:	0109a703          	lw	a4,16(s3)
ffffffffc0201204:	4785                	li	a5,1
ffffffffc0201206:	3cf71763          	bne	a4,a5,ffffffffc02015d4 <default_check+0x602>
ffffffffc020120a:	008a3783          	ld	a5,8(s4)
ffffffffc020120e:	8385                	srli	a5,a5,0x1
ffffffffc0201210:	8b85                	andi	a5,a5,1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201212:	3a078163          	beqz	a5,ffffffffc02015b4 <default_check+0x5e2>
ffffffffc0201216:	010a2703          	lw	a4,16(s4)
ffffffffc020121a:	478d                	li	a5,3
ffffffffc020121c:	38f71c63          	bne	a4,a5,ffffffffc02015b4 <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201220:	4505                	li	a0,1
ffffffffc0201222:	43b000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0201226:	36a99763          	bne	s3,a0,ffffffffc0201594 <default_check+0x5c2>
    free_page(p0);
ffffffffc020122a:	4585                	li	a1,1
ffffffffc020122c:	46f000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201230:	4509                	li	a0,2
ffffffffc0201232:	42b000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0201236:	32aa1f63          	bne	s4,a0,ffffffffc0201574 <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc020123a:	4589                	li	a1,2
ffffffffc020123c:	45f000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    free_page(p2);
ffffffffc0201240:	4585                	li	a1,1
ffffffffc0201242:	8562                	mv	a0,s8
ffffffffc0201244:	457000ef          	jal	ra,ffffffffc0201e9a <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201248:	4515                	li	a0,5
ffffffffc020124a:	413000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc020124e:	89aa                	mv	s3,a0
ffffffffc0201250:	48050263          	beqz	a0,ffffffffc02016d4 <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc0201254:	4505                	li	a0,1
ffffffffc0201256:	407000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc020125a:	2c051d63          	bnez	a0,ffffffffc0201534 <default_check+0x562>

    assert(nr_free == 0);
ffffffffc020125e:	481c                	lw	a5,16(s0)
ffffffffc0201260:	2a079a63          	bnez	a5,ffffffffc0201514 <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc0201264:	4595                	li	a1,5
ffffffffc0201266:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc0201268:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc020126c:	01643023          	sd	s6,0(s0)
ffffffffc0201270:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc0201274:	427000ef          	jal	ra,ffffffffc0201e9a <free_pages>
    return listelm->next;
ffffffffc0201278:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc020127a:	00878963          	beq	a5,s0,ffffffffc020128c <default_check+0x2ba>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc020127e:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201282:	679c                	ld	a5,8(a5)
ffffffffc0201284:	397d                	addiw	s2,s2,-1
ffffffffc0201286:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0201288:	fe879be3          	bne	a5,s0,ffffffffc020127e <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc020128c:	26091463          	bnez	s2,ffffffffc02014f4 <default_check+0x522>
    assert(total == 0);
ffffffffc0201290:	46049263          	bnez	s1,ffffffffc02016f4 <default_check+0x722>
}
ffffffffc0201294:	60a6                	ld	ra,72(sp)
ffffffffc0201296:	6406                	ld	s0,64(sp)
ffffffffc0201298:	74e2                	ld	s1,56(sp)
ffffffffc020129a:	7942                	ld	s2,48(sp)
ffffffffc020129c:	79a2                	ld	s3,40(sp)
ffffffffc020129e:	7a02                	ld	s4,32(sp)
ffffffffc02012a0:	6ae2                	ld	s5,24(sp)
ffffffffc02012a2:	6b42                	ld	s6,16(sp)
ffffffffc02012a4:	6ba2                	ld	s7,8(sp)
ffffffffc02012a6:	6c02                	ld	s8,0(sp)
ffffffffc02012a8:	6161                	addi	sp,sp,80
ffffffffc02012aa:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc02012ac:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc02012ae:	4481                	li	s1,0
ffffffffc02012b0:	4901                	li	s2,0
ffffffffc02012b2:	b38d                	j	ffffffffc0201014 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc02012b4:	00005697          	auipc	a3,0x5
ffffffffc02012b8:	d5c68693          	addi	a3,a3,-676 # ffffffffc0206010 <commands+0x788>
ffffffffc02012bc:	00005617          	auipc	a2,0x5
ffffffffc02012c0:	d6460613          	addi	a2,a2,-668 # ffffffffc0206020 <commands+0x798>
ffffffffc02012c4:	0c000593          	li	a1,192
ffffffffc02012c8:	00005517          	auipc	a0,0x5
ffffffffc02012cc:	d7050513          	addi	a0,a0,-656 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02012d0:	97eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc02012d4:	00005697          	auipc	a3,0x5
ffffffffc02012d8:	dfc68693          	addi	a3,a3,-516 # ffffffffc02060d0 <commands+0x848>
ffffffffc02012dc:	00005617          	auipc	a2,0x5
ffffffffc02012e0:	d4460613          	addi	a2,a2,-700 # ffffffffc0206020 <commands+0x798>
ffffffffc02012e4:	08b00593          	li	a1,139
ffffffffc02012e8:	00005517          	auipc	a0,0x5
ffffffffc02012ec:	d5050513          	addi	a0,a0,-688 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02012f0:	95eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc02012f4:	00005697          	auipc	a3,0x5
ffffffffc02012f8:	e0468693          	addi	a3,a3,-508 # ffffffffc02060f8 <commands+0x870>
ffffffffc02012fc:	00005617          	auipc	a2,0x5
ffffffffc0201300:	d2460613          	addi	a2,a2,-732 # ffffffffc0206020 <commands+0x798>
ffffffffc0201304:	08c00593          	li	a1,140
ffffffffc0201308:	00005517          	auipc	a0,0x5
ffffffffc020130c:	d3050513          	addi	a0,a0,-720 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201310:	93eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0201314:	00005697          	auipc	a3,0x5
ffffffffc0201318:	e2468693          	addi	a3,a3,-476 # ffffffffc0206138 <commands+0x8b0>
ffffffffc020131c:	00005617          	auipc	a2,0x5
ffffffffc0201320:	d0460613          	addi	a2,a2,-764 # ffffffffc0206020 <commands+0x798>
ffffffffc0201324:	08e00593          	li	a1,142
ffffffffc0201328:	00005517          	auipc	a0,0x5
ffffffffc020132c:	d1050513          	addi	a0,a0,-752 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201330:	91eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!list_empty(&free_list));
ffffffffc0201334:	00005697          	auipc	a3,0x5
ffffffffc0201338:	e8c68693          	addi	a3,a3,-372 # ffffffffc02061c0 <commands+0x938>
ffffffffc020133c:	00005617          	auipc	a2,0x5
ffffffffc0201340:	ce460613          	addi	a2,a2,-796 # ffffffffc0206020 <commands+0x798>
ffffffffc0201344:	0a700593          	li	a1,167
ffffffffc0201348:	00005517          	auipc	a0,0x5
ffffffffc020134c:	cf050513          	addi	a0,a0,-784 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201350:	8feff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201354:	00005697          	auipc	a3,0x5
ffffffffc0201358:	d1c68693          	addi	a3,a3,-740 # ffffffffc0206070 <commands+0x7e8>
ffffffffc020135c:	00005617          	auipc	a2,0x5
ffffffffc0201360:	cc460613          	addi	a2,a2,-828 # ffffffffc0206020 <commands+0x798>
ffffffffc0201364:	0a000593          	li	a1,160
ffffffffc0201368:	00005517          	auipc	a0,0x5
ffffffffc020136c:	cd050513          	addi	a0,a0,-816 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201370:	8deff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 3);
ffffffffc0201374:	00005697          	auipc	a3,0x5
ffffffffc0201378:	e3c68693          	addi	a3,a3,-452 # ffffffffc02061b0 <commands+0x928>
ffffffffc020137c:	00005617          	auipc	a2,0x5
ffffffffc0201380:	ca460613          	addi	a2,a2,-860 # ffffffffc0206020 <commands+0x798>
ffffffffc0201384:	09e00593          	li	a1,158
ffffffffc0201388:	00005517          	auipc	a0,0x5
ffffffffc020138c:	cb050513          	addi	a0,a0,-848 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201390:	8beff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201394:	00005697          	auipc	a3,0x5
ffffffffc0201398:	e0468693          	addi	a3,a3,-508 # ffffffffc0206198 <commands+0x910>
ffffffffc020139c:	00005617          	auipc	a2,0x5
ffffffffc02013a0:	c8460613          	addi	a2,a2,-892 # ffffffffc0206020 <commands+0x798>
ffffffffc02013a4:	09900593          	li	a1,153
ffffffffc02013a8:	00005517          	auipc	a0,0x5
ffffffffc02013ac:	c9050513          	addi	a0,a0,-880 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02013b0:	89eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc02013b4:	00005697          	auipc	a3,0x5
ffffffffc02013b8:	dc468693          	addi	a3,a3,-572 # ffffffffc0206178 <commands+0x8f0>
ffffffffc02013bc:	00005617          	auipc	a2,0x5
ffffffffc02013c0:	c6460613          	addi	a2,a2,-924 # ffffffffc0206020 <commands+0x798>
ffffffffc02013c4:	09000593          	li	a1,144
ffffffffc02013c8:	00005517          	auipc	a0,0x5
ffffffffc02013cc:	c7050513          	addi	a0,a0,-912 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02013d0:	87eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != NULL);
ffffffffc02013d4:	00005697          	auipc	a3,0x5
ffffffffc02013d8:	e3468693          	addi	a3,a3,-460 # ffffffffc0206208 <commands+0x980>
ffffffffc02013dc:	00005617          	auipc	a2,0x5
ffffffffc02013e0:	c4460613          	addi	a2,a2,-956 # ffffffffc0206020 <commands+0x798>
ffffffffc02013e4:	0c800593          	li	a1,200
ffffffffc02013e8:	00005517          	auipc	a0,0x5
ffffffffc02013ec:	c5050513          	addi	a0,a0,-944 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02013f0:	85eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc02013f4:	00005697          	auipc	a3,0x5
ffffffffc02013f8:	e0468693          	addi	a3,a3,-508 # ffffffffc02061f8 <commands+0x970>
ffffffffc02013fc:	00005617          	auipc	a2,0x5
ffffffffc0201400:	c2460613          	addi	a2,a2,-988 # ffffffffc0206020 <commands+0x798>
ffffffffc0201404:	0ad00593          	li	a1,173
ffffffffc0201408:	00005517          	auipc	a0,0x5
ffffffffc020140c:	c3050513          	addi	a0,a0,-976 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201410:	83eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201414:	00005697          	auipc	a3,0x5
ffffffffc0201418:	d8468693          	addi	a3,a3,-636 # ffffffffc0206198 <commands+0x910>
ffffffffc020141c:	00005617          	auipc	a2,0x5
ffffffffc0201420:	c0460613          	addi	a2,a2,-1020 # ffffffffc0206020 <commands+0x798>
ffffffffc0201424:	0ab00593          	li	a1,171
ffffffffc0201428:	00005517          	auipc	a0,0x5
ffffffffc020142c:	c1050513          	addi	a0,a0,-1008 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201430:	81eff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc0201434:	00005697          	auipc	a3,0x5
ffffffffc0201438:	da468693          	addi	a3,a3,-604 # ffffffffc02061d8 <commands+0x950>
ffffffffc020143c:	00005617          	auipc	a2,0x5
ffffffffc0201440:	be460613          	addi	a2,a2,-1052 # ffffffffc0206020 <commands+0x798>
ffffffffc0201444:	0aa00593          	li	a1,170
ffffffffc0201448:	00005517          	auipc	a0,0x5
ffffffffc020144c:	bf050513          	addi	a0,a0,-1040 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201450:	ffffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201454:	00005697          	auipc	a3,0x5
ffffffffc0201458:	c1c68693          	addi	a3,a3,-996 # ffffffffc0206070 <commands+0x7e8>
ffffffffc020145c:	00005617          	auipc	a2,0x5
ffffffffc0201460:	bc460613          	addi	a2,a2,-1084 # ffffffffc0206020 <commands+0x798>
ffffffffc0201464:	08700593          	li	a1,135
ffffffffc0201468:	00005517          	auipc	a0,0x5
ffffffffc020146c:	bd050513          	addi	a0,a0,-1072 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201470:	fdffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201474:	00005697          	auipc	a3,0x5
ffffffffc0201478:	d2468693          	addi	a3,a3,-732 # ffffffffc0206198 <commands+0x910>
ffffffffc020147c:	00005617          	auipc	a2,0x5
ffffffffc0201480:	ba460613          	addi	a2,a2,-1116 # ffffffffc0206020 <commands+0x798>
ffffffffc0201484:	0a400593          	li	a1,164
ffffffffc0201488:	00005517          	auipc	a0,0x5
ffffffffc020148c:	bb050513          	addi	a0,a0,-1104 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201490:	fbffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201494:	00005697          	auipc	a3,0x5
ffffffffc0201498:	c1c68693          	addi	a3,a3,-996 # ffffffffc02060b0 <commands+0x828>
ffffffffc020149c:	00005617          	auipc	a2,0x5
ffffffffc02014a0:	b8460613          	addi	a2,a2,-1148 # ffffffffc0206020 <commands+0x798>
ffffffffc02014a4:	0a200593          	li	a1,162
ffffffffc02014a8:	00005517          	auipc	a0,0x5
ffffffffc02014ac:	b9050513          	addi	a0,a0,-1136 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02014b0:	f9ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02014b4:	00005697          	auipc	a3,0x5
ffffffffc02014b8:	bdc68693          	addi	a3,a3,-1060 # ffffffffc0206090 <commands+0x808>
ffffffffc02014bc:	00005617          	auipc	a2,0x5
ffffffffc02014c0:	b6460613          	addi	a2,a2,-1180 # ffffffffc0206020 <commands+0x798>
ffffffffc02014c4:	0a100593          	li	a1,161
ffffffffc02014c8:	00005517          	auipc	a0,0x5
ffffffffc02014cc:	b7050513          	addi	a0,a0,-1168 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02014d0:	f7ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02014d4:	00005697          	auipc	a3,0x5
ffffffffc02014d8:	bdc68693          	addi	a3,a3,-1060 # ffffffffc02060b0 <commands+0x828>
ffffffffc02014dc:	00005617          	auipc	a2,0x5
ffffffffc02014e0:	b4460613          	addi	a2,a2,-1212 # ffffffffc0206020 <commands+0x798>
ffffffffc02014e4:	08900593          	li	a1,137
ffffffffc02014e8:	00005517          	auipc	a0,0x5
ffffffffc02014ec:	b5050513          	addi	a0,a0,-1200 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02014f0:	f5ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(count == 0);
ffffffffc02014f4:	00005697          	auipc	a3,0x5
ffffffffc02014f8:	e6468693          	addi	a3,a3,-412 # ffffffffc0206358 <commands+0xad0>
ffffffffc02014fc:	00005617          	auipc	a2,0x5
ffffffffc0201500:	b2460613          	addi	a2,a2,-1244 # ffffffffc0206020 <commands+0x798>
ffffffffc0201504:	0f600593          	li	a1,246
ffffffffc0201508:	00005517          	auipc	a0,0x5
ffffffffc020150c:	b3050513          	addi	a0,a0,-1232 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201510:	f3ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201514:	00005697          	auipc	a3,0x5
ffffffffc0201518:	ce468693          	addi	a3,a3,-796 # ffffffffc02061f8 <commands+0x970>
ffffffffc020151c:	00005617          	auipc	a2,0x5
ffffffffc0201520:	b0460613          	addi	a2,a2,-1276 # ffffffffc0206020 <commands+0x798>
ffffffffc0201524:	0ea00593          	li	a1,234
ffffffffc0201528:	00005517          	auipc	a0,0x5
ffffffffc020152c:	b1050513          	addi	a0,a0,-1264 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201530:	f1ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201534:	00005697          	auipc	a3,0x5
ffffffffc0201538:	c6468693          	addi	a3,a3,-924 # ffffffffc0206198 <commands+0x910>
ffffffffc020153c:	00005617          	auipc	a2,0x5
ffffffffc0201540:	ae460613          	addi	a2,a2,-1308 # ffffffffc0206020 <commands+0x798>
ffffffffc0201544:	0e800593          	li	a1,232
ffffffffc0201548:	00005517          	auipc	a0,0x5
ffffffffc020154c:	af050513          	addi	a0,a0,-1296 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201550:	efffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201554:	00005697          	auipc	a3,0x5
ffffffffc0201558:	c0468693          	addi	a3,a3,-1020 # ffffffffc0206158 <commands+0x8d0>
ffffffffc020155c:	00005617          	auipc	a2,0x5
ffffffffc0201560:	ac460613          	addi	a2,a2,-1340 # ffffffffc0206020 <commands+0x798>
ffffffffc0201564:	08f00593          	li	a1,143
ffffffffc0201568:	00005517          	auipc	a0,0x5
ffffffffc020156c:	ad050513          	addi	a0,a0,-1328 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201570:	edffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201574:	00005697          	auipc	a3,0x5
ffffffffc0201578:	da468693          	addi	a3,a3,-604 # ffffffffc0206318 <commands+0xa90>
ffffffffc020157c:	00005617          	auipc	a2,0x5
ffffffffc0201580:	aa460613          	addi	a2,a2,-1372 # ffffffffc0206020 <commands+0x798>
ffffffffc0201584:	0e200593          	li	a1,226
ffffffffc0201588:	00005517          	auipc	a0,0x5
ffffffffc020158c:	ab050513          	addi	a0,a0,-1360 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201590:	ebffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201594:	00005697          	auipc	a3,0x5
ffffffffc0201598:	d6468693          	addi	a3,a3,-668 # ffffffffc02062f8 <commands+0xa70>
ffffffffc020159c:	00005617          	auipc	a2,0x5
ffffffffc02015a0:	a8460613          	addi	a2,a2,-1404 # ffffffffc0206020 <commands+0x798>
ffffffffc02015a4:	0e000593          	li	a1,224
ffffffffc02015a8:	00005517          	auipc	a0,0x5
ffffffffc02015ac:	a9050513          	addi	a0,a0,-1392 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02015b0:	e9ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc02015b4:	00005697          	auipc	a3,0x5
ffffffffc02015b8:	d1c68693          	addi	a3,a3,-740 # ffffffffc02062d0 <commands+0xa48>
ffffffffc02015bc:	00005617          	auipc	a2,0x5
ffffffffc02015c0:	a6460613          	addi	a2,a2,-1436 # ffffffffc0206020 <commands+0x798>
ffffffffc02015c4:	0de00593          	li	a1,222
ffffffffc02015c8:	00005517          	auipc	a0,0x5
ffffffffc02015cc:	a7050513          	addi	a0,a0,-1424 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02015d0:	e7ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc02015d4:	00005697          	auipc	a3,0x5
ffffffffc02015d8:	cd468693          	addi	a3,a3,-812 # ffffffffc02062a8 <commands+0xa20>
ffffffffc02015dc:	00005617          	auipc	a2,0x5
ffffffffc02015e0:	a4460613          	addi	a2,a2,-1468 # ffffffffc0206020 <commands+0x798>
ffffffffc02015e4:	0dd00593          	li	a1,221
ffffffffc02015e8:	00005517          	auipc	a0,0x5
ffffffffc02015ec:	a5050513          	addi	a0,a0,-1456 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02015f0:	e5ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 + 2 == p1);
ffffffffc02015f4:	00005697          	auipc	a3,0x5
ffffffffc02015f8:	ca468693          	addi	a3,a3,-860 # ffffffffc0206298 <commands+0xa10>
ffffffffc02015fc:	00005617          	auipc	a2,0x5
ffffffffc0201600:	a2460613          	addi	a2,a2,-1500 # ffffffffc0206020 <commands+0x798>
ffffffffc0201604:	0d800593          	li	a1,216
ffffffffc0201608:	00005517          	auipc	a0,0x5
ffffffffc020160c:	a3050513          	addi	a0,a0,-1488 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201610:	e3ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201614:	00005697          	auipc	a3,0x5
ffffffffc0201618:	b8468693          	addi	a3,a3,-1148 # ffffffffc0206198 <commands+0x910>
ffffffffc020161c:	00005617          	auipc	a2,0x5
ffffffffc0201620:	a0460613          	addi	a2,a2,-1532 # ffffffffc0206020 <commands+0x798>
ffffffffc0201624:	0d700593          	li	a1,215
ffffffffc0201628:	00005517          	auipc	a0,0x5
ffffffffc020162c:	a1050513          	addi	a0,a0,-1520 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201630:	e1ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201634:	00005697          	auipc	a3,0x5
ffffffffc0201638:	c4468693          	addi	a3,a3,-956 # ffffffffc0206278 <commands+0x9f0>
ffffffffc020163c:	00005617          	auipc	a2,0x5
ffffffffc0201640:	9e460613          	addi	a2,a2,-1564 # ffffffffc0206020 <commands+0x798>
ffffffffc0201644:	0d600593          	li	a1,214
ffffffffc0201648:	00005517          	auipc	a0,0x5
ffffffffc020164c:	9f050513          	addi	a0,a0,-1552 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201650:	dfffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201654:	00005697          	auipc	a3,0x5
ffffffffc0201658:	bf468693          	addi	a3,a3,-1036 # ffffffffc0206248 <commands+0x9c0>
ffffffffc020165c:	00005617          	auipc	a2,0x5
ffffffffc0201660:	9c460613          	addi	a2,a2,-1596 # ffffffffc0206020 <commands+0x798>
ffffffffc0201664:	0d500593          	li	a1,213
ffffffffc0201668:	00005517          	auipc	a0,0x5
ffffffffc020166c:	9d050513          	addi	a0,a0,-1584 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201670:	ddffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc0201674:	00005697          	auipc	a3,0x5
ffffffffc0201678:	bbc68693          	addi	a3,a3,-1092 # ffffffffc0206230 <commands+0x9a8>
ffffffffc020167c:	00005617          	auipc	a2,0x5
ffffffffc0201680:	9a460613          	addi	a2,a2,-1628 # ffffffffc0206020 <commands+0x798>
ffffffffc0201684:	0d400593          	li	a1,212
ffffffffc0201688:	00005517          	auipc	a0,0x5
ffffffffc020168c:	9b050513          	addi	a0,a0,-1616 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201690:	dbffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201694:	00005697          	auipc	a3,0x5
ffffffffc0201698:	b0468693          	addi	a3,a3,-1276 # ffffffffc0206198 <commands+0x910>
ffffffffc020169c:	00005617          	auipc	a2,0x5
ffffffffc02016a0:	98460613          	addi	a2,a2,-1660 # ffffffffc0206020 <commands+0x798>
ffffffffc02016a4:	0ce00593          	li	a1,206
ffffffffc02016a8:	00005517          	auipc	a0,0x5
ffffffffc02016ac:	99050513          	addi	a0,a0,-1648 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02016b0:	d9ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!PageProperty(p0));
ffffffffc02016b4:	00005697          	auipc	a3,0x5
ffffffffc02016b8:	b6468693          	addi	a3,a3,-1180 # ffffffffc0206218 <commands+0x990>
ffffffffc02016bc:	00005617          	auipc	a2,0x5
ffffffffc02016c0:	96460613          	addi	a2,a2,-1692 # ffffffffc0206020 <commands+0x798>
ffffffffc02016c4:	0c900593          	li	a1,201
ffffffffc02016c8:	00005517          	auipc	a0,0x5
ffffffffc02016cc:	97050513          	addi	a0,a0,-1680 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02016d0:	d7ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02016d4:	00005697          	auipc	a3,0x5
ffffffffc02016d8:	c6468693          	addi	a3,a3,-924 # ffffffffc0206338 <commands+0xab0>
ffffffffc02016dc:	00005617          	auipc	a2,0x5
ffffffffc02016e0:	94460613          	addi	a2,a2,-1724 # ffffffffc0206020 <commands+0x798>
ffffffffc02016e4:	0e700593          	li	a1,231
ffffffffc02016e8:	00005517          	auipc	a0,0x5
ffffffffc02016ec:	95050513          	addi	a0,a0,-1712 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02016f0:	d5ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == 0);
ffffffffc02016f4:	00005697          	auipc	a3,0x5
ffffffffc02016f8:	c7468693          	addi	a3,a3,-908 # ffffffffc0206368 <commands+0xae0>
ffffffffc02016fc:	00005617          	auipc	a2,0x5
ffffffffc0201700:	92460613          	addi	a2,a2,-1756 # ffffffffc0206020 <commands+0x798>
ffffffffc0201704:	0f700593          	li	a1,247
ffffffffc0201708:	00005517          	auipc	a0,0x5
ffffffffc020170c:	93050513          	addi	a0,a0,-1744 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201710:	d3ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == nr_free_pages());
ffffffffc0201714:	00005697          	auipc	a3,0x5
ffffffffc0201718:	93c68693          	addi	a3,a3,-1732 # ffffffffc0206050 <commands+0x7c8>
ffffffffc020171c:	00005617          	auipc	a2,0x5
ffffffffc0201720:	90460613          	addi	a2,a2,-1788 # ffffffffc0206020 <commands+0x798>
ffffffffc0201724:	0c300593          	li	a1,195
ffffffffc0201728:	00005517          	auipc	a0,0x5
ffffffffc020172c:	91050513          	addi	a0,a0,-1776 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201730:	d1ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201734:	00005697          	auipc	a3,0x5
ffffffffc0201738:	95c68693          	addi	a3,a3,-1700 # ffffffffc0206090 <commands+0x808>
ffffffffc020173c:	00005617          	auipc	a2,0x5
ffffffffc0201740:	8e460613          	addi	a2,a2,-1820 # ffffffffc0206020 <commands+0x798>
ffffffffc0201744:	08800593          	li	a1,136
ffffffffc0201748:	00005517          	auipc	a0,0x5
ffffffffc020174c:	8f050513          	addi	a0,a0,-1808 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201750:	cfffe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201754 <best_fit_free_pages>:
best_fit_free_pages(struct Page *base, size_t n) {
ffffffffc0201754:	1141                	addi	sp,sp,-16
ffffffffc0201756:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201758:	12058363          	beqz	a1,ffffffffc020187e <best_fit_free_pages+0x12a>
    for (; p != base + n; p++) {
ffffffffc020175c:	00659693          	slli	a3,a1,0x6
ffffffffc0201760:	96aa                	add	a3,a3,a0
ffffffffc0201762:	87aa                	mv	a5,a0
ffffffffc0201764:	02d50063          	beq	a0,a3,ffffffffc0201784 <best_fit_free_pages+0x30>
ffffffffc0201768:	6798                	ld	a4,8(a5)
ffffffffc020176a:	8b05                	andi	a4,a4,1
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc020176c:	eb6d                	bnez	a4,ffffffffc020185e <best_fit_free_pages+0x10a>
ffffffffc020176e:	6798                	ld	a4,8(a5)
ffffffffc0201770:	8b09                	andi	a4,a4,2
ffffffffc0201772:	e775                	bnez	a4,ffffffffc020185e <best_fit_free_pages+0x10a>
        p->flags = 0;
ffffffffc0201774:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc0201778:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p++) {
ffffffffc020177c:	04078793          	addi	a5,a5,64
ffffffffc0201780:	fed794e3          	bne	a5,a3,ffffffffc0201768 <best_fit_free_pages+0x14>
    base->property = n;
ffffffffc0201784:	2581                	sext.w	a1,a1
ffffffffc0201786:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201788:	4789                	li	a5,2
ffffffffc020178a:	00850713          	addi	a4,a0,8
ffffffffc020178e:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc0201792:	00097617          	auipc	a2,0x97
ffffffffc0201796:	35660613          	addi	a2,a2,854 # ffffffffc0298ae8 <default_free_area>
ffffffffc020179a:	4a18                	lw	a4,16(a2)
    list_entry_t *le = &free_list;
ffffffffc020179c:	86b2                	mv	a3,a2
ffffffffc020179e:	87b2                	mv	a5,a2
    nr_free += n;
ffffffffc02017a0:	9db9                	addw	a1,a1,a4
ffffffffc02017a2:	ca0c                	sw	a1,16(a2)
    while ((le = list_next(le)) != &free_list) {
ffffffffc02017a4:	a029                	j	ffffffffc02017ae <best_fit_free_pages+0x5a>
        struct Page *page = le2page(le, page_link);
ffffffffc02017a6:	fe878713          	addi	a4,a5,-24
        if (base < page) {
ffffffffc02017aa:	08e56463          	bltu	a0,a4,ffffffffc0201832 <best_fit_free_pages+0xde>
ffffffffc02017ae:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc02017b0:	fed79be3          	bne	a5,a3,ffffffffc02017a6 <best_fit_free_pages+0x52>
    __list_add(elm, listelm->prev, listelm);
ffffffffc02017b4:	620c                	ld	a1,0(a2)
    list_add_before(&free_list, &(base->page_link));
ffffffffc02017b6:	01850793          	addi	a5,a0,24
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc02017ba:	e21c                	sd	a5,0(a2)
ffffffffc02017bc:	e59c                	sd	a5,8(a1)
    elm->next = next;
ffffffffc02017be:	f110                	sd	a2,32(a0)
    elm->prev = prev;
ffffffffc02017c0:	ed0c                	sd	a1,24(a0)
    if (le != &free_list) {
ffffffffc02017c2:	06d58563          	beq	a1,a3,ffffffffc020182c <best_fit_free_pages+0xd8>
        if (p + p->property == base) {
ffffffffc02017c6:	ff85a803          	lw	a6,-8(a1)
        p = le2page(le, page_link);
ffffffffc02017ca:	fe858613          	addi	a2,a1,-24
        if (p + p->property == base) {
ffffffffc02017ce:	02081713          	slli	a4,a6,0x20
ffffffffc02017d2:	01a75793          	srli	a5,a4,0x1a
ffffffffc02017d6:	97b2                	add	a5,a5,a2
ffffffffc02017d8:	04f51a63          	bne	a0,a5,ffffffffc020182c <best_fit_free_pages+0xd8>
            p->property += base->property;
ffffffffc02017dc:	491c                	lw	a5,16(a0)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02017de:	00850713          	addi	a4,a0,8
ffffffffc02017e2:	0107883b          	addw	a6,a5,a6
ffffffffc02017e6:	ff05ac23          	sw	a6,-8(a1)
ffffffffc02017ea:	57f5                	li	a5,-3
ffffffffc02017ec:	60f7302f          	amoand.d	zero,a5,(a4)
    __list_del(listelm->prev, listelm->next);
ffffffffc02017f0:	6d0c                	ld	a1,24(a0)
ffffffffc02017f2:	7118                	ld	a4,32(a0)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc02017f4:	e598                	sd	a4,8(a1)
    return listelm->next;
ffffffffc02017f6:	721c                	ld	a5,32(a2)
    next->prev = prev;
ffffffffc02017f8:	e30c                	sd	a1,0(a4)
    if (le != &free_list) {
ffffffffc02017fa:	02d78963          	beq	a5,a3,ffffffffc020182c <best_fit_free_pages+0xd8>
ffffffffc02017fe:	fe878713          	addi	a4,a5,-24
        if (base + base->property == p) {
ffffffffc0201802:	4a0c                	lw	a1,16(a2)
ffffffffc0201804:	02059513          	slli	a0,a1,0x20
ffffffffc0201808:	01a55693          	srli	a3,a0,0x1a
ffffffffc020180c:	96b2                	add	a3,a3,a2
ffffffffc020180e:	00d71f63          	bne	a4,a3,ffffffffc020182c <best_fit_free_pages+0xd8>
            base->property += p->property;
ffffffffc0201812:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201816:	ff078693          	addi	a3,a5,-16
ffffffffc020181a:	9db9                	addw	a1,a1,a4
ffffffffc020181c:	ca0c                	sw	a1,16(a2)
ffffffffc020181e:	5775                	li	a4,-3
ffffffffc0201820:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201824:	6398                	ld	a4,0(a5)
ffffffffc0201826:	679c                	ld	a5,8(a5)
    prev->next = next;
ffffffffc0201828:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc020182a:	e398                	sd	a4,0(a5)
}
ffffffffc020182c:	60a2                	ld	ra,8(sp)
ffffffffc020182e:	0141                	addi	sp,sp,16
ffffffffc0201830:	8082                	ret
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201832:	638c                	ld	a1,0(a5)
            list_add_before(le, &(base->page_link));
ffffffffc0201834:	01850613          	addi	a2,a0,24
    prev->next = next->prev = elm;
ffffffffc0201838:	e390                	sd	a2,0(a5)
ffffffffc020183a:	e590                	sd	a2,8(a1)
    elm->next = next;
ffffffffc020183c:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc020183e:	ed0c                	sd	a1,24(a0)
    if (le != &free_list) {
ffffffffc0201840:	00d58d63          	beq	a1,a3,ffffffffc020185a <best_fit_free_pages+0x106>
        if (p + p->property == base) {
ffffffffc0201844:	ff85a803          	lw	a6,-8(a1)
        p = le2page(le, page_link);
ffffffffc0201848:	fe858613          	addi	a2,a1,-24
        if (p + p->property == base) {
ffffffffc020184c:	02081313          	slli	t1,a6,0x20
ffffffffc0201850:	01a35893          	srli	a7,t1,0x1a
ffffffffc0201854:	98b2                	add	a7,a7,a2
ffffffffc0201856:	f91503e3          	beq	a0,a7,ffffffffc02017dc <best_fit_free_pages+0x88>
    return listelm->next;
ffffffffc020185a:	862a                	mv	a2,a0
ffffffffc020185c:	b75d                	j	ffffffffc0201802 <best_fit_free_pages+0xae>
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc020185e:	00005697          	auipc	a3,0x5
ffffffffc0201862:	b2268693          	addi	a3,a3,-1246 # ffffffffc0206380 <commands+0xaf8>
ffffffffc0201866:	00004617          	auipc	a2,0x4
ffffffffc020186a:	7ba60613          	addi	a2,a2,1978 # ffffffffc0206020 <commands+0x798>
ffffffffc020186e:	05c00593          	li	a1,92
ffffffffc0201872:	00004517          	auipc	a0,0x4
ffffffffc0201876:	7c650513          	addi	a0,a0,1990 # ffffffffc0206038 <commands+0x7b0>
ffffffffc020187a:	bd5fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc020187e:	00005697          	auipc	a3,0x5
ffffffffc0201882:	afa68693          	addi	a3,a3,-1286 # ffffffffc0206378 <commands+0xaf0>
ffffffffc0201886:	00004617          	auipc	a2,0x4
ffffffffc020188a:	79a60613          	addi	a2,a2,1946 # ffffffffc0206020 <commands+0x798>
ffffffffc020188e:	05900593          	li	a1,89
ffffffffc0201892:	00004517          	auipc	a0,0x4
ffffffffc0201896:	7a650513          	addi	a0,a0,1958 # ffffffffc0206038 <commands+0x7b0>
ffffffffc020189a:	bb5fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020189e <best_fit_alloc_pages>:
    assert(n > 0);
ffffffffc020189e:	cd59                	beqz	a0,ffffffffc020193c <best_fit_alloc_pages+0x9e>
    if (n > nr_free) {
ffffffffc02018a0:	00097597          	auipc	a1,0x97
ffffffffc02018a4:	24858593          	addi	a1,a1,584 # ffffffffc0298ae8 <default_free_area>
ffffffffc02018a8:	0105a883          	lw	a7,16(a1)
ffffffffc02018ac:	86aa                	mv	a3,a0
ffffffffc02018ae:	02089793          	slli	a5,a7,0x20
ffffffffc02018b2:	9381                	srli	a5,a5,0x20
ffffffffc02018b4:	08a7e263          	bltu	a5,a0,ffffffffc0201938 <best_fit_alloc_pages+0x9a>
ffffffffc02018b8:	659c                	ld	a5,8(a1)
    struct Page *page = NULL;
ffffffffc02018ba:	4501                	li	a0,0
    while ((le = list_next(le)) != &free_list) {
ffffffffc02018bc:	06b78d63          	beq	a5,a1,ffffffffc0201936 <best_fit_alloc_pages+0x98>
        if (p->property >= n) {
ffffffffc02018c0:	ff87a703          	lw	a4,-8(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc02018c4:	fe878813          	addi	a6,a5,-24
        if (p->property >= n) {
ffffffffc02018c8:	02071613          	slli	a2,a4,0x20
ffffffffc02018cc:	9201                	srli	a2,a2,0x20
ffffffffc02018ce:	00d66763          	bltu	a2,a3,ffffffffc02018dc <best_fit_alloc_pages+0x3e>
            if (page == NULL || p->property < page->property) {
ffffffffc02018d2:	c501                	beqz	a0,ffffffffc02018da <best_fit_alloc_pages+0x3c>
ffffffffc02018d4:	4910                	lw	a2,16(a0)
ffffffffc02018d6:	00c77363          	bgeu	a4,a2,ffffffffc02018dc <best_fit_alloc_pages+0x3e>
                page = p;
ffffffffc02018da:	8542                	mv	a0,a6
ffffffffc02018dc:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc02018de:	feb791e3          	bne	a5,a1,ffffffffc02018c0 <best_fit_alloc_pages+0x22>
    if (page != NULL) {
ffffffffc02018e2:	c931                	beqz	a0,ffffffffc0201936 <best_fit_alloc_pages+0x98>
    __list_del(listelm->prev, listelm->next);
ffffffffc02018e4:	7110                	ld	a2,32(a0)
    return listelm->prev;
ffffffffc02018e6:	6d1c                	ld	a5,24(a0)
        if (page->property > n) {
ffffffffc02018e8:	4918                	lw	a4,16(a0)
            p->property = page->property - n;
ffffffffc02018ea:	0006881b          	sext.w	a6,a3
    prev->next = next;
ffffffffc02018ee:	e790                	sd	a2,8(a5)
    next->prev = prev;
ffffffffc02018f0:	e21c                	sd	a5,0(a2)
        if (page->property > n) {
ffffffffc02018f2:	02071613          	slli	a2,a4,0x20
ffffffffc02018f6:	9201                	srli	a2,a2,0x20
ffffffffc02018f8:	02c6f563          	bgeu	a3,a2,ffffffffc0201922 <best_fit_alloc_pages+0x84>
            struct Page *p = page + n;
ffffffffc02018fc:	069a                	slli	a3,a3,0x6
ffffffffc02018fe:	96aa                	add	a3,a3,a0
            p->property = page->property - n;
ffffffffc0201900:	4107073b          	subw	a4,a4,a6
ffffffffc0201904:	ca98                	sw	a4,16(a3)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201906:	00868613          	addi	a2,a3,8
ffffffffc020190a:	4709                	li	a4,2
ffffffffc020190c:	40e6302f          	amoor.d	zero,a4,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc0201910:	6798                	ld	a4,8(a5)
            list_add(prev, &(p->page_link));
ffffffffc0201912:	01868613          	addi	a2,a3,24
        nr_free -= n;
ffffffffc0201916:	0105a883          	lw	a7,16(a1)
    prev->next = next->prev = elm;
ffffffffc020191a:	e310                	sd	a2,0(a4)
ffffffffc020191c:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc020191e:	f298                	sd	a4,32(a3)
    elm->prev = prev;
ffffffffc0201920:	ee9c                	sd	a5,24(a3)
ffffffffc0201922:	410888bb          	subw	a7,a7,a6
ffffffffc0201926:	0115a823          	sw	a7,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc020192a:	57f5                	li	a5,-3
ffffffffc020192c:	00850713          	addi	a4,a0,8
ffffffffc0201930:	60f7302f          	amoand.d	zero,a5,(a4)
}
ffffffffc0201934:	8082                	ret
}
ffffffffc0201936:	8082                	ret
        return NULL;
ffffffffc0201938:	4501                	li	a0,0
ffffffffc020193a:	8082                	ret
best_fit_alloc_pages(size_t n) {
ffffffffc020193c:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc020193e:	00005697          	auipc	a3,0x5
ffffffffc0201942:	a3a68693          	addi	a3,a3,-1478 # ffffffffc0206378 <commands+0xaf0>
ffffffffc0201946:	00004617          	auipc	a2,0x4
ffffffffc020194a:	6da60613          	addi	a2,a2,1754 # ffffffffc0206020 <commands+0x798>
ffffffffc020194e:	03600593          	li	a1,54
ffffffffc0201952:	00004517          	auipc	a0,0x4
ffffffffc0201956:	6e650513          	addi	a0,a0,1766 # ffffffffc0206038 <commands+0x7b0>
best_fit_alloc_pages(size_t n) {
ffffffffc020195a:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc020195c:	af3fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201960 <best_fit_init_memmap>:
best_fit_init_memmap(struct Page *base, size_t n) {
ffffffffc0201960:	1141                	addi	sp,sp,-16
ffffffffc0201962:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201964:	c5d1                	beqz	a1,ffffffffc02019f0 <best_fit_init_memmap+0x90>
    for (; p != base + n; p++) {
ffffffffc0201966:	00659693          	slli	a3,a1,0x6
ffffffffc020196a:	96aa                	add	a3,a3,a0
ffffffffc020196c:	87aa                	mv	a5,a0
ffffffffc020196e:	00d50f63          	beq	a0,a3,ffffffffc020198c <best_fit_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201972:	6798                	ld	a4,8(a5)
ffffffffc0201974:	8b05                	andi	a4,a4,1
        assert(PageReserved(p));
ffffffffc0201976:	cf29                	beqz	a4,ffffffffc02019d0 <best_fit_init_memmap+0x70>
        p->flags = p->property = 0;
ffffffffc0201978:	0007a823          	sw	zero,16(a5)
ffffffffc020197c:	0007b423          	sd	zero,8(a5)
ffffffffc0201980:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p++) {
ffffffffc0201984:	04078793          	addi	a5,a5,64
ffffffffc0201988:	fed795e3          	bne	a5,a3,ffffffffc0201972 <best_fit_init_memmap+0x12>
    base->property = n;
ffffffffc020198c:	2581                	sext.w	a1,a1
ffffffffc020198e:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201990:	4789                	li	a5,2
ffffffffc0201992:	00850713          	addi	a4,a0,8
ffffffffc0201996:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc020199a:	00097717          	auipc	a4,0x97
ffffffffc020199e:	14e70713          	addi	a4,a4,334 # ffffffffc0298ae8 <default_free_area>
ffffffffc02019a2:	4b10                	lw	a2,16(a4)
    list_entry_t *le = &free_list;
ffffffffc02019a4:	86ba                	mv	a3,a4
ffffffffc02019a6:	87ba                	mv	a5,a4
    nr_free += n;
ffffffffc02019a8:	9db1                	addw	a1,a1,a2
ffffffffc02019aa:	cb0c                	sw	a1,16(a4)
    while ((le = list_next(le)) != &free_list) {
ffffffffc02019ac:	a029                	j	ffffffffc02019b6 <best_fit_init_memmap+0x56>
        struct Page *page = le2page(le, page_link);
ffffffffc02019ae:	fe878713          	addi	a4,a5,-24
        if (base < page) {
ffffffffc02019b2:	00e56563          	bltu	a0,a4,ffffffffc02019bc <best_fit_init_memmap+0x5c>
    return listelm->next;
ffffffffc02019b6:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc02019b8:	fed79be3          	bne	a5,a3,ffffffffc02019ae <best_fit_init_memmap+0x4e>
    __list_add(elm, listelm->prev, listelm);
ffffffffc02019bc:	6398                	ld	a4,0(a5)
    list_add_before(&free_list, &(base->page_link));
ffffffffc02019be:	01850693          	addi	a3,a0,24
    prev->next = next->prev = elm;
ffffffffc02019c2:	e394                	sd	a3,0(a5)
}
ffffffffc02019c4:	60a2                	ld	ra,8(sp)
ffffffffc02019c6:	e714                	sd	a3,8(a4)
    elm->next = next;
ffffffffc02019c8:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02019ca:	ed18                	sd	a4,24(a0)
ffffffffc02019cc:	0141                	addi	sp,sp,16
ffffffffc02019ce:	8082                	ret
        assert(PageReserved(p));
ffffffffc02019d0:	00005697          	auipc	a3,0x5
ffffffffc02019d4:	9d868693          	addi	a3,a3,-1576 # ffffffffc02063a8 <commands+0xb20>
ffffffffc02019d8:	00004617          	auipc	a2,0x4
ffffffffc02019dc:	64860613          	addi	a2,a2,1608 # ffffffffc0206020 <commands+0x798>
ffffffffc02019e0:	02a00593          	li	a1,42
ffffffffc02019e4:	00004517          	auipc	a0,0x4
ffffffffc02019e8:	65450513          	addi	a0,a0,1620 # ffffffffc0206038 <commands+0x7b0>
ffffffffc02019ec:	a63fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc02019f0:	00005697          	auipc	a3,0x5
ffffffffc02019f4:	98868693          	addi	a3,a3,-1656 # ffffffffc0206378 <commands+0xaf0>
ffffffffc02019f8:	00004617          	auipc	a2,0x4
ffffffffc02019fc:	62860613          	addi	a2,a2,1576 # ffffffffc0206020 <commands+0x798>
ffffffffc0201a00:	02700593          	li	a1,39
ffffffffc0201a04:	00004517          	auipc	a0,0x4
ffffffffc0201a08:	63450513          	addi	a0,a0,1588 # ffffffffc0206038 <commands+0x7b0>
ffffffffc0201a0c:	a43fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201a10 <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc0201a10:	c94d                	beqz	a0,ffffffffc0201ac2 <slob_free+0xb2>
{
ffffffffc0201a12:	1141                	addi	sp,sp,-16
ffffffffc0201a14:	e022                	sd	s0,0(sp)
ffffffffc0201a16:	e406                	sd	ra,8(sp)
ffffffffc0201a18:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc0201a1a:	e9c1                	bnez	a1,ffffffffc0201aaa <slob_free+0x9a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a1c:	100027f3          	csrr	a5,sstatus
ffffffffc0201a20:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201a22:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a24:	ebd9                	bnez	a5,ffffffffc0201aba <slob_free+0xaa>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201a26:	00097617          	auipc	a2,0x97
ffffffffc0201a2a:	cb260613          	addi	a2,a2,-846 # ffffffffc02986d8 <slobfree>
ffffffffc0201a2e:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201a30:	873e                	mv	a4,a5
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201a32:	679c                	ld	a5,8(a5)
ffffffffc0201a34:	02877a63          	bgeu	a4,s0,ffffffffc0201a68 <slob_free+0x58>
ffffffffc0201a38:	00f46463          	bltu	s0,a5,ffffffffc0201a40 <slob_free+0x30>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201a3c:	fef76ae3          	bltu	a4,a5,ffffffffc0201a30 <slob_free+0x20>
			break;

	if (b + b->units == cur->next)
ffffffffc0201a40:	400c                	lw	a1,0(s0)
ffffffffc0201a42:	00459693          	slli	a3,a1,0x4
ffffffffc0201a46:	96a2                	add	a3,a3,s0
ffffffffc0201a48:	02d78a63          	beq	a5,a3,ffffffffc0201a7c <slob_free+0x6c>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc0201a4c:	4314                	lw	a3,0(a4)
		b->next = cur->next;
ffffffffc0201a4e:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0201a50:	00469793          	slli	a5,a3,0x4
ffffffffc0201a54:	97ba                	add	a5,a5,a4
ffffffffc0201a56:	02f40e63          	beq	s0,a5,ffffffffc0201a92 <slob_free+0x82>
	{
		cur->units += b->units;
		cur->next = b->next;
	}
	else
		cur->next = b;
ffffffffc0201a5a:	e700                	sd	s0,8(a4)

	slobfree = cur;
ffffffffc0201a5c:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc0201a5e:	e129                	bnez	a0,ffffffffc0201aa0 <slob_free+0x90>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc0201a60:	60a2                	ld	ra,8(sp)
ffffffffc0201a62:	6402                	ld	s0,0(sp)
ffffffffc0201a64:	0141                	addi	sp,sp,16
ffffffffc0201a66:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201a68:	fcf764e3          	bltu	a4,a5,ffffffffc0201a30 <slob_free+0x20>
ffffffffc0201a6c:	fcf472e3          	bgeu	s0,a5,ffffffffc0201a30 <slob_free+0x20>
	if (b + b->units == cur->next)
ffffffffc0201a70:	400c                	lw	a1,0(s0)
ffffffffc0201a72:	00459693          	slli	a3,a1,0x4
ffffffffc0201a76:	96a2                	add	a3,a3,s0
ffffffffc0201a78:	fcd79ae3          	bne	a5,a3,ffffffffc0201a4c <slob_free+0x3c>
		b->units += cur->next->units;
ffffffffc0201a7c:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc0201a7e:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc0201a80:	9db5                	addw	a1,a1,a3
ffffffffc0201a82:	c00c                	sw	a1,0(s0)
	if (cur + cur->units == b)
ffffffffc0201a84:	4314                	lw	a3,0(a4)
		b->next = cur->next->next;
ffffffffc0201a86:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0201a88:	00469793          	slli	a5,a3,0x4
ffffffffc0201a8c:	97ba                	add	a5,a5,a4
ffffffffc0201a8e:	fcf416e3          	bne	s0,a5,ffffffffc0201a5a <slob_free+0x4a>
		cur->units += b->units;
ffffffffc0201a92:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc0201a94:	640c                	ld	a1,8(s0)
	slobfree = cur;
ffffffffc0201a96:	e218                	sd	a4,0(a2)
		cur->units += b->units;
ffffffffc0201a98:	9ebd                	addw	a3,a3,a5
ffffffffc0201a9a:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc0201a9c:	e70c                	sd	a1,8(a4)
ffffffffc0201a9e:	d169                	beqz	a0,ffffffffc0201a60 <slob_free+0x50>
}
ffffffffc0201aa0:	6402                	ld	s0,0(sp)
ffffffffc0201aa2:	60a2                	ld	ra,8(sp)
ffffffffc0201aa4:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0201aa6:	ec9fe06f          	j	ffffffffc020096e <intr_enable>
		b->units = SLOB_UNITS(size);
ffffffffc0201aaa:	25bd                	addiw	a1,a1,15
ffffffffc0201aac:	8191                	srli	a1,a1,0x4
ffffffffc0201aae:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ab0:	100027f3          	csrr	a5,sstatus
ffffffffc0201ab4:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201ab6:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ab8:	d7bd                	beqz	a5,ffffffffc0201a26 <slob_free+0x16>
        intr_disable();
ffffffffc0201aba:	ebbfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0201abe:	4505                	li	a0,1
ffffffffc0201ac0:	b79d                	j	ffffffffc0201a26 <slob_free+0x16>
ffffffffc0201ac2:	8082                	ret

ffffffffc0201ac4 <__slob_get_free_pages.constprop.0>:
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201ac4:	1141                	addi	sp,sp,-16
ffffffffc0201ac6:	e022                	sd	s0,0(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201ac8:	4405                	li	s0,1
ffffffffc0201aca:	00a4143b          	sllw	s0,s0,a0
ffffffffc0201ace:	8522                	mv	a0,s0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201ad0:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201ad2:	38a000ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
	if (!page)
ffffffffc0201ad6:	c521                	beqz	a0,ffffffffc0201b1e <__slob_get_free_pages.constprop.0+0x5a>
	slob_pages += 1 << order;
ffffffffc0201ad8:	0009b717          	auipc	a4,0x9b
ffffffffc0201adc:	06870713          	addi	a4,a4,104 # ffffffffc029cb40 <slob_pages>
    return page - pages + nbase;
ffffffffc0201ae0:	0009b697          	auipc	a3,0x9b
ffffffffc0201ae4:	0806b683          	ld	a3,128(a3) # ffffffffc029cb60 <pages>
ffffffffc0201ae8:	631c                	ld	a5,0(a4)
ffffffffc0201aea:	40d506b3          	sub	a3,a0,a3
ffffffffc0201aee:	8699                	srai	a3,a3,0x6
ffffffffc0201af0:	00006517          	auipc	a0,0x6
ffffffffc0201af4:	b5853503          	ld	a0,-1192(a0) # ffffffffc0207648 <nbase>
ffffffffc0201af8:	96aa                	add	a3,a3,a0
ffffffffc0201afa:	943e                	add	s0,s0,a5
    return KADDR(page2pa(page));
ffffffffc0201afc:	00c69793          	slli	a5,a3,0xc
ffffffffc0201b00:	e300                	sd	s0,0(a4)
ffffffffc0201b02:	83b1                	srli	a5,a5,0xc
ffffffffc0201b04:	0009b717          	auipc	a4,0x9b
ffffffffc0201b08:	05473703          	ld	a4,84(a4) # ffffffffc029cb58 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201b0c:	00c69513          	slli	a0,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0201b10:	00e7fb63          	bgeu	a5,a4,ffffffffc0201b26 <__slob_get_free_pages.constprop.0+0x62>
ffffffffc0201b14:	0009b697          	auipc	a3,0x9b
ffffffffc0201b18:	05c6b683          	ld	a3,92(a3) # ffffffffc029cb70 <va_pa_offset>
ffffffffc0201b1c:	9536                	add	a0,a0,a3
}
ffffffffc0201b1e:	60a2                	ld	ra,8(sp)
ffffffffc0201b20:	6402                	ld	s0,0(sp)
ffffffffc0201b22:	0141                	addi	sp,sp,16
ffffffffc0201b24:	8082                	ret
ffffffffc0201b26:	86aa                	mv	a3,a0
ffffffffc0201b28:	00005617          	auipc	a2,0x5
ffffffffc0201b2c:	8e060613          	addi	a2,a2,-1824 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0201b30:	07600593          	li	a1,118
ffffffffc0201b34:	00005517          	auipc	a0,0x5
ffffffffc0201b38:	8fc50513          	addi	a0,a0,-1796 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0201b3c:	913fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201b40 <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201b40:	1101                	addi	sp,sp,-32
ffffffffc0201b42:	ec06                	sd	ra,24(sp)
ffffffffc0201b44:	e822                	sd	s0,16(sp)
ffffffffc0201b46:	e426                	sd	s1,8(sp)
ffffffffc0201b48:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201b4a:	01050713          	addi	a4,a0,16
ffffffffc0201b4e:	6785                	lui	a5,0x1
ffffffffc0201b50:	0cf77363          	bgeu	a4,a5,ffffffffc0201c16 <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201b54:	00f50493          	addi	s1,a0,15
ffffffffc0201b58:	8091                	srli	s1,s1,0x4
ffffffffc0201b5a:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201b5c:	10002673          	csrr	a2,sstatus
ffffffffc0201b60:	8a09                	andi	a2,a2,2
ffffffffc0201b62:	e25d                	bnez	a2,ffffffffc0201c08 <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201b64:	00097917          	auipc	s2,0x97
ffffffffc0201b68:	b7490913          	addi	s2,s2,-1164 # ffffffffc02986d8 <slobfree>
ffffffffc0201b6c:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201b70:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201b72:	4398                	lw	a4,0(a5)
ffffffffc0201b74:	08975e63          	bge	a4,s1,ffffffffc0201c10 <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201b78:	00f68b63          	beq	a3,a5,ffffffffc0201b8e <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201b7c:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201b7e:	4018                	lw	a4,0(s0)
ffffffffc0201b80:	02975a63          	bge	a4,s1,ffffffffc0201bb4 <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0201b84:	00093683          	ld	a3,0(s2)
ffffffffc0201b88:	87a2                	mv	a5,s0
ffffffffc0201b8a:	fef699e3          	bne	a3,a5,ffffffffc0201b7c <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc0201b8e:	ee31                	bnez	a2,ffffffffc0201bea <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc0201b90:	4501                	li	a0,0
ffffffffc0201b92:	f33ff0ef          	jal	ra,ffffffffc0201ac4 <__slob_get_free_pages.constprop.0>
ffffffffc0201b96:	842a                	mv	s0,a0
			if (!cur)
ffffffffc0201b98:	cd05                	beqz	a0,ffffffffc0201bd0 <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc0201b9a:	6585                	lui	a1,0x1
ffffffffc0201b9c:	e75ff0ef          	jal	ra,ffffffffc0201a10 <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ba0:	10002673          	csrr	a2,sstatus
ffffffffc0201ba4:	8a09                	andi	a2,a2,2
ffffffffc0201ba6:	ee05                	bnez	a2,ffffffffc0201bde <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc0201ba8:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201bac:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201bae:	4018                	lw	a4,0(s0)
ffffffffc0201bb0:	fc974ae3          	blt	a4,s1,ffffffffc0201b84 <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc0201bb4:	04e48763          	beq	s1,a4,ffffffffc0201c02 <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc0201bb8:	00449693          	slli	a3,s1,0x4
ffffffffc0201bbc:	96a2                	add	a3,a3,s0
ffffffffc0201bbe:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc0201bc0:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc0201bc2:	9f05                	subw	a4,a4,s1
ffffffffc0201bc4:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc0201bc6:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc0201bc8:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc0201bca:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc0201bce:	e20d                	bnez	a2,ffffffffc0201bf0 <slob_alloc.constprop.0+0xb0>
}
ffffffffc0201bd0:	60e2                	ld	ra,24(sp)
ffffffffc0201bd2:	8522                	mv	a0,s0
ffffffffc0201bd4:	6442                	ld	s0,16(sp)
ffffffffc0201bd6:	64a2                	ld	s1,8(sp)
ffffffffc0201bd8:	6902                	ld	s2,0(sp)
ffffffffc0201bda:	6105                	addi	sp,sp,32
ffffffffc0201bdc:	8082                	ret
        intr_disable();
ffffffffc0201bde:	d97fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
			cur = slobfree;
ffffffffc0201be2:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201be6:	4605                	li	a2,1
ffffffffc0201be8:	b7d1                	j	ffffffffc0201bac <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201bea:	d85fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201bee:	b74d                	j	ffffffffc0201b90 <slob_alloc.constprop.0+0x50>
ffffffffc0201bf0:	d7ffe0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc0201bf4:	60e2                	ld	ra,24(sp)
ffffffffc0201bf6:	8522                	mv	a0,s0
ffffffffc0201bf8:	6442                	ld	s0,16(sp)
ffffffffc0201bfa:	64a2                	ld	s1,8(sp)
ffffffffc0201bfc:	6902                	ld	s2,0(sp)
ffffffffc0201bfe:	6105                	addi	sp,sp,32
ffffffffc0201c00:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201c02:	6418                	ld	a4,8(s0)
ffffffffc0201c04:	e798                	sd	a4,8(a5)
ffffffffc0201c06:	b7d1                	j	ffffffffc0201bca <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201c08:	d6dfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0201c0c:	4605                	li	a2,1
ffffffffc0201c0e:	bf99                	j	ffffffffc0201b64 <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0201c10:	843e                	mv	s0,a5
ffffffffc0201c12:	87b6                	mv	a5,a3
ffffffffc0201c14:	b745                	j	ffffffffc0201bb4 <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201c16:	00005697          	auipc	a3,0x5
ffffffffc0201c1a:	82a68693          	addi	a3,a3,-2006 # ffffffffc0206440 <default_pmm_manager+0x70>
ffffffffc0201c1e:	00004617          	auipc	a2,0x4
ffffffffc0201c22:	40260613          	addi	a2,a2,1026 # ffffffffc0206020 <commands+0x798>
ffffffffc0201c26:	06e00593          	li	a1,110
ffffffffc0201c2a:	00005517          	auipc	a0,0x5
ffffffffc0201c2e:	83650513          	addi	a0,a0,-1994 # ffffffffc0206460 <default_pmm_manager+0x90>
ffffffffc0201c32:	81dfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201c36 <kalloc_pages>:
}
ffffffffc0201c36:	0009b517          	auipc	a0,0x9b
ffffffffc0201c3a:	f0a53503          	ld	a0,-246(a0) # ffffffffc029cb40 <slob_pages>
ffffffffc0201c3e:	8082                	ret

ffffffffc0201c40 <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201c40:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201c42:	00005517          	auipc	a0,0x5
ffffffffc0201c46:	83650513          	addi	a0,a0,-1994 # ffffffffc0206478 <default_pmm_manager+0xa8>
{
ffffffffc0201c4a:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201c4c:	d48fe0ef          	jal	ra,ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201c50:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201c52:	00005517          	auipc	a0,0x5
ffffffffc0201c56:	83e50513          	addi	a0,a0,-1986 # ffffffffc0206490 <default_pmm_manager+0xc0>
}
ffffffffc0201c5a:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201c5c:	d38fe06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0201c60 <kallocated>:

size_t
kallocated(void)
{
	return slob_allocated();
}
ffffffffc0201c60:	4501                	li	a0,0
ffffffffc0201c62:	8082                	ret

ffffffffc0201c64 <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201c64:	1101                	addi	sp,sp,-32
ffffffffc0201c66:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201c68:	6905                	lui	s2,0x1
{
ffffffffc0201c6a:	e822                	sd	s0,16(sp)
ffffffffc0201c6c:	ec06                	sd	ra,24(sp)
ffffffffc0201c6e:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201c70:	fef90793          	addi	a5,s2,-17 # fef <_binary_obj___user_softint_out_size-0x80a9>
{
ffffffffc0201c74:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201c76:	04a7f963          	bgeu	a5,a0,ffffffffc0201cc8 <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201c7a:	4561                	li	a0,24
ffffffffc0201c7c:	ec5ff0ef          	jal	ra,ffffffffc0201b40 <slob_alloc.constprop.0>
ffffffffc0201c80:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201c82:	c929                	beqz	a0,ffffffffc0201cd4 <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0201c84:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc0201c88:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201c8a:	00f95763          	bge	s2,a5,ffffffffc0201c98 <kmalloc+0x34>
ffffffffc0201c8e:	6705                	lui	a4,0x1
ffffffffc0201c90:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201c92:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201c94:	fef74ee3          	blt	a4,a5,ffffffffc0201c90 <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201c98:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201c9a:	e2bff0ef          	jal	ra,ffffffffc0201ac4 <__slob_get_free_pages.constprop.0>
ffffffffc0201c9e:	e488                	sd	a0,8(s1)
ffffffffc0201ca0:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc0201ca2:	c525                	beqz	a0,ffffffffc0201d0a <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ca4:	100027f3          	csrr	a5,sstatus
ffffffffc0201ca8:	8b89                	andi	a5,a5,2
ffffffffc0201caa:	ef8d                	bnez	a5,ffffffffc0201ce4 <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201cac:	0009b797          	auipc	a5,0x9b
ffffffffc0201cb0:	e8c78793          	addi	a5,a5,-372 # ffffffffc029cb38 <bigblocks>
ffffffffc0201cb4:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201cb6:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201cb8:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc0201cba:	60e2                	ld	ra,24(sp)
ffffffffc0201cbc:	8522                	mv	a0,s0
ffffffffc0201cbe:	6442                	ld	s0,16(sp)
ffffffffc0201cc0:	64a2                	ld	s1,8(sp)
ffffffffc0201cc2:	6902                	ld	s2,0(sp)
ffffffffc0201cc4:	6105                	addi	sp,sp,32
ffffffffc0201cc6:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201cc8:	0541                	addi	a0,a0,16
ffffffffc0201cca:	e77ff0ef          	jal	ra,ffffffffc0201b40 <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc0201cce:	01050413          	addi	s0,a0,16
ffffffffc0201cd2:	f565                	bnez	a0,ffffffffc0201cba <kmalloc+0x56>
ffffffffc0201cd4:	4401                	li	s0,0
}
ffffffffc0201cd6:	60e2                	ld	ra,24(sp)
ffffffffc0201cd8:	8522                	mv	a0,s0
ffffffffc0201cda:	6442                	ld	s0,16(sp)
ffffffffc0201cdc:	64a2                	ld	s1,8(sp)
ffffffffc0201cde:	6902                	ld	s2,0(sp)
ffffffffc0201ce0:	6105                	addi	sp,sp,32
ffffffffc0201ce2:	8082                	ret
        intr_disable();
ffffffffc0201ce4:	c91fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		bb->next = bigblocks;
ffffffffc0201ce8:	0009b797          	auipc	a5,0x9b
ffffffffc0201cec:	e5078793          	addi	a5,a5,-432 # ffffffffc029cb38 <bigblocks>
ffffffffc0201cf0:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201cf2:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201cf4:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201cf6:	c79fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
		return bb->pages;
ffffffffc0201cfa:	6480                	ld	s0,8(s1)
}
ffffffffc0201cfc:	60e2                	ld	ra,24(sp)
ffffffffc0201cfe:	64a2                	ld	s1,8(sp)
ffffffffc0201d00:	8522                	mv	a0,s0
ffffffffc0201d02:	6442                	ld	s0,16(sp)
ffffffffc0201d04:	6902                	ld	s2,0(sp)
ffffffffc0201d06:	6105                	addi	sp,sp,32
ffffffffc0201d08:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201d0a:	45e1                	li	a1,24
ffffffffc0201d0c:	8526                	mv	a0,s1
ffffffffc0201d0e:	d03ff0ef          	jal	ra,ffffffffc0201a10 <slob_free>
	return __kmalloc(size, 0);
ffffffffc0201d12:	b765                	j	ffffffffc0201cba <kmalloc+0x56>

ffffffffc0201d14 <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201d14:	cd71                	beqz	a0,ffffffffc0201df0 <kfree+0xdc>
{
ffffffffc0201d16:	1101                	addi	sp,sp,-32
ffffffffc0201d18:	e822                	sd	s0,16(sp)
ffffffffc0201d1a:	ec06                	sd	ra,24(sp)
ffffffffc0201d1c:	e426                	sd	s1,8(sp)
ffffffffc0201d1e:	e04a                	sd	s2,0(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201d20:	03451793          	slli	a5,a0,0x34
ffffffffc0201d24:	842a                	mv	s0,a0
ffffffffc0201d26:	efd1                	bnez	a5,ffffffffc0201dc2 <kfree+0xae>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d28:	100027f3          	csrr	a5,sstatus
ffffffffc0201d2c:	8b89                	andi	a5,a5,2
ffffffffc0201d2e:	e3dd                	bnez	a5,ffffffffc0201dd4 <kfree+0xc0>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201d30:	0009b797          	auipc	a5,0x9b
ffffffffc0201d34:	e087b783          	ld	a5,-504(a5) # ffffffffc029cb38 <bigblocks>
    return 0;
ffffffffc0201d38:	4601                	li	a2,0
ffffffffc0201d3a:	c7c1                	beqz	a5,ffffffffc0201dc2 <kfree+0xae>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201d3c:	0009b697          	auipc	a3,0x9b
ffffffffc0201d40:	dfc68693          	addi	a3,a3,-516 # ffffffffc029cb38 <bigblocks>
ffffffffc0201d44:	a021                	j	ffffffffc0201d4c <kfree+0x38>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201d46:	01048693          	addi	a3,s1,16
ffffffffc0201d4a:	cbbd                	beqz	a5,ffffffffc0201dc0 <kfree+0xac>
		{
			if (bb->pages == block)
ffffffffc0201d4c:	6798                	ld	a4,8(a5)
ffffffffc0201d4e:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201d50:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201d52:	fe871ae3          	bne	a4,s0,ffffffffc0201d46 <kfree+0x32>
				*last = bb->next;
ffffffffc0201d56:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0201d58:	ea49                	bnez	a2,ffffffffc0201dea <kfree+0xd6>
    return pa2page(PADDR(kva));
ffffffffc0201d5a:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc0201d5e:	4098                	lw	a4,0(s1)
ffffffffc0201d60:	0af46563          	bltu	s0,a5,ffffffffc0201e0a <kfree+0xf6>
ffffffffc0201d64:	0009b697          	auipc	a3,0x9b
ffffffffc0201d68:	e0c6b683          	ld	a3,-500(a3) # ffffffffc029cb70 <va_pa_offset>
ffffffffc0201d6c:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0201d6e:	8031                	srli	s0,s0,0xc
ffffffffc0201d70:	0009b797          	auipc	a5,0x9b
ffffffffc0201d74:	de87b783          	ld	a5,-536(a5) # ffffffffc029cb58 <npage>
ffffffffc0201d78:	06f47d63          	bgeu	s0,a5,ffffffffc0201df2 <kfree+0xde>
    return &pages[PPN(pa) - nbase];
ffffffffc0201d7c:	00006517          	auipc	a0,0x6
ffffffffc0201d80:	8cc53503          	ld	a0,-1844(a0) # ffffffffc0207648 <nbase>
ffffffffc0201d84:	8c09                	sub	s0,s0,a0
        free_pages(kva2page((void *)kva), 1 << order);
ffffffffc0201d86:	4905                	li	s2,1
ffffffffc0201d88:	00e9193b          	sllw	s2,s2,a4
ffffffffc0201d8c:	041a                	slli	s0,s0,0x6
ffffffffc0201d8e:	0009b517          	auipc	a0,0x9b
ffffffffc0201d92:	dd253503          	ld	a0,-558(a0) # ffffffffc029cb60 <pages>
ffffffffc0201d96:	85ca                	mv	a1,s2
ffffffffc0201d98:	9522                	add	a0,a0,s0
ffffffffc0201d9a:	100000ef          	jal	ra,ffffffffc0201e9a <free_pages>
        slob_pages -= 1 << order;
ffffffffc0201d9e:	0009b717          	auipc	a4,0x9b
ffffffffc0201da2:	da270713          	addi	a4,a4,-606 # ffffffffc029cb40 <slob_pages>
ffffffffc0201da6:	631c                	ld	a5,0(a4)
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201da8:	6442                	ld	s0,16(sp)
ffffffffc0201daa:	60e2                	ld	ra,24(sp)
        slob_pages -= 1 << order;
ffffffffc0201dac:	41278933          	sub	s2,a5,s2
ffffffffc0201db0:	01273023          	sd	s2,0(a4)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201db4:	8526                	mv	a0,s1
}
ffffffffc0201db6:	6902                	ld	s2,0(sp)
ffffffffc0201db8:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201dba:	45e1                	li	a1,24
}
ffffffffc0201dbc:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201dbe:	b989                	j	ffffffffc0201a10 <slob_free>
ffffffffc0201dc0:	e215                	bnez	a2,ffffffffc0201de4 <kfree+0xd0>
ffffffffc0201dc2:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201dc6:	6442                	ld	s0,16(sp)
ffffffffc0201dc8:	60e2                	ld	ra,24(sp)
ffffffffc0201dca:	64a2                	ld	s1,8(sp)
ffffffffc0201dcc:	6902                	ld	s2,0(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201dce:	4581                	li	a1,0
}
ffffffffc0201dd0:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201dd2:	b93d                	j	ffffffffc0201a10 <slob_free>
        intr_disable();
ffffffffc0201dd4:	ba1fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201dd8:	0009b797          	auipc	a5,0x9b
ffffffffc0201ddc:	d607b783          	ld	a5,-672(a5) # ffffffffc029cb38 <bigblocks>
        return 1;
ffffffffc0201de0:	4605                	li	a2,1
ffffffffc0201de2:	ffa9                	bnez	a5,ffffffffc0201d3c <kfree+0x28>
        intr_enable();
ffffffffc0201de4:	b8bfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201de8:	bfe9                	j	ffffffffc0201dc2 <kfree+0xae>
ffffffffc0201dea:	b85fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201dee:	b7b5                	j	ffffffffc0201d5a <kfree+0x46>
ffffffffc0201df0:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201df2:	00004617          	auipc	a2,0x4
ffffffffc0201df6:	6e660613          	addi	a2,a2,1766 # ffffffffc02064d8 <default_pmm_manager+0x108>
ffffffffc0201dfa:	06e00593          	li	a1,110
ffffffffc0201dfe:	00004517          	auipc	a0,0x4
ffffffffc0201e02:	63250513          	addi	a0,a0,1586 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0201e06:	e48fe0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201e0a:	86a2                	mv	a3,s0
ffffffffc0201e0c:	00004617          	auipc	a2,0x4
ffffffffc0201e10:	6a460613          	addi	a2,a2,1700 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0201e14:	07c00593          	li	a1,124
ffffffffc0201e18:	00004517          	auipc	a0,0x4
ffffffffc0201e1c:	61850513          	addi	a0,a0,1560 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0201e20:	e2efe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201e24 <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201e24:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201e26:	00004617          	auipc	a2,0x4
ffffffffc0201e2a:	6b260613          	addi	a2,a2,1714 # ffffffffc02064d8 <default_pmm_manager+0x108>
ffffffffc0201e2e:	06e00593          	li	a1,110
ffffffffc0201e32:	00004517          	auipc	a0,0x4
ffffffffc0201e36:	5fe50513          	addi	a0,a0,1534 # ffffffffc0206430 <default_pmm_manager+0x60>
pa2page(uintptr_t pa)
ffffffffc0201e3a:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201e3c:	e12fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201e40 <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc0201e40:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc0201e42:	00004617          	auipc	a2,0x4
ffffffffc0201e46:	6b660613          	addi	a2,a2,1718 # ffffffffc02064f8 <default_pmm_manager+0x128>
ffffffffc0201e4a:	08400593          	li	a1,132
ffffffffc0201e4e:	00004517          	auipc	a0,0x4
ffffffffc0201e52:	5e250513          	addi	a0,a0,1506 # ffffffffc0206430 <default_pmm_manager+0x60>
pte2page(pte_t pte)
ffffffffc0201e56:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0201e58:	df6fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201e5c <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e5c:	100027f3          	csrr	a5,sstatus
ffffffffc0201e60:	8b89                	andi	a5,a5,2
ffffffffc0201e62:	e799                	bnez	a5,ffffffffc0201e70 <alloc_pages+0x14>
{
    struct Page *page = NULL;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        page = pmm_manager->alloc_pages(n);
ffffffffc0201e64:	0009b797          	auipc	a5,0x9b
ffffffffc0201e68:	d047b783          	ld	a5,-764(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0201e6c:	6f9c                	ld	a5,24(a5)
ffffffffc0201e6e:	8782                	jr	a5
{
ffffffffc0201e70:	1141                	addi	sp,sp,-16
ffffffffc0201e72:	e406                	sd	ra,8(sp)
ffffffffc0201e74:	e022                	sd	s0,0(sp)
ffffffffc0201e76:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201e78:	afdfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201e7c:	0009b797          	auipc	a5,0x9b
ffffffffc0201e80:	cec7b783          	ld	a5,-788(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0201e84:	6f9c                	ld	a5,24(a5)
ffffffffc0201e86:	8522                	mv	a0,s0
ffffffffc0201e88:	9782                	jalr	a5
ffffffffc0201e8a:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201e8c:	ae3fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return page;
}
ffffffffc0201e90:	60a2                	ld	ra,8(sp)
ffffffffc0201e92:	8522                	mv	a0,s0
ffffffffc0201e94:	6402                	ld	s0,0(sp)
ffffffffc0201e96:	0141                	addi	sp,sp,16
ffffffffc0201e98:	8082                	ret

ffffffffc0201e9a <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e9a:	100027f3          	csrr	a5,sstatus
ffffffffc0201e9e:	8b89                	andi	a5,a5,2
ffffffffc0201ea0:	e799                	bnez	a5,ffffffffc0201eae <free_pages+0x14>
void free_pages(struct Page *base, size_t n)
{
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        pmm_manager->free_pages(base, n);
ffffffffc0201ea2:	0009b797          	auipc	a5,0x9b
ffffffffc0201ea6:	cc67b783          	ld	a5,-826(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0201eaa:	739c                	ld	a5,32(a5)
ffffffffc0201eac:	8782                	jr	a5
{
ffffffffc0201eae:	1101                	addi	sp,sp,-32
ffffffffc0201eb0:	ec06                	sd	ra,24(sp)
ffffffffc0201eb2:	e822                	sd	s0,16(sp)
ffffffffc0201eb4:	e426                	sd	s1,8(sp)
ffffffffc0201eb6:	842a                	mv	s0,a0
ffffffffc0201eb8:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201eba:	abbfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201ebe:	0009b797          	auipc	a5,0x9b
ffffffffc0201ec2:	caa7b783          	ld	a5,-854(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0201ec6:	739c                	ld	a5,32(a5)
ffffffffc0201ec8:	85a6                	mv	a1,s1
ffffffffc0201eca:	8522                	mv	a0,s0
ffffffffc0201ecc:	9782                	jalr	a5
    }
    local_intr_restore(intr_flag);
}
ffffffffc0201ece:	6442                	ld	s0,16(sp)
ffffffffc0201ed0:	60e2                	ld	ra,24(sp)
ffffffffc0201ed2:	64a2                	ld	s1,8(sp)
ffffffffc0201ed4:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201ed6:	a99fe06f          	j	ffffffffc020096e <intr_enable>

ffffffffc0201eda <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201eda:	100027f3          	csrr	a5,sstatus
ffffffffc0201ede:	8b89                	andi	a5,a5,2
ffffffffc0201ee0:	e799                	bnez	a5,ffffffffc0201eee <nr_free_pages+0x14>
{
    size_t ret;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        ret = pmm_manager->nr_free_pages();
ffffffffc0201ee2:	0009b797          	auipc	a5,0x9b
ffffffffc0201ee6:	c867b783          	ld	a5,-890(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0201eea:	779c                	ld	a5,40(a5)
ffffffffc0201eec:	8782                	jr	a5
{
ffffffffc0201eee:	1141                	addi	sp,sp,-16
ffffffffc0201ef0:	e406                	sd	ra,8(sp)
ffffffffc0201ef2:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201ef4:	a81fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201ef8:	0009b797          	auipc	a5,0x9b
ffffffffc0201efc:	c707b783          	ld	a5,-912(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0201f00:	779c                	ld	a5,40(a5)
ffffffffc0201f02:	9782                	jalr	a5
ffffffffc0201f04:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201f06:	a69fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc0201f0a:	60a2                	ld	ra,8(sp)
ffffffffc0201f0c:	8522                	mv	a0,s0
ffffffffc0201f0e:	6402                	ld	s0,0(sp)
ffffffffc0201f10:	0141                	addi	sp,sp,16
ffffffffc0201f12:	8082                	ret

ffffffffc0201f14 <get_pte>:
//  la:     the linear address need to map
//  create: a logical value to decide if alloc a page for PT
// return vaule: the kernel virtual address of this pte
pte_t *get_pte(pde_t *pgdir, uintptr_t la, bool create)
{
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f14:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201f18:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201f1c:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f1e:	078e                	slli	a5,a5,0x3
{
ffffffffc0201f20:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f22:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201f26:	6094                	ld	a3,0(s1)
{
ffffffffc0201f28:	f04a                	sd	s2,32(sp)
ffffffffc0201f2a:	ec4e                	sd	s3,24(sp)
ffffffffc0201f2c:	e852                	sd	s4,16(sp)
ffffffffc0201f2e:	fc06                	sd	ra,56(sp)
ffffffffc0201f30:	f822                	sd	s0,48(sp)
ffffffffc0201f32:	e456                	sd	s5,8(sp)
ffffffffc0201f34:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201f36:	0016f793          	andi	a5,a3,1
{
ffffffffc0201f3a:	892e                	mv	s2,a1
ffffffffc0201f3c:	8a32                	mv	s4,a2
ffffffffc0201f3e:	0009b997          	auipc	s3,0x9b
ffffffffc0201f42:	c1a98993          	addi	s3,s3,-998 # ffffffffc029cb58 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0201f46:	efbd                	bnez	a5,ffffffffc0201fc4 <get_pte+0xb0>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f48:	14060c63          	beqz	a2,ffffffffc02020a0 <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201f4c:	100027f3          	csrr	a5,sstatus
ffffffffc0201f50:	8b89                	andi	a5,a5,2
ffffffffc0201f52:	14079963          	bnez	a5,ffffffffc02020a4 <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201f56:	0009b797          	auipc	a5,0x9b
ffffffffc0201f5a:	c127b783          	ld	a5,-1006(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0201f5e:	6f9c                	ld	a5,24(a5)
ffffffffc0201f60:	4505                	li	a0,1
ffffffffc0201f62:	9782                	jalr	a5
ffffffffc0201f64:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f66:	12040d63          	beqz	s0,ffffffffc02020a0 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201f6a:	0009bb17          	auipc	s6,0x9b
ffffffffc0201f6e:	bf6b0b13          	addi	s6,s6,-1034 # ffffffffc029cb60 <pages>
ffffffffc0201f72:	000b3503          	ld	a0,0(s6)
ffffffffc0201f76:	00080ab7          	lui	s5,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201f7a:	0009b997          	auipc	s3,0x9b
ffffffffc0201f7e:	bde98993          	addi	s3,s3,-1058 # ffffffffc029cb58 <npage>
ffffffffc0201f82:	40a40533          	sub	a0,s0,a0
ffffffffc0201f86:	8519                	srai	a0,a0,0x6
ffffffffc0201f88:	9556                	add	a0,a0,s5
ffffffffc0201f8a:	0009b703          	ld	a4,0(s3)
ffffffffc0201f8e:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201f92:	4685                	li	a3,1
ffffffffc0201f94:	c014                	sw	a3,0(s0)
ffffffffc0201f96:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201f98:	0532                	slli	a0,a0,0xc
ffffffffc0201f9a:	16e7f763          	bgeu	a5,a4,ffffffffc0202108 <get_pte+0x1f4>
ffffffffc0201f9e:	0009b797          	auipc	a5,0x9b
ffffffffc0201fa2:	bd27b783          	ld	a5,-1070(a5) # ffffffffc029cb70 <va_pa_offset>
ffffffffc0201fa6:	6605                	lui	a2,0x1
ffffffffc0201fa8:	4581                	li	a1,0
ffffffffc0201faa:	953e                	add	a0,a0,a5
ffffffffc0201fac:	64a030ef          	jal	ra,ffffffffc02055f6 <memset>
    return page - pages + nbase;
ffffffffc0201fb0:	000b3683          	ld	a3,0(s6)
ffffffffc0201fb4:	40d406b3          	sub	a3,s0,a3
ffffffffc0201fb8:	8699                	srai	a3,a3,0x6
ffffffffc0201fba:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201fbc:	06aa                	slli	a3,a3,0xa
ffffffffc0201fbe:	0016e693          	ori	a3,a3,1
        /* 非叶子页表项只置 V；U 位由 page_insert 按叶子权限向上传播 */
        *pdep1 = pte_create(page2ppn(page), PTE_V);
ffffffffc0201fc2:	e094                	sd	a3,0(s1)
    }

    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201fc4:	77fd                	lui	a5,0xfffff
ffffffffc0201fc6:	068a                	slli	a3,a3,0x2
ffffffffc0201fc8:	0009b703          	ld	a4,0(s3)
ffffffffc0201fcc:	8efd                	and	a3,a3,a5
ffffffffc0201fce:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201fd2:	10e7ff63          	bgeu	a5,a4,ffffffffc02020f0 <get_pte+0x1dc>
ffffffffc0201fd6:	0009ba97          	auipc	s5,0x9b
ffffffffc0201fda:	b9aa8a93          	addi	s5,s5,-1126 # ffffffffc029cb70 <va_pa_offset>
ffffffffc0201fde:	000ab403          	ld	s0,0(s5)
ffffffffc0201fe2:	01595793          	srli	a5,s2,0x15
ffffffffc0201fe6:	1ff7f793          	andi	a5,a5,511
ffffffffc0201fea:	96a2                	add	a3,a3,s0
ffffffffc0201fec:	00379413          	slli	s0,a5,0x3
ffffffffc0201ff0:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc0201ff2:	6014                	ld	a3,0(s0)
ffffffffc0201ff4:	0016f793          	andi	a5,a3,1
ffffffffc0201ff8:	ebad                	bnez	a5,ffffffffc020206a <get_pte+0x156>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201ffa:	0a0a0363          	beqz	s4,ffffffffc02020a0 <get_pte+0x18c>
ffffffffc0201ffe:	100027f3          	csrr	a5,sstatus
ffffffffc0202002:	8b89                	andi	a5,a5,2
ffffffffc0202004:	efcd                	bnez	a5,ffffffffc02020be <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202006:	0009b797          	auipc	a5,0x9b
ffffffffc020200a:	b627b783          	ld	a5,-1182(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc020200e:	6f9c                	ld	a5,24(a5)
ffffffffc0202010:	4505                	li	a0,1
ffffffffc0202012:	9782                	jalr	a5
ffffffffc0202014:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202016:	c4c9                	beqz	s1,ffffffffc02020a0 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0202018:	0009bb17          	auipc	s6,0x9b
ffffffffc020201c:	b48b0b13          	addi	s6,s6,-1208 # ffffffffc029cb60 <pages>
ffffffffc0202020:	000b3503          	ld	a0,0(s6)
ffffffffc0202024:	00080a37          	lui	s4,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202028:	0009b703          	ld	a4,0(s3)
ffffffffc020202c:	40a48533          	sub	a0,s1,a0
ffffffffc0202030:	8519                	srai	a0,a0,0x6
ffffffffc0202032:	9552                	add	a0,a0,s4
ffffffffc0202034:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0202038:	4685                	li	a3,1
ffffffffc020203a:	c094                	sw	a3,0(s1)
ffffffffc020203c:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc020203e:	0532                	slli	a0,a0,0xc
ffffffffc0202040:	0ee7f163          	bgeu	a5,a4,ffffffffc0202122 <get_pte+0x20e>
ffffffffc0202044:	000ab783          	ld	a5,0(s5)
ffffffffc0202048:	6605                	lui	a2,0x1
ffffffffc020204a:	4581                	li	a1,0
ffffffffc020204c:	953e                	add	a0,a0,a5
ffffffffc020204e:	5a8030ef          	jal	ra,ffffffffc02055f6 <memset>
    return page - pages + nbase;
ffffffffc0202052:	000b3683          	ld	a3,0(s6)
ffffffffc0202056:	40d486b3          	sub	a3,s1,a3
ffffffffc020205a:	8699                	srai	a3,a3,0x6
ffffffffc020205c:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc020205e:	06aa                	slli	a3,a3,0xa
ffffffffc0202060:	0016e693          	ori	a3,a3,1
        *pdep0 = pte_create(page2ppn(page), PTE_V);
ffffffffc0202064:	e014                	sd	a3,0(s0)
    }
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202066:	0009b703          	ld	a4,0(s3)
ffffffffc020206a:	068a                	slli	a3,a3,0x2
ffffffffc020206c:	757d                	lui	a0,0xfffff
ffffffffc020206e:	8ee9                	and	a3,a3,a0
ffffffffc0202070:	00c6d793          	srli	a5,a3,0xc
ffffffffc0202074:	06e7f263          	bgeu	a5,a4,ffffffffc02020d8 <get_pte+0x1c4>
ffffffffc0202078:	000ab503          	ld	a0,0(s5)
ffffffffc020207c:	00c95913          	srli	s2,s2,0xc
ffffffffc0202080:	1ff97913          	andi	s2,s2,511
ffffffffc0202084:	96aa                	add	a3,a3,a0
ffffffffc0202086:	00391513          	slli	a0,s2,0x3
ffffffffc020208a:	9536                	add	a0,a0,a3
}
ffffffffc020208c:	70e2                	ld	ra,56(sp)
ffffffffc020208e:	7442                	ld	s0,48(sp)
ffffffffc0202090:	74a2                	ld	s1,40(sp)
ffffffffc0202092:	7902                	ld	s2,32(sp)
ffffffffc0202094:	69e2                	ld	s3,24(sp)
ffffffffc0202096:	6a42                	ld	s4,16(sp)
ffffffffc0202098:	6aa2                	ld	s5,8(sp)
ffffffffc020209a:	6b02                	ld	s6,0(sp)
ffffffffc020209c:	6121                	addi	sp,sp,64
ffffffffc020209e:	8082                	ret
            return NULL;
ffffffffc02020a0:	4501                	li	a0,0
ffffffffc02020a2:	b7ed                	j	ffffffffc020208c <get_pte+0x178>
        intr_disable();
ffffffffc02020a4:	8d1fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02020a8:	0009b797          	auipc	a5,0x9b
ffffffffc02020ac:	ac07b783          	ld	a5,-1344(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc02020b0:	6f9c                	ld	a5,24(a5)
ffffffffc02020b2:	4505                	li	a0,1
ffffffffc02020b4:	9782                	jalr	a5
ffffffffc02020b6:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02020b8:	8b7fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02020bc:	b56d                	j	ffffffffc0201f66 <get_pte+0x52>
        intr_disable();
ffffffffc02020be:	8b7fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02020c2:	0009b797          	auipc	a5,0x9b
ffffffffc02020c6:	aa67b783          	ld	a5,-1370(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc02020ca:	6f9c                	ld	a5,24(a5)
ffffffffc02020cc:	4505                	li	a0,1
ffffffffc02020ce:	9782                	jalr	a5
ffffffffc02020d0:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc02020d2:	89dfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02020d6:	b781                	j	ffffffffc0202016 <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc02020d8:	00004617          	auipc	a2,0x4
ffffffffc02020dc:	33060613          	addi	a2,a2,816 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc02020e0:	10900593          	li	a1,265
ffffffffc02020e4:	00004517          	auipc	a0,0x4
ffffffffc02020e8:	43c50513          	addi	a0,a0,1084 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc02020ec:	b62fe0ef          	jal	ra,ffffffffc020044e <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc02020f0:	00004617          	auipc	a2,0x4
ffffffffc02020f4:	31860613          	addi	a2,a2,792 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc02020f8:	0fc00593          	li	a1,252
ffffffffc02020fc:	00004517          	auipc	a0,0x4
ffffffffc0202100:	42450513          	addi	a0,a0,1060 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202104:	b4afe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202108:	86aa                	mv	a3,a0
ffffffffc020210a:	00004617          	auipc	a2,0x4
ffffffffc020210e:	2fe60613          	addi	a2,a2,766 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0202112:	0f700593          	li	a1,247
ffffffffc0202116:	00004517          	auipc	a0,0x4
ffffffffc020211a:	40a50513          	addi	a0,a0,1034 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020211e:	b30fe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202122:	86aa                	mv	a3,a0
ffffffffc0202124:	00004617          	auipc	a2,0x4
ffffffffc0202128:	2e460613          	addi	a2,a2,740 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc020212c:	10600593          	li	a1,262
ffffffffc0202130:	00004517          	auipc	a0,0x4
ffffffffc0202134:	3f050513          	addi	a0,a0,1008 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202138:	b16fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020213c <get_page>:

// get_page - get related Page struct for linear address la using PDT pgdir
struct Page *get_page(pde_t *pgdir, uintptr_t la, pte_t **ptep_store)
{
ffffffffc020213c:	1141                	addi	sp,sp,-16
ffffffffc020213e:	e022                	sd	s0,0(sp)
ffffffffc0202140:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202142:	4601                	li	a2,0
{
ffffffffc0202144:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202146:	dcfff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
    if (ptep_store != NULL)
ffffffffc020214a:	c011                	beqz	s0,ffffffffc020214e <get_page+0x12>
    {
        *ptep_store = ptep;
ffffffffc020214c:	e008                	sd	a0,0(s0)
    }
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc020214e:	c511                	beqz	a0,ffffffffc020215a <get_page+0x1e>
ffffffffc0202150:	611c                	ld	a5,0(a0)
    {
        return pte2page(*ptep);
    }
    return NULL;
ffffffffc0202152:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0202154:	0017f713          	andi	a4,a5,1
ffffffffc0202158:	e709                	bnez	a4,ffffffffc0202162 <get_page+0x26>
}
ffffffffc020215a:	60a2                	ld	ra,8(sp)
ffffffffc020215c:	6402                	ld	s0,0(sp)
ffffffffc020215e:	0141                	addi	sp,sp,16
ffffffffc0202160:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202162:	078a                	slli	a5,a5,0x2
ffffffffc0202164:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202166:	0009b717          	auipc	a4,0x9b
ffffffffc020216a:	9f273703          	ld	a4,-1550(a4) # ffffffffc029cb58 <npage>
ffffffffc020216e:	00e7ff63          	bgeu	a5,a4,ffffffffc020218c <get_page+0x50>
ffffffffc0202172:	60a2                	ld	ra,8(sp)
ffffffffc0202174:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc0202176:	fff80537          	lui	a0,0xfff80
ffffffffc020217a:	97aa                	add	a5,a5,a0
ffffffffc020217c:	079a                	slli	a5,a5,0x6
ffffffffc020217e:	0009b517          	auipc	a0,0x9b
ffffffffc0202182:	9e253503          	ld	a0,-1566(a0) # ffffffffc029cb60 <pages>
ffffffffc0202186:	953e                	add	a0,a0,a5
ffffffffc0202188:	0141                	addi	sp,sp,16
ffffffffc020218a:	8082                	ret
ffffffffc020218c:	c99ff0ef          	jal	ra,ffffffffc0201e24 <pa2page.part.0>

ffffffffc0202190 <unmap_range>:
        tlb_invalidate(pgdir, la);
    }
}

void unmap_range(pde_t *pgdir, uintptr_t start, uintptr_t end)
{
ffffffffc0202190:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202192:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202196:	f486                	sd	ra,104(sp)
ffffffffc0202198:	f0a2                	sd	s0,96(sp)
ffffffffc020219a:	eca6                	sd	s1,88(sp)
ffffffffc020219c:	e8ca                	sd	s2,80(sp)
ffffffffc020219e:	e4ce                	sd	s3,72(sp)
ffffffffc02021a0:	e0d2                	sd	s4,64(sp)
ffffffffc02021a2:	fc56                	sd	s5,56(sp)
ffffffffc02021a4:	f85a                	sd	s6,48(sp)
ffffffffc02021a6:	f45e                	sd	s7,40(sp)
ffffffffc02021a8:	f062                	sd	s8,32(sp)
ffffffffc02021aa:	ec66                	sd	s9,24(sp)
ffffffffc02021ac:	e86a                	sd	s10,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021ae:	17d2                	slli	a5,a5,0x34
ffffffffc02021b0:	e3ed                	bnez	a5,ffffffffc0202292 <unmap_range+0x102>
    assert(USER_ACCESS(start, end));
ffffffffc02021b2:	002007b7          	lui	a5,0x200
ffffffffc02021b6:	842e                	mv	s0,a1
ffffffffc02021b8:	0ef5ed63          	bltu	a1,a5,ffffffffc02022b2 <unmap_range+0x122>
ffffffffc02021bc:	8932                	mv	s2,a2
ffffffffc02021be:	0ec5fa63          	bgeu	a1,a2,ffffffffc02022b2 <unmap_range+0x122>
ffffffffc02021c2:	4785                	li	a5,1
ffffffffc02021c4:	07fe                	slli	a5,a5,0x1f
ffffffffc02021c6:	0ec7e663          	bltu	a5,a2,ffffffffc02022b2 <unmap_range+0x122>
ffffffffc02021ca:	89aa                	mv	s3,a0
        }
        if (*ptep != 0)
        {
            page_remove_pte(pgdir, start, ptep);
        }
        start += PGSIZE;
ffffffffc02021cc:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc02021ce:	0009bc97          	auipc	s9,0x9b
ffffffffc02021d2:	98ac8c93          	addi	s9,s9,-1654 # ffffffffc029cb58 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc02021d6:	0009bc17          	auipc	s8,0x9b
ffffffffc02021da:	98ac0c13          	addi	s8,s8,-1654 # ffffffffc029cb60 <pages>
ffffffffc02021de:	fff80bb7          	lui	s7,0xfff80
        pmm_manager->free_pages(base, n);
ffffffffc02021e2:	0009bd17          	auipc	s10,0x9b
ffffffffc02021e6:	986d0d13          	addi	s10,s10,-1658 # ffffffffc029cb68 <pmm_manager>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02021ea:	00200b37          	lui	s6,0x200
ffffffffc02021ee:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc02021f2:	4601                	li	a2,0
ffffffffc02021f4:	85a2                	mv	a1,s0
ffffffffc02021f6:	854e                	mv	a0,s3
ffffffffc02021f8:	d1dff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
ffffffffc02021fc:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc02021fe:	cd29                	beqz	a0,ffffffffc0202258 <unmap_range+0xc8>
        if (*ptep != 0)
ffffffffc0202200:	611c                	ld	a5,0(a0)
ffffffffc0202202:	e395                	bnez	a5,ffffffffc0202226 <unmap_range+0x96>
        start += PGSIZE;
ffffffffc0202204:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202206:	ff2466e3          	bltu	s0,s2,ffffffffc02021f2 <unmap_range+0x62>
}
ffffffffc020220a:	70a6                	ld	ra,104(sp)
ffffffffc020220c:	7406                	ld	s0,96(sp)
ffffffffc020220e:	64e6                	ld	s1,88(sp)
ffffffffc0202210:	6946                	ld	s2,80(sp)
ffffffffc0202212:	69a6                	ld	s3,72(sp)
ffffffffc0202214:	6a06                	ld	s4,64(sp)
ffffffffc0202216:	7ae2                	ld	s5,56(sp)
ffffffffc0202218:	7b42                	ld	s6,48(sp)
ffffffffc020221a:	7ba2                	ld	s7,40(sp)
ffffffffc020221c:	7c02                	ld	s8,32(sp)
ffffffffc020221e:	6ce2                	ld	s9,24(sp)
ffffffffc0202220:	6d42                	ld	s10,16(sp)
ffffffffc0202222:	6165                	addi	sp,sp,112
ffffffffc0202224:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc0202226:	0017f713          	andi	a4,a5,1
ffffffffc020222a:	df69                	beqz	a4,ffffffffc0202204 <unmap_range+0x74>
    if (PPN(pa) >= npage)
ffffffffc020222c:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202230:	078a                	slli	a5,a5,0x2
ffffffffc0202232:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202234:	08e7ff63          	bgeu	a5,a4,ffffffffc02022d2 <unmap_range+0x142>
    return &pages[PPN(pa) - nbase];
ffffffffc0202238:	000c3503          	ld	a0,0(s8)
ffffffffc020223c:	97de                	add	a5,a5,s7
ffffffffc020223e:	079a                	slli	a5,a5,0x6
ffffffffc0202240:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc0202242:	411c                	lw	a5,0(a0)
ffffffffc0202244:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202248:	c118                	sw	a4,0(a0)
        if (page_ref(page) == 0)
ffffffffc020224a:	cf11                	beqz	a4,ffffffffc0202266 <unmap_range+0xd6>
        *ptep = 0;
ffffffffc020224c:	0004b023          	sd	zero,0(s1)

// invalidate a TLB entry, but only if the page tables being
// edited are the ones currently in use by the processor.
void tlb_invalidate(pde_t *pgdir, uintptr_t la)
{
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202250:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc0202254:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202256:	bf45                	j	ffffffffc0202206 <unmap_range+0x76>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202258:	945a                	add	s0,s0,s6
ffffffffc020225a:	01547433          	and	s0,s0,s5
    } while (start != 0 && start < end);
ffffffffc020225e:	d455                	beqz	s0,ffffffffc020220a <unmap_range+0x7a>
ffffffffc0202260:	f92469e3          	bltu	s0,s2,ffffffffc02021f2 <unmap_range+0x62>
ffffffffc0202264:	b75d                	j	ffffffffc020220a <unmap_range+0x7a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202266:	100027f3          	csrr	a5,sstatus
ffffffffc020226a:	8b89                	andi	a5,a5,2
ffffffffc020226c:	e799                	bnez	a5,ffffffffc020227a <unmap_range+0xea>
        pmm_manager->free_pages(base, n);
ffffffffc020226e:	000d3783          	ld	a5,0(s10)
ffffffffc0202272:	4585                	li	a1,1
ffffffffc0202274:	739c                	ld	a5,32(a5)
ffffffffc0202276:	9782                	jalr	a5
    if (flag)
ffffffffc0202278:	bfd1                	j	ffffffffc020224c <unmap_range+0xbc>
ffffffffc020227a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020227c:	ef8fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202280:	000d3783          	ld	a5,0(s10)
ffffffffc0202284:	6522                	ld	a0,8(sp)
ffffffffc0202286:	4585                	li	a1,1
ffffffffc0202288:	739c                	ld	a5,32(a5)
ffffffffc020228a:	9782                	jalr	a5
        intr_enable();
ffffffffc020228c:	ee2fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202290:	bf75                	j	ffffffffc020224c <unmap_range+0xbc>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202292:	00004697          	auipc	a3,0x4
ffffffffc0202296:	29e68693          	addi	a3,a3,670 # ffffffffc0206530 <default_pmm_manager+0x160>
ffffffffc020229a:	00004617          	auipc	a2,0x4
ffffffffc020229e:	d8660613          	addi	a2,a2,-634 # ffffffffc0206020 <commands+0x798>
ffffffffc02022a2:	12f00593          	li	a1,303
ffffffffc02022a6:	00004517          	auipc	a0,0x4
ffffffffc02022aa:	27a50513          	addi	a0,a0,634 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc02022ae:	9a0fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc02022b2:	00004697          	auipc	a3,0x4
ffffffffc02022b6:	2ae68693          	addi	a3,a3,686 # ffffffffc0206560 <default_pmm_manager+0x190>
ffffffffc02022ba:	00004617          	auipc	a2,0x4
ffffffffc02022be:	d6660613          	addi	a2,a2,-666 # ffffffffc0206020 <commands+0x798>
ffffffffc02022c2:	13000593          	li	a1,304
ffffffffc02022c6:	00004517          	auipc	a0,0x4
ffffffffc02022ca:	25a50513          	addi	a0,a0,602 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc02022ce:	980fe0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02022d2:	b53ff0ef          	jal	ra,ffffffffc0201e24 <pa2page.part.0>

ffffffffc02022d6 <page_remove>:
{
ffffffffc02022d6:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02022d8:	4601                	li	a2,0
{
ffffffffc02022da:	e822                	sd	s0,16(sp)
ffffffffc02022dc:	ec06                	sd	ra,24(sp)
ffffffffc02022de:	e426                	sd	s1,8(sp)
ffffffffc02022e0:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02022e2:	c33ff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
    if (ptep != NULL && (*ptep & PTE_V))
ffffffffc02022e6:	c509                	beqz	a0,ffffffffc02022f0 <page_remove+0x1a>
ffffffffc02022e8:	611c                	ld	a5,0(a0)
ffffffffc02022ea:	0017f713          	andi	a4,a5,1
ffffffffc02022ee:	e711                	bnez	a4,ffffffffc02022fa <page_remove+0x24>
}
ffffffffc02022f0:	60e2                	ld	ra,24(sp)
ffffffffc02022f2:	6442                	ld	s0,16(sp)
ffffffffc02022f4:	64a2                	ld	s1,8(sp)
ffffffffc02022f6:	6105                	addi	sp,sp,32
ffffffffc02022f8:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02022fa:	078a                	slli	a5,a5,0x2
ffffffffc02022fc:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02022fe:	0009b717          	auipc	a4,0x9b
ffffffffc0202302:	85a73703          	ld	a4,-1958(a4) # ffffffffc029cb58 <npage>
ffffffffc0202306:	06e7f763          	bgeu	a5,a4,ffffffffc0202374 <page_remove+0x9e>
    return &pages[PPN(pa) - nbase];
ffffffffc020230a:	fff80737          	lui	a4,0xfff80
ffffffffc020230e:	97ba                	add	a5,a5,a4
ffffffffc0202310:	0009b497          	auipc	s1,0x9b
ffffffffc0202314:	8504b483          	ld	s1,-1968(s1) # ffffffffc029cb60 <pages>
ffffffffc0202318:	079a                	slli	a5,a5,0x6
ffffffffc020231a:	94be                	add	s1,s1,a5
    page->ref -= 1;
ffffffffc020231c:	409c                	lw	a5,0(s1)
        *ptep = 0;
ffffffffc020231e:	00053023          	sd	zero,0(a0)
ffffffffc0202322:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202326:	c098                	sw	a4,0(s1)
        if (page_ref_dec(page) == 0)
ffffffffc0202328:	cb01                	beqz	a4,ffffffffc0202338 <page_remove+0x62>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020232a:	12040073          	sfence.vma	s0
}
ffffffffc020232e:	60e2                	ld	ra,24(sp)
ffffffffc0202330:	6442                	ld	s0,16(sp)
ffffffffc0202332:	64a2                	ld	s1,8(sp)
ffffffffc0202334:	6105                	addi	sp,sp,32
ffffffffc0202336:	8082                	ret
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202338:	100027f3          	csrr	a5,sstatus
ffffffffc020233c:	8b89                	andi	a5,a5,2
ffffffffc020233e:	ef81                	bnez	a5,ffffffffc0202356 <page_remove+0x80>
        pmm_manager->free_pages(base, n);
ffffffffc0202340:	0009b797          	auipc	a5,0x9b
ffffffffc0202344:	8287b783          	ld	a5,-2008(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0202348:	739c                	ld	a5,32(a5)
ffffffffc020234a:	4585                	li	a1,1
ffffffffc020234c:	8526                	mv	a0,s1
ffffffffc020234e:	9782                	jalr	a5
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202350:	12040073          	sfence.vma	s0
ffffffffc0202354:	bfe9                	j	ffffffffc020232e <page_remove+0x58>
        intr_disable();
ffffffffc0202356:	e1efe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc020235a:	0009b797          	auipc	a5,0x9b
ffffffffc020235e:	80e7b783          	ld	a5,-2034(a5) # ffffffffc029cb68 <pmm_manager>
ffffffffc0202362:	739c                	ld	a5,32(a5)
ffffffffc0202364:	4585                	li	a1,1
ffffffffc0202366:	8526                	mv	a0,s1
ffffffffc0202368:	9782                	jalr	a5
        intr_enable();
ffffffffc020236a:	e04fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020236e:	12040073          	sfence.vma	s0
ffffffffc0202372:	bf75                	j	ffffffffc020232e <page_remove+0x58>
ffffffffc0202374:	ab1ff0ef          	jal	ra,ffffffffc0201e24 <pa2page.part.0>

ffffffffc0202378 <page_insert>:
{
ffffffffc0202378:	7139                	addi	sp,sp,-64
ffffffffc020237a:	e852                	sd	s4,16(sp)
ffffffffc020237c:	8a32                	mv	s4,a2
ffffffffc020237e:	f822                	sd	s0,48(sp)
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202380:	4605                	li	a2,1
{
ffffffffc0202382:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202384:	85d2                	mv	a1,s4
{
ffffffffc0202386:	f426                	sd	s1,40(sp)
ffffffffc0202388:	ec4e                	sd	s3,24(sp)
ffffffffc020238a:	fc06                	sd	ra,56(sp)
ffffffffc020238c:	f04a                	sd	s2,32(sp)
ffffffffc020238e:	e456                	sd	s5,8(sp)
ffffffffc0202390:	89aa                	mv	s3,a0
ffffffffc0202392:	84b6                	mv	s1,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202394:	b81ff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
    if (ptep == NULL)
ffffffffc0202398:	cd71                	beqz	a0,ffffffffc0202474 <page_insert+0xfc>
    page->ref += 1;
ffffffffc020239a:	4014                	lw	a3,0(s0)
    if (*ptep & PTE_V)
ffffffffc020239c:	611c                	ld	a5,0(a0)
ffffffffc020239e:	892a                	mv	s2,a0
ffffffffc02023a0:	0016871b          	addiw	a4,a3,1
ffffffffc02023a4:	c018                	sw	a4,0(s0)
ffffffffc02023a6:	0017f713          	andi	a4,a5,1
ffffffffc02023aa:	e751                	bnez	a4,ffffffffc0202436 <page_insert+0xbe>
    return page - pages + nbase;
ffffffffc02023ac:	0009a797          	auipc	a5,0x9a
ffffffffc02023b0:	7b47b783          	ld	a5,1972(a5) # ffffffffc029cb60 <pages>
ffffffffc02023b4:	40f407b3          	sub	a5,s0,a5
ffffffffc02023b8:	8799                	srai	a5,a5,0x6
ffffffffc02023ba:	00080437          	lui	s0,0x80
ffffffffc02023be:	97a2                	add	a5,a5,s0
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc02023c0:	07aa                	slli	a5,a5,0xa
ffffffffc02023c2:	8fc5                	or	a5,a5,s1
ffffffffc02023c4:	0c17e793          	ori	a5,a5,193
    *ptep = pte_create(page2ppn(page), PTE_V | perm | PTE_A | PTE_D);
ffffffffc02023c8:	00f93023          	sd	a5,0(s2)
    if (perm & PTE_U)
ffffffffc02023cc:	88c1                	andi	s1,s1,16
ffffffffc02023ce:	c8a1                	beqz	s1,ffffffffc020241e <page_insert+0xa6>
        pgdir[PDX1(la)] |= PTE_U;
ffffffffc02023d0:	01ea5513          	srli	a0,s4,0x1e
ffffffffc02023d4:	1ff57513          	andi	a0,a0,511
ffffffffc02023d8:	050e                	slli	a0,a0,0x3
ffffffffc02023da:	99aa                	add	s3,s3,a0
ffffffffc02023dc:	0009b783          	ld	a5,0(s3)
ffffffffc02023e0:	0107e793          	ori	a5,a5,16
        pte_t *pdep0 = &((pte_t *)KADDR(PDE_ADDR(pgdir[PDX1(la)])))[PDX0(la)];
ffffffffc02023e4:	00279693          	slli	a3,a5,0x2
        pgdir[PDX1(la)] |= PTE_U;
ffffffffc02023e8:	00f9b023          	sd	a5,0(s3)
        pte_t *pdep0 = &((pte_t *)KADDR(PDE_ADDR(pgdir[PDX1(la)])))[PDX0(la)];
ffffffffc02023ec:	77fd                	lui	a5,0xfffff
ffffffffc02023ee:	8efd                	and	a3,a3,a5
ffffffffc02023f0:	00c6d793          	srli	a5,a3,0xc
ffffffffc02023f4:	0009a717          	auipc	a4,0x9a
ffffffffc02023f8:	76473703          	ld	a4,1892(a4) # ffffffffc029cb58 <npage>
ffffffffc02023fc:	06e7fe63          	bgeu	a5,a4,ffffffffc0202478 <page_insert+0x100>
ffffffffc0202400:	015a5793          	srli	a5,s4,0x15
ffffffffc0202404:	0009a717          	auipc	a4,0x9a
ffffffffc0202408:	76c73703          	ld	a4,1900(a4) # ffffffffc029cb70 <va_pa_offset>
ffffffffc020240c:	1ff7f793          	andi	a5,a5,511
ffffffffc0202410:	078e                	slli	a5,a5,0x3
ffffffffc0202412:	96ba                	add	a3,a3,a4
ffffffffc0202414:	96be                	add	a3,a3,a5
        *pdep0 |= PTE_U;
ffffffffc0202416:	629c                	ld	a5,0(a3)
ffffffffc0202418:	0107e793          	ori	a5,a5,16
ffffffffc020241c:	e29c                	sd	a5,0(a3)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020241e:	120a0073          	sfence.vma	s4
    return 0;
ffffffffc0202422:	4501                	li	a0,0
}
ffffffffc0202424:	70e2                	ld	ra,56(sp)
ffffffffc0202426:	7442                	ld	s0,48(sp)
ffffffffc0202428:	74a2                	ld	s1,40(sp)
ffffffffc020242a:	7902                	ld	s2,32(sp)
ffffffffc020242c:	69e2                	ld	s3,24(sp)
ffffffffc020242e:	6a42                	ld	s4,16(sp)
ffffffffc0202430:	6aa2                	ld	s5,8(sp)
ffffffffc0202432:	6121                	addi	sp,sp,64
ffffffffc0202434:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202436:	078a                	slli	a5,a5,0x2
ffffffffc0202438:	00c7d713          	srli	a4,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020243c:	0009a797          	auipc	a5,0x9a
ffffffffc0202440:	71c7b783          	ld	a5,1820(a5) # ffffffffc029cb58 <npage>
ffffffffc0202444:	04f77663          	bgeu	a4,a5,ffffffffc0202490 <page_insert+0x118>
    return &pages[PPN(pa) - nbase];
ffffffffc0202448:	0009aa97          	auipc	s5,0x9a
ffffffffc020244c:	718a8a93          	addi	s5,s5,1816 # ffffffffc029cb60 <pages>
ffffffffc0202450:	000ab783          	ld	a5,0(s5)
ffffffffc0202454:	fff80637          	lui	a2,0xfff80
ffffffffc0202458:	9732                	add	a4,a4,a2
ffffffffc020245a:	071a                	slli	a4,a4,0x6
ffffffffc020245c:	973e                	add	a4,a4,a5
        if (p == page)
ffffffffc020245e:	00e40963          	beq	s0,a4,ffffffffc0202470 <page_insert+0xf8>
            page_remove(pgdir, la);
ffffffffc0202462:	85d2                	mv	a1,s4
ffffffffc0202464:	854e                	mv	a0,s3
ffffffffc0202466:	e71ff0ef          	jal	ra,ffffffffc02022d6 <page_remove>
    return page - pages + nbase;
ffffffffc020246a:	000ab783          	ld	a5,0(s5)
ffffffffc020246e:	b799                	j	ffffffffc02023b4 <page_insert+0x3c>
    page->ref -= 1;
ffffffffc0202470:	c014                	sw	a3,0(s0)
    return page->ref;
ffffffffc0202472:	b789                	j	ffffffffc02023b4 <page_insert+0x3c>
        return -E_NO_MEM;
ffffffffc0202474:	5571                	li	a0,-4
ffffffffc0202476:	b77d                	j	ffffffffc0202424 <page_insert+0xac>
        pte_t *pdep0 = &((pte_t *)KADDR(PDE_ADDR(pgdir[PDX1(la)])))[PDX0(la)];
ffffffffc0202478:	00004617          	auipc	a2,0x4
ffffffffc020247c:	f9060613          	addi	a2,a2,-112 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0202480:	1cf00593          	li	a1,463
ffffffffc0202484:	00004517          	auipc	a0,0x4
ffffffffc0202488:	09c50513          	addi	a0,a0,156 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020248c:	fc3fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202490:	995ff0ef          	jal	ra,ffffffffc0201e24 <pa2page.part.0>

ffffffffc0202494 <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc0202494:	00004797          	auipc	a5,0x4
ffffffffc0202498:	f3c78793          	addi	a5,a5,-196 # ffffffffc02063d0 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc020249c:	638c                	ld	a1,0(a5)
{
ffffffffc020249e:	7159                	addi	sp,sp,-112
ffffffffc02024a0:	f85a                	sd	s6,48(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc02024a2:	00004517          	auipc	a0,0x4
ffffffffc02024a6:	0d650513          	addi	a0,a0,214 # ffffffffc0206578 <default_pmm_manager+0x1a8>
    pmm_manager = &default_pmm_manager;
ffffffffc02024aa:	0009ab17          	auipc	s6,0x9a
ffffffffc02024ae:	6beb0b13          	addi	s6,s6,1726 # ffffffffc029cb68 <pmm_manager>
{
ffffffffc02024b2:	f486                	sd	ra,104(sp)
ffffffffc02024b4:	e0d2                	sd	s4,64(sp)
ffffffffc02024b6:	f0a2                	sd	s0,96(sp)
ffffffffc02024b8:	eca6                	sd	s1,88(sp)
ffffffffc02024ba:	e8ca                	sd	s2,80(sp)
ffffffffc02024bc:	e4ce                	sd	s3,72(sp)
ffffffffc02024be:	fc56                	sd	s5,56(sp)
ffffffffc02024c0:	f45e                	sd	s7,40(sp)
ffffffffc02024c2:	f062                	sd	s8,32(sp)
ffffffffc02024c4:	ec66                	sd	s9,24(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc02024c6:	00fb3023          	sd	a5,0(s6)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc02024ca:	ccbfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc02024ce:	000b3783          	ld	a5,0(s6)
ffffffffc02024d2:	679c                	ld	a5,8(a5)
ffffffffc02024d4:	9782                	jalr	a5
    uint64_t mem_base = get_memory_base();
ffffffffc02024d6:	c84fe0ef          	jal	ra,ffffffffc020095a <get_memory_base>
ffffffffc02024da:	8a2a                	mv	s4,a0
    uint64_t mem_size = get_memory_size();
ffffffffc02024dc:	c88fe0ef          	jal	ra,ffffffffc0200964 <get_memory_size>
    if (mem_base == 0 || mem_size == 0)
ffffffffc02024e0:	360a04e3          	beqz	s4,ffffffffc0203048 <pmm_init+0xbb4>
ffffffffc02024e4:	360502e3          	beqz	a0,ffffffffc0203048 <pmm_init+0xbb4>
    mem_end = mem_base + mem_size;
ffffffffc02024e8:	00aa0433          	add	s0,s4,a0
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02024ec:	57f5                	li	a5,-3
ffffffffc02024ee:	07fa                	slli	a5,a5,0x1e
ffffffffc02024f0:	0009a997          	auipc	s3,0x9a
ffffffffc02024f4:	68098993          	addi	s3,s3,1664 # ffffffffc029cb70 <va_pa_offset>
    npage = PPN(mem_end);
ffffffffc02024f8:	00c45713          	srli	a4,s0,0xc
ffffffffc02024fc:	0009a497          	auipc	s1,0x9a
ffffffffc0202500:	65c48493          	addi	s1,s1,1628 # ffffffffc029cb58 <npage>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0202504:	00f9b023          	sd	a5,0(s3)
    npage = PPN(mem_end);
ffffffffc0202508:	e098                	sd	a4,0(s1)
    if (npage <= nbase)
ffffffffc020250a:	000807b7          	lui	a5,0x80
ffffffffc020250e:	2ae7fce3          	bgeu	a5,a4,ffffffffc0202fc6 <pmm_init+0xb32>
    pages = (struct Page *)ROUNDUP(end_va, PGSIZE);
ffffffffc0202512:	777d                	lui	a4,0xfffff
ffffffffc0202514:	0009b797          	auipc	a5,0x9b
ffffffffc0202518:	67f78793          	addi	a5,a5,1663 # ffffffffc029db93 <end+0xfff>
ffffffffc020251c:	8ff9                	and	a5,a5,a4
ffffffffc020251e:	0009ab97          	auipc	s7,0x9a
ffffffffc0202522:	642b8b93          	addi	s7,s7,1602 # ffffffffc029cb60 <pages>
ffffffffc0202526:	00fbb023          	sd	a5,0(s7)
    for (size_t i = 0; i < npage - nbase; i++)
ffffffffc020252a:	4701                	li	a4,0
ffffffffc020252c:	4585                	li	a1,1
ffffffffc020252e:	fff80937          	lui	s2,0xfff80
ffffffffc0202532:	a019                	j	ffffffffc0202538 <pmm_init+0xa4>
        pages[i].ref = 0;
ffffffffc0202534:	000bb783          	ld	a5,0(s7)
ffffffffc0202538:	00671693          	slli	a3,a4,0x6
ffffffffc020253c:	97b6                	add	a5,a5,a3
ffffffffc020253e:	0007a023          	sw	zero,0(a5)
        pages[i].flags = 0;
ffffffffc0202542:	0007b423          	sd	zero,8(a5)
        pages[i].property = 0;
ffffffffc0202546:	0007a823          	sw	zero,16(a5)
ffffffffc020254a:	07a1                	addi	a5,a5,8
ffffffffc020254c:	40b7b02f          	amoor.d	zero,a1,(a5)
    for (size_t i = 0; i < npage - nbase; i++)
ffffffffc0202550:	609c                	ld	a5,0(s1)
ffffffffc0202552:	0705                	addi	a4,a4,1
ffffffffc0202554:	97ca                	add	a5,a5,s2
ffffffffc0202556:	fcf76fe3          	bltu	a4,a5,ffffffffc0202534 <pmm_init+0xa0>
    cprintf("physical memory map:\n");
ffffffffc020255a:	00004517          	auipc	a0,0x4
ffffffffc020255e:	09650513          	addi	a0,a0,150 # ffffffffc02065f0 <default_pmm_manager+0x220>
ffffffffc0202562:	c33fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  memory: 0x%016lx, [0x%016lx, 0x%016lx].\n",
ffffffffc0202566:	fff40693          	addi	a3,s0,-1 # 7ffff <_binary_obj___user_waitkill_out_size+0x76117>
ffffffffc020256a:	8652                	mv	a2,s4
ffffffffc020256c:	85d2                	mv	a1,s4
ffffffffc020256e:	00004517          	auipc	a0,0x4
ffffffffc0202572:	09a50513          	addi	a0,a0,154 # ffffffffc0206608 <default_pmm_manager+0x238>
ffffffffc0202576:	c1ffd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    uintptr_t pages_pa = PADDR((uintptr_t)pages);
ffffffffc020257a:	000bb683          	ld	a3,0(s7)
ffffffffc020257e:	c02007b7          	lui	a5,0xc0200
ffffffffc0202582:	22f6e6e3          	bltu	a3,a5,ffffffffc0202fae <pmm_init+0xb1a>
        pages_pa + (npage - nbase) * sizeof(struct Page);
ffffffffc0202586:	608c                	ld	a1,0(s1)
    uintptr_t pages_pa = PADDR((uintptr_t)pages);
ffffffffc0202588:	0009b783          	ld	a5,0(s3)
    uintptr_t free_start_pa = ROUNDUP(pages_end_pa, PGSIZE);
ffffffffc020258c:	6605                	lui	a2,0x1
ffffffffc020258e:	167d                	addi	a2,a2,-1
    uintptr_t pages_pa = PADDR((uintptr_t)pages);
ffffffffc0202590:	40f687b3          	sub	a5,a3,a5
        pages_pa + (npage - nbase) * sizeof(struct Page);
ffffffffc0202594:	01258733          	add	a4,a1,s2
    uintptr_t free_start_pa = ROUNDUP(pages_end_pa, PGSIZE);
ffffffffc0202598:	97b2                	add	a5,a5,a2
        pages_pa + (npage - nbase) * sizeof(struct Page);
ffffffffc020259a:	071a                	slli	a4,a4,0x6
ffffffffc020259c:	767d                	lui	a2,0xfffff
    uintptr_t free_start_pa = ROUNDUP(pages_end_pa, PGSIZE);
ffffffffc020259e:	97ba                	add	a5,a5,a4
ffffffffc02025a0:	8ff1                	and	a5,a5,a2
    uintptr_t free_end_pa = ROUNDDOWN(mem_end, PGSIZE);
ffffffffc02025a2:	8c71                	and	s0,s0,a2
    if (free_start_pa < free_end_pa)
ffffffffc02025a4:	4c87e263          	bltu	a5,s0,ffffffffc0202a68 <pmm_init+0x5d4>
    return page;
}

static void check_alloc_page(void)
{
    pmm_manager->check();
ffffffffc02025a8:	000b3783          	ld	a5,0(s6)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc02025ac:	0009a917          	auipc	s2,0x9a
ffffffffc02025b0:	5a490913          	addi	s2,s2,1444 # ffffffffc029cb50 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc02025b4:	7b9c                	ld	a5,48(a5)
ffffffffc02025b6:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc02025b8:	00004517          	auipc	a0,0x4
ffffffffc02025bc:	08050513          	addi	a0,a0,128 # ffffffffc0206638 <default_pmm_manager+0x268>
ffffffffc02025c0:	bd5fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc02025c4:	00008697          	auipc	a3,0x8
ffffffffc02025c8:	a3c68693          	addi	a3,a3,-1476 # ffffffffc020a000 <boot_page_table_sv39>
ffffffffc02025cc:	00d93023          	sd	a3,0(s2)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc02025d0:	c02007b7          	lui	a5,0xc0200
ffffffffc02025d4:	2af6e6e3          	bltu	a3,a5,ffffffffc0203080 <pmm_init+0xbec>
ffffffffc02025d8:	0009b783          	ld	a5,0(s3)
ffffffffc02025dc:	8e9d                	sub	a3,a3,a5
ffffffffc02025de:	0009a797          	auipc	a5,0x9a
ffffffffc02025e2:	56d7b523          	sd	a3,1386(a5) # ffffffffc029cb48 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02025e6:	100027f3          	csrr	a5,sstatus
ffffffffc02025ea:	8b89                	andi	a5,a5,2
ffffffffc02025ec:	4c079463          	bnez	a5,ffffffffc0202ab4 <pmm_init+0x620>
        ret = pmm_manager->nr_free_pages();
ffffffffc02025f0:	000b3783          	ld	a5,0(s6)
ffffffffc02025f4:	779c                	ld	a5,40(a5)
ffffffffc02025f6:	9782                	jalr	a5
ffffffffc02025f8:	842a                	mv	s0,a0
    // so npage is always larger than KMEMSIZE / PGSIZE
    size_t nr_free_store;

    nr_free_store = nr_free_pages();

    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02025fa:	6098                	ld	a4,0(s1)
ffffffffc02025fc:	c80007b7          	lui	a5,0xc8000
ffffffffc0202600:	83b1                	srli	a5,a5,0xc
ffffffffc0202602:	24e7efe3          	bltu	a5,a4,ffffffffc0203060 <pmm_init+0xbcc>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0202606:	00093503          	ld	a0,0(s2)
ffffffffc020260a:	000502e3          	beqz	a0,ffffffffc0202e0e <pmm_init+0x97a>
ffffffffc020260e:	03451793          	slli	a5,a0,0x34
ffffffffc0202612:	7e079e63          	bnez	a5,ffffffffc0202e0e <pmm_init+0x97a>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0202616:	4601                	li	a2,0
ffffffffc0202618:	4581                	li	a1,0
ffffffffc020261a:	b23ff0ef          	jal	ra,ffffffffc020213c <get_page>
ffffffffc020261e:	72051863          	bnez	a0,ffffffffc0202d4e <pmm_init+0x8ba>
ffffffffc0202622:	100027f3          	csrr	a5,sstatus
ffffffffc0202626:	8b89                	andi	a5,a5,2
ffffffffc0202628:	46079b63          	bnez	a5,ffffffffc0202a9e <pmm_init+0x60a>
        page = pmm_manager->alloc_pages(n);
ffffffffc020262c:	000b3783          	ld	a5,0(s6)
ffffffffc0202630:	4505                	li	a0,1
ffffffffc0202632:	6f9c                	ld	a5,24(a5)
ffffffffc0202634:	9782                	jalr	a5
ffffffffc0202636:	8a2a                	mv	s4,a0

    struct Page *p1, *p2;
    p1 = alloc_page();
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202638:	00093503          	ld	a0,0(s2)
ffffffffc020263c:	4681                	li	a3,0
ffffffffc020263e:	4601                	li	a2,0
ffffffffc0202640:	85d2                	mv	a1,s4
ffffffffc0202642:	d37ff0ef          	jal	ra,ffffffffc0202378 <page_insert>
ffffffffc0202646:	74051463          	bnez	a0,ffffffffc0202d8e <pmm_init+0x8fa>

    pte_t *ptep;
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc020264a:	00093503          	ld	a0,0(s2)
ffffffffc020264e:	4601                	li	a2,0
ffffffffc0202650:	4581                	li	a1,0
ffffffffc0202652:	8c3ff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
ffffffffc0202656:	70050c63          	beqz	a0,ffffffffc0202d6e <pmm_init+0x8da>
    assert(pte2page(*ptep) == p1);
ffffffffc020265a:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc020265c:	0017f713          	andi	a4,a5,1
ffffffffc0202660:	22070ce3          	beqz	a4,ffffffffc0203098 <pmm_init+0xc04>
    if (PPN(pa) >= npage)
ffffffffc0202664:	6098                	ld	a4,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202666:	078a                	slli	a5,a5,0x2
ffffffffc0202668:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020266a:	58e7f063          	bgeu	a5,a4,ffffffffc0202bea <pmm_init+0x756>
    return &pages[PPN(pa) - nbase];
ffffffffc020266e:	000bb683          	ld	a3,0(s7)
ffffffffc0202672:	fff80637          	lui	a2,0xfff80
ffffffffc0202676:	97b2                	add	a5,a5,a2
ffffffffc0202678:	079a                	slli	a5,a5,0x6
ffffffffc020267a:	97b6                	add	a5,a5,a3
ffffffffc020267c:	10fa19e3          	bne	s4,a5,ffffffffc0202f8e <pmm_init+0xafa>
    assert(page_ref(p1) == 1);
ffffffffc0202680:	000a2683          	lw	a3,0(s4) # 1000 <_binary_obj___user_softint_out_size-0x8098>
ffffffffc0202684:	4785                	li	a5,1
ffffffffc0202686:	20f69be3          	bne	a3,a5,ffffffffc020309c <pmm_init+0xc08>

    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc020268a:	00093503          	ld	a0,0(s2)
ffffffffc020268e:	77fd                	lui	a5,0xfffff
ffffffffc0202690:	6114                	ld	a3,0(a0)
ffffffffc0202692:	068a                	slli	a3,a3,0x2
ffffffffc0202694:	8efd                	and	a3,a3,a5
ffffffffc0202696:	00c6d613          	srli	a2,a3,0xc
ffffffffc020269a:	14e67fe3          	bgeu	a2,a4,ffffffffc0202ff8 <pmm_init+0xb64>
ffffffffc020269e:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02026a2:	96e2                	add	a3,a3,s8
ffffffffc02026a4:	0006ba83          	ld	s5,0(a3)
ffffffffc02026a8:	0a8a                	slli	s5,s5,0x2
ffffffffc02026aa:	00fafab3          	and	s5,s5,a5
ffffffffc02026ae:	00cad793          	srli	a5,s5,0xc
ffffffffc02026b2:	12e7f6e3          	bgeu	a5,a4,ffffffffc0202fde <pmm_init+0xb4a>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02026b6:	4601                	li	a2,0
ffffffffc02026b8:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02026ba:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02026bc:	859ff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc02026c0:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc02026c2:	67551663          	bne	a0,s5,ffffffffc0202d2e <pmm_init+0x89a>
ffffffffc02026c6:	100027f3          	csrr	a5,sstatus
ffffffffc02026ca:	8b89                	andi	a5,a5,2
ffffffffc02026cc:	3a079e63          	bnez	a5,ffffffffc0202a88 <pmm_init+0x5f4>
        page = pmm_manager->alloc_pages(n);
ffffffffc02026d0:	000b3783          	ld	a5,0(s6)
ffffffffc02026d4:	4505                	li	a0,1
ffffffffc02026d6:	6f9c                	ld	a5,24(a5)
ffffffffc02026d8:	9782                	jalr	a5
ffffffffc02026da:	8c2a                	mv	s8,a0

    p2 = alloc_page();
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc02026dc:	00093503          	ld	a0,0(s2)
ffffffffc02026e0:	46d1                	li	a3,20
ffffffffc02026e2:	6605                	lui	a2,0x1
ffffffffc02026e4:	85e2                	mv	a1,s8
ffffffffc02026e6:	c93ff0ef          	jal	ra,ffffffffc0202378 <page_insert>
ffffffffc02026ea:	52051263          	bnez	a0,ffffffffc0202c0e <pmm_init+0x77a>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02026ee:	00093503          	ld	a0,0(s2)
ffffffffc02026f2:	4601                	li	a2,0
ffffffffc02026f4:	6585                	lui	a1,0x1
ffffffffc02026f6:	81fff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
ffffffffc02026fa:	76050a63          	beqz	a0,ffffffffc0202e6e <pmm_init+0x9da>
    assert(*ptep & PTE_U);
ffffffffc02026fe:	611c                	ld	a5,0(a0)
ffffffffc0202700:	0107f713          	andi	a4,a5,16
ffffffffc0202704:	74070563          	beqz	a4,ffffffffc0202e4e <pmm_init+0x9ba>
    assert(*ptep & PTE_W);
ffffffffc0202708:	8b91                	andi	a5,a5,4
ffffffffc020270a:	72078263          	beqz	a5,ffffffffc0202e2e <pmm_init+0x99a>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc020270e:	00093503          	ld	a0,0(s2)
ffffffffc0202712:	611c                	ld	a5,0(a0)
ffffffffc0202714:	8bc1                	andi	a5,a5,16
ffffffffc0202716:	1a0783e3          	beqz	a5,ffffffffc02030bc <pmm_init+0xc28>
    assert(page_ref(p2) == 1);
ffffffffc020271a:	000c2703          	lw	a4,0(s8)
ffffffffc020271e:	4785                	li	a5,1
ffffffffc0202720:	6cf71763          	bne	a4,a5,ffffffffc0202dee <pmm_init+0x95a>

    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202724:	4681                	li	a3,0
ffffffffc0202726:	6605                	lui	a2,0x1
ffffffffc0202728:	85d2                	mv	a1,s4
ffffffffc020272a:	c4fff0ef          	jal	ra,ffffffffc0202378 <page_insert>
ffffffffc020272e:	6a051063          	bnez	a0,ffffffffc0202dce <pmm_init+0x93a>
    assert(page_ref(p1) == 2);
ffffffffc0202732:	000a2703          	lw	a4,0(s4)
ffffffffc0202736:	4789                	li	a5,2
ffffffffc0202738:	66f71b63          	bne	a4,a5,ffffffffc0202dae <pmm_init+0x91a>
    assert(page_ref(p2) == 0);
ffffffffc020273c:	000c2783          	lw	a5,0(s8)
ffffffffc0202740:	7c079763          	bnez	a5,ffffffffc0202f0e <pmm_init+0xa7a>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202744:	00093503          	ld	a0,0(s2)
ffffffffc0202748:	4601                	li	a2,0
ffffffffc020274a:	6585                	lui	a1,0x1
ffffffffc020274c:	fc8ff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
ffffffffc0202750:	78050f63          	beqz	a0,ffffffffc0202eee <pmm_init+0xa5a>
    assert(pte2page(*ptep) == p1);
ffffffffc0202754:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202756:	00177793          	andi	a5,a4,1
ffffffffc020275a:	12078fe3          	beqz	a5,ffffffffc0203098 <pmm_init+0xc04>
    if (PPN(pa) >= npage)
ffffffffc020275e:	6094                	ld	a3,0(s1)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202760:	00271793          	slli	a5,a4,0x2
ffffffffc0202764:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202766:	48d7f263          	bgeu	a5,a3,ffffffffc0202bea <pmm_init+0x756>
    return &pages[PPN(pa) - nbase];
ffffffffc020276a:	000bb683          	ld	a3,0(s7)
ffffffffc020276e:	fff80ab7          	lui	s5,0xfff80
ffffffffc0202772:	97d6                	add	a5,a5,s5
ffffffffc0202774:	079a                	slli	a5,a5,0x6
ffffffffc0202776:	97b6                	add	a5,a5,a3
ffffffffc0202778:	74fa1b63          	bne	s4,a5,ffffffffc0202ece <pmm_init+0xa3a>
    assert((*ptep & PTE_U) == 0);
ffffffffc020277c:	8b41                	andi	a4,a4,16
ffffffffc020277e:	72071863          	bnez	a4,ffffffffc0202eae <pmm_init+0xa1a>

    page_remove(boot_pgdir_va, 0x0);
ffffffffc0202782:	00093503          	ld	a0,0(s2)
ffffffffc0202786:	4581                	li	a1,0
ffffffffc0202788:	b4fff0ef          	jal	ra,ffffffffc02022d6 <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc020278c:	000a2c83          	lw	s9,0(s4)
ffffffffc0202790:	4785                	li	a5,1
ffffffffc0202792:	6efc9e63          	bne	s9,a5,ffffffffc0202e8e <pmm_init+0x9fa>
    assert(page_ref(p2) == 0);
ffffffffc0202796:	000c2783          	lw	a5,0(s8)
ffffffffc020279a:	7c079a63          	bnez	a5,ffffffffc0202f6e <pmm_init+0xada>

    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc020279e:	00093503          	ld	a0,0(s2)
ffffffffc02027a2:	6585                	lui	a1,0x1
ffffffffc02027a4:	b33ff0ef          	jal	ra,ffffffffc02022d6 <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc02027a8:	000a2783          	lw	a5,0(s4)
ffffffffc02027ac:	7a079163          	bnez	a5,ffffffffc0202f4e <pmm_init+0xaba>
    assert(page_ref(p2) == 0);
ffffffffc02027b0:	000c2783          	lw	a5,0(s8)
ffffffffc02027b4:	76079d63          	bnez	a5,ffffffffc0202f2e <pmm_init+0xa9a>

    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc02027b8:	00093a03          	ld	s4,0(s2)
    if (PPN(pa) >= npage)
ffffffffc02027bc:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc02027be:	000a3683          	ld	a3,0(s4)
ffffffffc02027c2:	068a                	slli	a3,a3,0x2
ffffffffc02027c4:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc02027c6:	42e6f263          	bgeu	a3,a4,ffffffffc0202bea <pmm_init+0x756>
    return &pages[PPN(pa) - nbase];
ffffffffc02027ca:	000bb503          	ld	a0,0(s7)
ffffffffc02027ce:	96d6                	add	a3,a3,s5
ffffffffc02027d0:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc02027d2:	00d507b3          	add	a5,a0,a3
ffffffffc02027d6:	439c                	lw	a5,0(a5)
ffffffffc02027d8:	059798e3          	bne	a5,s9,ffffffffc0203028 <pmm_init+0xb94>
    return page - pages + nbase;
ffffffffc02027dc:	8699                	srai	a3,a3,0x6
ffffffffc02027de:	000805b7          	lui	a1,0x80
ffffffffc02027e2:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc02027e4:	00c69613          	slli	a2,a3,0xc
ffffffffc02027e8:	8231                	srli	a2,a2,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc02027ea:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02027ec:	02e672e3          	bgeu	a2,a4,ffffffffc0203010 <pmm_init+0xb7c>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
    free_page(pde2page(pd0[0]));
ffffffffc02027f0:	0009b603          	ld	a2,0(s3)
ffffffffc02027f4:	96b2                	add	a3,a3,a2
    return pa2page(PDE_ADDR(pde));
ffffffffc02027f6:	629c                	ld	a5,0(a3)
ffffffffc02027f8:	078a                	slli	a5,a5,0x2
ffffffffc02027fa:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02027fc:	3ee7f763          	bgeu	a5,a4,ffffffffc0202bea <pmm_init+0x756>
    return &pages[PPN(pa) - nbase];
ffffffffc0202800:	8f8d                	sub	a5,a5,a1
ffffffffc0202802:	079a                	slli	a5,a5,0x6
ffffffffc0202804:	953e                	add	a0,a0,a5
ffffffffc0202806:	100027f3          	csrr	a5,sstatus
ffffffffc020280a:	8b89                	andi	a5,a5,2
ffffffffc020280c:	2e079e63          	bnez	a5,ffffffffc0202b08 <pmm_init+0x674>
        pmm_manager->free_pages(base, n);
ffffffffc0202810:	000b3783          	ld	a5,0(s6)
ffffffffc0202814:	4585                	li	a1,1
ffffffffc0202816:	739c                	ld	a5,32(a5)
ffffffffc0202818:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc020281a:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc020281e:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202820:	078a                	slli	a5,a5,0x2
ffffffffc0202822:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202824:	3ce7f363          	bgeu	a5,a4,ffffffffc0202bea <pmm_init+0x756>
    return &pages[PPN(pa) - nbase];
ffffffffc0202828:	000bb503          	ld	a0,0(s7)
ffffffffc020282c:	fff80737          	lui	a4,0xfff80
ffffffffc0202830:	97ba                	add	a5,a5,a4
ffffffffc0202832:	079a                	slli	a5,a5,0x6
ffffffffc0202834:	953e                	add	a0,a0,a5
ffffffffc0202836:	100027f3          	csrr	a5,sstatus
ffffffffc020283a:	8b89                	andi	a5,a5,2
ffffffffc020283c:	2a079a63          	bnez	a5,ffffffffc0202af0 <pmm_init+0x65c>
ffffffffc0202840:	000b3783          	ld	a5,0(s6)
ffffffffc0202844:	4585                	li	a1,1
ffffffffc0202846:	739c                	ld	a5,32(a5)
ffffffffc0202848:	9782                	jalr	a5
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc020284a:	00093783          	ld	a5,0(s2)
ffffffffc020284e:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd6246c>
    asm volatile("sfence.vma");
ffffffffc0202852:	12000073          	sfence.vma
ffffffffc0202856:	100027f3          	csrr	a5,sstatus
ffffffffc020285a:	8b89                	andi	a5,a5,2
ffffffffc020285c:	28079063          	bnez	a5,ffffffffc0202adc <pmm_init+0x648>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202860:	000b3783          	ld	a5,0(s6)
ffffffffc0202864:	779c                	ld	a5,40(a5)
ffffffffc0202866:	9782                	jalr	a5
ffffffffc0202868:	8a2a                	mv	s4,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc020286a:	41441263          	bne	s0,s4,ffffffffc0202c6e <pmm_init+0x7da>

    cprintf("check_pgdir() succeeded!\n");
ffffffffc020286e:	00004517          	auipc	a0,0x4
ffffffffc0202872:	0f250513          	addi	a0,a0,242 # ffffffffc0206960 <default_pmm_manager+0x590>
ffffffffc0202876:	91ffd0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc020287a:	100027f3          	csrr	a5,sstatus
ffffffffc020287e:	8b89                	andi	a5,a5,2
ffffffffc0202880:	24079463          	bnez	a5,ffffffffc0202ac8 <pmm_init+0x634>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202884:	000b3783          	ld	a5,0(s6)
ffffffffc0202888:	779c                	ld	a5,40(a5)
ffffffffc020288a:	9782                	jalr	a5
ffffffffc020288c:	8c2a                	mv	s8,a0
    pte_t *ptep;
    int i;

    nr_free_store = nr_free_pages();

    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc020288e:	6098                	ld	a4,0(s1)
ffffffffc0202890:	c0200437          	lui	s0,0xc0200
    {
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202894:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202896:	00c71793          	slli	a5,a4,0xc
ffffffffc020289a:	6a05                	lui	s4,0x1
ffffffffc020289c:	02f47c63          	bgeu	s0,a5,ffffffffc02028d4 <pmm_init+0x440>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc02028a0:	00c45793          	srli	a5,s0,0xc
ffffffffc02028a4:	00093503          	ld	a0,0(s2)
ffffffffc02028a8:	32e7f463          	bgeu	a5,a4,ffffffffc0202bd0 <pmm_init+0x73c>
ffffffffc02028ac:	0009b583          	ld	a1,0(s3)
ffffffffc02028b0:	4601                	li	a2,0
ffffffffc02028b2:	95a2                	add	a1,a1,s0
ffffffffc02028b4:	e60ff0ef          	jal	ra,ffffffffc0201f14 <get_pte>
ffffffffc02028b8:	2e050c63          	beqz	a0,ffffffffc0202bb0 <pmm_init+0x71c>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc02028bc:	611c                	ld	a5,0(a0)
ffffffffc02028be:	078a                	slli	a5,a5,0x2
ffffffffc02028c0:	0157f7b3          	and	a5,a5,s5
ffffffffc02028c4:	2c879663          	bne	a5,s0,ffffffffc0202b90 <pmm_init+0x6fc>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc02028c8:	6098                	ld	a4,0(s1)
ffffffffc02028ca:	9452                	add	s0,s0,s4
ffffffffc02028cc:	00c71793          	slli	a5,a4,0xc
ffffffffc02028d0:	fcf468e3          	bltu	s0,a5,ffffffffc02028a0 <pmm_init+0x40c>
    }

    assert(boot_pgdir_va[0] == 0);
ffffffffc02028d4:	00093783          	ld	a5,0(s2)
ffffffffc02028d8:	639c                	ld	a5,0(a5)
ffffffffc02028da:	3a079a63          	bnez	a5,ffffffffc0202c8e <pmm_init+0x7fa>
ffffffffc02028de:	100027f3          	csrr	a5,sstatus
ffffffffc02028e2:	8b89                	andi	a5,a5,2
ffffffffc02028e4:	22079e63          	bnez	a5,ffffffffc0202b20 <pmm_init+0x68c>
        page = pmm_manager->alloc_pages(n);
ffffffffc02028e8:	000b3783          	ld	a5,0(s6)
ffffffffc02028ec:	4505                	li	a0,1
ffffffffc02028ee:	6f9c                	ld	a5,24(a5)
ffffffffc02028f0:	9782                	jalr	a5
ffffffffc02028f2:	8a2a                	mv	s4,a0

    struct Page *p;
    p = alloc_page();
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc02028f4:	00093503          	ld	a0,0(s2)
ffffffffc02028f8:	4699                	li	a3,6
ffffffffc02028fa:	10000613          	li	a2,256
ffffffffc02028fe:	85d2                	mv	a1,s4
ffffffffc0202900:	a79ff0ef          	jal	ra,ffffffffc0202378 <page_insert>
ffffffffc0202904:	40051563          	bnez	a0,ffffffffc0202d0e <pmm_init+0x87a>
    assert(page_ref(p) == 1);
ffffffffc0202908:	000a2703          	lw	a4,0(s4) # 1000 <_binary_obj___user_softint_out_size-0x8098>
ffffffffc020290c:	4785                	li	a5,1
ffffffffc020290e:	3ef71063          	bne	a4,a5,ffffffffc0202cee <pmm_init+0x85a>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202912:	00093503          	ld	a0,0(s2)
ffffffffc0202916:	6405                	lui	s0,0x1
ffffffffc0202918:	4699                	li	a3,6
ffffffffc020291a:	10040613          	addi	a2,s0,256 # 1100 <_binary_obj___user_softint_out_size-0x7f98>
ffffffffc020291e:	85d2                	mv	a1,s4
ffffffffc0202920:	a59ff0ef          	jal	ra,ffffffffc0202378 <page_insert>
ffffffffc0202924:	3a051563          	bnez	a0,ffffffffc0202cce <pmm_init+0x83a>
    assert(page_ref(p) == 2);
ffffffffc0202928:	000a2703          	lw	a4,0(s4)
ffffffffc020292c:	4789                	li	a5,2
ffffffffc020292e:	38f71063          	bne	a4,a5,ffffffffc0202cae <pmm_init+0x81a>

    const char *str = "ucore: Hello world!!";
    strcpy((void *)0x100, str);
ffffffffc0202932:	00004597          	auipc	a1,0x4
ffffffffc0202936:	17658593          	addi	a1,a1,374 # ffffffffc0206aa8 <default_pmm_manager+0x6d8>
ffffffffc020293a:	10000513          	li	a0,256
ffffffffc020293e:	44d020ef          	jal	ra,ffffffffc020558a <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202942:	10040593          	addi	a1,s0,256
ffffffffc0202946:	10000513          	li	a0,256
ffffffffc020294a:	453020ef          	jal	ra,ffffffffc020559c <strcmp>
ffffffffc020294e:	30051063          	bnez	a0,ffffffffc0202c4e <pmm_init+0x7ba>
    return page - pages + nbase;
ffffffffc0202952:	000bb683          	ld	a3,0(s7)
ffffffffc0202956:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc020295a:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc020295c:	40da06b3          	sub	a3,s4,a3
ffffffffc0202960:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0202962:	609c                	ld	a5,0(s1)
    return page - pages + nbase;
ffffffffc0202964:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0202966:	8031                	srli	s0,s0,0xc
ffffffffc0202968:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc020296c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020296e:	6af77163          	bgeu	a4,a5,ffffffffc0203010 <pmm_init+0xb7c>

    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202972:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202976:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc020297a:	96be                	add	a3,a3,a5
ffffffffc020297c:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202980:	3d5020ef          	jal	ra,ffffffffc0205554 <strlen>
ffffffffc0202984:	2a051563          	bnez	a0,ffffffffc0202c2e <pmm_init+0x79a>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202988:	00093a83          	ld	s5,0(s2)
    if (PPN(pa) >= npage)
ffffffffc020298c:	609c                	ld	a5,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc020298e:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fd6246c>
ffffffffc0202992:	068a                	slli	a3,a3,0x2
ffffffffc0202994:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202996:	24f6fa63          	bgeu	a3,a5,ffffffffc0202bea <pmm_init+0x756>
    return KADDR(page2pa(page));
ffffffffc020299a:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc020299c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020299e:	66f47963          	bgeu	s0,a5,ffffffffc0203010 <pmm_init+0xb7c>
ffffffffc02029a2:	0009b403          	ld	s0,0(s3)
ffffffffc02029a6:	9436                	add	s0,s0,a3
ffffffffc02029a8:	100027f3          	csrr	a5,sstatus
ffffffffc02029ac:	8b89                	andi	a5,a5,2
ffffffffc02029ae:	1c079663          	bnez	a5,ffffffffc0202b7a <pmm_init+0x6e6>
        pmm_manager->free_pages(base, n);
ffffffffc02029b2:	000b3783          	ld	a5,0(s6)
ffffffffc02029b6:	4585                	li	a1,1
ffffffffc02029b8:	8552                	mv	a0,s4
ffffffffc02029ba:	739c                	ld	a5,32(a5)
ffffffffc02029bc:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc02029be:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc02029c0:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc02029c2:	078a                	slli	a5,a5,0x2
ffffffffc02029c4:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02029c6:	22e7f263          	bgeu	a5,a4,ffffffffc0202bea <pmm_init+0x756>
    return &pages[PPN(pa) - nbase];
ffffffffc02029ca:	000bb503          	ld	a0,0(s7)
ffffffffc02029ce:	fff80737          	lui	a4,0xfff80
ffffffffc02029d2:	97ba                	add	a5,a5,a4
ffffffffc02029d4:	079a                	slli	a5,a5,0x6
ffffffffc02029d6:	953e                	add	a0,a0,a5
ffffffffc02029d8:	100027f3          	csrr	a5,sstatus
ffffffffc02029dc:	8b89                	andi	a5,a5,2
ffffffffc02029de:	18079263          	bnez	a5,ffffffffc0202b62 <pmm_init+0x6ce>
ffffffffc02029e2:	000b3783          	ld	a5,0(s6)
ffffffffc02029e6:	4585                	li	a1,1
ffffffffc02029e8:	739c                	ld	a5,32(a5)
ffffffffc02029ea:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc02029ec:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc02029f0:	6098                	ld	a4,0(s1)
    return pa2page(PDE_ADDR(pde));
ffffffffc02029f2:	078a                	slli	a5,a5,0x2
ffffffffc02029f4:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02029f6:	1ee7fa63          	bgeu	a5,a4,ffffffffc0202bea <pmm_init+0x756>
    return &pages[PPN(pa) - nbase];
ffffffffc02029fa:	000bb503          	ld	a0,0(s7)
ffffffffc02029fe:	fff80737          	lui	a4,0xfff80
ffffffffc0202a02:	97ba                	add	a5,a5,a4
ffffffffc0202a04:	079a                	slli	a5,a5,0x6
ffffffffc0202a06:	953e                	add	a0,a0,a5
ffffffffc0202a08:	100027f3          	csrr	a5,sstatus
ffffffffc0202a0c:	8b89                	andi	a5,a5,2
ffffffffc0202a0e:	12079e63          	bnez	a5,ffffffffc0202b4a <pmm_init+0x6b6>
ffffffffc0202a12:	000b3783          	ld	a5,0(s6)
ffffffffc0202a16:	4585                	li	a1,1
ffffffffc0202a18:	739c                	ld	a5,32(a5)
ffffffffc0202a1a:	9782                	jalr	a5
    free_page(p);
    free_page(pde2page(pd0[0]));
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202a1c:	00093783          	ld	a5,0(s2)
ffffffffc0202a20:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0202a24:	12000073          	sfence.vma
ffffffffc0202a28:	100027f3          	csrr	a5,sstatus
ffffffffc0202a2c:	8b89                	andi	a5,a5,2
ffffffffc0202a2e:	10079463          	bnez	a5,ffffffffc0202b36 <pmm_init+0x6a2>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202a32:	000b3783          	ld	a5,0(s6)
ffffffffc0202a36:	779c                	ld	a5,40(a5)
ffffffffc0202a38:	9782                	jalr	a5
ffffffffc0202a3a:	842a                	mv	s0,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202a3c:	1a8c1963          	bne	s8,s0,ffffffffc0202bee <pmm_init+0x75a>

    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc0202a40:	00004517          	auipc	a0,0x4
ffffffffc0202a44:	0e050513          	addi	a0,a0,224 # ffffffffc0206b20 <default_pmm_manager+0x750>
ffffffffc0202a48:	f4cfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0202a4c:	7406                	ld	s0,96(sp)
ffffffffc0202a4e:	70a6                	ld	ra,104(sp)
ffffffffc0202a50:	64e6                	ld	s1,88(sp)
ffffffffc0202a52:	6946                	ld	s2,80(sp)
ffffffffc0202a54:	69a6                	ld	s3,72(sp)
ffffffffc0202a56:	6a06                	ld	s4,64(sp)
ffffffffc0202a58:	7ae2                	ld	s5,56(sp)
ffffffffc0202a5a:	7b42                	ld	s6,48(sp)
ffffffffc0202a5c:	7ba2                	ld	s7,40(sp)
ffffffffc0202a5e:	7c02                	ld	s8,32(sp)
ffffffffc0202a60:	6ce2                	ld	s9,24(sp)
ffffffffc0202a62:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc0202a64:	9dcff06f          	j	ffffffffc0201c40 <kmalloc_init>
    if (PPN(pa) >= npage)
ffffffffc0202a68:	00c7d713          	srli	a4,a5,0xc
ffffffffc0202a6c:	16b77f63          	bgeu	a4,a1,ffffffffc0202bea <pmm_init+0x756>
    pmm_manager->init_memmap(base, n);
ffffffffc0202a70:	000b3603          	ld	a2,0(s6)
        size_t n = (free_end_pa - free_start_pa) / PGSIZE;
ffffffffc0202a74:	8c1d                	sub	s0,s0,a5
    return &pages[PPN(pa) - nbase];
ffffffffc0202a76:	974a                	add	a4,a4,s2
    pmm_manager->init_memmap(base, n);
ffffffffc0202a78:	6a1c                	ld	a5,16(a2)
ffffffffc0202a7a:	00671513          	slli	a0,a4,0x6
ffffffffc0202a7e:	00c45593          	srli	a1,s0,0xc
ffffffffc0202a82:	9536                	add	a0,a0,a3
ffffffffc0202a84:	9782                	jalr	a5
}
ffffffffc0202a86:	b60d                	j	ffffffffc02025a8 <pmm_init+0x114>
        intr_disable();
ffffffffc0202a88:	eedfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202a8c:	000b3783          	ld	a5,0(s6)
ffffffffc0202a90:	4505                	li	a0,1
ffffffffc0202a92:	6f9c                	ld	a5,24(a5)
ffffffffc0202a94:	9782                	jalr	a5
ffffffffc0202a96:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202a98:	ed7fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202a9c:	b181                	j	ffffffffc02026dc <pmm_init+0x248>
        intr_disable();
ffffffffc0202a9e:	ed7fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202aa2:	000b3783          	ld	a5,0(s6)
ffffffffc0202aa6:	4505                	li	a0,1
ffffffffc0202aa8:	6f9c                	ld	a5,24(a5)
ffffffffc0202aaa:	9782                	jalr	a5
ffffffffc0202aac:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202aae:	ec1fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202ab2:	b659                	j	ffffffffc0202638 <pmm_init+0x1a4>
        intr_disable();
ffffffffc0202ab4:	ec1fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202ab8:	000b3783          	ld	a5,0(s6)
ffffffffc0202abc:	779c                	ld	a5,40(a5)
ffffffffc0202abe:	9782                	jalr	a5
ffffffffc0202ac0:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202ac2:	eadfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202ac6:	be15                	j	ffffffffc02025fa <pmm_init+0x166>
        intr_disable();
ffffffffc0202ac8:	eadfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202acc:	000b3783          	ld	a5,0(s6)
ffffffffc0202ad0:	779c                	ld	a5,40(a5)
ffffffffc0202ad2:	9782                	jalr	a5
ffffffffc0202ad4:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202ad6:	e99fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202ada:	bb55                	j	ffffffffc020288e <pmm_init+0x3fa>
        intr_disable();
ffffffffc0202adc:	e99fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202ae0:	000b3783          	ld	a5,0(s6)
ffffffffc0202ae4:	779c                	ld	a5,40(a5)
ffffffffc0202ae6:	9782                	jalr	a5
ffffffffc0202ae8:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202aea:	e85fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202aee:	bbb5                	j	ffffffffc020286a <pmm_init+0x3d6>
ffffffffc0202af0:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202af2:	e83fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202af6:	000b3783          	ld	a5,0(s6)
ffffffffc0202afa:	6522                	ld	a0,8(sp)
ffffffffc0202afc:	4585                	li	a1,1
ffffffffc0202afe:	739c                	ld	a5,32(a5)
ffffffffc0202b00:	9782                	jalr	a5
        intr_enable();
ffffffffc0202b02:	e6dfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202b06:	b391                	j	ffffffffc020284a <pmm_init+0x3b6>
ffffffffc0202b08:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202b0a:	e6bfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202b0e:	000b3783          	ld	a5,0(s6)
ffffffffc0202b12:	6522                	ld	a0,8(sp)
ffffffffc0202b14:	4585                	li	a1,1
ffffffffc0202b16:	739c                	ld	a5,32(a5)
ffffffffc0202b18:	9782                	jalr	a5
        intr_enable();
ffffffffc0202b1a:	e55fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202b1e:	b9f5                	j	ffffffffc020281a <pmm_init+0x386>
        intr_disable();
ffffffffc0202b20:	e55fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202b24:	000b3783          	ld	a5,0(s6)
ffffffffc0202b28:	4505                	li	a0,1
ffffffffc0202b2a:	6f9c                	ld	a5,24(a5)
ffffffffc0202b2c:	9782                	jalr	a5
ffffffffc0202b2e:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202b30:	e3ffd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202b34:	b3c1                	j	ffffffffc02028f4 <pmm_init+0x460>
        intr_disable();
ffffffffc0202b36:	e3ffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202b3a:	000b3783          	ld	a5,0(s6)
ffffffffc0202b3e:	779c                	ld	a5,40(a5)
ffffffffc0202b40:	9782                	jalr	a5
ffffffffc0202b42:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202b44:	e2bfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202b48:	bdd5                	j	ffffffffc0202a3c <pmm_init+0x5a8>
ffffffffc0202b4a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202b4c:	e29fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202b50:	000b3783          	ld	a5,0(s6)
ffffffffc0202b54:	6522                	ld	a0,8(sp)
ffffffffc0202b56:	4585                	li	a1,1
ffffffffc0202b58:	739c                	ld	a5,32(a5)
ffffffffc0202b5a:	9782                	jalr	a5
        intr_enable();
ffffffffc0202b5c:	e13fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202b60:	bd75                	j	ffffffffc0202a1c <pmm_init+0x588>
ffffffffc0202b62:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202b64:	e11fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202b68:	000b3783          	ld	a5,0(s6)
ffffffffc0202b6c:	6522                	ld	a0,8(sp)
ffffffffc0202b6e:	4585                	li	a1,1
ffffffffc0202b70:	739c                	ld	a5,32(a5)
ffffffffc0202b72:	9782                	jalr	a5
        intr_enable();
ffffffffc0202b74:	dfbfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202b78:	bd95                	j	ffffffffc02029ec <pmm_init+0x558>
        intr_disable();
ffffffffc0202b7a:	dfbfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202b7e:	000b3783          	ld	a5,0(s6)
ffffffffc0202b82:	4585                	li	a1,1
ffffffffc0202b84:	8552                	mv	a0,s4
ffffffffc0202b86:	739c                	ld	a5,32(a5)
ffffffffc0202b88:	9782                	jalr	a5
        intr_enable();
ffffffffc0202b8a:	de5fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202b8e:	bd05                	j	ffffffffc02029be <pmm_init+0x52a>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202b90:	00004697          	auipc	a3,0x4
ffffffffc0202b94:	e3068693          	addi	a3,a3,-464 # ffffffffc02069c0 <default_pmm_manager+0x5f0>
ffffffffc0202b98:	00003617          	auipc	a2,0x3
ffffffffc0202b9c:	48860613          	addi	a2,a2,1160 # ffffffffc0206020 <commands+0x798>
ffffffffc0202ba0:	25a00593          	li	a1,602
ffffffffc0202ba4:	00004517          	auipc	a0,0x4
ffffffffc0202ba8:	97c50513          	addi	a0,a0,-1668 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202bac:	8a3fd0ef          	jal	ra,ffffffffc020044e <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202bb0:	00004697          	auipc	a3,0x4
ffffffffc0202bb4:	dd068693          	addi	a3,a3,-560 # ffffffffc0206980 <default_pmm_manager+0x5b0>
ffffffffc0202bb8:	00003617          	auipc	a2,0x3
ffffffffc0202bbc:	46860613          	addi	a2,a2,1128 # ffffffffc0206020 <commands+0x798>
ffffffffc0202bc0:	25900593          	li	a1,601
ffffffffc0202bc4:	00004517          	auipc	a0,0x4
ffffffffc0202bc8:	95c50513          	addi	a0,a0,-1700 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202bcc:	883fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202bd0:	86a2                	mv	a3,s0
ffffffffc0202bd2:	00004617          	auipc	a2,0x4
ffffffffc0202bd6:	83660613          	addi	a2,a2,-1994 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0202bda:	25900593          	li	a1,601
ffffffffc0202bde:	00004517          	auipc	a0,0x4
ffffffffc0202be2:	94250513          	addi	a0,a0,-1726 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202be6:	869fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202bea:	a3aff0ef          	jal	ra,ffffffffc0201e24 <pa2page.part.0>
    assert(nr_free_store == nr_free_pages());
ffffffffc0202bee:	00004697          	auipc	a3,0x4
ffffffffc0202bf2:	d4a68693          	addi	a3,a3,-694 # ffffffffc0206938 <default_pmm_manager+0x568>
ffffffffc0202bf6:	00003617          	auipc	a2,0x3
ffffffffc0202bfa:	42a60613          	addi	a2,a2,1066 # ffffffffc0206020 <commands+0x798>
ffffffffc0202bfe:	27400593          	li	a1,628
ffffffffc0202c02:	00004517          	auipc	a0,0x4
ffffffffc0202c06:	91e50513          	addi	a0,a0,-1762 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202c0a:	845fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202c0e:	00004697          	auipc	a3,0x4
ffffffffc0202c12:	b9a68693          	addi	a3,a3,-1126 # ffffffffc02067a8 <default_pmm_manager+0x3d8>
ffffffffc0202c16:	00003617          	auipc	a2,0x3
ffffffffc0202c1a:	40a60613          	addi	a2,a2,1034 # ffffffffc0206020 <commands+0x798>
ffffffffc0202c1e:	22c00593          	li	a1,556
ffffffffc0202c22:	00004517          	auipc	a0,0x4
ffffffffc0202c26:	8fe50513          	addi	a0,a0,-1794 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202c2a:	825fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202c2e:	00004697          	auipc	a3,0x4
ffffffffc0202c32:	eca68693          	addi	a3,a3,-310 # ffffffffc0206af8 <default_pmm_manager+0x728>
ffffffffc0202c36:	00003617          	auipc	a2,0x3
ffffffffc0202c3a:	3ea60613          	addi	a2,a2,1002 # ffffffffc0206020 <commands+0x798>
ffffffffc0202c3e:	26b00593          	li	a1,619
ffffffffc0202c42:	00004517          	auipc	a0,0x4
ffffffffc0202c46:	8de50513          	addi	a0,a0,-1826 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202c4a:	805fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202c4e:	00004697          	auipc	a3,0x4
ffffffffc0202c52:	e7268693          	addi	a3,a3,-398 # ffffffffc0206ac0 <default_pmm_manager+0x6f0>
ffffffffc0202c56:	00003617          	auipc	a2,0x3
ffffffffc0202c5a:	3ca60613          	addi	a2,a2,970 # ffffffffc0206020 <commands+0x798>
ffffffffc0202c5e:	26800593          	li	a1,616
ffffffffc0202c62:	00004517          	auipc	a0,0x4
ffffffffc0202c66:	8be50513          	addi	a0,a0,-1858 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202c6a:	fe4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0202c6e:	00004697          	auipc	a3,0x4
ffffffffc0202c72:	cca68693          	addi	a3,a3,-822 # ffffffffc0206938 <default_pmm_manager+0x568>
ffffffffc0202c76:	00003617          	auipc	a2,0x3
ffffffffc0202c7a:	3aa60613          	addi	a2,a2,938 # ffffffffc0206020 <commands+0x798>
ffffffffc0202c7e:	24a00593          	li	a1,586
ffffffffc0202c82:	00004517          	auipc	a0,0x4
ffffffffc0202c86:	89e50513          	addi	a0,a0,-1890 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202c8a:	fc4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0202c8e:	00004697          	auipc	a3,0x4
ffffffffc0202c92:	d4a68693          	addi	a3,a3,-694 # ffffffffc02069d8 <default_pmm_manager+0x608>
ffffffffc0202c96:	00003617          	auipc	a2,0x3
ffffffffc0202c9a:	38a60613          	addi	a2,a2,906 # ffffffffc0206020 <commands+0x798>
ffffffffc0202c9e:	25d00593          	li	a1,605
ffffffffc0202ca2:	00004517          	auipc	a0,0x4
ffffffffc0202ca6:	87e50513          	addi	a0,a0,-1922 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202caa:	fa4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 2);
ffffffffc0202cae:	00004697          	auipc	a3,0x4
ffffffffc0202cb2:	de268693          	addi	a3,a3,-542 # ffffffffc0206a90 <default_pmm_manager+0x6c0>
ffffffffc0202cb6:	00003617          	auipc	a2,0x3
ffffffffc0202cba:	36a60613          	addi	a2,a2,874 # ffffffffc0206020 <commands+0x798>
ffffffffc0202cbe:	26400593          	li	a1,612
ffffffffc0202cc2:	00004517          	auipc	a0,0x4
ffffffffc0202cc6:	85e50513          	addi	a0,a0,-1954 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202cca:	f84fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202cce:	00004697          	auipc	a3,0x4
ffffffffc0202cd2:	d7a68693          	addi	a3,a3,-646 # ffffffffc0206a48 <default_pmm_manager+0x678>
ffffffffc0202cd6:	00003617          	auipc	a2,0x3
ffffffffc0202cda:	34a60613          	addi	a2,a2,842 # ffffffffc0206020 <commands+0x798>
ffffffffc0202cde:	26300593          	li	a1,611
ffffffffc0202ce2:	00004517          	auipc	a0,0x4
ffffffffc0202ce6:	83e50513          	addi	a0,a0,-1986 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202cea:	f64fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 1);
ffffffffc0202cee:	00004697          	auipc	a3,0x4
ffffffffc0202cf2:	d4268693          	addi	a3,a3,-702 # ffffffffc0206a30 <default_pmm_manager+0x660>
ffffffffc0202cf6:	00003617          	auipc	a2,0x3
ffffffffc0202cfa:	32a60613          	addi	a2,a2,810 # ffffffffc0206020 <commands+0x798>
ffffffffc0202cfe:	26200593          	li	a1,610
ffffffffc0202d02:	00004517          	auipc	a0,0x4
ffffffffc0202d06:	81e50513          	addi	a0,a0,-2018 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202d0a:	f44fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202d0e:	00004697          	auipc	a3,0x4
ffffffffc0202d12:	ce268693          	addi	a3,a3,-798 # ffffffffc02069f0 <default_pmm_manager+0x620>
ffffffffc0202d16:	00003617          	auipc	a2,0x3
ffffffffc0202d1a:	30a60613          	addi	a2,a2,778 # ffffffffc0206020 <commands+0x798>
ffffffffc0202d1e:	26100593          	li	a1,609
ffffffffc0202d22:	00003517          	auipc	a0,0x3
ffffffffc0202d26:	7fe50513          	addi	a0,a0,2046 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202d2a:	f24fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202d2e:	00004697          	auipc	a3,0x4
ffffffffc0202d32:	a4a68693          	addi	a3,a3,-1462 # ffffffffc0206778 <default_pmm_manager+0x3a8>
ffffffffc0202d36:	00003617          	auipc	a2,0x3
ffffffffc0202d3a:	2ea60613          	addi	a2,a2,746 # ffffffffc0206020 <commands+0x798>
ffffffffc0202d3e:	22900593          	li	a1,553
ffffffffc0202d42:	00003517          	auipc	a0,0x3
ffffffffc0202d46:	7de50513          	addi	a0,a0,2014 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202d4a:	f04fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0202d4e:	00004697          	auipc	a3,0x4
ffffffffc0202d52:	96a68693          	addi	a3,a3,-1686 # ffffffffc02066b8 <default_pmm_manager+0x2e8>
ffffffffc0202d56:	00003617          	auipc	a2,0x3
ffffffffc0202d5a:	2ca60613          	addi	a2,a2,714 # ffffffffc0206020 <commands+0x798>
ffffffffc0202d5e:	21c00593          	li	a1,540
ffffffffc0202d62:	00003517          	auipc	a0,0x3
ffffffffc0202d66:	7be50513          	addi	a0,a0,1982 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202d6a:	ee4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202d6e:	00004697          	auipc	a3,0x4
ffffffffc0202d72:	9aa68693          	addi	a3,a3,-1622 # ffffffffc0206718 <default_pmm_manager+0x348>
ffffffffc0202d76:	00003617          	auipc	a2,0x3
ffffffffc0202d7a:	2aa60613          	addi	a2,a2,682 # ffffffffc0206020 <commands+0x798>
ffffffffc0202d7e:	22300593          	li	a1,547
ffffffffc0202d82:	00003517          	auipc	a0,0x3
ffffffffc0202d86:	79e50513          	addi	a0,a0,1950 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202d8a:	ec4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202d8e:	00004697          	auipc	a3,0x4
ffffffffc0202d92:	95a68693          	addi	a3,a3,-1702 # ffffffffc02066e8 <default_pmm_manager+0x318>
ffffffffc0202d96:	00003617          	auipc	a2,0x3
ffffffffc0202d9a:	28a60613          	addi	a2,a2,650 # ffffffffc0206020 <commands+0x798>
ffffffffc0202d9e:	22000593          	li	a1,544
ffffffffc0202da2:	00003517          	auipc	a0,0x3
ffffffffc0202da6:	77e50513          	addi	a0,a0,1918 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202daa:	ea4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 2);
ffffffffc0202dae:	00004697          	auipc	a3,0x4
ffffffffc0202db2:	afa68693          	addi	a3,a3,-1286 # ffffffffc02068a8 <default_pmm_manager+0x4d8>
ffffffffc0202db6:	00003617          	auipc	a2,0x3
ffffffffc0202dba:	26a60613          	addi	a2,a2,618 # ffffffffc0206020 <commands+0x798>
ffffffffc0202dbe:	23400593          	li	a1,564
ffffffffc0202dc2:	00003517          	auipc	a0,0x3
ffffffffc0202dc6:	75e50513          	addi	a0,a0,1886 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202dca:	e84fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202dce:	00004697          	auipc	a3,0x4
ffffffffc0202dd2:	aaa68693          	addi	a3,a3,-1366 # ffffffffc0206878 <default_pmm_manager+0x4a8>
ffffffffc0202dd6:	00003617          	auipc	a2,0x3
ffffffffc0202dda:	24a60613          	addi	a2,a2,586 # ffffffffc0206020 <commands+0x798>
ffffffffc0202dde:	23300593          	li	a1,563
ffffffffc0202de2:	00003517          	auipc	a0,0x3
ffffffffc0202de6:	73e50513          	addi	a0,a0,1854 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202dea:	e64fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 1);
ffffffffc0202dee:	00004697          	auipc	a3,0x4
ffffffffc0202df2:	a7268693          	addi	a3,a3,-1422 # ffffffffc0206860 <default_pmm_manager+0x490>
ffffffffc0202df6:	00003617          	auipc	a2,0x3
ffffffffc0202dfa:	22a60613          	addi	a2,a2,554 # ffffffffc0206020 <commands+0x798>
ffffffffc0202dfe:	23100593          	li	a1,561
ffffffffc0202e02:	00003517          	auipc	a0,0x3
ffffffffc0202e06:	71e50513          	addi	a0,a0,1822 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202e0a:	e44fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0202e0e:	00004697          	auipc	a3,0x4
ffffffffc0202e12:	86a68693          	addi	a3,a3,-1942 # ffffffffc0206678 <default_pmm_manager+0x2a8>
ffffffffc0202e16:	00003617          	auipc	a2,0x3
ffffffffc0202e1a:	20a60613          	addi	a2,a2,522 # ffffffffc0206020 <commands+0x798>
ffffffffc0202e1e:	21b00593          	li	a1,539
ffffffffc0202e22:	00003517          	auipc	a0,0x3
ffffffffc0202e26:	6fe50513          	addi	a0,a0,1790 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202e2a:	e24fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_W);
ffffffffc0202e2e:	00004697          	auipc	a3,0x4
ffffffffc0202e32:	a0268693          	addi	a3,a3,-1534 # ffffffffc0206830 <default_pmm_manager+0x460>
ffffffffc0202e36:	00003617          	auipc	a2,0x3
ffffffffc0202e3a:	1ea60613          	addi	a2,a2,490 # ffffffffc0206020 <commands+0x798>
ffffffffc0202e3e:	22f00593          	li	a1,559
ffffffffc0202e42:	00003517          	auipc	a0,0x3
ffffffffc0202e46:	6de50513          	addi	a0,a0,1758 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202e4a:	e04fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_U);
ffffffffc0202e4e:	00004697          	auipc	a3,0x4
ffffffffc0202e52:	9d268693          	addi	a3,a3,-1582 # ffffffffc0206820 <default_pmm_manager+0x450>
ffffffffc0202e56:	00003617          	auipc	a2,0x3
ffffffffc0202e5a:	1ca60613          	addi	a2,a2,458 # ffffffffc0206020 <commands+0x798>
ffffffffc0202e5e:	22e00593          	li	a1,558
ffffffffc0202e62:	00003517          	auipc	a0,0x3
ffffffffc0202e66:	6be50513          	addi	a0,a0,1726 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202e6a:	de4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202e6e:	00004697          	auipc	a3,0x4
ffffffffc0202e72:	97a68693          	addi	a3,a3,-1670 # ffffffffc02067e8 <default_pmm_manager+0x418>
ffffffffc0202e76:	00003617          	auipc	a2,0x3
ffffffffc0202e7a:	1aa60613          	addi	a2,a2,426 # ffffffffc0206020 <commands+0x798>
ffffffffc0202e7e:	22d00593          	li	a1,557
ffffffffc0202e82:	00003517          	auipc	a0,0x3
ffffffffc0202e86:	69e50513          	addi	a0,a0,1694 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202e8a:	dc4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0202e8e:	00004697          	auipc	a3,0x4
ffffffffc0202e92:	8d268693          	addi	a3,a3,-1838 # ffffffffc0206760 <default_pmm_manager+0x390>
ffffffffc0202e96:	00003617          	auipc	a2,0x3
ffffffffc0202e9a:	18a60613          	addi	a2,a2,394 # ffffffffc0206020 <commands+0x798>
ffffffffc0202e9e:	23b00593          	li	a1,571
ffffffffc0202ea2:	00003517          	auipc	a0,0x3
ffffffffc0202ea6:	67e50513          	addi	a0,a0,1662 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202eaa:	da4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202eae:	00004697          	auipc	a3,0x4
ffffffffc0202eb2:	a2a68693          	addi	a3,a3,-1494 # ffffffffc02068d8 <default_pmm_manager+0x508>
ffffffffc0202eb6:	00003617          	auipc	a2,0x3
ffffffffc0202eba:	16a60613          	addi	a2,a2,362 # ffffffffc0206020 <commands+0x798>
ffffffffc0202ebe:	23800593          	li	a1,568
ffffffffc0202ec2:	00003517          	auipc	a0,0x3
ffffffffc0202ec6:	65e50513          	addi	a0,a0,1630 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202eca:	d84fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0202ece:	00004697          	auipc	a3,0x4
ffffffffc0202ed2:	87a68693          	addi	a3,a3,-1926 # ffffffffc0206748 <default_pmm_manager+0x378>
ffffffffc0202ed6:	00003617          	auipc	a2,0x3
ffffffffc0202eda:	14a60613          	addi	a2,a2,330 # ffffffffc0206020 <commands+0x798>
ffffffffc0202ede:	23700593          	li	a1,567
ffffffffc0202ee2:	00003517          	auipc	a0,0x3
ffffffffc0202ee6:	63e50513          	addi	a0,a0,1598 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202eea:	d64fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202eee:	00004697          	auipc	a3,0x4
ffffffffc0202ef2:	8fa68693          	addi	a3,a3,-1798 # ffffffffc02067e8 <default_pmm_manager+0x418>
ffffffffc0202ef6:	00003617          	auipc	a2,0x3
ffffffffc0202efa:	12a60613          	addi	a2,a2,298 # ffffffffc0206020 <commands+0x798>
ffffffffc0202efe:	23600593          	li	a1,566
ffffffffc0202f02:	00003517          	auipc	a0,0x3
ffffffffc0202f06:	61e50513          	addi	a0,a0,1566 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202f0a:	d44fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0202f0e:	00004697          	auipc	a3,0x4
ffffffffc0202f12:	9b268693          	addi	a3,a3,-1614 # ffffffffc02068c0 <default_pmm_manager+0x4f0>
ffffffffc0202f16:	00003617          	auipc	a2,0x3
ffffffffc0202f1a:	10a60613          	addi	a2,a2,266 # ffffffffc0206020 <commands+0x798>
ffffffffc0202f1e:	23500593          	li	a1,565
ffffffffc0202f22:	00003517          	auipc	a0,0x3
ffffffffc0202f26:	5fe50513          	addi	a0,a0,1534 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202f2a:	d24fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0202f2e:	00004697          	auipc	a3,0x4
ffffffffc0202f32:	99268693          	addi	a3,a3,-1646 # ffffffffc02068c0 <default_pmm_manager+0x4f0>
ffffffffc0202f36:	00003617          	auipc	a2,0x3
ffffffffc0202f3a:	0ea60613          	addi	a2,a2,234 # ffffffffc0206020 <commands+0x798>
ffffffffc0202f3e:	24000593          	li	a1,576
ffffffffc0202f42:	00003517          	auipc	a0,0x3
ffffffffc0202f46:	5de50513          	addi	a0,a0,1502 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202f4a:	d04fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 0);
ffffffffc0202f4e:	00004697          	auipc	a3,0x4
ffffffffc0202f52:	9a268693          	addi	a3,a3,-1630 # ffffffffc02068f0 <default_pmm_manager+0x520>
ffffffffc0202f56:	00003617          	auipc	a2,0x3
ffffffffc0202f5a:	0ca60613          	addi	a2,a2,202 # ffffffffc0206020 <commands+0x798>
ffffffffc0202f5e:	23f00593          	li	a1,575
ffffffffc0202f62:	00003517          	auipc	a0,0x3
ffffffffc0202f66:	5be50513          	addi	a0,a0,1470 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202f6a:	ce4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0202f6e:	00004697          	auipc	a3,0x4
ffffffffc0202f72:	95268693          	addi	a3,a3,-1710 # ffffffffc02068c0 <default_pmm_manager+0x4f0>
ffffffffc0202f76:	00003617          	auipc	a2,0x3
ffffffffc0202f7a:	0aa60613          	addi	a2,a2,170 # ffffffffc0206020 <commands+0x798>
ffffffffc0202f7e:	23c00593          	li	a1,572
ffffffffc0202f82:	00003517          	auipc	a0,0x3
ffffffffc0202f86:	59e50513          	addi	a0,a0,1438 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202f8a:	cc4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0202f8e:	00003697          	auipc	a3,0x3
ffffffffc0202f92:	7ba68693          	addi	a3,a3,1978 # ffffffffc0206748 <default_pmm_manager+0x378>
ffffffffc0202f96:	00003617          	auipc	a2,0x3
ffffffffc0202f9a:	08a60613          	addi	a2,a2,138 # ffffffffc0206020 <commands+0x798>
ffffffffc0202f9e:	22400593          	li	a1,548
ffffffffc0202fa2:	00003517          	auipc	a0,0x3
ffffffffc0202fa6:	57e50513          	addi	a0,a0,1406 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202faa:	ca4fd0ef          	jal	ra,ffffffffc020044e <__panic>
    uintptr_t pages_pa = PADDR((uintptr_t)pages);
ffffffffc0202fae:	00003617          	auipc	a2,0x3
ffffffffc0202fb2:	50260613          	addi	a2,a2,1282 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0202fb6:	08b00593          	li	a1,139
ffffffffc0202fba:	00003517          	auipc	a0,0x3
ffffffffc0202fbe:	56650513          	addi	a0,a0,1382 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202fc2:	c8cfd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: physical memory range too small");
ffffffffc0202fc6:	00003617          	auipc	a2,0x3
ffffffffc0202fca:	5fa60613          	addi	a2,a2,1530 # ffffffffc02065c0 <default_pmm_manager+0x1f0>
ffffffffc0202fce:	07400593          	li	a1,116
ffffffffc0202fd2:	00003517          	auipc	a0,0x3
ffffffffc0202fd6:	54e50513          	addi	a0,a0,1358 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202fda:	c74fd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202fde:	86d6                	mv	a3,s5
ffffffffc0202fe0:	00003617          	auipc	a2,0x3
ffffffffc0202fe4:	42860613          	addi	a2,a2,1064 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0202fe8:	22800593          	li	a1,552
ffffffffc0202fec:	00003517          	auipc	a0,0x3
ffffffffc0202ff0:	53450513          	addi	a0,a0,1332 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0202ff4:	c5afd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202ff8:	00003617          	auipc	a2,0x3
ffffffffc0202ffc:	41060613          	addi	a2,a2,1040 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0203000:	22700593          	li	a1,551
ffffffffc0203004:	00003517          	auipc	a0,0x3
ffffffffc0203008:	51c50513          	addi	a0,a0,1308 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020300c:	c42fd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0203010:	00003617          	auipc	a2,0x3
ffffffffc0203014:	3f860613          	addi	a2,a2,1016 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0203018:	07600593          	li	a1,118
ffffffffc020301c:	00003517          	auipc	a0,0x3
ffffffffc0203020:	41450513          	addi	a0,a0,1044 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0203024:	c2afd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0203028:	00004697          	auipc	a3,0x4
ffffffffc020302c:	8e068693          	addi	a3,a3,-1824 # ffffffffc0206908 <default_pmm_manager+0x538>
ffffffffc0203030:	00003617          	auipc	a2,0x3
ffffffffc0203034:	ff060613          	addi	a2,a2,-16 # ffffffffc0206020 <commands+0x798>
ffffffffc0203038:	24200593          	li	a1,578
ffffffffc020303c:	00003517          	auipc	a0,0x3
ffffffffc0203040:	4e450513          	addi	a0,a0,1252 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0203044:	c0afd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: invalid physical memory information");
ffffffffc0203048:	00003617          	auipc	a2,0x3
ffffffffc020304c:	54860613          	addi	a2,a2,1352 # ffffffffc0206590 <default_pmm_manager+0x1c0>
ffffffffc0203050:	06900593          	li	a1,105
ffffffffc0203054:	00003517          	auipc	a0,0x3
ffffffffc0203058:	4cc50513          	addi	a0,a0,1228 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020305c:	bf2fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0203060:	00003697          	auipc	a3,0x3
ffffffffc0203064:	5f868693          	addi	a3,a3,1528 # ffffffffc0206658 <default_pmm_manager+0x288>
ffffffffc0203068:	00003617          	auipc	a2,0x3
ffffffffc020306c:	fb860613          	addi	a2,a2,-72 # ffffffffc0206020 <commands+0x798>
ffffffffc0203070:	21a00593          	li	a1,538
ffffffffc0203074:	00003517          	auipc	a0,0x3
ffffffffc0203078:	4ac50513          	addi	a0,a0,1196 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020307c:	bd2fd0ef          	jal	ra,ffffffffc020044e <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0203080:	00003617          	auipc	a2,0x3
ffffffffc0203084:	43060613          	addi	a2,a2,1072 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0203088:	0d700593          	li	a1,215
ffffffffc020308c:	00003517          	auipc	a0,0x3
ffffffffc0203090:	49450513          	addi	a0,a0,1172 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0203094:	bbafd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203098:	da9fe0ef          	jal	ra,ffffffffc0201e40 <pte2page.part.0>
    assert(page_ref(p1) == 1);
ffffffffc020309c:	00003697          	auipc	a3,0x3
ffffffffc02030a0:	6c468693          	addi	a3,a3,1732 # ffffffffc0206760 <default_pmm_manager+0x390>
ffffffffc02030a4:	00003617          	auipc	a2,0x3
ffffffffc02030a8:	f7c60613          	addi	a2,a2,-132 # ffffffffc0206020 <commands+0x798>
ffffffffc02030ac:	22500593          	li	a1,549
ffffffffc02030b0:	00003517          	auipc	a0,0x3
ffffffffc02030b4:	47050513          	addi	a0,a0,1136 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc02030b8:	b96fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc02030bc:	00003697          	auipc	a3,0x3
ffffffffc02030c0:	78468693          	addi	a3,a3,1924 # ffffffffc0206840 <default_pmm_manager+0x470>
ffffffffc02030c4:	00003617          	auipc	a2,0x3
ffffffffc02030c8:	f5c60613          	addi	a2,a2,-164 # ffffffffc0206020 <commands+0x798>
ffffffffc02030cc:	23000593          	li	a1,560
ffffffffc02030d0:	00003517          	auipc	a0,0x3
ffffffffc02030d4:	45050513          	addi	a0,a0,1104 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc02030d8:	b76fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02030dc <pgdir_alloc_page>:
{
ffffffffc02030dc:	7179                	addi	sp,sp,-48
ffffffffc02030de:	ec26                	sd	s1,24(sp)
ffffffffc02030e0:	e84a                	sd	s2,16(sp)
ffffffffc02030e2:	e052                	sd	s4,0(sp)
ffffffffc02030e4:	f406                	sd	ra,40(sp)
ffffffffc02030e6:	f022                	sd	s0,32(sp)
ffffffffc02030e8:	e44e                	sd	s3,8(sp)
ffffffffc02030ea:	8a2a                	mv	s4,a0
ffffffffc02030ec:	84ae                	mv	s1,a1
ffffffffc02030ee:	8932                	mv	s2,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02030f0:	100027f3          	csrr	a5,sstatus
ffffffffc02030f4:	8b89                	andi	a5,a5,2
        page = pmm_manager->alloc_pages(n);
ffffffffc02030f6:	0009a997          	auipc	s3,0x9a
ffffffffc02030fa:	a7298993          	addi	s3,s3,-1422 # ffffffffc029cb68 <pmm_manager>
ffffffffc02030fe:	ef8d                	bnez	a5,ffffffffc0203138 <pgdir_alloc_page+0x5c>
ffffffffc0203100:	0009b783          	ld	a5,0(s3)
ffffffffc0203104:	4505                	li	a0,1
ffffffffc0203106:	6f9c                	ld	a5,24(a5)
ffffffffc0203108:	9782                	jalr	a5
ffffffffc020310a:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc020310c:	cc09                	beqz	s0,ffffffffc0203126 <pgdir_alloc_page+0x4a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc020310e:	86ca                	mv	a3,s2
ffffffffc0203110:	8626                	mv	a2,s1
ffffffffc0203112:	85a2                	mv	a1,s0
ffffffffc0203114:	8552                	mv	a0,s4
ffffffffc0203116:	a62ff0ef          	jal	ra,ffffffffc0202378 <page_insert>
ffffffffc020311a:	e915                	bnez	a0,ffffffffc020314e <pgdir_alloc_page+0x72>
        assert(page_ref(page) == 1);
ffffffffc020311c:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc020311e:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc0203120:	4785                	li	a5,1
ffffffffc0203122:	04f71e63          	bne	a4,a5,ffffffffc020317e <pgdir_alloc_page+0xa2>
}
ffffffffc0203126:	70a2                	ld	ra,40(sp)
ffffffffc0203128:	8522                	mv	a0,s0
ffffffffc020312a:	7402                	ld	s0,32(sp)
ffffffffc020312c:	64e2                	ld	s1,24(sp)
ffffffffc020312e:	6942                	ld	s2,16(sp)
ffffffffc0203130:	69a2                	ld	s3,8(sp)
ffffffffc0203132:	6a02                	ld	s4,0(sp)
ffffffffc0203134:	6145                	addi	sp,sp,48
ffffffffc0203136:	8082                	ret
        intr_disable();
ffffffffc0203138:	83dfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020313c:	0009b783          	ld	a5,0(s3)
ffffffffc0203140:	4505                	li	a0,1
ffffffffc0203142:	6f9c                	ld	a5,24(a5)
ffffffffc0203144:	9782                	jalr	a5
ffffffffc0203146:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203148:	827fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020314c:	b7c1                	j	ffffffffc020310c <pgdir_alloc_page+0x30>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020314e:	100027f3          	csrr	a5,sstatus
ffffffffc0203152:	8b89                	andi	a5,a5,2
ffffffffc0203154:	eb89                	bnez	a5,ffffffffc0203166 <pgdir_alloc_page+0x8a>
        pmm_manager->free_pages(base, n);
ffffffffc0203156:	0009b783          	ld	a5,0(s3)
ffffffffc020315a:	8522                	mv	a0,s0
ffffffffc020315c:	4585                	li	a1,1
ffffffffc020315e:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203160:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203162:	9782                	jalr	a5
    if (flag)
ffffffffc0203164:	b7c9                	j	ffffffffc0203126 <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc0203166:	80ffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020316a:	0009b783          	ld	a5,0(s3)
ffffffffc020316e:	8522                	mv	a0,s0
ffffffffc0203170:	4585                	li	a1,1
ffffffffc0203172:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203174:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203176:	9782                	jalr	a5
        intr_enable();
ffffffffc0203178:	ff6fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020317c:	b76d                	j	ffffffffc0203126 <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc020317e:	00004697          	auipc	a3,0x4
ffffffffc0203182:	9c268693          	addi	a3,a3,-1598 # ffffffffc0206b40 <default_pmm_manager+0x770>
ffffffffc0203186:	00003617          	auipc	a2,0x3
ffffffffc020318a:	e9a60613          	addi	a2,a2,-358 # ffffffffc0206020 <commands+0x798>
ffffffffc020318e:	20100593          	li	a1,513
ffffffffc0203192:	00003517          	auipc	a0,0x3
ffffffffc0203196:	38e50513          	addi	a0,a0,910 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020319a:	ab4fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020319e <clear_parent_pte_u>:
}

// clear_parent_pte_u - 清除非叶子页表项的 U 位
void clear_parent_pte_u(pde_t *pgdir, uintptr_t la)
{
    if (!(pgdir[PDX1(la)] & PTE_V))
ffffffffc020319e:	01e5d793          	srli	a5,a1,0x1e
ffffffffc02031a2:	1ff7f793          	andi	a5,a5,511
ffffffffc02031a6:	078e                	slli	a5,a5,0x3
ffffffffc02031a8:	97aa                	add	a5,a5,a0
ffffffffc02031aa:	6398                	ld	a4,0(a5)
ffffffffc02031ac:	00177693          	andi	a3,a4,1
ffffffffc02031b0:	ce85                	beqz	a3,ffffffffc02031e8 <clear_parent_pte_u+0x4a>
    {
        return;
    }
    pgdir[PDX1(la)] &= ~PTE_U;
ffffffffc02031b2:	9b3d                	andi	a4,a4,-17
    pde_t *pd0 = &((pde_t *)KADDR(PDE_ADDR(pgdir[PDX1(la)])))[PDX0(la)];
ffffffffc02031b4:	00271693          	slli	a3,a4,0x2
    pgdir[PDX1(la)] &= ~PTE_U;
ffffffffc02031b8:	e398                	sd	a4,0(a5)
    pde_t *pd0 = &((pde_t *)KADDR(PDE_ADDR(pgdir[PDX1(la)])))[PDX0(la)];
ffffffffc02031ba:	77fd                	lui	a5,0xfffff
ffffffffc02031bc:	8efd                	and	a3,a3,a5
ffffffffc02031be:	00c6d793          	srli	a5,a3,0xc
ffffffffc02031c2:	0009a717          	auipc	a4,0x9a
ffffffffc02031c6:	99673703          	ld	a4,-1642(a4) # ffffffffc029cb58 <npage>
ffffffffc02031ca:	02e7f063          	bgeu	a5,a4,ffffffffc02031ea <clear_parent_pte_u+0x4c>
ffffffffc02031ce:	81d5                	srli	a1,a1,0x15
ffffffffc02031d0:	0009a797          	auipc	a5,0x9a
ffffffffc02031d4:	9a07b783          	ld	a5,-1632(a5) # ffffffffc029cb70 <va_pa_offset>
ffffffffc02031d8:	1ff5f593          	andi	a1,a1,511
ffffffffc02031dc:	96be                	add	a3,a3,a5
ffffffffc02031de:	058e                	slli	a1,a1,0x3
ffffffffc02031e0:	95b6                	add	a1,a1,a3
    *pd0 &= ~PTE_U;
ffffffffc02031e2:	619c                	ld	a5,0(a1)
ffffffffc02031e4:	9bbd                	andi	a5,a5,-17
ffffffffc02031e6:	e19c                	sd	a5,0(a1)
ffffffffc02031e8:	8082                	ret
{
ffffffffc02031ea:	1141                	addi	sp,sp,-16
    pde_t *pd0 = &((pde_t *)KADDR(PDE_ADDR(pgdir[PDX1(la)])))[PDX0(la)];
ffffffffc02031ec:	00003617          	auipc	a2,0x3
ffffffffc02031f0:	21c60613          	addi	a2,a2,540 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc02031f4:	2b900593          	li	a1,697
ffffffffc02031f8:	00003517          	auipc	a0,0x3
ffffffffc02031fc:	32850513          	addi	a0,a0,808 # ffffffffc0206520 <default_pmm_manager+0x150>
{
ffffffffc0203200:	e406                	sd	ra,8(sp)
    pde_t *pd0 = &((pde_t *)KADDR(PDE_ADDR(pgdir[PDX1(la)])))[PDX0(la)];
ffffffffc0203202:	a4cfd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203206 <copy_range>:
{
ffffffffc0203206:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0203208:	00d66733          	or	a4,a2,a3
{
ffffffffc020320c:	f486                	sd	ra,104(sp)
ffffffffc020320e:	f0a2                	sd	s0,96(sp)
ffffffffc0203210:	eca6                	sd	s1,88(sp)
ffffffffc0203212:	e8ca                	sd	s2,80(sp)
ffffffffc0203214:	e4ce                	sd	s3,72(sp)
ffffffffc0203216:	e0d2                	sd	s4,64(sp)
ffffffffc0203218:	fc56                	sd	s5,56(sp)
ffffffffc020321a:	f85a                	sd	s6,48(sp)
ffffffffc020321c:	f45e                	sd	s7,40(sp)
ffffffffc020321e:	f062                	sd	s8,32(sp)
ffffffffc0203220:	ec66                	sd	s9,24(sp)
ffffffffc0203222:	e86a                	sd	s10,16(sp)
ffffffffc0203224:	e46e                	sd	s11,8(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0203226:	1752                	slli	a4,a4,0x34
ffffffffc0203228:	20071d63          	bnez	a4,ffffffffc0203442 <copy_range+0x23c>
    assert(USER_ACCESS(start, end));
ffffffffc020322c:	00200737          	lui	a4,0x200
ffffffffc0203230:	8d32                	mv	s10,a2
ffffffffc0203232:	16e66363          	bltu	a2,a4,ffffffffc0203398 <copy_range+0x192>
ffffffffc0203236:	84b6                	mv	s1,a3
ffffffffc0203238:	16d67063          	bgeu	a2,a3,ffffffffc0203398 <copy_range+0x192>
ffffffffc020323c:	4705                	li	a4,1
ffffffffc020323e:	077e                	slli	a4,a4,0x1f
ffffffffc0203240:	14d76c63          	bltu	a4,a3,ffffffffc0203398 <copy_range+0x192>
ffffffffc0203244:	5afd                	li	s5,-1
ffffffffc0203246:	89aa                	mv	s3,a0
ffffffffc0203248:	892e                	mv	s2,a1
        start += PGSIZE;
ffffffffc020324a:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc020324c:	0009ab97          	auipc	s7,0x9a
ffffffffc0203250:	90cb8b93          	addi	s7,s7,-1780 # ffffffffc029cb58 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0203254:	0009ab17          	auipc	s6,0x9a
ffffffffc0203258:	90cb0b13          	addi	s6,s6,-1780 # ffffffffc029cb60 <pages>
    return KADDR(page2pa(page));
ffffffffc020325c:	00cada93          	srli	s5,s5,0xc
        page = pmm_manager->alloc_pages(n);
ffffffffc0203260:	0009ac97          	auipc	s9,0x9a
ffffffffc0203264:	908c8c93          	addi	s9,s9,-1784 # ffffffffc029cb68 <pmm_manager>
        pte_t *ptep = get_pte(from, start, 0), *nptep;
ffffffffc0203268:	4601                	li	a2,0
ffffffffc020326a:	85ea                	mv	a1,s10
ffffffffc020326c:	854a                	mv	a0,s2
ffffffffc020326e:	ca7fe0ef          	jal	ra,ffffffffc0201f14 <get_pte>
ffffffffc0203272:	842a                	mv	s0,a0
        if (ptep == NULL)
ffffffffc0203274:	cd61                	beqz	a0,ffffffffc020334c <copy_range+0x146>
        if (*ptep & PTE_V)
ffffffffc0203276:	6118                	ld	a4,0(a0)
ffffffffc0203278:	8b05                	andi	a4,a4,1
ffffffffc020327a:	e705                	bnez	a4,ffffffffc02032a2 <copy_range+0x9c>
        start += PGSIZE;
ffffffffc020327c:	9d52                	add	s10,s10,s4
    } while (start != 0 && start < end);
ffffffffc020327e:	fe9d65e3          	bltu	s10,s1,ffffffffc0203268 <copy_range+0x62>
    return 0;
ffffffffc0203282:	4501                	li	a0,0
}
ffffffffc0203284:	70a6                	ld	ra,104(sp)
ffffffffc0203286:	7406                	ld	s0,96(sp)
ffffffffc0203288:	64e6                	ld	s1,88(sp)
ffffffffc020328a:	6946                	ld	s2,80(sp)
ffffffffc020328c:	69a6                	ld	s3,72(sp)
ffffffffc020328e:	6a06                	ld	s4,64(sp)
ffffffffc0203290:	7ae2                	ld	s5,56(sp)
ffffffffc0203292:	7b42                	ld	s6,48(sp)
ffffffffc0203294:	7ba2                	ld	s7,40(sp)
ffffffffc0203296:	7c02                	ld	s8,32(sp)
ffffffffc0203298:	6ce2                	ld	s9,24(sp)
ffffffffc020329a:	6d42                	ld	s10,16(sp)
ffffffffc020329c:	6da2                	ld	s11,8(sp)
ffffffffc020329e:	6165                	addi	sp,sp,112
ffffffffc02032a0:	8082                	ret
            if ((nptep = get_pte(to, start, 1)) == NULL)
ffffffffc02032a2:	4605                	li	a2,1
ffffffffc02032a4:	85ea                	mv	a1,s10
ffffffffc02032a6:	854e                	mv	a0,s3
ffffffffc02032a8:	c6dfe0ef          	jal	ra,ffffffffc0201f14 <get_pte>
ffffffffc02032ac:	c961                	beqz	a0,ffffffffc020337c <copy_range+0x176>
            uint32_t perm = (*ptep & PTE_USER);
ffffffffc02032ae:	6018                	ld	a4,0(s0)
    if (!(pte & PTE_V))
ffffffffc02032b0:	00177693          	andi	a3,a4,1
ffffffffc02032b4:	01f77c13          	andi	s8,a4,31
ffffffffc02032b8:	c6e1                	beqz	a3,ffffffffc0203380 <copy_range+0x17a>
    if (PPN(pa) >= npage)
ffffffffc02032ba:	000bb683          	ld	a3,0(s7)
    return pa2page(PTE_ADDR(pte));
ffffffffc02032be:	070a                	slli	a4,a4,0x2
ffffffffc02032c0:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc02032c2:	16d77463          	bgeu	a4,a3,ffffffffc020342a <copy_range+0x224>
    return &pages[PPN(pa) - nbase];
ffffffffc02032c6:	000b3403          	ld	s0,0(s6)
ffffffffc02032ca:	fff807b7          	lui	a5,0xfff80
ffffffffc02032ce:	973e                	add	a4,a4,a5
ffffffffc02032d0:	071a                	slli	a4,a4,0x6
ffffffffc02032d2:	943a                	add	s0,s0,a4
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02032d4:	10002773          	csrr	a4,sstatus
ffffffffc02032d8:	8b09                	andi	a4,a4,2
ffffffffc02032da:	e751                	bnez	a4,ffffffffc0203366 <copy_range+0x160>
        page = pmm_manager->alloc_pages(n);
ffffffffc02032dc:	000cb703          	ld	a4,0(s9)
ffffffffc02032e0:	4505                	li	a0,1
ffffffffc02032e2:	6f18                	ld	a4,24(a4)
ffffffffc02032e4:	9702                	jalr	a4
ffffffffc02032e6:	8daa                	mv	s11,a0
            assert(npage != NULL);
ffffffffc02032e8:	120d8163          	beqz	s11,ffffffffc020340a <copy_range+0x204>
    return page - pages + nbase;
ffffffffc02032ec:	000b3683          	ld	a3,0(s6)
ffffffffc02032f0:	00080537          	lui	a0,0x80
    return KADDR(page2pa(page));
ffffffffc02032f4:	000bb603          	ld	a2,0(s7)
    return page - pages + nbase;
ffffffffc02032f8:	40dd8733          	sub	a4,s11,a3
ffffffffc02032fc:	8719                	srai	a4,a4,0x6
ffffffffc02032fe:	972a                	add	a4,a4,a0
    return KADDR(page2pa(page));
ffffffffc0203300:	015775b3          	and	a1,a4,s5
    return page2ppn(page) << PGSHIFT;
ffffffffc0203304:	0732                	slli	a4,a4,0xc
    return KADDR(page2pa(page));
ffffffffc0203306:	0ec5f563          	bgeu	a1,a2,ffffffffc02033f0 <copy_range+0x1ea>
    return page - pages + nbase;
ffffffffc020330a:	40d406b3          	sub	a3,s0,a3
    return KADDR(page2pa(page));
ffffffffc020330e:	0009a797          	auipc	a5,0x9a
ffffffffc0203312:	86278793          	addi	a5,a5,-1950 # ffffffffc029cb70 <va_pa_offset>
ffffffffc0203316:	638c                	ld	a1,0(a5)
    return page - pages + nbase;
ffffffffc0203318:	8699                	srai	a3,a3,0x6
ffffffffc020331a:	96aa                	add	a3,a3,a0
    return KADDR(page2pa(page));
ffffffffc020331c:	0156f8b3          	and	a7,a3,s5
ffffffffc0203320:	00b70533          	add	a0,a4,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc0203324:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0203326:	0ac8f963          	bgeu	a7,a2,ffffffffc02033d8 <copy_range+0x1d2>
            memcpy(page2kva(npage), page2kva(page), PGSIZE);
ffffffffc020332a:	95b6                	add	a1,a1,a3
ffffffffc020332c:	6605                	lui	a2,0x1
ffffffffc020332e:	2da020ef          	jal	ra,ffffffffc0205608 <memcpy>
            int ret = page_insert(to, npage, start, perm);
ffffffffc0203332:	86e2                	mv	a3,s8
ffffffffc0203334:	866a                	mv	a2,s10
ffffffffc0203336:	85ee                	mv	a1,s11
ffffffffc0203338:	854e                	mv	a0,s3
ffffffffc020333a:	83eff0ef          	jal	ra,ffffffffc0202378 <page_insert>
            assert(ret == 0);
ffffffffc020333e:	ed2d                	bnez	a0,ffffffffc02033b8 <copy_range+0x1b2>
            clear_parent_pte_u(to, start);
ffffffffc0203340:	85ea                	mv	a1,s10
ffffffffc0203342:	854e                	mv	a0,s3
ffffffffc0203344:	e5bff0ef          	jal	ra,ffffffffc020319e <clear_parent_pte_u>
        start += PGSIZE;
ffffffffc0203348:	9d52                	add	s10,s10,s4
    } while (start != 0 && start < end);
ffffffffc020334a:	bf15                	j	ffffffffc020327e <copy_range+0x78>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc020334c:	00200637          	lui	a2,0x200
ffffffffc0203350:	00cd07b3          	add	a5,s10,a2
ffffffffc0203354:	ffe00637          	lui	a2,0xffe00
ffffffffc0203358:	00c7fd33          	and	s10,a5,a2
    } while (start != 0 && start < end);
ffffffffc020335c:	f20d03e3          	beqz	s10,ffffffffc0203282 <copy_range+0x7c>
ffffffffc0203360:	f09d64e3          	bltu	s10,s1,ffffffffc0203268 <copy_range+0x62>
ffffffffc0203364:	bf39                	j	ffffffffc0203282 <copy_range+0x7c>
        intr_disable();
ffffffffc0203366:	e0efd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020336a:	000cb703          	ld	a4,0(s9)
ffffffffc020336e:	4505                	li	a0,1
ffffffffc0203370:	6f18                	ld	a4,24(a4)
ffffffffc0203372:	9702                	jalr	a4
ffffffffc0203374:	8daa                	mv	s11,a0
        intr_enable();
ffffffffc0203376:	df8fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020337a:	b7bd                	j	ffffffffc02032e8 <copy_range+0xe2>
                return -E_NO_MEM;
ffffffffc020337c:	5571                	li	a0,-4
ffffffffc020337e:	b719                	j	ffffffffc0203284 <copy_range+0x7e>
        panic("pte2page called with invalid pte");
ffffffffc0203380:	00003617          	auipc	a2,0x3
ffffffffc0203384:	17860613          	addi	a2,a2,376 # ffffffffc02064f8 <default_pmm_manager+0x128>
ffffffffc0203388:	08400593          	li	a1,132
ffffffffc020338c:	00003517          	auipc	a0,0x3
ffffffffc0203390:	0a450513          	addi	a0,a0,164 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0203394:	8bafd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0203398:	00003697          	auipc	a3,0x3
ffffffffc020339c:	1c868693          	addi	a3,a3,456 # ffffffffc0206560 <default_pmm_manager+0x190>
ffffffffc02033a0:	00003617          	auipc	a2,0x3
ffffffffc02033a4:	c8060613          	addi	a2,a2,-896 # ffffffffc0206020 <commands+0x798>
ffffffffc02033a8:	18800593          	li	a1,392
ffffffffc02033ac:	00003517          	auipc	a0,0x3
ffffffffc02033b0:	17450513          	addi	a0,a0,372 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc02033b4:	89afd0ef          	jal	ra,ffffffffc020044e <__panic>
            assert(ret == 0);
ffffffffc02033b8:	00003697          	auipc	a3,0x3
ffffffffc02033bc:	7b068693          	addi	a3,a3,1968 # ffffffffc0206b68 <default_pmm_manager+0x798>
ffffffffc02033c0:	00003617          	auipc	a2,0x3
ffffffffc02033c4:	c6060613          	addi	a2,a2,-928 # ffffffffc0206020 <commands+0x798>
ffffffffc02033c8:	19f00593          	li	a1,415
ffffffffc02033cc:	00003517          	auipc	a0,0x3
ffffffffc02033d0:	15450513          	addi	a0,a0,340 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc02033d4:	87afd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc02033d8:	00003617          	auipc	a2,0x3
ffffffffc02033dc:	03060613          	addi	a2,a2,48 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc02033e0:	07600593          	li	a1,118
ffffffffc02033e4:	00003517          	auipc	a0,0x3
ffffffffc02033e8:	04c50513          	addi	a0,a0,76 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc02033ec:	862fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02033f0:	86ba                	mv	a3,a4
ffffffffc02033f2:	00003617          	auipc	a2,0x3
ffffffffc02033f6:	01660613          	addi	a2,a2,22 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc02033fa:	07600593          	li	a1,118
ffffffffc02033fe:	00003517          	auipc	a0,0x3
ffffffffc0203402:	03250513          	addi	a0,a0,50 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0203406:	848fd0ef          	jal	ra,ffffffffc020044e <__panic>
            assert(npage != NULL);
ffffffffc020340a:	00003697          	auipc	a3,0x3
ffffffffc020340e:	74e68693          	addi	a3,a3,1870 # ffffffffc0206b58 <default_pmm_manager+0x788>
ffffffffc0203412:	00003617          	auipc	a2,0x3
ffffffffc0203416:	c0e60613          	addi	a2,a2,-1010 # ffffffffc0206020 <commands+0x798>
ffffffffc020341a:	19c00593          	li	a1,412
ffffffffc020341e:	00003517          	auipc	a0,0x3
ffffffffc0203422:	10250513          	addi	a0,a0,258 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0203426:	828fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc020342a:	00003617          	auipc	a2,0x3
ffffffffc020342e:	0ae60613          	addi	a2,a2,174 # ffffffffc02064d8 <default_pmm_manager+0x108>
ffffffffc0203432:	06e00593          	li	a1,110
ffffffffc0203436:	00003517          	auipc	a0,0x3
ffffffffc020343a:	ffa50513          	addi	a0,a0,-6 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc020343e:	810fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0203442:	00003697          	auipc	a3,0x3
ffffffffc0203446:	0ee68693          	addi	a3,a3,238 # ffffffffc0206530 <default_pmm_manager+0x160>
ffffffffc020344a:	00003617          	auipc	a2,0x3
ffffffffc020344e:	bd660613          	addi	a2,a2,-1066 # ffffffffc0206020 <commands+0x798>
ffffffffc0203452:	18700593          	li	a1,391
ffffffffc0203456:	00003517          	auipc	a0,0x3
ffffffffc020345a:	0ca50513          	addi	a0,a0,202 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020345e:	ff1fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203462 <print_pgdir>:
}

// print_pgdir - 打印当前页表中的有效映射，供 SYS_pgdir 使用
void print_pgdir(void)
{
ffffffffc0203462:	7175                	addi	sp,sp,-144
    cprintf("-------------------- BEGIN --------------------\n");
ffffffffc0203464:	00003517          	auipc	a0,0x3
ffffffffc0203468:	73450513          	addi	a0,a0,1844 # ffffffffc0206b98 <default_pmm_manager+0x7c8>
{
ffffffffc020346c:	e506                	sd	ra,136(sp)
ffffffffc020346e:	e122                	sd	s0,128(sp)
ffffffffc0203470:	fca6                	sd	s1,120(sp)
ffffffffc0203472:	f8ca                	sd	s2,112(sp)
ffffffffc0203474:	f4ce                	sd	s3,104(sp)
ffffffffc0203476:	f0d2                	sd	s4,96(sp)
ffffffffc0203478:	ecd6                	sd	s5,88(sp)
ffffffffc020347a:	e8da                	sd	s6,80(sp)
ffffffffc020347c:	e4de                	sd	s7,72(sp)
ffffffffc020347e:	e0e2                	sd	s8,64(sp)
ffffffffc0203480:	fc66                	sd	s9,56(sp)
ffffffffc0203482:	f86a                	sd	s10,48(sp)
ffffffffc0203484:	f46e                	sd	s11,40(sp)
    cprintf("-------------------- BEGIN --------------------\n");
ffffffffc0203486:	d0ffc0ef          	jal	ra,ffffffffc0200194 <cprintf>

    pde_t *pgdir = boot_pgdir_va;
    if (current != NULL && current->mm != NULL)
ffffffffc020348a:	00099717          	auipc	a4,0x99
ffffffffc020348e:	6ee73703          	ld	a4,1774(a4) # ffffffffc029cb78 <current>
    pde_t *pgdir = boot_pgdir_va;
ffffffffc0203492:	00099797          	auipc	a5,0x99
ffffffffc0203496:	6be7b783          	ld	a5,1726(a5) # ffffffffc029cb50 <boot_pgdir_va>
    if (current != NULL && current->mm != NULL)
ffffffffc020349a:	c701                	beqz	a4,ffffffffc02034a2 <print_pgdir+0x40>
ffffffffc020349c:	7718                	ld	a4,40(a4)
ffffffffc020349e:	c311                	beqz	a4,ffffffffc02034a2 <print_pgdir+0x40>
    {
        pgdir = current->mm->pgdir;
ffffffffc02034a0:	6f1c                	ld	a5,24(a4)
    }

    /* 只遍历用户地址空间可覆盖的前两级表 */
    size_t max_d1 = PDX1(USERTOP) + 1;
    for (size_t i1 = 0; i1 < max_d1; i1++)
ffffffffc02034a2:	ec3e                	sd	a5,24(sp)
{
ffffffffc02034a4:	e802                	sd	zero,16(sp)
                if (!(pte & PTE_V))
                {
                    continue;
                }
                uintptr_t la = PGADDR(i1, i0, i, 0);
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc02034a6:	00003b17          	auipc	s6,0x3
ffffffffc02034aa:	6d2b0b13          	addi	s6,s6,1746 # ffffffffc0206b78 <default_pmm_manager+0x7a8>
ffffffffc02034ae:	00004a97          	auipc	s5,0x4
ffffffffc02034b2:	04aa8a93          	addi	s5,s5,74 # ffffffffc02074f8 <syscalls+0x2c0>
ffffffffc02034b6:	00003a17          	auipc	s4,0x3
ffffffffc02034ba:	6d2a0a13          	addi	s4,s4,1746 # ffffffffc0206b88 <default_pmm_manager+0x7b8>
        pde_t pde1 = pgdir[i1];
ffffffffc02034be:	67e2                	ld	a5,24(sp)
        if (!(pde1 & PTE_V) || (pde1 & (PTE_R | PTE_W | PTE_X)))
ffffffffc02034c0:	4705                	li	a4,1
        pde_t pde1 = pgdir[i1];
ffffffffc02034c2:	639c                	ld	a5,0(a5)
        if (!(pde1 & PTE_V) || (pde1 & (PTE_R | PTE_W | PTE_X)))
ffffffffc02034c4:	00f7f693          	andi	a3,a5,15
ffffffffc02034c8:	04e68263          	beq	a3,a4,ffffffffc020350c <print_pgdir+0xaa>
    for (size_t i1 = 0; i1 < max_d1; i1++)
ffffffffc02034cc:	6742                	ld	a4,16(sp)
ffffffffc02034ce:	66e2                	ld	a3,24(sp)
ffffffffc02034d0:	400007b7          	lui	a5,0x40000
ffffffffc02034d4:	973e                	add	a4,a4,a5
ffffffffc02034d6:	06a1                	addi	a3,a3,8
ffffffffc02034d8:	478d                	li	a5,3
ffffffffc02034da:	e83a                	sd	a4,16(sp)
ffffffffc02034dc:	07fa                	slli	a5,a5,0x1e
ffffffffc02034de:	ec36                	sd	a3,24(sp)
ffffffffc02034e0:	fcf71fe3          	bne	a4,a5,ffffffffc02034be <print_pgdir+0x5c>
            }
        }
    }

    cprintf("-------------------- END --------------------\n");
}
ffffffffc02034e4:	640a                	ld	s0,128(sp)
ffffffffc02034e6:	60aa                	ld	ra,136(sp)
ffffffffc02034e8:	74e6                	ld	s1,120(sp)
ffffffffc02034ea:	7946                	ld	s2,112(sp)
ffffffffc02034ec:	79a6                	ld	s3,104(sp)
ffffffffc02034ee:	7a06                	ld	s4,96(sp)
ffffffffc02034f0:	6ae6                	ld	s5,88(sp)
ffffffffc02034f2:	6b46                	ld	s6,80(sp)
ffffffffc02034f4:	6ba6                	ld	s7,72(sp)
ffffffffc02034f6:	6c06                	ld	s8,64(sp)
ffffffffc02034f8:	7ce2                	ld	s9,56(sp)
ffffffffc02034fa:	7d42                	ld	s10,48(sp)
ffffffffc02034fc:	7da2                	ld	s11,40(sp)
    cprintf("-------------------- END --------------------\n");
ffffffffc02034fe:	00003517          	auipc	a0,0x3
ffffffffc0203502:	72250513          	addi	a0,a0,1826 # ffffffffc0206c20 <default_pmm_manager+0x850>
}
ffffffffc0203506:	6149                	addi	sp,sp,144
    cprintf("-------------------- END --------------------\n");
ffffffffc0203508:	c8dfc06f          	j	ffffffffc0200194 <cprintf>
        pde_t *pd0 = (pde_t *)KADDR(PDE_ADDR(pde1));
ffffffffc020350c:	00099717          	auipc	a4,0x99
ffffffffc0203510:	64c70713          	addi	a4,a4,1612 # ffffffffc029cb58 <npage>
ffffffffc0203514:	078a                	slli	a5,a5,0x2
ffffffffc0203516:	76fd                	lui	a3,0xfffff
ffffffffc0203518:	6318                	ld	a4,0(a4)
ffffffffc020351a:	8efd                	and	a3,a3,a5
ffffffffc020351c:	00c6d793          	srli	a5,a3,0xc
ffffffffc0203520:	12e7f163          	bgeu	a5,a4,ffffffffc0203642 <print_pgdir+0x1e0>
ffffffffc0203524:	00099797          	auipc	a5,0x99
ffffffffc0203528:	64c78793          	addi	a5,a5,1612 # ffffffffc029cb70 <va_pa_offset>
ffffffffc020352c:	0007bc83          	ld	s9,0(a5)
ffffffffc0203530:	4c01                	li	s8,0
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc0203532:	00003b97          	auipc	s7,0x3
ffffffffc0203536:	65eb8b93          	addi	s7,s7,1630 # ffffffffc0206b90 <default_pmm_manager+0x7c0>
        pde_t *pd0 = (pde_t *)KADDR(PDE_ADDR(pde1));
ffffffffc020353a:	019687b3          	add	a5,a3,s9
ffffffffc020353e:	e43e                	sd	a5,8(sp)
            pde_t pde0 = pd0[i0];
ffffffffc0203540:	67a2                	ld	a5,8(sp)
ffffffffc0203542:	0007b883          	ld	a7,0(a5)
            if (!(pde0 & PTE_V))
ffffffffc0203546:	0018f793          	andi	a5,a7,1
ffffffffc020354a:	c3c5                	beqz	a5,ffffffffc02035ea <print_pgdir+0x188>
                        PGADDR(i1, i0, 0, 0), PDE_ADDR(pde0));
ffffffffc020354c:	00289613          	slli	a2,a7,0x2
                cprintf("  va 0x%016lx -> pa 0x%016lx (2M)\n",
ffffffffc0203550:	737d                	lui	t1,0xfffff
            if (pde0 & (PTE_R | PTE_W | PTE_X))
ffffffffc0203552:	00e8fc93          	andi	s9,a7,14
                cprintf("  va 0x%016lx -> pa 0x%016lx (2M)\n",
ffffffffc0203556:	00667633          	and	a2,a2,t1
            if (pde0 & (PTE_R | PTE_W | PTE_X))
ffffffffc020355a:	0a0c9363          	bnez	s9,ffffffffc0203600 <print_pgdir+0x19e>
            pte_t *pt = (pte_t *)KADDR(PDE_ADDR(pde0));
ffffffffc020355e:	00099797          	auipc	a5,0x99
ffffffffc0203562:	5fa78793          	addi	a5,a5,1530 # ffffffffc029cb58 <npage>
ffffffffc0203566:	6398                	ld	a4,0(a5)
ffffffffc0203568:	00c65793          	srli	a5,a2,0xc
ffffffffc020356c:	0ae7fe63          	bgeu	a5,a4,ffffffffc0203628 <print_pgdir+0x1c6>
ffffffffc0203570:	00099797          	auipc	a5,0x99
ffffffffc0203574:	60078793          	addi	a5,a5,1536 # ffffffffc029cb70 <va_pa_offset>
ffffffffc0203578:	0007b303          	ld	t1,0(a5)
                uintptr_t la = PGADDR(i1, i0, i, 0);
ffffffffc020357c:	67c2                	ld	a5,16(sp)
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc020357e:	797d                	lui	s2,0xfffff
            pte_t *pt = (pte_t *)KADDR(PDE_ADDR(pde0));
ffffffffc0203580:	00660db3          	add	s11,a2,t1
                uintptr_t la = PGADDR(i1, i0, i, 0);
ffffffffc0203584:	0187e9b3          	or	s3,a5,s8
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc0203588:	00003497          	auipc	s1,0x3
ffffffffc020358c:	67048493          	addi	s1,s1,1648 # ffffffffc0206bf8 <default_pmm_manager+0x828>
ffffffffc0203590:	00003d17          	auipc	s10,0x3
ffffffffc0203594:	5f0d0d13          	addi	s10,s10,1520 # ffffffffc0206b80 <default_pmm_manager+0x7b0>
            for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc0203598:	6405                	lui	s0,0x1
                pte_t pte = pt[i];
ffffffffc020359a:	000db503          	ld	a0,0(s11)
                if (!(pte & PTE_V))
ffffffffc020359e:	00157793          	andi	a5,a0,1
ffffffffc02035a2:	cf95                	beqz	a5,ffffffffc02035de <print_pgdir+0x17c>
                        la, PTE_ADDR(pte),
ffffffffc02035a4:	00251613          	slli	a2,a0,0x2
                        (pte & PTE_U) ? "u" : "-",
ffffffffc02035a8:	01057793          	andi	a5,a0,16
                uintptr_t la = PGADDR(i1, i0, i, 0);
ffffffffc02035ac:	0199e5b3          	or	a1,s3,s9
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc02035b0:	01267633          	and	a2,a2,s2
ffffffffc02035b4:	86da                	mv	a3,s6
ffffffffc02035b6:	e391                	bnez	a5,ffffffffc02035ba <print_pgdir+0x158>
ffffffffc02035b8:	86ea                	mv	a3,s10
                        (pte & PTE_R) ? "r" : "-",
ffffffffc02035ba:	00257793          	andi	a5,a0,2
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc02035be:	8756                	mv	a4,s5
ffffffffc02035c0:	e391                	bnez	a5,ffffffffc02035c4 <print_pgdir+0x162>
ffffffffc02035c2:	876a                	mv	a4,s10
                        (pte & PTE_W) ? "w" : "-",
ffffffffc02035c4:	00457813          	andi	a6,a0,4
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc02035c8:	87d2                	mv	a5,s4
ffffffffc02035ca:	00081363          	bnez	a6,ffffffffc02035d0 <print_pgdir+0x16e>
ffffffffc02035ce:	87ea                	mv	a5,s10
                        (pte & PTE_X) ? "x" : "-");
ffffffffc02035d0:	8921                	andi	a0,a0,8
                cprintf("  va 0x%016lx -> pa 0x%016lx %s%s%s%s\n",
ffffffffc02035d2:	885e                	mv	a6,s7
ffffffffc02035d4:	e111                	bnez	a0,ffffffffc02035d8 <print_pgdir+0x176>
ffffffffc02035d6:	886a                	mv	a6,s10
ffffffffc02035d8:	8526                	mv	a0,s1
ffffffffc02035da:	bbbfc0ef          	jal	ra,ffffffffc0200194 <cprintf>
            for (size_t i = 0; i < NPTEENTRY; i++)
ffffffffc02035de:	9ca2                	add	s9,s9,s0
ffffffffc02035e0:	002007b7          	lui	a5,0x200
ffffffffc02035e4:	0da1                	addi	s11,s11,8
ffffffffc02035e6:	fafc9ae3          	bne	s9,a5,ffffffffc020359a <print_pgdir+0x138>
        for (size_t i0 = 0; i0 < NPTEENTRY; i0++)
ffffffffc02035ea:	6722                	ld	a4,8(sp)
ffffffffc02035ec:	002007b7          	lui	a5,0x200
ffffffffc02035f0:	9c3e                	add	s8,s8,a5
ffffffffc02035f2:	0721                	addi	a4,a4,8
ffffffffc02035f4:	400007b7          	lui	a5,0x40000
ffffffffc02035f8:	e43a                	sd	a4,8(sp)
ffffffffc02035fa:	f4fc13e3          	bne	s8,a5,ffffffffc0203540 <print_pgdir+0xde>
ffffffffc02035fe:	b5f9                	j	ffffffffc02034cc <print_pgdir+0x6a>
                cprintf("  va 0x%016lx -> pa 0x%016lx (2M)\n",
ffffffffc0203600:	67c2                	ld	a5,16(sp)
ffffffffc0203602:	00003517          	auipc	a0,0x3
ffffffffc0203606:	5ce50513          	addi	a0,a0,1486 # ffffffffc0206bd0 <default_pmm_manager+0x800>
ffffffffc020360a:	0187e5b3          	or	a1,a5,s8
ffffffffc020360e:	b87fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        for (size_t i0 = 0; i0 < NPTEENTRY; i0++)
ffffffffc0203612:	6722                	ld	a4,8(sp)
ffffffffc0203614:	002007b7          	lui	a5,0x200
ffffffffc0203618:	9c3e                	add	s8,s8,a5
ffffffffc020361a:	0721                	addi	a4,a4,8
ffffffffc020361c:	400007b7          	lui	a5,0x40000
ffffffffc0203620:	e43a                	sd	a4,8(sp)
ffffffffc0203622:	f0fc1fe3          	bne	s8,a5,ffffffffc0203540 <print_pgdir+0xde>
ffffffffc0203626:	b55d                	j	ffffffffc02034cc <print_pgdir+0x6a>
            pte_t *pt = (pte_t *)KADDR(PDE_ADDR(pde0));
ffffffffc0203628:	86b2                	mv	a3,a2
ffffffffc020362a:	2e100593          	li	a1,737
ffffffffc020362e:	00003617          	auipc	a2,0x3
ffffffffc0203632:	dda60613          	addi	a2,a2,-550 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0203636:	00003517          	auipc	a0,0x3
ffffffffc020363a:	eea50513          	addi	a0,a0,-278 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc020363e:	e11fc0ef          	jal	ra,ffffffffc020044e <__panic>
        pde_t *pd0 = (pde_t *)KADDR(PDE_ADDR(pde1));
ffffffffc0203642:	00003617          	auipc	a2,0x3
ffffffffc0203646:	dc660613          	addi	a2,a2,-570 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc020364a:	2d200593          	li	a1,722
ffffffffc020364e:	00003517          	auipc	a0,0x3
ffffffffc0203652:	ed250513          	addi	a0,a0,-302 # ffffffffc0206520 <default_pmm_manager+0x150>
ffffffffc0203656:	df9fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020365a <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc020365a:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc020365c:	00003697          	auipc	a3,0x3
ffffffffc0203660:	5f468693          	addi	a3,a3,1524 # ffffffffc0206c50 <default_pmm_manager+0x880>
ffffffffc0203664:	00003617          	auipc	a2,0x3
ffffffffc0203668:	9bc60613          	addi	a2,a2,-1604 # ffffffffc0206020 <commands+0x798>
ffffffffc020366c:	07400593          	li	a1,116
ffffffffc0203670:	00003517          	auipc	a0,0x3
ffffffffc0203674:	60050513          	addi	a0,a0,1536 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0203678:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc020367a:	dd5fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020367e <mm_create>:
{
ffffffffc020367e:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203680:	04000513          	li	a0,64
{
ffffffffc0203684:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203686:	ddefe0ef          	jal	ra,ffffffffc0201c64 <kmalloc>
    if (mm != NULL)
ffffffffc020368a:	cd19                	beqz	a0,ffffffffc02036a8 <mm_create+0x2a>
    elm->prev = elm->next = elm;
ffffffffc020368c:	e508                	sd	a0,8(a0)
ffffffffc020368e:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203690:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203694:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203698:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc020369c:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc02036a0:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc02036a4:	02053c23          	sd	zero,56(a0)
}
ffffffffc02036a8:	60a2                	ld	ra,8(sp)
ffffffffc02036aa:	0141                	addi	sp,sp,16
ffffffffc02036ac:	8082                	ret

ffffffffc02036ae <find_vma>:
{
ffffffffc02036ae:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc02036b0:	c505                	beqz	a0,ffffffffc02036d8 <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc02036b2:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc02036b4:	c501                	beqz	a0,ffffffffc02036bc <find_vma+0xe>
ffffffffc02036b6:	651c                	ld	a5,8(a0)
ffffffffc02036b8:	02f5f263          	bgeu	a1,a5,ffffffffc02036dc <find_vma+0x2e>
    return listelm->next;
ffffffffc02036bc:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc02036be:	00f68d63          	beq	a3,a5,ffffffffc02036d8 <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc02036c2:	fe87b703          	ld	a4,-24(a5) # 3fffffe8 <_binary_obj___user_waitkill_out_size+0x3fff6100>
ffffffffc02036c6:	00e5e663          	bltu	a1,a4,ffffffffc02036d2 <find_vma+0x24>
ffffffffc02036ca:	ff07b703          	ld	a4,-16(a5)
ffffffffc02036ce:	00e5ec63          	bltu	a1,a4,ffffffffc02036e6 <find_vma+0x38>
ffffffffc02036d2:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc02036d4:	fef697e3          	bne	a3,a5,ffffffffc02036c2 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc02036d8:	4501                	li	a0,0
}
ffffffffc02036da:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc02036dc:	691c                	ld	a5,16(a0)
ffffffffc02036de:	fcf5ffe3          	bgeu	a1,a5,ffffffffc02036bc <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc02036e2:	ea88                	sd	a0,16(a3)
ffffffffc02036e4:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc02036e6:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc02036ea:	ea88                	sd	a0,16(a3)
ffffffffc02036ec:	8082                	ret

ffffffffc02036ee <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc02036ee:	6590                	ld	a2,8(a1)
ffffffffc02036f0:	0105b803          	ld	a6,16(a1)
{
ffffffffc02036f4:	1141                	addi	sp,sp,-16
ffffffffc02036f6:	e406                	sd	ra,8(sp)
ffffffffc02036f8:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc02036fa:	01066763          	bltu	a2,a6,ffffffffc0203708 <insert_vma_struct+0x1a>
ffffffffc02036fe:	a085                	j	ffffffffc020375e <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203700:	fe87b703          	ld	a4,-24(a5)
ffffffffc0203704:	04e66863          	bltu	a2,a4,ffffffffc0203754 <insert_vma_struct+0x66>
ffffffffc0203708:	86be                	mv	a3,a5
ffffffffc020370a:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc020370c:	fef51ae3          	bne	a0,a5,ffffffffc0203700 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc0203710:	02a68463          	beq	a3,a0,ffffffffc0203738 <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc0203714:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203718:	fe86b883          	ld	a7,-24(a3)
ffffffffc020371c:	08e8f163          	bgeu	a7,a4,ffffffffc020379e <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0203720:	04e66f63          	bltu	a2,a4,ffffffffc020377e <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc0203724:	00f50a63          	beq	a0,a5,ffffffffc0203738 <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203728:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc020372c:	05076963          	bltu	a4,a6,ffffffffc020377e <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc0203730:	ff07b603          	ld	a2,-16(a5)
ffffffffc0203734:	02c77363          	bgeu	a4,a2,ffffffffc020375a <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc0203738:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc020373a:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc020373c:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc0203740:	e390                	sd	a2,0(a5)
ffffffffc0203742:	e690                	sd	a2,8(a3)
}
ffffffffc0203744:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc0203746:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc0203748:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc020374a:	0017079b          	addiw	a5,a4,1
ffffffffc020374e:	d11c                	sw	a5,32(a0)
}
ffffffffc0203750:	0141                	addi	sp,sp,16
ffffffffc0203752:	8082                	ret
    if (le_prev != list)
ffffffffc0203754:	fca690e3          	bne	a3,a0,ffffffffc0203714 <insert_vma_struct+0x26>
ffffffffc0203758:	bfd1                	j	ffffffffc020372c <insert_vma_struct+0x3e>
ffffffffc020375a:	f01ff0ef          	jal	ra,ffffffffc020365a <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc020375e:	00003697          	auipc	a3,0x3
ffffffffc0203762:	52268693          	addi	a3,a3,1314 # ffffffffc0206c80 <default_pmm_manager+0x8b0>
ffffffffc0203766:	00003617          	auipc	a2,0x3
ffffffffc020376a:	8ba60613          	addi	a2,a2,-1862 # ffffffffc0206020 <commands+0x798>
ffffffffc020376e:	07a00593          	li	a1,122
ffffffffc0203772:	00003517          	auipc	a0,0x3
ffffffffc0203776:	4fe50513          	addi	a0,a0,1278 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc020377a:	cd5fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc020377e:	00003697          	auipc	a3,0x3
ffffffffc0203782:	54268693          	addi	a3,a3,1346 # ffffffffc0206cc0 <default_pmm_manager+0x8f0>
ffffffffc0203786:	00003617          	auipc	a2,0x3
ffffffffc020378a:	89a60613          	addi	a2,a2,-1894 # ffffffffc0206020 <commands+0x798>
ffffffffc020378e:	07300593          	li	a1,115
ffffffffc0203792:	00003517          	auipc	a0,0x3
ffffffffc0203796:	4de50513          	addi	a0,a0,1246 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc020379a:	cb5fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc020379e:	00003697          	auipc	a3,0x3
ffffffffc02037a2:	50268693          	addi	a3,a3,1282 # ffffffffc0206ca0 <default_pmm_manager+0x8d0>
ffffffffc02037a6:	00003617          	auipc	a2,0x3
ffffffffc02037aa:	87a60613          	addi	a2,a2,-1926 # ffffffffc0206020 <commands+0x798>
ffffffffc02037ae:	07200593          	li	a1,114
ffffffffc02037b2:	00003517          	auipc	a0,0x3
ffffffffc02037b6:	4be50513          	addi	a0,a0,1214 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc02037ba:	c95fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02037be <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc02037be:	591c                	lw	a5,48(a0)
{
ffffffffc02037c0:	1141                	addi	sp,sp,-16
ffffffffc02037c2:	e406                	sd	ra,8(sp)
ffffffffc02037c4:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc02037c6:	e78d                	bnez	a5,ffffffffc02037f0 <mm_destroy+0x32>
ffffffffc02037c8:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc02037ca:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc02037cc:	00a40c63          	beq	s0,a0,ffffffffc02037e4 <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc02037d0:	6118                	ld	a4,0(a0)
ffffffffc02037d2:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc02037d4:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc02037d6:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc02037d8:	e398                	sd	a4,0(a5)
ffffffffc02037da:	d3afe0ef          	jal	ra,ffffffffc0201d14 <kfree>
    return listelm->next;
ffffffffc02037de:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc02037e0:	fea418e3          	bne	s0,a0,ffffffffc02037d0 <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc02037e4:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc02037e6:	6402                	ld	s0,0(sp)
ffffffffc02037e8:	60a2                	ld	ra,8(sp)
ffffffffc02037ea:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc02037ec:	d28fe06f          	j	ffffffffc0201d14 <kfree>
    assert(mm_count(mm) == 0);
ffffffffc02037f0:	00003697          	auipc	a3,0x3
ffffffffc02037f4:	4f068693          	addi	a3,a3,1264 # ffffffffc0206ce0 <default_pmm_manager+0x910>
ffffffffc02037f8:	00003617          	auipc	a2,0x3
ffffffffc02037fc:	82860613          	addi	a2,a2,-2008 # ffffffffc0206020 <commands+0x798>
ffffffffc0203800:	09e00593          	li	a1,158
ffffffffc0203804:	00003517          	auipc	a0,0x3
ffffffffc0203808:	46c50513          	addi	a0,a0,1132 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc020380c:	c43fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203810 <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
ffffffffc0203810:	7139                	addi	sp,sp,-64
ffffffffc0203812:	f822                	sd	s0,48(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203814:	6405                	lui	s0,0x1
ffffffffc0203816:	147d                	addi	s0,s0,-1
ffffffffc0203818:	77fd                	lui	a5,0xfffff
ffffffffc020381a:	9622                	add	a2,a2,s0
ffffffffc020381c:	962e                	add	a2,a2,a1
{
ffffffffc020381e:	f426                	sd	s1,40(sp)
ffffffffc0203820:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203822:	00f5f4b3          	and	s1,a1,a5
{
ffffffffc0203826:	f04a                	sd	s2,32(sp)
ffffffffc0203828:	ec4e                	sd	s3,24(sp)
ffffffffc020382a:	e852                	sd	s4,16(sp)
ffffffffc020382c:	e456                	sd	s5,8(sp)
    if (!USER_ACCESS(start, end))
ffffffffc020382e:	002005b7          	lui	a1,0x200
ffffffffc0203832:	00f67433          	and	s0,a2,a5
ffffffffc0203836:	06b4e363          	bltu	s1,a1,ffffffffc020389c <mm_map+0x8c>
ffffffffc020383a:	0684f163          	bgeu	s1,s0,ffffffffc020389c <mm_map+0x8c>
ffffffffc020383e:	4785                	li	a5,1
ffffffffc0203840:	07fe                	slli	a5,a5,0x1f
ffffffffc0203842:	0487ed63          	bltu	a5,s0,ffffffffc020389c <mm_map+0x8c>
ffffffffc0203846:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc0203848:	cd21                	beqz	a0,ffffffffc02038a0 <mm_map+0x90>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc020384a:	85a6                	mv	a1,s1
ffffffffc020384c:	8ab6                	mv	s5,a3
ffffffffc020384e:	8a3a                	mv	s4,a4
ffffffffc0203850:	e5fff0ef          	jal	ra,ffffffffc02036ae <find_vma>
ffffffffc0203854:	c501                	beqz	a0,ffffffffc020385c <mm_map+0x4c>
ffffffffc0203856:	651c                	ld	a5,8(a0)
ffffffffc0203858:	0487e263          	bltu	a5,s0,ffffffffc020389c <mm_map+0x8c>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020385c:	03000513          	li	a0,48
ffffffffc0203860:	c04fe0ef          	jal	ra,ffffffffc0201c64 <kmalloc>
ffffffffc0203864:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc0203866:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc0203868:	02090163          	beqz	s2,ffffffffc020388a <mm_map+0x7a>

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc020386c:	854e                	mv	a0,s3
        vma->vm_start = vm_start;
ffffffffc020386e:	00993423          	sd	s1,8(s2) # fffffffffffff008 <end+0x3fd62474>
        vma->vm_end = vm_end;
ffffffffc0203872:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc0203876:	01592c23          	sw	s5,24(s2)
    insert_vma_struct(mm, vma);
ffffffffc020387a:	85ca                	mv	a1,s2
ffffffffc020387c:	e73ff0ef          	jal	ra,ffffffffc02036ee <insert_vma_struct>
    if (vma_store != NULL)
    {
        *vma_store = vma;
    }
    ret = 0;
ffffffffc0203880:	4501                	li	a0,0
    if (vma_store != NULL)
ffffffffc0203882:	000a0463          	beqz	s4,ffffffffc020388a <mm_map+0x7a>
        *vma_store = vma;
ffffffffc0203886:	012a3023          	sd	s2,0(s4)

out:
    return ret;
}
ffffffffc020388a:	70e2                	ld	ra,56(sp)
ffffffffc020388c:	7442                	ld	s0,48(sp)
ffffffffc020388e:	74a2                	ld	s1,40(sp)
ffffffffc0203890:	7902                	ld	s2,32(sp)
ffffffffc0203892:	69e2                	ld	s3,24(sp)
ffffffffc0203894:	6a42                	ld	s4,16(sp)
ffffffffc0203896:	6aa2                	ld	s5,8(sp)
ffffffffc0203898:	6121                	addi	sp,sp,64
ffffffffc020389a:	8082                	ret
        return -E_INVAL;
ffffffffc020389c:	5575                	li	a0,-3
ffffffffc020389e:	b7f5                	j	ffffffffc020388a <mm_map+0x7a>
    assert(mm != NULL);
ffffffffc02038a0:	00003697          	auipc	a3,0x3
ffffffffc02038a4:	45868693          	addi	a3,a3,1112 # ffffffffc0206cf8 <default_pmm_manager+0x928>
ffffffffc02038a8:	00002617          	auipc	a2,0x2
ffffffffc02038ac:	77860613          	addi	a2,a2,1912 # ffffffffc0206020 <commands+0x798>
ffffffffc02038b0:	0b300593          	li	a1,179
ffffffffc02038b4:	00003517          	auipc	a0,0x3
ffffffffc02038b8:	3bc50513          	addi	a0,a0,956 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc02038bc:	b93fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02038c0 <dup_mmap>:
/*
 * dup_mmap - 把 from 的虚拟内存区间复制到 to。
 * 复制 vma 描述的同时调用 copy_range 复制实际页内容。
 */
int dup_mmap(struct mm_struct *to, struct mm_struct *from)
{
ffffffffc02038c0:	7139                	addi	sp,sp,-64
ffffffffc02038c2:	fc06                	sd	ra,56(sp)
ffffffffc02038c4:	f822                	sd	s0,48(sp)
ffffffffc02038c6:	f426                	sd	s1,40(sp)
ffffffffc02038c8:	f04a                	sd	s2,32(sp)
ffffffffc02038ca:	ec4e                	sd	s3,24(sp)
ffffffffc02038cc:	e852                	sd	s4,16(sp)
ffffffffc02038ce:	e456                	sd	s5,8(sp)
    assert(to != NULL && from != NULL);
ffffffffc02038d0:	c52d                	beqz	a0,ffffffffc020393a <dup_mmap+0x7a>
ffffffffc02038d2:	892a                	mv	s2,a0
ffffffffc02038d4:	84ae                	mv	s1,a1
    list_entry_t *list = &(from->mmap_list), *le = list;
ffffffffc02038d6:	842e                	mv	s0,a1
    assert(to != NULL && from != NULL);
ffffffffc02038d8:	e595                	bnez	a1,ffffffffc0203904 <dup_mmap+0x44>
ffffffffc02038da:	a085                	j	ffffffffc020393a <dup_mmap+0x7a>
        struct vma_struct *nvma = vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
        if (nvma == NULL)
        {
            return -E_NO_MEM;
        }
        insert_vma_struct(to, nvma);
ffffffffc02038dc:	854a                	mv	a0,s2
        vma->vm_start = vm_start;
ffffffffc02038de:	0155b423          	sd	s5,8(a1) # 200008 <_binary_obj___user_waitkill_out_size+0x1f6120>
        vma->vm_end = vm_end;
ffffffffc02038e2:	0145b823          	sd	s4,16(a1)
        vma->vm_flags = vm_flags;
ffffffffc02038e6:	0135ac23          	sw	s3,24(a1)
        insert_vma_struct(to, nvma);
ffffffffc02038ea:	e05ff0ef          	jal	ra,ffffffffc02036ee <insert_vma_struct>

        bool share = 0;
        if (copy_range(to->pgdir, from->pgdir, vma->vm_start, vma->vm_end, share) != 0)
ffffffffc02038ee:	ff043683          	ld	a3,-16(s0) # ff0 <_binary_obj___user_softint_out_size-0x80a8>
ffffffffc02038f2:	fe843603          	ld	a2,-24(s0)
ffffffffc02038f6:	6c8c                	ld	a1,24(s1)
ffffffffc02038f8:	01893503          	ld	a0,24(s2)
ffffffffc02038fc:	4701                	li	a4,0
ffffffffc02038fe:	909ff0ef          	jal	ra,ffffffffc0203206 <copy_range>
ffffffffc0203902:	e105                	bnez	a0,ffffffffc0203922 <dup_mmap+0x62>
ffffffffc0203904:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203906:	02848863          	beq	s1,s0,ffffffffc0203936 <dup_mmap+0x76>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020390a:	03000513          	li	a0,48
        struct vma_struct *nvma = vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
ffffffffc020390e:	fe843a83          	ld	s5,-24(s0)
ffffffffc0203912:	ff043a03          	ld	s4,-16(s0)
ffffffffc0203916:	ff842983          	lw	s3,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020391a:	b4afe0ef          	jal	ra,ffffffffc0201c64 <kmalloc>
ffffffffc020391e:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0203920:	fd55                	bnez	a0,ffffffffc02038dc <dup_mmap+0x1c>
            return -E_NO_MEM;
ffffffffc0203922:	5571                	li	a0,-4
        {
            return -E_NO_MEM;
        }
    }
    return 0;
}
ffffffffc0203924:	70e2                	ld	ra,56(sp)
ffffffffc0203926:	7442                	ld	s0,48(sp)
ffffffffc0203928:	74a2                	ld	s1,40(sp)
ffffffffc020392a:	7902                	ld	s2,32(sp)
ffffffffc020392c:	69e2                	ld	s3,24(sp)
ffffffffc020392e:	6a42                	ld	s4,16(sp)
ffffffffc0203930:	6aa2                	ld	s5,8(sp)
ffffffffc0203932:	6121                	addi	sp,sp,64
ffffffffc0203934:	8082                	ret
    return 0;
ffffffffc0203936:	4501                	li	a0,0
ffffffffc0203938:	b7f5                	j	ffffffffc0203924 <dup_mmap+0x64>
    assert(to != NULL && from != NULL);
ffffffffc020393a:	00003697          	auipc	a3,0x3
ffffffffc020393e:	3ce68693          	addi	a3,a3,974 # ffffffffc0206d08 <default_pmm_manager+0x938>
ffffffffc0203942:	00002617          	auipc	a2,0x2
ffffffffc0203946:	6de60613          	addi	a2,a2,1758 # ffffffffc0206020 <commands+0x798>
ffffffffc020394a:	0d400593          	li	a1,212
ffffffffc020394e:	00003517          	auipc	a0,0x3
ffffffffc0203952:	32250513          	addi	a0,a0,802 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203956:	af9fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020395a <exit_mmap>:



void exit_mmap(struct mm_struct *mm)
{
ffffffffc020395a:	711d                	addi	sp,sp,-96
ffffffffc020395c:	ec86                	sd	ra,88(sp)
ffffffffc020395e:	e8a2                	sd	s0,80(sp)
ffffffffc0203960:	e4a6                	sd	s1,72(sp)
ffffffffc0203962:	e0ca                	sd	s2,64(sp)
ffffffffc0203964:	fc4e                	sd	s3,56(sp)
ffffffffc0203966:	f852                	sd	s4,48(sp)
ffffffffc0203968:	f456                	sd	s5,40(sp)
ffffffffc020396a:	f05a                	sd	s6,32(sp)
ffffffffc020396c:	ec5e                	sd	s7,24(sp)
ffffffffc020396e:	e862                	sd	s8,16(sp)
ffffffffc0203970:	e466                	sd	s9,8(sp)
ffffffffc0203972:	e06a                	sd	s10,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203974:	12050263          	beqz	a0,ffffffffc0203a98 <exit_mmap+0x13e>
ffffffffc0203978:	591c                	lw	a5,48(a0)
ffffffffc020397a:	84aa                	mv	s1,a0
ffffffffc020397c:	10079e63          	bnez	a5,ffffffffc0203a98 <exit_mmap+0x13e>
ffffffffc0203980:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc0203982:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc0203986:	00850c63          	beq	a0,s0,ffffffffc020399e <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc020398a:	ff043603          	ld	a2,-16(s0)
ffffffffc020398e:	fe843583          	ld	a1,-24(s0)
ffffffffc0203992:	854a                	mv	a0,s2
ffffffffc0203994:	ffcfe0ef          	jal	ra,ffffffffc0202190 <unmap_range>
ffffffffc0203998:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc020399a:	fe8498e3          	bne	s1,s0,ffffffffc020398a <exit_mmap+0x30>
ffffffffc020399e:	01890993          	addi	s3,s2,24
     */
    for (size_t i1 = 0; i1 <= PDX1(USERTOP); i1++)
    {
        pde_t e1 = pgdir[i1];
        /* 跳过无效项与 1GB 大页（大页属于内核引导页表，不能释放） */
        if (!(e1 & PTE_V) || (e1 & (PTE_R | PTE_W | PTE_X)))
ffffffffc02039a2:	4b85                	li	s7,1
        {
            continue;
        }
        pde_t *pd0 = (pde_t *)KADDR(PDE_ADDR(e1));
ffffffffc02039a4:	7afd                	lui	s5,0xfffff
ffffffffc02039a6:	00099497          	auipc	s1,0x99
ffffffffc02039aa:	1b248493          	addi	s1,s1,434 # ffffffffc029cb58 <npage>
ffffffffc02039ae:	00099a17          	auipc	s4,0x99
ffffffffc02039b2:	1c2a0a13          	addi	s4,s4,450 # ffffffffc029cb70 <va_pa_offset>
    return &pages[PPN(pa) - nbase];
ffffffffc02039b6:	00099d17          	auipc	s10,0x99
ffffffffc02039ba:	1aad0d13          	addi	s10,s10,426 # ffffffffc029cb60 <pages>
ffffffffc02039be:	00004c97          	auipc	s9,0x4
ffffffffc02039c2:	c8ac8c93          	addi	s9,s9,-886 # ffffffffc0207648 <nbase>
        pde_t e1 = pgdir[i1];
ffffffffc02039c6:	00093783          	ld	a5,0(s2)
        if (!(e1 & PTE_V) || (e1 & (PTE_R | PTE_W | PTE_X)))
ffffffffc02039ca:	00f7f713          	andi	a4,a5,15
ffffffffc02039ce:	03770363          	beq	a4,s7,ffffffffc02039f4 <exit_mmap+0x9a>
    for (size_t i1 = 0; i1 <= PDX1(USERTOP); i1++)
ffffffffc02039d2:	0921                	addi	s2,s2,8
ffffffffc02039d4:	ff2999e3          	bne	s3,s2,ffffffffc02039c6 <exit_mmap+0x6c>
            pd0[i0] = 0;
        }
        free_page(pde2page(e1));
        pgdir[i1] = 0;
    }
}
ffffffffc02039d8:	60e6                	ld	ra,88(sp)
ffffffffc02039da:	6446                	ld	s0,80(sp)
ffffffffc02039dc:	64a6                	ld	s1,72(sp)
ffffffffc02039de:	6906                	ld	s2,64(sp)
ffffffffc02039e0:	79e2                	ld	s3,56(sp)
ffffffffc02039e2:	7a42                	ld	s4,48(sp)
ffffffffc02039e4:	7aa2                	ld	s5,40(sp)
ffffffffc02039e6:	7b02                	ld	s6,32(sp)
ffffffffc02039e8:	6be2                	ld	s7,24(sp)
ffffffffc02039ea:	6c42                	ld	s8,16(sp)
ffffffffc02039ec:	6ca2                	ld	s9,8(sp)
ffffffffc02039ee:	6d02                	ld	s10,0(sp)
ffffffffc02039f0:	6125                	addi	sp,sp,96
ffffffffc02039f2:	8082                	ret
        pde_t *pd0 = (pde_t *)KADDR(PDE_ADDR(e1));
ffffffffc02039f4:	078a                	slli	a5,a5,0x2
ffffffffc02039f6:	6090                	ld	a2,0(s1)
ffffffffc02039f8:	0157f6b3          	and	a3,a5,s5
ffffffffc02039fc:	00c6db13          	srli	s6,a3,0xc
ffffffffc0203a00:	08cb7063          	bgeu	s6,a2,ffffffffc0203a80 <exit_mmap+0x126>
ffffffffc0203a04:	000a3403          	ld	s0,0(s4)
ffffffffc0203a08:	6c05                	lui	s8,0x1
ffffffffc0203a0a:	9436                	add	s0,s0,a3
        for (size_t i0 = 0; i0 < NPTEENTRY; i0++)
ffffffffc0203a0c:	9c22                	add	s8,s8,s0
ffffffffc0203a0e:	a021                	j	ffffffffc0203a16 <exit_mmap+0xbc>
ffffffffc0203a10:	0421                	addi	s0,s0,8
ffffffffc0203a12:	028c0b63          	beq	s8,s0,ffffffffc0203a48 <exit_mmap+0xee>
            pde_t e0 = pd0[i0];
ffffffffc0203a16:	601c                	ld	a5,0(s0)
            if (!(e0 & PTE_V) || (e0 & (PTE_R | PTE_W | PTE_X)))
ffffffffc0203a18:	00f7f713          	andi	a4,a5,15
ffffffffc0203a1c:	ff771ae3          	bne	a4,s7,ffffffffc0203a10 <exit_mmap+0xb6>
    return pa2page(PDE_ADDR(pde));
ffffffffc0203a20:	078a                	slli	a5,a5,0x2
ffffffffc0203a22:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0203a24:	04c7f263          	bgeu	a5,a2,ffffffffc0203a68 <exit_mmap+0x10e>
    return &pages[PPN(pa) - nbase];
ffffffffc0203a28:	000cb703          	ld	a4,0(s9)
ffffffffc0203a2c:	000d3503          	ld	a0,0(s10)
            free_page(pde2page(e0));
ffffffffc0203a30:	4585                	li	a1,1
ffffffffc0203a32:	8f99                	sub	a5,a5,a4
ffffffffc0203a34:	079a                	slli	a5,a5,0x6
ffffffffc0203a36:	953e                	add	a0,a0,a5
ffffffffc0203a38:	c62fe0ef          	jal	ra,ffffffffc0201e9a <free_pages>
        for (size_t i0 = 0; i0 < NPTEENTRY; i0++)
ffffffffc0203a3c:	0421                	addi	s0,s0,8
            pd0[i0] = 0;
ffffffffc0203a3e:	fe043c23          	sd	zero,-8(s0)
    if (PPN(pa) >= npage)
ffffffffc0203a42:	6090                	ld	a2,0(s1)
        for (size_t i0 = 0; i0 < NPTEENTRY; i0++)
ffffffffc0203a44:	fc8c19e3          	bne	s8,s0,ffffffffc0203a16 <exit_mmap+0xbc>
ffffffffc0203a48:	02cb7063          	bgeu	s6,a2,ffffffffc0203a68 <exit_mmap+0x10e>
    return &pages[PPN(pa) - nbase];
ffffffffc0203a4c:	000cb783          	ld	a5,0(s9)
ffffffffc0203a50:	000d3503          	ld	a0,0(s10)
        free_page(pde2page(e1));
ffffffffc0203a54:	4585                	li	a1,1
ffffffffc0203a56:	40fb07b3          	sub	a5,s6,a5
ffffffffc0203a5a:	079a                	slli	a5,a5,0x6
ffffffffc0203a5c:	953e                	add	a0,a0,a5
ffffffffc0203a5e:	c3cfe0ef          	jal	ra,ffffffffc0201e9a <free_pages>
        pgdir[i1] = 0;
ffffffffc0203a62:	00093023          	sd	zero,0(s2)
ffffffffc0203a66:	b7b5                	j	ffffffffc02039d2 <exit_mmap+0x78>
        panic("pa2page called with invalid pa");
ffffffffc0203a68:	00003617          	auipc	a2,0x3
ffffffffc0203a6c:	a7060613          	addi	a2,a2,-1424 # ffffffffc02064d8 <default_pmm_manager+0x108>
ffffffffc0203a70:	06e00593          	li	a1,110
ffffffffc0203a74:	00003517          	auipc	a0,0x3
ffffffffc0203a78:	9bc50513          	addi	a0,a0,-1604 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0203a7c:	9d3fc0ef          	jal	ra,ffffffffc020044e <__panic>
        pde_t *pd0 = (pde_t *)KADDR(PDE_ADDR(e1));
ffffffffc0203a80:	00003617          	auipc	a2,0x3
ffffffffc0203a84:	98860613          	addi	a2,a2,-1656 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0203a88:	10400593          	li	a1,260
ffffffffc0203a8c:	00003517          	auipc	a0,0x3
ffffffffc0203a90:	1e450513          	addi	a0,a0,484 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203a94:	9bbfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203a98:	00003697          	auipc	a3,0x3
ffffffffc0203a9c:	29068693          	addi	a3,a3,656 # ffffffffc0206d28 <default_pmm_manager+0x958>
ffffffffc0203aa0:	00002617          	auipc	a2,0x2
ffffffffc0203aa4:	58060613          	addi	a2,a2,1408 # ffffffffc0206020 <commands+0x798>
ffffffffc0203aa8:	0ed00593          	li	a1,237
ffffffffc0203aac:	00003517          	auipc	a0,0x3
ffffffffc0203ab0:	1c450513          	addi	a0,a0,452 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203ab4:	99bfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203ab8 <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0203ab8:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203aba:	04000513          	li	a0,64
{
ffffffffc0203abe:	fc06                	sd	ra,56(sp)
ffffffffc0203ac0:	f822                	sd	s0,48(sp)
ffffffffc0203ac2:	f426                	sd	s1,40(sp)
ffffffffc0203ac4:	f04a                	sd	s2,32(sp)
ffffffffc0203ac6:	ec4e                	sd	s3,24(sp)
ffffffffc0203ac8:	e852                	sd	s4,16(sp)
ffffffffc0203aca:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203acc:	998fe0ef          	jal	ra,ffffffffc0201c64 <kmalloc>
    if (mm != NULL)
ffffffffc0203ad0:	2e050663          	beqz	a0,ffffffffc0203dbc <vmm_init+0x304>
ffffffffc0203ad4:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc0203ad6:	e508                	sd	a0,8(a0)
ffffffffc0203ad8:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203ada:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203ade:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203ae2:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203ae6:	02053423          	sd	zero,40(a0)
ffffffffc0203aea:	02052823          	sw	zero,48(a0)
ffffffffc0203aee:	02053c23          	sd	zero,56(a0)
ffffffffc0203af2:	03200413          	li	s0,50
ffffffffc0203af6:	a811                	j	ffffffffc0203b0a <vmm_init+0x52>
        vma->vm_start = vm_start;
ffffffffc0203af8:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203afa:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203afc:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0203b00:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203b02:	8526                	mv	a0,s1
ffffffffc0203b04:	bebff0ef          	jal	ra,ffffffffc02036ee <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0203b08:	c80d                	beqz	s0,ffffffffc0203b3a <vmm_init+0x82>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203b0a:	03000513          	li	a0,48
ffffffffc0203b0e:	956fe0ef          	jal	ra,ffffffffc0201c64 <kmalloc>
ffffffffc0203b12:	85aa                	mv	a1,a0
ffffffffc0203b14:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203b18:	f165                	bnez	a0,ffffffffc0203af8 <vmm_init+0x40>
        assert(vma != NULL);
ffffffffc0203b1a:	00003697          	auipc	a3,0x3
ffffffffc0203b1e:	3a668693          	addi	a3,a3,934 # ffffffffc0206ec0 <default_pmm_manager+0xaf0>
ffffffffc0203b22:	00002617          	auipc	a2,0x2
ffffffffc0203b26:	4fe60613          	addi	a2,a2,1278 # ffffffffc0206020 <commands+0x798>
ffffffffc0203b2a:	14a00593          	li	a1,330
ffffffffc0203b2e:	00003517          	auipc	a0,0x3
ffffffffc0203b32:	14250513          	addi	a0,a0,322 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203b36:	919fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203b3a:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b3e:	1f900913          	li	s2,505
ffffffffc0203b42:	a819                	j	ffffffffc0203b58 <vmm_init+0xa0>
        vma->vm_start = vm_start;
ffffffffc0203b44:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203b46:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203b48:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b4c:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203b4e:	8526                	mv	a0,s1
ffffffffc0203b50:	b9fff0ef          	jal	ra,ffffffffc02036ee <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b54:	03240a63          	beq	s0,s2,ffffffffc0203b88 <vmm_init+0xd0>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203b58:	03000513          	li	a0,48
ffffffffc0203b5c:	908fe0ef          	jal	ra,ffffffffc0201c64 <kmalloc>
ffffffffc0203b60:	85aa                	mv	a1,a0
ffffffffc0203b62:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203b66:	fd79                	bnez	a0,ffffffffc0203b44 <vmm_init+0x8c>
        assert(vma != NULL);
ffffffffc0203b68:	00003697          	auipc	a3,0x3
ffffffffc0203b6c:	35868693          	addi	a3,a3,856 # ffffffffc0206ec0 <default_pmm_manager+0xaf0>
ffffffffc0203b70:	00002617          	auipc	a2,0x2
ffffffffc0203b74:	4b060613          	addi	a2,a2,1200 # ffffffffc0206020 <commands+0x798>
ffffffffc0203b78:	15100593          	li	a1,337
ffffffffc0203b7c:	00003517          	auipc	a0,0x3
ffffffffc0203b80:	0f450513          	addi	a0,a0,244 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203b84:	8cbfc0ef          	jal	ra,ffffffffc020044e <__panic>
    return listelm->next;
ffffffffc0203b88:	649c                	ld	a5,8(s1)
ffffffffc0203b8a:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0203b8c:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203b90:	16f48663          	beq	s1,a5,ffffffffc0203cfc <vmm_init+0x244>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203b94:	fe87b603          	ld	a2,-24(a5) # ffffffffffffefe8 <end+0x3fd62454>
ffffffffc0203b98:	ffe70693          	addi	a3,a4,-2
ffffffffc0203b9c:	10d61063          	bne	a2,a3,ffffffffc0203c9c <vmm_init+0x1e4>
ffffffffc0203ba0:	ff07b683          	ld	a3,-16(a5)
ffffffffc0203ba4:	0ed71c63          	bne	a4,a3,ffffffffc0203c9c <vmm_init+0x1e4>
    for (i = 1; i <= step2; i++)
ffffffffc0203ba8:	0715                	addi	a4,a4,5
ffffffffc0203baa:	679c                	ld	a5,8(a5)
ffffffffc0203bac:	feb712e3          	bne	a4,a1,ffffffffc0203b90 <vmm_init+0xd8>
ffffffffc0203bb0:	4a1d                	li	s4,7
ffffffffc0203bb2:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203bb4:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203bb8:	85a2                	mv	a1,s0
ffffffffc0203bba:	8526                	mv	a0,s1
ffffffffc0203bbc:	af3ff0ef          	jal	ra,ffffffffc02036ae <find_vma>
ffffffffc0203bc0:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc0203bc2:	16050d63          	beqz	a0,ffffffffc0203d3c <vmm_init+0x284>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203bc6:	00140593          	addi	a1,s0,1
ffffffffc0203bca:	8526                	mv	a0,s1
ffffffffc0203bcc:	ae3ff0ef          	jal	ra,ffffffffc02036ae <find_vma>
ffffffffc0203bd0:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc0203bd2:	14050563          	beqz	a0,ffffffffc0203d1c <vmm_init+0x264>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203bd6:	85d2                	mv	a1,s4
ffffffffc0203bd8:	8526                	mv	a0,s1
ffffffffc0203bda:	ad5ff0ef          	jal	ra,ffffffffc02036ae <find_vma>
        assert(vma3 == NULL);
ffffffffc0203bde:	16051f63          	bnez	a0,ffffffffc0203d5c <vmm_init+0x2a4>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203be2:	00340593          	addi	a1,s0,3
ffffffffc0203be6:	8526                	mv	a0,s1
ffffffffc0203be8:	ac7ff0ef          	jal	ra,ffffffffc02036ae <find_vma>
        assert(vma4 == NULL);
ffffffffc0203bec:	1a051863          	bnez	a0,ffffffffc0203d9c <vmm_init+0x2e4>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203bf0:	00440593          	addi	a1,s0,4
ffffffffc0203bf4:	8526                	mv	a0,s1
ffffffffc0203bf6:	ab9ff0ef          	jal	ra,ffffffffc02036ae <find_vma>
        assert(vma5 == NULL);
ffffffffc0203bfa:	18051163          	bnez	a0,ffffffffc0203d7c <vmm_init+0x2c4>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203bfe:	00893783          	ld	a5,8(s2)
ffffffffc0203c02:	0a879d63          	bne	a5,s0,ffffffffc0203cbc <vmm_init+0x204>
ffffffffc0203c06:	01093783          	ld	a5,16(s2)
ffffffffc0203c0a:	0b479963          	bne	a5,s4,ffffffffc0203cbc <vmm_init+0x204>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203c0e:	0089b783          	ld	a5,8(s3)
ffffffffc0203c12:	0c879563          	bne	a5,s0,ffffffffc0203cdc <vmm_init+0x224>
ffffffffc0203c16:	0109b783          	ld	a5,16(s3)
ffffffffc0203c1a:	0d479163          	bne	a5,s4,ffffffffc0203cdc <vmm_init+0x224>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203c1e:	0415                	addi	s0,s0,5
ffffffffc0203c20:	0a15                	addi	s4,s4,5
ffffffffc0203c22:	f9541be3          	bne	s0,s5,ffffffffc0203bb8 <vmm_init+0x100>
ffffffffc0203c26:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203c28:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203c2a:	85a2                	mv	a1,s0
ffffffffc0203c2c:	8526                	mv	a0,s1
ffffffffc0203c2e:	a81ff0ef          	jal	ra,ffffffffc02036ae <find_vma>
ffffffffc0203c32:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0203c36:	c90d                	beqz	a0,ffffffffc0203c68 <vmm_init+0x1b0>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203c38:	6914                	ld	a3,16(a0)
ffffffffc0203c3a:	6510                	ld	a2,8(a0)
ffffffffc0203c3c:	00003517          	auipc	a0,0x3
ffffffffc0203c40:	20c50513          	addi	a0,a0,524 # ffffffffc0206e48 <default_pmm_manager+0xa78>
ffffffffc0203c44:	d50fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc0203c48:	00003697          	auipc	a3,0x3
ffffffffc0203c4c:	22868693          	addi	a3,a3,552 # ffffffffc0206e70 <default_pmm_manager+0xaa0>
ffffffffc0203c50:	00002617          	auipc	a2,0x2
ffffffffc0203c54:	3d060613          	addi	a2,a2,976 # ffffffffc0206020 <commands+0x798>
ffffffffc0203c58:	17700593          	li	a1,375
ffffffffc0203c5c:	00003517          	auipc	a0,0x3
ffffffffc0203c60:	01450513          	addi	a0,a0,20 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203c64:	feafc0ef          	jal	ra,ffffffffc020044e <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc0203c68:	147d                	addi	s0,s0,-1
ffffffffc0203c6a:	fd2410e3          	bne	s0,s2,ffffffffc0203c2a <vmm_init+0x172>
    }

    mm_destroy(mm);
ffffffffc0203c6e:	8526                	mv	a0,s1
ffffffffc0203c70:	b4fff0ef          	jal	ra,ffffffffc02037be <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203c74:	00003517          	auipc	a0,0x3
ffffffffc0203c78:	21450513          	addi	a0,a0,532 # ffffffffc0206e88 <default_pmm_manager+0xab8>
ffffffffc0203c7c:	d18fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0203c80:	7442                	ld	s0,48(sp)
ffffffffc0203c82:	70e2                	ld	ra,56(sp)
ffffffffc0203c84:	74a2                	ld	s1,40(sp)
ffffffffc0203c86:	7902                	ld	s2,32(sp)
ffffffffc0203c88:	69e2                	ld	s3,24(sp)
ffffffffc0203c8a:	6a42                	ld	s4,16(sp)
ffffffffc0203c8c:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203c8e:	00003517          	auipc	a0,0x3
ffffffffc0203c92:	21a50513          	addi	a0,a0,538 # ffffffffc0206ea8 <default_pmm_manager+0xad8>
}
ffffffffc0203c96:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203c98:	cfcfc06f          	j	ffffffffc0200194 <cprintf>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203c9c:	00003697          	auipc	a3,0x3
ffffffffc0203ca0:	0c468693          	addi	a3,a3,196 # ffffffffc0206d60 <default_pmm_manager+0x990>
ffffffffc0203ca4:	00002617          	auipc	a2,0x2
ffffffffc0203ca8:	37c60613          	addi	a2,a2,892 # ffffffffc0206020 <commands+0x798>
ffffffffc0203cac:	15b00593          	li	a1,347
ffffffffc0203cb0:	00003517          	auipc	a0,0x3
ffffffffc0203cb4:	fc050513          	addi	a0,a0,-64 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203cb8:	f96fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203cbc:	00003697          	auipc	a3,0x3
ffffffffc0203cc0:	12c68693          	addi	a3,a3,300 # ffffffffc0206de8 <default_pmm_manager+0xa18>
ffffffffc0203cc4:	00002617          	auipc	a2,0x2
ffffffffc0203cc8:	35c60613          	addi	a2,a2,860 # ffffffffc0206020 <commands+0x798>
ffffffffc0203ccc:	16c00593          	li	a1,364
ffffffffc0203cd0:	00003517          	auipc	a0,0x3
ffffffffc0203cd4:	fa050513          	addi	a0,a0,-96 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203cd8:	f76fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203cdc:	00003697          	auipc	a3,0x3
ffffffffc0203ce0:	13c68693          	addi	a3,a3,316 # ffffffffc0206e18 <default_pmm_manager+0xa48>
ffffffffc0203ce4:	00002617          	auipc	a2,0x2
ffffffffc0203ce8:	33c60613          	addi	a2,a2,828 # ffffffffc0206020 <commands+0x798>
ffffffffc0203cec:	16d00593          	li	a1,365
ffffffffc0203cf0:	00003517          	auipc	a0,0x3
ffffffffc0203cf4:	f8050513          	addi	a0,a0,-128 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203cf8:	f56fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0203cfc:	00003697          	auipc	a3,0x3
ffffffffc0203d00:	04c68693          	addi	a3,a3,76 # ffffffffc0206d48 <default_pmm_manager+0x978>
ffffffffc0203d04:	00002617          	auipc	a2,0x2
ffffffffc0203d08:	31c60613          	addi	a2,a2,796 # ffffffffc0206020 <commands+0x798>
ffffffffc0203d0c:	15900593          	li	a1,345
ffffffffc0203d10:	00003517          	auipc	a0,0x3
ffffffffc0203d14:	f6050513          	addi	a0,a0,-160 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203d18:	f36fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2 != NULL);
ffffffffc0203d1c:	00003697          	auipc	a3,0x3
ffffffffc0203d20:	08c68693          	addi	a3,a3,140 # ffffffffc0206da8 <default_pmm_manager+0x9d8>
ffffffffc0203d24:	00002617          	auipc	a2,0x2
ffffffffc0203d28:	2fc60613          	addi	a2,a2,764 # ffffffffc0206020 <commands+0x798>
ffffffffc0203d2c:	16400593          	li	a1,356
ffffffffc0203d30:	00003517          	auipc	a0,0x3
ffffffffc0203d34:	f4050513          	addi	a0,a0,-192 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203d38:	f16fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1 != NULL);
ffffffffc0203d3c:	00003697          	auipc	a3,0x3
ffffffffc0203d40:	05c68693          	addi	a3,a3,92 # ffffffffc0206d98 <default_pmm_manager+0x9c8>
ffffffffc0203d44:	00002617          	auipc	a2,0x2
ffffffffc0203d48:	2dc60613          	addi	a2,a2,732 # ffffffffc0206020 <commands+0x798>
ffffffffc0203d4c:	16200593          	li	a1,354
ffffffffc0203d50:	00003517          	auipc	a0,0x3
ffffffffc0203d54:	f2050513          	addi	a0,a0,-224 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203d58:	ef6fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma3 == NULL);
ffffffffc0203d5c:	00003697          	auipc	a3,0x3
ffffffffc0203d60:	05c68693          	addi	a3,a3,92 # ffffffffc0206db8 <default_pmm_manager+0x9e8>
ffffffffc0203d64:	00002617          	auipc	a2,0x2
ffffffffc0203d68:	2bc60613          	addi	a2,a2,700 # ffffffffc0206020 <commands+0x798>
ffffffffc0203d6c:	16600593          	li	a1,358
ffffffffc0203d70:	00003517          	auipc	a0,0x3
ffffffffc0203d74:	f0050513          	addi	a0,a0,-256 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203d78:	ed6fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma5 == NULL);
ffffffffc0203d7c:	00003697          	auipc	a3,0x3
ffffffffc0203d80:	05c68693          	addi	a3,a3,92 # ffffffffc0206dd8 <default_pmm_manager+0xa08>
ffffffffc0203d84:	00002617          	auipc	a2,0x2
ffffffffc0203d88:	29c60613          	addi	a2,a2,668 # ffffffffc0206020 <commands+0x798>
ffffffffc0203d8c:	16a00593          	li	a1,362
ffffffffc0203d90:	00003517          	auipc	a0,0x3
ffffffffc0203d94:	ee050513          	addi	a0,a0,-288 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203d98:	eb6fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma4 == NULL);
ffffffffc0203d9c:	00003697          	auipc	a3,0x3
ffffffffc0203da0:	02c68693          	addi	a3,a3,44 # ffffffffc0206dc8 <default_pmm_manager+0x9f8>
ffffffffc0203da4:	00002617          	auipc	a2,0x2
ffffffffc0203da8:	27c60613          	addi	a2,a2,636 # ffffffffc0206020 <commands+0x798>
ffffffffc0203dac:	16800593          	li	a1,360
ffffffffc0203db0:	00003517          	auipc	a0,0x3
ffffffffc0203db4:	ec050513          	addi	a0,a0,-320 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203db8:	e96fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm != NULL);
ffffffffc0203dbc:	00003697          	auipc	a3,0x3
ffffffffc0203dc0:	f3c68693          	addi	a3,a3,-196 # ffffffffc0206cf8 <default_pmm_manager+0x928>
ffffffffc0203dc4:	00002617          	auipc	a2,0x2
ffffffffc0203dc8:	25c60613          	addi	a2,a2,604 # ffffffffc0206020 <commands+0x798>
ffffffffc0203dcc:	14200593          	li	a1,322
ffffffffc0203dd0:	00003517          	auipc	a0,0x3
ffffffffc0203dd4:	ea050513          	addi	a0,a0,-352 # ffffffffc0206c70 <default_pmm_manager+0x8a0>
ffffffffc0203dd8:	e76fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203ddc <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc0203ddc:	7179                	addi	sp,sp,-48
ffffffffc0203dde:	f022                	sd	s0,32(sp)
ffffffffc0203de0:	f406                	sd	ra,40(sp)
ffffffffc0203de2:	ec26                	sd	s1,24(sp)
ffffffffc0203de4:	e84a                	sd	s2,16(sp)
ffffffffc0203de6:	e44e                	sd	s3,8(sp)
ffffffffc0203de8:	e052                	sd	s4,0(sp)
ffffffffc0203dea:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc0203dec:	c135                	beqz	a0,ffffffffc0203e50 <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc0203dee:	002007b7          	lui	a5,0x200
ffffffffc0203df2:	04f5e663          	bltu	a1,a5,ffffffffc0203e3e <user_mem_check+0x62>
ffffffffc0203df6:	00c584b3          	add	s1,a1,a2
ffffffffc0203dfa:	0495f263          	bgeu	a1,s1,ffffffffc0203e3e <user_mem_check+0x62>
ffffffffc0203dfe:	4785                	li	a5,1
ffffffffc0203e00:	07fe                	slli	a5,a5,0x1f
ffffffffc0203e02:	0297ee63          	bltu	a5,s1,ffffffffc0203e3e <user_mem_check+0x62>
ffffffffc0203e06:	892a                	mv	s2,a0
ffffffffc0203e08:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e0a:	6a05                	lui	s4,0x1
ffffffffc0203e0c:	a821                	j	ffffffffc0203e24 <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e0e:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e12:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203e14:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e16:	c685                	beqz	a3,ffffffffc0203e3e <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203e18:	c399                	beqz	a5,ffffffffc0203e1e <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e1a:	02e46263          	bltu	s0,a4,ffffffffc0203e3e <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0203e1e:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0203e20:	04947663          	bgeu	s0,s1,ffffffffc0203e6c <user_mem_check+0x90>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0203e24:	85a2                	mv	a1,s0
ffffffffc0203e26:	854a                	mv	a0,s2
ffffffffc0203e28:	887ff0ef          	jal	ra,ffffffffc02036ae <find_vma>
ffffffffc0203e2c:	c909                	beqz	a0,ffffffffc0203e3e <user_mem_check+0x62>
ffffffffc0203e2e:	6518                	ld	a4,8(a0)
ffffffffc0203e30:	00e46763          	bltu	s0,a4,ffffffffc0203e3e <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e34:	4d1c                	lw	a5,24(a0)
ffffffffc0203e36:	fc099ce3          	bnez	s3,ffffffffc0203e0e <user_mem_check+0x32>
ffffffffc0203e3a:	8b85                	andi	a5,a5,1
ffffffffc0203e3c:	f3ed                	bnez	a5,ffffffffc0203e1e <user_mem_check+0x42>
            return 0;
ffffffffc0203e3e:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203e40:	70a2                	ld	ra,40(sp)
ffffffffc0203e42:	7402                	ld	s0,32(sp)
ffffffffc0203e44:	64e2                	ld	s1,24(sp)
ffffffffc0203e46:	6942                	ld	s2,16(sp)
ffffffffc0203e48:	69a2                	ld	s3,8(sp)
ffffffffc0203e4a:	6a02                	ld	s4,0(sp)
ffffffffc0203e4c:	6145                	addi	sp,sp,48
ffffffffc0203e4e:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203e50:	c02007b7          	lui	a5,0xc0200
ffffffffc0203e54:	4501                	li	a0,0
ffffffffc0203e56:	fef5e5e3          	bltu	a1,a5,ffffffffc0203e40 <user_mem_check+0x64>
ffffffffc0203e5a:	962e                	add	a2,a2,a1
ffffffffc0203e5c:	fec5f2e3          	bgeu	a1,a2,ffffffffc0203e40 <user_mem_check+0x64>
ffffffffc0203e60:	c8000537          	lui	a0,0xc8000
ffffffffc0203e64:	0505                	addi	a0,a0,1
ffffffffc0203e66:	00a63533          	sltu	a0,a2,a0
ffffffffc0203e6a:	bfd9                	j	ffffffffc0203e40 <user_mem_check+0x64>
        return 1;
ffffffffc0203e6c:	4505                	li	a0,1
ffffffffc0203e6e:	bfc9                	j	ffffffffc0203e40 <user_mem_check+0x64>

ffffffffc0203e70 <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc0203e70:	8526                	mv	a0,s1
	jalr s0
ffffffffc0203e72:	9402                	jalr	s0

	jal do_exit
ffffffffc0203e74:	50a000ef          	jal	ra,ffffffffc020437e <do_exit>

ffffffffc0203e78 <alloc_proc>:

//lab4 请补充你在lab4中的代码
//lab5 function2 YOUR CODE update alloc_proc
// alloc_proc - 分配一个 proc_struct 并初始化其所有字段
static struct proc_struct *
alloc_proc(void) {
ffffffffc0203e78:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203e7a:	10800513          	li	a0,264
alloc_proc(void) {
ffffffffc0203e7e:	e022                	sd	s0,0(sp)
ffffffffc0203e80:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203e82:	de3fd0ef          	jal	ra,ffffffffc0201c64 <kmalloc>
ffffffffc0203e86:	842a                	mv	s0,a0
    if (proc != NULL) {
ffffffffc0203e88:	cd21                	beqz	a0,ffffffffc0203ee0 <alloc_proc+0x68>
        proc->state = PROC_UNINIT; // 进程状态：尚未初始化
ffffffffc0203e8a:	57fd                	li	a5,-1
ffffffffc0203e8c:	1782                	slli	a5,a5,0x20
ffffffffc0203e8e:	e11c                	sd	a5,0(a0)
        proc->runs = 0;            // 运行时间片计数
        proc->kstack = 0;          // 内核栈地址，setup_kstack 中分配
        proc->need_resched = 0;    // 是否需要重新调度
        proc->parent = NULL;       // 父进程
        proc->mm = NULL;           // 地址空间，copy_mm 中设置
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc0203e90:	07000613          	li	a2,112
ffffffffc0203e94:	4581                	li	a1,0
        proc->runs = 0;            // 运行时间片计数
ffffffffc0203e96:	00052423          	sw	zero,8(a0) # ffffffffc8000008 <end+0x7d63474>
        proc->kstack = 0;          // 内核栈地址，setup_kstack 中分配
ffffffffc0203e9a:	00053823          	sd	zero,16(a0)
        proc->need_resched = 0;    // 是否需要重新调度
ffffffffc0203e9e:	00053c23          	sd	zero,24(a0)
        proc->parent = NULL;       // 父进程
ffffffffc0203ea2:	02053023          	sd	zero,32(a0)
        proc->mm = NULL;           // 地址空间，copy_mm 中设置
ffffffffc0203ea6:	02053423          	sd	zero,40(a0)
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc0203eaa:	03050513          	addi	a0,a0,48
ffffffffc0203eae:	748010ef          	jal	ra,ffffffffc02055f6 <memset>
        proc->tf = NULL;             // 中断帧，copy_thread 中设置
        proc->pgdir = boot_pgdir_pa; // 默认共享内核页表（保存物理地址）
ffffffffc0203eb2:	00099797          	auipc	a5,0x99
ffffffffc0203eb6:	c967b783          	ld	a5,-874(a5) # ffffffffc029cb48 <boot_pgdir_pa>
        proc->tf = NULL;             // 中断帧，copy_thread 中设置
ffffffffc0203eba:	0a043023          	sd	zero,160(s0)
        proc->pgdir = boot_pgdir_pa; // 默认共享内核页表（保存物理地址）
ffffffffc0203ebe:	f45c                	sd	a5,168(s0)
        proc->flags = 0;
ffffffffc0203ec0:	0a042823          	sw	zero,176(s0)
        memset(proc->name, 0, sizeof(proc->name));
ffffffffc0203ec4:	4641                	li	a2,16
ffffffffc0203ec6:	4581                	li	a1,0
ffffffffc0203ec8:	0b440513          	addi	a0,s0,180
ffffffffc0203ecc:	72a010ef          	jal	ra,ffffffffc02055f6 <memset>
        proc->exit_code = 0;   // 退出码
ffffffffc0203ed0:	0e043423          	sd	zero,232(s0)
        proc->wait_state = 0;  // 等待状态
        proc->cptr = proc->yptr = proc->optr = NULL; // 进程关系链
ffffffffc0203ed4:	0e043823          	sd	zero,240(s0)
ffffffffc0203ed8:	0e043c23          	sd	zero,248(s0)
ffffffffc0203edc:	10043023          	sd	zero,256(s0)
    }
    return proc;
}
ffffffffc0203ee0:	60a2                	ld	ra,8(sp)
ffffffffc0203ee2:	8522                	mv	a0,s0
ffffffffc0203ee4:	6402                	ld	s0,0(sp)
ffffffffc0203ee6:	0141                	addi	sp,sp,16
ffffffffc0203ee8:	8082                	ret

ffffffffc0203eea <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0203eea:	00099797          	auipc	a5,0x99
ffffffffc0203eee:	c8e7b783          	ld	a5,-882(a5) # ffffffffc029cb78 <current>
ffffffffc0203ef2:	73c8                	ld	a0,160(a5)
ffffffffc0203ef4:	8befd06f          	j	ffffffffc0200fb2 <forkrets>

ffffffffc0203ef8 <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0203ef8:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0203efa:	00002617          	auipc	a2,0x2
ffffffffc0203efe:	5de60613          	addi	a2,a2,1502 # ffffffffc02064d8 <default_pmm_manager+0x108>
ffffffffc0203f02:	06e00593          	li	a1,110
ffffffffc0203f06:	00002517          	auipc	a0,0x2
ffffffffc0203f0a:	52a50513          	addi	a0,a0,1322 # ffffffffc0206430 <default_pmm_manager+0x60>
pa2page(uintptr_t pa)
ffffffffc0203f0e:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0203f10:	d3efc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203f14 <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc0203f14:	6d14                	ld	a3,24(a0)
}

// put_pgdir - free the memory space of PDT
static void
put_pgdir(struct mm_struct *mm)
{
ffffffffc0203f16:	1141                	addi	sp,sp,-16
ffffffffc0203f18:	e406                	sd	ra,8(sp)
ffffffffc0203f1a:	c02007b7          	lui	a5,0xc0200
ffffffffc0203f1e:	02f6ee63          	bltu	a3,a5,ffffffffc0203f5a <put_pgdir+0x46>
ffffffffc0203f22:	00099517          	auipc	a0,0x99
ffffffffc0203f26:	c4e53503          	ld	a0,-946(a0) # ffffffffc029cb70 <va_pa_offset>
ffffffffc0203f2a:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0203f2c:	82b1                	srli	a3,a3,0xc
ffffffffc0203f2e:	00099797          	auipc	a5,0x99
ffffffffc0203f32:	c2a7b783          	ld	a5,-982(a5) # ffffffffc029cb58 <npage>
ffffffffc0203f36:	02f6fe63          	bgeu	a3,a5,ffffffffc0203f72 <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0203f3a:	00003517          	auipc	a0,0x3
ffffffffc0203f3e:	70e53503          	ld	a0,1806(a0) # ffffffffc0207648 <nbase>
    free_page(kva2page(mm->pgdir));
}
ffffffffc0203f42:	60a2                	ld	ra,8(sp)
ffffffffc0203f44:	8e89                	sub	a3,a3,a0
ffffffffc0203f46:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0203f48:	00099517          	auipc	a0,0x99
ffffffffc0203f4c:	c1853503          	ld	a0,-1000(a0) # ffffffffc029cb60 <pages>
ffffffffc0203f50:	4585                	li	a1,1
ffffffffc0203f52:	9536                	add	a0,a0,a3
}
ffffffffc0203f54:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc0203f56:	f45fd06f          	j	ffffffffc0201e9a <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0203f5a:	00002617          	auipc	a2,0x2
ffffffffc0203f5e:	55660613          	addi	a2,a2,1366 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0203f62:	07c00593          	li	a1,124
ffffffffc0203f66:	00002517          	auipc	a0,0x2
ffffffffc0203f6a:	4ca50513          	addi	a0,a0,1226 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0203f6e:	ce0fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203f72:	f87ff0ef          	jal	ra,ffffffffc0203ef8 <pa2page.part.0>

ffffffffc0203f76 <do_fork>:


//lab5 function3 YOUR CODE
// do_fork - 创建新进程/线程的公共流程
int
do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf) {
ffffffffc0203f76:	7119                	addi	sp,sp,-128
ffffffffc0203f78:	f0ca                	sd	s2,96(sp)
    int ret = -E_NO_FREE_PROC;
    struct proc_struct *proc;

    if (nr_process >= MAX_PROCESS) {
ffffffffc0203f7a:	00099917          	auipc	s2,0x99
ffffffffc0203f7e:	c1690913          	addi	s2,s2,-1002 # ffffffffc029cb90 <nr_process>
ffffffffc0203f82:	00092703          	lw	a4,0(s2)
do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf) {
ffffffffc0203f86:	fc86                	sd	ra,120(sp)
ffffffffc0203f88:	f8a2                	sd	s0,112(sp)
ffffffffc0203f8a:	f4a6                	sd	s1,104(sp)
ffffffffc0203f8c:	ecce                	sd	s3,88(sp)
ffffffffc0203f8e:	e8d2                	sd	s4,80(sp)
ffffffffc0203f90:	e4d6                	sd	s5,72(sp)
ffffffffc0203f92:	e0da                	sd	s6,64(sp)
ffffffffc0203f94:	fc5e                	sd	s7,56(sp)
ffffffffc0203f96:	f862                	sd	s8,48(sp)
ffffffffc0203f98:	f466                	sd	s9,40(sp)
ffffffffc0203f9a:	f06a                	sd	s10,32(sp)
ffffffffc0203f9c:	ec6e                	sd	s11,24(sp)
    if (nr_process >= MAX_PROCESS) {
ffffffffc0203f9e:	6785                	lui	a5,0x1
ffffffffc0203fa0:	32f75163          	bge	a4,a5,ffffffffc02042c2 <do_fork+0x34c>
ffffffffc0203fa4:	8a2a                	mv	s4,a0
ffffffffc0203fa6:	89ae                	mv	s3,a1
ffffffffc0203fa8:	8432                	mv	s0,a2
        goto fork_out;
    }
    ret = -E_NO_MEM;
    if ((proc = alloc_proc()) == NULL) {
ffffffffc0203faa:	ecfff0ef          	jal	ra,ffffffffc0203e78 <alloc_proc>
ffffffffc0203fae:	84aa                	mv	s1,a0
ffffffffc0203fb0:	2c050e63          	beqz	a0,ffffffffc020428c <do_fork+0x316>
        goto fork_out;
    }

    proc->parent = current;
ffffffffc0203fb4:	00099c17          	auipc	s8,0x99
ffffffffc0203fb8:	bc4c0c13          	addi	s8,s8,-1084 # ffffffffc029cb78 <current>
ffffffffc0203fbc:	000c3783          	ld	a5,0(s8)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0203fc0:	4509                	li	a0,2
    proc->parent = current;
ffffffffc0203fc2:	f09c                	sd	a5,32(s1)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0203fc4:	e99fd0ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
    if (page != NULL)
ffffffffc0203fc8:	2a050f63          	beqz	a0,ffffffffc0204286 <do_fork+0x310>
    return page - pages + nbase;
ffffffffc0203fcc:	00099a97          	auipc	s5,0x99
ffffffffc0203fd0:	b94a8a93          	addi	s5,s5,-1132 # ffffffffc029cb60 <pages>
ffffffffc0203fd4:	000ab683          	ld	a3,0(s5)
ffffffffc0203fd8:	00003b17          	auipc	s6,0x3
ffffffffc0203fdc:	670b0b13          	addi	s6,s6,1648 # ffffffffc0207648 <nbase>
ffffffffc0203fe0:	000b3783          	ld	a5,0(s6)
ffffffffc0203fe4:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc0203fe8:	00099b97          	auipc	s7,0x99
ffffffffc0203fec:	b70b8b93          	addi	s7,s7,-1168 # ffffffffc029cb58 <npage>
    return page - pages + nbase;
ffffffffc0203ff0:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0203ff2:	5dfd                	li	s11,-1
ffffffffc0203ff4:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0203ff8:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc0203ffa:	00cddd93          	srli	s11,s11,0xc
ffffffffc0203ffe:	01b6f633          	and	a2,a3,s11
    return page2ppn(page) << PGSHIFT;
ffffffffc0204002:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204004:	2ee67263          	bgeu	a2,a4,ffffffffc02042e8 <do_fork+0x372>
    struct mm_struct *mm, *oldmm = current->mm;
ffffffffc0204008:	000c3603          	ld	a2,0(s8)
ffffffffc020400c:	00099c17          	auipc	s8,0x99
ffffffffc0204010:	b64c0c13          	addi	s8,s8,-1180 # ffffffffc029cb70 <va_pa_offset>
ffffffffc0204014:	000c3703          	ld	a4,0(s8)
ffffffffc0204018:	02863d03          	ld	s10,40(a2)
ffffffffc020401c:	96ba                	add	a3,a3,a4
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc020401e:	e894                	sd	a3,16(s1)
    if (oldmm == NULL) {
ffffffffc0204020:	280d0463          	beqz	s10,ffffffffc02042a8 <do_fork+0x332>
    if (clone_flags & CLONE_VM) {
ffffffffc0204024:	e43e                	sd	a5,8(sp)
ffffffffc0204026:	100a7a13          	andi	s4,s4,256
ffffffffc020402a:	1a0a0063          	beqz	s4,ffffffffc02041ca <do_fork+0x254>
}

static inline int
mm_count_inc(struct mm_struct *mm)
{
    mm->mm_count += 1;
ffffffffc020402e:	030d2703          	lw	a4,48(s10)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204032:	018d3783          	ld	a5,24(s10)
ffffffffc0204036:	c02006b7          	lui	a3,0xc0200
ffffffffc020403a:	2705                	addiw	a4,a4,1
ffffffffc020403c:	02ed2823          	sw	a4,48(s10)
    proc->mm = mm;
ffffffffc0204040:	03a4b423          	sd	s10,40(s1)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204044:	2ad7ee63          	bltu	a5,a3,ffffffffc0204300 <do_fork+0x38a>
ffffffffc0204048:	000c3703          	ld	a4,0(s8)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc020404c:	6894                	ld	a3,16(s1)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc020404e:	8f99                	sub	a5,a5,a4
ffffffffc0204050:	f4dc                	sd	a5,168(s1)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204052:	6789                	lui	a5,0x2
ffffffffc0204054:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_softint_out_size-0x71b8>
ffffffffc0204058:	96be                	add	a3,a3,a5
    *(proc->tf) = *tf;
ffffffffc020405a:	8622                	mv	a2,s0
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc020405c:	f0d4                	sd	a3,160(s1)
    *(proc->tf) = *tf;
ffffffffc020405e:	87b6                	mv	a5,a3
ffffffffc0204060:	12040893          	addi	a7,s0,288
ffffffffc0204064:	00063803          	ld	a6,0(a2)
ffffffffc0204068:	6608                	ld	a0,8(a2)
ffffffffc020406a:	6a0c                	ld	a1,16(a2)
ffffffffc020406c:	6e18                	ld	a4,24(a2)
ffffffffc020406e:	0107b023          	sd	a6,0(a5)
ffffffffc0204072:	e788                	sd	a0,8(a5)
ffffffffc0204074:	eb8c                	sd	a1,16(a5)
ffffffffc0204076:	ef98                	sd	a4,24(a5)
ffffffffc0204078:	02060613          	addi	a2,a2,32
ffffffffc020407c:	02078793          	addi	a5,a5,32
ffffffffc0204080:	ff1612e3          	bne	a2,a7,ffffffffc0204064 <do_fork+0xee>
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)(proc->tf) : esp;
ffffffffc0204084:	14098163          	beqz	s3,ffffffffc02041c6 <do_fork+0x250>
ffffffffc0204088:	0136b823          	sd	s3,16(a3) # ffffffffc0200010 <kern_entry+0x10>
    proc->tf->gpr.a0 = 0;
ffffffffc020408c:	0406b823          	sd	zero,80(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc0204090:	00000797          	auipc	a5,0x0
ffffffffc0204094:	e5a78793          	addi	a5,a5,-422 # ffffffffc0203eea <forkret>
ffffffffc0204098:	f89c                	sd	a5,48(s1)
    proc->context.sp = (uintptr_t)(proc->tf);
ffffffffc020409a:	fc94                	sd	a3,56(s1)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020409c:	100027f3          	csrr	a5,sstatus
ffffffffc02040a0:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02040a2:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02040a4:	1e079e63          	bnez	a5,ffffffffc02042a0 <do_fork+0x32a>
    if (++last_pid >= MAX_PID)
ffffffffc02040a8:	00094817          	auipc	a6,0x94
ffffffffc02040ac:	63880813          	addi	a6,a6,1592 # ffffffffc02986e0 <last_pid.1>
ffffffffc02040b0:	00082783          	lw	a5,0(a6)
ffffffffc02040b4:	6709                	lui	a4,0x2
ffffffffc02040b6:	0017851b          	addiw	a0,a5,1
ffffffffc02040ba:	00a82023          	sw	a0,0(a6)
ffffffffc02040be:	08e55d63          	bge	a0,a4,ffffffffc0204158 <do_fork+0x1e2>
    if (last_pid >= next_safe)
ffffffffc02040c2:	00094317          	auipc	t1,0x94
ffffffffc02040c6:	62230313          	addi	t1,t1,1570 # ffffffffc02986e4 <next_safe.0>
ffffffffc02040ca:	00032783          	lw	a5,0(t1)
ffffffffc02040ce:	00099417          	auipc	s0,0x99
ffffffffc02040d2:	a3240413          	addi	s0,s0,-1486 # ffffffffc029cb00 <proc_list>
ffffffffc02040d6:	08f55963          	bge	a0,a5,ffffffffc0204168 <do_fork+0x1f2>
    copy_thread(proc, stack, tf);

    bool intr_flag;
    local_intr_save(intr_flag);
    {
        proc->pid = get_pid();
ffffffffc02040da:	c0c8                	sw	a0,4(s1)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc02040dc:	45a9                	li	a1,10
ffffffffc02040de:	2501                	sext.w	a0,a0
ffffffffc02040e0:	070010ef          	jal	ra,ffffffffc0205150 <hash32>
ffffffffc02040e4:	02051793          	slli	a5,a0,0x20
ffffffffc02040e8:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02040ec:	00095797          	auipc	a5,0x95
ffffffffc02040f0:	a1478793          	addi	a5,a5,-1516 # ffffffffc0298b00 <hash_list>
ffffffffc02040f4:	953e                	add	a0,a0,a5
    __list_add(elm, listelm, listelm->next);
ffffffffc02040f6:	650c                	ld	a1,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc02040f8:	7094                	ld	a3,32(s1)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc02040fa:	0d848793          	addi	a5,s1,216
    prev->next = next->prev = elm;
ffffffffc02040fe:	e19c                	sd	a5,0(a1)
    __list_add(elm, listelm, listelm->next);
ffffffffc0204100:	6410                	ld	a2,8(s0)
    prev->next = next->prev = elm;
ffffffffc0204102:	e51c                	sd	a5,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204104:	7af8                	ld	a4,240(a3)
    list_add(&proc_list, &(proc->list_link));
ffffffffc0204106:	0c848793          	addi	a5,s1,200
    elm->next = next;
ffffffffc020410a:	f0ec                	sd	a1,224(s1)
    elm->prev = prev;
ffffffffc020410c:	ece8                	sd	a0,216(s1)
    prev->next = next->prev = elm;
ffffffffc020410e:	e21c                	sd	a5,0(a2)
ffffffffc0204110:	e41c                	sd	a5,8(s0)
    elm->next = next;
ffffffffc0204112:	e8f0                	sd	a2,208(s1)
    elm->prev = prev;
ffffffffc0204114:	e4e0                	sd	s0,200(s1)
    proc->yptr = NULL;
ffffffffc0204116:	0e04bc23          	sd	zero,248(s1)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020411a:	10e4b023          	sd	a4,256(s1)
ffffffffc020411e:	c311                	beqz	a4,ffffffffc0204122 <do_fork+0x1ac>
        proc->optr->yptr = proc;
ffffffffc0204120:	ff64                	sd	s1,248(a4)
    nr_process++;
ffffffffc0204122:	00092783          	lw	a5,0(s2)
    proc->parent->cptr = proc;
ffffffffc0204126:	fae4                	sd	s1,240(a3)
    nr_process++;
ffffffffc0204128:	2785                	addiw	a5,a5,1
ffffffffc020412a:	00f92023          	sw	a5,0(s2)
    if (flag)
ffffffffc020412e:	16099163          	bnez	s3,ffffffffc0204290 <do_fork+0x31a>
        hash_proc(proc);
        set_links(proc);
    }
    local_intr_restore(intr_flag);

    wakeup_proc(proc);
ffffffffc0204132:	8526                	mv	a0,s1
ffffffffc0204134:	663000ef          	jal	ra,ffffffffc0204f96 <wakeup_proc>
    ret = proc->pid;
ffffffffc0204138:	40c8                	lw	a0,4(s1)
bad_fork_cleanup_kstack:
    put_kstack(proc);
bad_fork_cleanup_proc:
    kfree(proc);
    goto fork_out;
}
ffffffffc020413a:	70e6                	ld	ra,120(sp)
ffffffffc020413c:	7446                	ld	s0,112(sp)
ffffffffc020413e:	74a6                	ld	s1,104(sp)
ffffffffc0204140:	7906                	ld	s2,96(sp)
ffffffffc0204142:	69e6                	ld	s3,88(sp)
ffffffffc0204144:	6a46                	ld	s4,80(sp)
ffffffffc0204146:	6aa6                	ld	s5,72(sp)
ffffffffc0204148:	6b06                	ld	s6,64(sp)
ffffffffc020414a:	7be2                	ld	s7,56(sp)
ffffffffc020414c:	7c42                	ld	s8,48(sp)
ffffffffc020414e:	7ca2                	ld	s9,40(sp)
ffffffffc0204150:	7d02                	ld	s10,32(sp)
ffffffffc0204152:	6de2                	ld	s11,24(sp)
ffffffffc0204154:	6109                	addi	sp,sp,128
ffffffffc0204156:	8082                	ret
        last_pid = 1;
ffffffffc0204158:	4785                	li	a5,1
ffffffffc020415a:	00f82023          	sw	a5,0(a6)
        goto inside;
ffffffffc020415e:	4505                	li	a0,1
ffffffffc0204160:	00094317          	auipc	t1,0x94
ffffffffc0204164:	58430313          	addi	t1,t1,1412 # ffffffffc02986e4 <next_safe.0>
    return listelm->next;
ffffffffc0204168:	00099417          	auipc	s0,0x99
ffffffffc020416c:	99840413          	addi	s0,s0,-1640 # ffffffffc029cb00 <proc_list>
ffffffffc0204170:	00843e03          	ld	t3,8(s0)
        next_safe = MAX_PID;
ffffffffc0204174:	6789                	lui	a5,0x2
ffffffffc0204176:	00f32023          	sw	a5,0(t1)
ffffffffc020417a:	86aa                	mv	a3,a0
ffffffffc020417c:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc020417e:	6e89                	lui	t4,0x2
ffffffffc0204180:	128e0c63          	beq	t3,s0,ffffffffc02042b8 <do_fork+0x342>
ffffffffc0204184:	88ae                	mv	a7,a1
ffffffffc0204186:	87f2                	mv	a5,t3
ffffffffc0204188:	6609                	lui	a2,0x2
ffffffffc020418a:	a811                	j	ffffffffc020419e <do_fork+0x228>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc020418c:	00e6d663          	bge	a3,a4,ffffffffc0204198 <do_fork+0x222>
ffffffffc0204190:	00c75463          	bge	a4,a2,ffffffffc0204198 <do_fork+0x222>
ffffffffc0204194:	863a                	mv	a2,a4
ffffffffc0204196:	4885                	li	a7,1
ffffffffc0204198:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc020419a:	00878d63          	beq	a5,s0,ffffffffc02041b4 <do_fork+0x23e>
            if (proc->pid == last_pid)
ffffffffc020419e:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_softint_out_size-0x715c>
ffffffffc02041a2:	fed715e3          	bne	a4,a3,ffffffffc020418c <do_fork+0x216>
                if (++last_pid >= next_safe)
ffffffffc02041a6:	2685                	addiw	a3,a3,1
ffffffffc02041a8:	0ec6d763          	bge	a3,a2,ffffffffc0204296 <do_fork+0x320>
ffffffffc02041ac:	679c                	ld	a5,8(a5)
ffffffffc02041ae:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc02041b0:	fe8797e3          	bne	a5,s0,ffffffffc020419e <do_fork+0x228>
ffffffffc02041b4:	c581                	beqz	a1,ffffffffc02041bc <do_fork+0x246>
ffffffffc02041b6:	00d82023          	sw	a3,0(a6)
ffffffffc02041ba:	8536                	mv	a0,a3
ffffffffc02041bc:	f0088fe3          	beqz	a7,ffffffffc02040da <do_fork+0x164>
ffffffffc02041c0:	00c32023          	sw	a2,0(t1)
ffffffffc02041c4:	bf19                	j	ffffffffc02040da <do_fork+0x164>
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)(proc->tf) : esp;
ffffffffc02041c6:	89b6                	mv	s3,a3
ffffffffc02041c8:	b5c1                	j	ffffffffc0204088 <do_fork+0x112>
    if ((mm = mm_create()) == NULL) {
ffffffffc02041ca:	cb4ff0ef          	jal	ra,ffffffffc020367e <mm_create>
ffffffffc02041ce:	8caa                	mv	s9,a0
ffffffffc02041d0:	c159                	beqz	a0,ffffffffc0204256 <do_fork+0x2e0>
    if ((page = alloc_page()) == NULL)
ffffffffc02041d2:	4505                	li	a0,1
ffffffffc02041d4:	c89fd0ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc02041d8:	cd25                	beqz	a0,ffffffffc0204250 <do_fork+0x2da>
    return page - pages + nbase;
ffffffffc02041da:	000ab683          	ld	a3,0(s5)
ffffffffc02041de:	67a2                	ld	a5,8(sp)
    return KADDR(page2pa(page));
ffffffffc02041e0:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc02041e4:	40d506b3          	sub	a3,a0,a3
ffffffffc02041e8:	8699                	srai	a3,a3,0x6
ffffffffc02041ea:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc02041ec:	01b6fdb3          	and	s11,a3,s11
    return page2ppn(page) << PGSHIFT;
ffffffffc02041f0:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02041f2:	0eedfb63          	bgeu	s11,a4,ffffffffc02042e8 <do_fork+0x372>
ffffffffc02041f6:	000c3a03          	ld	s4,0(s8)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc02041fa:	6605                	lui	a2,0x1
ffffffffc02041fc:	00099597          	auipc	a1,0x99
ffffffffc0204200:	9545b583          	ld	a1,-1708(a1) # ffffffffc029cb50 <boot_pgdir_va>
ffffffffc0204204:	9a36                	add	s4,s4,a3
ffffffffc0204206:	8552                	mv	a0,s4
ffffffffc0204208:	400010ef          	jal	ra,ffffffffc0205608 <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc020420c:	038d0d93          	addi	s11,s10,56
    mm->pgdir = pgdir;
ffffffffc0204210:	014cbc23          	sd	s4,24(s9)
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0204214:	4785                	li	a5,1
ffffffffc0204216:	40fdb7af          	amoor.d	a5,a5,(s11)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc020421a:	8b85                	andi	a5,a5,1
ffffffffc020421c:	4a05                	li	s4,1
ffffffffc020421e:	c799                	beqz	a5,ffffffffc020422c <do_fork+0x2b6>
    {
        schedule();
ffffffffc0204220:	5f7000ef          	jal	ra,ffffffffc0205016 <schedule>
ffffffffc0204224:	414db7af          	amoor.d	a5,s4,(s11)
    while (!try_lock(lock))
ffffffffc0204228:	8b85                	andi	a5,a5,1
ffffffffc020422a:	fbfd                	bnez	a5,ffffffffc0204220 <do_fork+0x2aa>
        ret = dup_mmap(mm, oldmm);
ffffffffc020422c:	85ea                	mv	a1,s10
ffffffffc020422e:	8566                	mv	a0,s9
ffffffffc0204230:	e90ff0ef          	jal	ra,ffffffffc02038c0 <dup_mmap>
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0204234:	57f9                	li	a5,-2
ffffffffc0204236:	60fdb7af          	amoand.d	a5,a5,(s11)
ffffffffc020423a:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc020423c:	cbc1                	beqz	a5,ffffffffc02042cc <do_fork+0x356>
good_mm:
ffffffffc020423e:	8d66                	mv	s10,s9
    if (ret != 0) {
ffffffffc0204240:	de0507e3          	beqz	a0,ffffffffc020402e <do_fork+0xb8>
    exit_mmap(mm);
ffffffffc0204244:	8566                	mv	a0,s9
ffffffffc0204246:	f14ff0ef          	jal	ra,ffffffffc020395a <exit_mmap>
    put_pgdir(mm);
ffffffffc020424a:	8566                	mv	a0,s9
ffffffffc020424c:	cc9ff0ef          	jal	ra,ffffffffc0203f14 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204250:	8566                	mv	a0,s9
ffffffffc0204252:	d6cff0ef          	jal	ra,ffffffffc02037be <mm_destroy>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc0204256:	6894                	ld	a3,16(s1)
    return pa2page(PADDR(kva));
ffffffffc0204258:	c02007b7          	lui	a5,0xc0200
ffffffffc020425c:	0af6ef63          	bltu	a3,a5,ffffffffc020431a <do_fork+0x3a4>
ffffffffc0204260:	000c3783          	ld	a5,0(s8)
    if (PPN(pa) >= npage)
ffffffffc0204264:	000bb703          	ld	a4,0(s7)
    return pa2page(PADDR(kva));
ffffffffc0204268:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc020426c:	83b1                	srli	a5,a5,0xc
ffffffffc020426e:	06e7fb63          	bgeu	a5,a4,ffffffffc02042e4 <do_fork+0x36e>
    return &pages[PPN(pa) - nbase];
ffffffffc0204272:	000b3703          	ld	a4,0(s6)
ffffffffc0204276:	000ab503          	ld	a0,0(s5)
ffffffffc020427a:	4589                	li	a1,2
ffffffffc020427c:	8f99                	sub	a5,a5,a4
ffffffffc020427e:	079a                	slli	a5,a5,0x6
ffffffffc0204280:	953e                	add	a0,a0,a5
ffffffffc0204282:	c19fd0ef          	jal	ra,ffffffffc0201e9a <free_pages>
    kfree(proc);
ffffffffc0204286:	8526                	mv	a0,s1
ffffffffc0204288:	a8dfd0ef          	jal	ra,ffffffffc0201d14 <kfree>
    ret = -E_NO_MEM;
ffffffffc020428c:	5571                	li	a0,-4
    return ret;
ffffffffc020428e:	b575                	j	ffffffffc020413a <do_fork+0x1c4>
        intr_enable();
ffffffffc0204290:	edefc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0204294:	bd79                	j	ffffffffc0204132 <do_fork+0x1bc>
                    if (last_pid >= MAX_PID)
ffffffffc0204296:	01d6c363          	blt	a3,t4,ffffffffc020429c <do_fork+0x326>
                        last_pid = 1;
ffffffffc020429a:	4685                	li	a3,1
                    goto repeat;
ffffffffc020429c:	4585                	li	a1,1
ffffffffc020429e:	b5cd                	j	ffffffffc0204180 <do_fork+0x20a>
        intr_disable();
ffffffffc02042a0:	ed4fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02042a4:	4985                	li	s3,1
ffffffffc02042a6:	b509                	j	ffffffffc02040a8 <do_fork+0x132>
        proc->pgdir = boot_pgdir_pa;
ffffffffc02042a8:	00099797          	auipc	a5,0x99
ffffffffc02042ac:	8a07b783          	ld	a5,-1888(a5) # ffffffffc029cb48 <boot_pgdir_pa>
        proc->mm = NULL;
ffffffffc02042b0:	0204b423          	sd	zero,40(s1)
        proc->pgdir = boot_pgdir_pa;
ffffffffc02042b4:	f4dc                	sd	a5,168(s1)
        return 0;
ffffffffc02042b6:	bb71                	j	ffffffffc0204052 <do_fork+0xdc>
ffffffffc02042b8:	c599                	beqz	a1,ffffffffc02042c6 <do_fork+0x350>
ffffffffc02042ba:	00d82023          	sw	a3,0(a6)
    return last_pid;
ffffffffc02042be:	8536                	mv	a0,a3
ffffffffc02042c0:	bd29                	j	ffffffffc02040da <do_fork+0x164>
    int ret = -E_NO_FREE_PROC;
ffffffffc02042c2:	556d                	li	a0,-5
ffffffffc02042c4:	bd9d                	j	ffffffffc020413a <do_fork+0x1c4>
    return last_pid;
ffffffffc02042c6:	00082503          	lw	a0,0(a6)
ffffffffc02042ca:	bd01                	j	ffffffffc02040da <do_fork+0x164>
    {
        panic("Unlock failed.\n");
ffffffffc02042cc:	00003617          	auipc	a2,0x3
ffffffffc02042d0:	c0460613          	addi	a2,a2,-1020 # ffffffffc0206ed0 <default_pmm_manager+0xb00>
ffffffffc02042d4:	03f00593          	li	a1,63
ffffffffc02042d8:	00003517          	auipc	a0,0x3
ffffffffc02042dc:	c0850513          	addi	a0,a0,-1016 # ffffffffc0206ee0 <default_pmm_manager+0xb10>
ffffffffc02042e0:	96efc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02042e4:	c15ff0ef          	jal	ra,ffffffffc0203ef8 <pa2page.part.0>
    return KADDR(page2pa(page));
ffffffffc02042e8:	00002617          	auipc	a2,0x2
ffffffffc02042ec:	12060613          	addi	a2,a2,288 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc02042f0:	07600593          	li	a1,118
ffffffffc02042f4:	00002517          	auipc	a0,0x2
ffffffffc02042f8:	13c50513          	addi	a0,a0,316 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc02042fc:	952fc0ef          	jal	ra,ffffffffc020044e <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204300:	86be                	mv	a3,a5
ffffffffc0204302:	00002617          	auipc	a2,0x2
ffffffffc0204306:	1ae60613          	addi	a2,a2,430 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc020430a:	16900593          	li	a1,361
ffffffffc020430e:	00003517          	auipc	a0,0x3
ffffffffc0204312:	bea50513          	addi	a0,a0,-1046 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204316:	938fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc020431a:	00002617          	auipc	a2,0x2
ffffffffc020431e:	19660613          	addi	a2,a2,406 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0204322:	07c00593          	li	a1,124
ffffffffc0204326:	00002517          	auipc	a0,0x2
ffffffffc020432a:	10a50513          	addi	a0,a0,266 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc020432e:	920fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204332 <kernel_thread>:
int kernel_thread(int (*fn)(void *), void *arg, uint32_t clone_flags) {
ffffffffc0204332:	7129                	addi	sp,sp,-320
ffffffffc0204334:	fa22                	sd	s0,304(sp)
ffffffffc0204336:	f626                	sd	s1,296(sp)
ffffffffc0204338:	f24a                	sd	s2,288(sp)
ffffffffc020433a:	84ae                	mv	s1,a1
ffffffffc020433c:	892a                	mv	s2,a0
ffffffffc020433e:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc0204340:	4581                	li	a1,0
ffffffffc0204342:	12000613          	li	a2,288
ffffffffc0204346:	850a                	mv	a0,sp
int kernel_thread(int (*fn)(void *), void *arg, uint32_t clone_flags) {
ffffffffc0204348:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc020434a:	2ac010ef          	jal	ra,ffffffffc02055f6 <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc020434e:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc0204350:	e4a6                	sd	s1,72(sp)
    tf.status = read_csr(sstatus);
ffffffffc0204352:	100027f3          	csrr	a5,sstatus
    tf.status &= ~SSTATUS_SIE;
ffffffffc0204356:	9bf5                	andi	a5,a5,-3
ffffffffc0204358:	1207e793          	ori	a5,a5,288
ffffffffc020435c:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags, 0, &tf);
ffffffffc020435e:	860a                	mv	a2,sp
ffffffffc0204360:	8522                	mv	a0,s0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204362:	00000797          	auipc	a5,0x0
ffffffffc0204366:	b0e78793          	addi	a5,a5,-1266 # ffffffffc0203e70 <kernel_thread_entry>
    return do_fork(clone_flags, 0, &tf);
ffffffffc020436a:	4581                	li	a1,0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc020436c:	e63e                	sd	a5,264(sp)
    return do_fork(clone_flags, 0, &tf);
ffffffffc020436e:	c09ff0ef          	jal	ra,ffffffffc0203f76 <do_fork>
}
ffffffffc0204372:	70f2                	ld	ra,312(sp)
ffffffffc0204374:	7452                	ld	s0,304(sp)
ffffffffc0204376:	74b2                	ld	s1,296(sp)
ffffffffc0204378:	7912                	ld	s2,288(sp)
ffffffffc020437a:	6131                	addi	sp,sp,320
ffffffffc020437c:	8082                	ret

ffffffffc020437e <do_exit>:

// do_exit - called by sys_exit
//   1. call exit_mmap & put_pgdir & mm_destroy to free the almost all memory space of process
//   2. set process' state as PROC_ZOMBIE, then call wakeup_proc(parent) to ask parent reclaim itself.
//   3. call scheduler to switch to other process
int do_exit(int error_code) {
ffffffffc020437e:	7179                	addi	sp,sp,-48
ffffffffc0204380:	f022                	sd	s0,32(sp)
    if (current == idleproc) {
ffffffffc0204382:	00098417          	auipc	s0,0x98
ffffffffc0204386:	7f640413          	addi	s0,s0,2038 # ffffffffc029cb78 <current>
ffffffffc020438a:	601c                	ld	a5,0(s0)
int do_exit(int error_code) {
ffffffffc020438c:	f406                	sd	ra,40(sp)
ffffffffc020438e:	ec26                	sd	s1,24(sp)
ffffffffc0204390:	e84a                	sd	s2,16(sp)
ffffffffc0204392:	e44e                	sd	s3,8(sp)
ffffffffc0204394:	e052                	sd	s4,0(sp)
    if (current == idleproc) {
ffffffffc0204396:	00098717          	auipc	a4,0x98
ffffffffc020439a:	7ea73703          	ld	a4,2026(a4) # ffffffffc029cb80 <idleproc>
ffffffffc020439e:	0ee78463          	beq	a5,a4,ffffffffc0204486 <do_exit+0x108>
        panic("idleproc exit.\n");
    }
    if (current == initproc) {
ffffffffc02043a2:	00098497          	auipc	s1,0x98
ffffffffc02043a6:	7e648493          	addi	s1,s1,2022 # ffffffffc029cb88 <initproc>
ffffffffc02043aa:	6098                	ld	a4,0(s1)
ffffffffc02043ac:	10e78363          	beq	a5,a4,ffffffffc02044b2 <do_exit+0x134>
        panic("initproc exit.\n");
    }

    /* 释放用户地址空间，并先切回内核页表 */
    struct mm_struct *mm = current->mm;
ffffffffc02043b0:	0287b983          	ld	s3,40(a5)
ffffffffc02043b4:	892a                	mv	s2,a0
    if (mm != NULL) {
ffffffffc02043b6:	00098a17          	auipc	s4,0x98
ffffffffc02043ba:	792a0a13          	addi	s4,s4,1938 # ffffffffc029cb48 <boot_pgdir_pa>
ffffffffc02043be:	02098663          	beqz	s3,ffffffffc02043ea <do_exit+0x6c>
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) | (pa >> RISCV_PGSHIFT));
ffffffffc02043c2:	000a3783          	ld	a5,0(s4)
ffffffffc02043c6:	577d                	li	a4,-1
ffffffffc02043c8:	177e                	slli	a4,a4,0x3f
ffffffffc02043ca:	83b1                	srli	a5,a5,0xc
ffffffffc02043cc:	8fd9                	or	a5,a5,a4
ffffffffc02043ce:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc02043d2:	12000073          	sfence.vma
    mm->mm_count -= 1;
ffffffffc02043d6:	0309a783          	lw	a5,48(s3)
ffffffffc02043da:	fff7871b          	addiw	a4,a5,-1
ffffffffc02043de:	02e9a823          	sw	a4,48(s3)
        lcr3(boot_pgdir_pa);
        if (mm_count_dec(mm) == 0) {
ffffffffc02043e2:	cf55                	beqz	a4,ffffffffc020449e <do_exit+0x120>
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
        }
        current->mm = NULL;
ffffffffc02043e4:	601c                	ld	a5,0(s0)
ffffffffc02043e6:	0207b423          	sd	zero,40(a5)
    }
    current->pgdir = boot_pgdir_pa;
ffffffffc02043ea:	601c                	ld	a5,0(s0)
ffffffffc02043ec:	000a3703          	ld	a4,0(s4)

    /* 标记为僵尸态，等待父进程回收 */
    current->state = PROC_ZOMBIE;
ffffffffc02043f0:	468d                	li	a3,3
ffffffffc02043f2:	c394                	sw	a3,0(a5)
    current->pgdir = boot_pgdir_pa;
ffffffffc02043f4:	f7d8                	sd	a4,168(a5)
    current->exit_code = error_code;
ffffffffc02043f6:	0f27a423          	sw	s2,232(a5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02043fa:	100027f3          	csrr	a5,sstatus
ffffffffc02043fe:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204400:	4a01                	li	s4,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204402:	e7e1                	bnez	a5,ffffffffc02044ca <do_exit+0x14c>
    bool intr_flag;
    struct proc_struct *proc;
    local_intr_save(intr_flag);
    {
        /* 唤醒等待自己的父进程 */
        proc = current->parent;
ffffffffc0204404:	601c                	ld	a5,0(s0)
ffffffffc0204406:	7388                	ld	a0,32(a5)
        if (proc != NULL && proc->wait_state == WT_CHILD) {
ffffffffc0204408:	c901                	beqz	a0,ffffffffc0204418 <do_exit+0x9a>
ffffffffc020440a:	0ec52703          	lw	a4,236(a0)
ffffffffc020440e:	800007b7          	lui	a5,0x80000
ffffffffc0204412:	0785                	addi	a5,a5,1
ffffffffc0204414:	06f70663          	beq	a4,a5,ffffffffc0204480 <do_exit+0x102>
            wakeup_proc(proc);
        }
        /* 把自己尚未回收的子进程过继给 initproc */
        while (current->cptr != NULL) {
ffffffffc0204418:	601c                	ld	a5,0(s0)
                initproc->cptr->yptr = proc;
            }
            proc->parent = initproc;
            initproc->cptr = proc;
            if (proc->state == PROC_ZOMBIE) {
                if (initproc->wait_state == WT_CHILD) {
ffffffffc020441a:	800009b7          	lui	s3,0x80000
            if (proc->state == PROC_ZOMBIE) {
ffffffffc020441e:	490d                	li	s2,3
        while (current->cptr != NULL) {
ffffffffc0204420:	7bfc                	ld	a5,240(a5)
                if (initproc->wait_state == WT_CHILD) {
ffffffffc0204422:	0985                	addi	s3,s3,1
        while (current->cptr != NULL) {
ffffffffc0204424:	e789                	bnez	a5,ffffffffc020442e <do_exit+0xb0>
ffffffffc0204426:	a805                	j	ffffffffc0204456 <do_exit+0xd8>
ffffffffc0204428:	601c                	ld	a5,0(s0)
ffffffffc020442a:	7bfc                	ld	a5,240(a5)
ffffffffc020442c:	c78d                	beqz	a5,ffffffffc0204456 <do_exit+0xd8>
            if ((proc->optr = initproc->cptr) != NULL) {
ffffffffc020442e:	6088                	ld	a0,0(s1)
            proc->yptr = NULL;
ffffffffc0204430:	0e07bc23          	sd	zero,248(a5) # ffffffff800000f8 <_binary_obj___user_waitkill_out_size+0xffffffff7fff6210>
            if ((proc->optr = initproc->cptr) != NULL) {
ffffffffc0204434:	7978                	ld	a4,240(a0)
ffffffffc0204436:	10e7b023          	sd	a4,256(a5)
ffffffffc020443a:	c311                	beqz	a4,ffffffffc020443e <do_exit+0xc0>
                initproc->cptr->yptr = proc;
ffffffffc020443c:	ff7c                	sd	a5,248(a4)
            if (proc->state == PROC_ZOMBIE) {
ffffffffc020443e:	4398                	lw	a4,0(a5)
            proc->parent = initproc;
ffffffffc0204440:	f388                	sd	a0,32(a5)
            initproc->cptr = proc;
ffffffffc0204442:	f97c                	sd	a5,240(a0)
            if (proc->state == PROC_ZOMBIE) {
ffffffffc0204444:	ff2712e3          	bne	a4,s2,ffffffffc0204428 <do_exit+0xaa>
                if (initproc->wait_state == WT_CHILD) {
ffffffffc0204448:	0ec52783          	lw	a5,236(a0)
ffffffffc020444c:	fd379ee3          	bne	a5,s3,ffffffffc0204428 <do_exit+0xaa>
                    wakeup_proc(initproc);
ffffffffc0204450:	347000ef          	jal	ra,ffffffffc0204f96 <wakeup_proc>
ffffffffc0204454:	bfd1                	j	ffffffffc0204428 <do_exit+0xaa>
    if (flag)
ffffffffc0204456:	020a1263          	bnez	s4,ffffffffc020447a <do_exit+0xfc>
        }
    }
    local_intr_restore(intr_flag);

    /* 让出 CPU，永不返回 */
    schedule();
ffffffffc020445a:	3bd000ef          	jal	ra,ffffffffc0205016 <schedule>
    panic("do_exit will not return!! %d.\n", current->pid);
ffffffffc020445e:	601c                	ld	a5,0(s0)
ffffffffc0204460:	00003617          	auipc	a2,0x3
ffffffffc0204464:	ad060613          	addi	a2,a2,-1328 # ffffffffc0206f30 <default_pmm_manager+0xb60>
ffffffffc0204468:	1fd00593          	li	a1,509
ffffffffc020446c:	43d4                	lw	a3,4(a5)
ffffffffc020446e:	00003517          	auipc	a0,0x3
ffffffffc0204472:	a8a50513          	addi	a0,a0,-1398 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204476:	fd9fb0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_enable();
ffffffffc020447a:	cf4fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020447e:	bff1                	j	ffffffffc020445a <do_exit+0xdc>
            wakeup_proc(proc);
ffffffffc0204480:	317000ef          	jal	ra,ffffffffc0204f96 <wakeup_proc>
ffffffffc0204484:	bf51                	j	ffffffffc0204418 <do_exit+0x9a>
        panic("idleproc exit.\n");
ffffffffc0204486:	00003617          	auipc	a2,0x3
ffffffffc020448a:	a8a60613          	addi	a2,a2,-1398 # ffffffffc0206f10 <default_pmm_manager+0xb40>
ffffffffc020448e:	1c900593          	li	a1,457
ffffffffc0204492:	00003517          	auipc	a0,0x3
ffffffffc0204496:	a6650513          	addi	a0,a0,-1434 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc020449a:	fb5fb0ef          	jal	ra,ffffffffc020044e <__panic>
            exit_mmap(mm);
ffffffffc020449e:	854e                	mv	a0,s3
ffffffffc02044a0:	cbaff0ef          	jal	ra,ffffffffc020395a <exit_mmap>
            put_pgdir(mm);
ffffffffc02044a4:	854e                	mv	a0,s3
ffffffffc02044a6:	a6fff0ef          	jal	ra,ffffffffc0203f14 <put_pgdir>
            mm_destroy(mm);
ffffffffc02044aa:	854e                	mv	a0,s3
ffffffffc02044ac:	b12ff0ef          	jal	ra,ffffffffc02037be <mm_destroy>
ffffffffc02044b0:	bf15                	j	ffffffffc02043e4 <do_exit+0x66>
        panic("initproc exit.\n");
ffffffffc02044b2:	00003617          	auipc	a2,0x3
ffffffffc02044b6:	a6e60613          	addi	a2,a2,-1426 # ffffffffc0206f20 <default_pmm_manager+0xb50>
ffffffffc02044ba:	1cc00593          	li	a1,460
ffffffffc02044be:	00003517          	auipc	a0,0x3
ffffffffc02044c2:	a3a50513          	addi	a0,a0,-1478 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc02044c6:	f89fb0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_disable();
ffffffffc02044ca:	caafc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02044ce:	4a05                	li	s4,1
ffffffffc02044d0:	bf15                	j	ffffffffc0204404 <do_exit+0x86>

ffffffffc02044d2 <do_wait.part.0>:
    panic("already exit: %e.\n", ret);
}

// do_wait - 等待子进程退出并回收其资源
int
do_wait(int pid, int *code_store) {
ffffffffc02044d2:	715d                	addi	sp,sp,-80
ffffffffc02044d4:	f84a                	sd	s2,48(sp)
ffffffffc02044d6:	f44e                	sd	s3,40(sp)
    }

    if (haskid) {
        /* 有子进程但尚未退出，睡眠等待 */
        current->state = PROC_SLEEPING;
        current->wait_state = WT_CHILD;
ffffffffc02044d8:	80000937          	lui	s2,0x80000
    if (0 < pid && pid < MAX_PID)
ffffffffc02044dc:	6989                	lui	s3,0x2
do_wait(int pid, int *code_store) {
ffffffffc02044de:	fc26                	sd	s1,56(sp)
ffffffffc02044e0:	f052                	sd	s4,32(sp)
ffffffffc02044e2:	ec56                	sd	s5,24(sp)
ffffffffc02044e4:	e85a                	sd	s6,16(sp)
ffffffffc02044e6:	e45e                	sd	s7,8(sp)
ffffffffc02044e8:	e486                	sd	ra,72(sp)
ffffffffc02044ea:	e0a2                	sd	s0,64(sp)
ffffffffc02044ec:	84aa                	mv	s1,a0
ffffffffc02044ee:	8a2e                	mv	s4,a1
        proc = current->cptr;
ffffffffc02044f0:	00098b97          	auipc	s7,0x98
ffffffffc02044f4:	688b8b93          	addi	s7,s7,1672 # ffffffffc029cb78 <current>
    if (0 < pid && pid < MAX_PID)
ffffffffc02044f8:	00050b1b          	sext.w	s6,a0
ffffffffc02044fc:	fff50a9b          	addiw	s5,a0,-1
ffffffffc0204500:	19f9                	addi	s3,s3,-2
        current->wait_state = WT_CHILD;
ffffffffc0204502:	0905                	addi	s2,s2,1
    if (pid != 0) {
ffffffffc0204504:	ccbd                	beqz	s1,ffffffffc0204582 <do_wait.part.0+0xb0>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204506:	0359e863          	bltu	s3,s5,ffffffffc0204536 <do_wait.part.0+0x64>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc020450a:	45a9                	li	a1,10
ffffffffc020450c:	855a                	mv	a0,s6
ffffffffc020450e:	443000ef          	jal	ra,ffffffffc0205150 <hash32>
ffffffffc0204512:	02051793          	slli	a5,a0,0x20
ffffffffc0204516:	01c7d513          	srli	a0,a5,0x1c
ffffffffc020451a:	00094797          	auipc	a5,0x94
ffffffffc020451e:	5e678793          	addi	a5,a5,1510 # ffffffffc0298b00 <hash_list>
ffffffffc0204522:	953e                	add	a0,a0,a5
ffffffffc0204524:	842a                	mv	s0,a0
        while ((le = list_next(le)) != list)
ffffffffc0204526:	a029                	j	ffffffffc0204530 <do_wait.part.0+0x5e>
            if (proc->pid == pid)
ffffffffc0204528:	f2c42783          	lw	a5,-212(s0)
ffffffffc020452c:	02978163          	beq	a5,s1,ffffffffc020454e <do_wait.part.0+0x7c>
ffffffffc0204530:	6400                	ld	s0,8(s0)
        while ((le = list_next(le)) != list)
ffffffffc0204532:	fe851be3          	bne	a0,s0,ffffffffc0204528 <do_wait.part.0+0x56>
        if (current->flags & PF_EXITING) {
            do_exit(-E_KILLED);
        }
        goto repeat;
    }
    return -E_BAD_PROC;
ffffffffc0204536:	5579                	li	a0,-2
    local_intr_restore(intr_flag);

    put_kstack(proc);
    kfree(proc);
    return 0;
}
ffffffffc0204538:	60a6                	ld	ra,72(sp)
ffffffffc020453a:	6406                	ld	s0,64(sp)
ffffffffc020453c:	74e2                	ld	s1,56(sp)
ffffffffc020453e:	7942                	ld	s2,48(sp)
ffffffffc0204540:	79a2                	ld	s3,40(sp)
ffffffffc0204542:	7a02                	ld	s4,32(sp)
ffffffffc0204544:	6ae2                	ld	s5,24(sp)
ffffffffc0204546:	6b42                	ld	s6,16(sp)
ffffffffc0204548:	6ba2                	ld	s7,8(sp)
ffffffffc020454a:	6161                	addi	sp,sp,80
ffffffffc020454c:	8082                	ret
        if (proc != NULL && proc->parent == current) {
ffffffffc020454e:	000bb683          	ld	a3,0(s7)
ffffffffc0204552:	f4843783          	ld	a5,-184(s0)
ffffffffc0204556:	fed790e3          	bne	a5,a3,ffffffffc0204536 <do_wait.part.0+0x64>
            if (proc->state == PROC_ZOMBIE) {
ffffffffc020455a:	f2842703          	lw	a4,-216(s0)
ffffffffc020455e:	478d                	li	a5,3
ffffffffc0204560:	0ef70b63          	beq	a4,a5,ffffffffc0204656 <do_wait.part.0+0x184>
        current->state = PROC_SLEEPING;
ffffffffc0204564:	4785                	li	a5,1
ffffffffc0204566:	c29c                	sw	a5,0(a3)
        current->wait_state = WT_CHILD;
ffffffffc0204568:	0f26a623          	sw	s2,236(a3)
        schedule();
ffffffffc020456c:	2ab000ef          	jal	ra,ffffffffc0205016 <schedule>
        if (current->flags & PF_EXITING) {
ffffffffc0204570:	000bb783          	ld	a5,0(s7)
ffffffffc0204574:	0b07a783          	lw	a5,176(a5)
ffffffffc0204578:	8b85                	andi	a5,a5,1
ffffffffc020457a:	d7c9                	beqz	a5,ffffffffc0204504 <do_wait.part.0+0x32>
            do_exit(-E_KILLED);
ffffffffc020457c:	555d                	li	a0,-9
ffffffffc020457e:	e01ff0ef          	jal	ra,ffffffffc020437e <do_exit>
        proc = current->cptr;
ffffffffc0204582:	000bb683          	ld	a3,0(s7)
ffffffffc0204586:	7ae0                	ld	s0,240(a3)
        for (; proc != NULL; proc = proc->optr) {
ffffffffc0204588:	d45d                	beqz	s0,ffffffffc0204536 <do_wait.part.0+0x64>
            if (proc->state == PROC_ZOMBIE) {
ffffffffc020458a:	470d                	li	a4,3
ffffffffc020458c:	a021                	j	ffffffffc0204594 <do_wait.part.0+0xc2>
        for (; proc != NULL; proc = proc->optr) {
ffffffffc020458e:	10043403          	ld	s0,256(s0)
ffffffffc0204592:	d869                	beqz	s0,ffffffffc0204564 <do_wait.part.0+0x92>
            if (proc->state == PROC_ZOMBIE) {
ffffffffc0204594:	401c                	lw	a5,0(s0)
ffffffffc0204596:	fee79ce3          	bne	a5,a4,ffffffffc020458e <do_wait.part.0+0xbc>
    if (proc == idleproc || proc == initproc) {
ffffffffc020459a:	00098797          	auipc	a5,0x98
ffffffffc020459e:	5e67b783          	ld	a5,1510(a5) # ffffffffc029cb80 <idleproc>
ffffffffc02045a2:	0c878963          	beq	a5,s0,ffffffffc0204674 <do_wait.part.0+0x1a2>
ffffffffc02045a6:	00098797          	auipc	a5,0x98
ffffffffc02045aa:	5e27b783          	ld	a5,1506(a5) # ffffffffc029cb88 <initproc>
ffffffffc02045ae:	0cf40363          	beq	s0,a5,ffffffffc0204674 <do_wait.part.0+0x1a2>
    if (code_store != NULL) {
ffffffffc02045b2:	000a0663          	beqz	s4,ffffffffc02045be <do_wait.part.0+0xec>
        *code_store = proc->exit_code;
ffffffffc02045b6:	0e842783          	lw	a5,232(s0)
ffffffffc02045ba:	00fa2023          	sw	a5,0(s4)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02045be:	100027f3          	csrr	a5,sstatus
ffffffffc02045c2:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02045c4:	4581                	li	a1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02045c6:	e7c1                	bnez	a5,ffffffffc020464e <do_wait.part.0+0x17c>
    __list_del(listelm->prev, listelm->next);
ffffffffc02045c8:	6c70                	ld	a2,216(s0)
ffffffffc02045ca:	7074                	ld	a3,224(s0)
    if (proc->optr != NULL)
ffffffffc02045cc:	10043703          	ld	a4,256(s0)
        proc->optr->yptr = proc->yptr;
ffffffffc02045d0:	7c7c                	ld	a5,248(s0)
    prev->next = next;
ffffffffc02045d2:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc02045d4:	e290                	sd	a2,0(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc02045d6:	6470                	ld	a2,200(s0)
ffffffffc02045d8:	6874                	ld	a3,208(s0)
    prev->next = next;
ffffffffc02045da:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc02045dc:	e290                	sd	a2,0(a3)
    if (proc->optr != NULL)
ffffffffc02045de:	c319                	beqz	a4,ffffffffc02045e4 <do_wait.part.0+0x112>
        proc->optr->yptr = proc->yptr;
ffffffffc02045e0:	ff7c                	sd	a5,248(a4)
    if (proc->yptr != NULL)
ffffffffc02045e2:	7c7c                	ld	a5,248(s0)
ffffffffc02045e4:	c3b5                	beqz	a5,ffffffffc0204648 <do_wait.part.0+0x176>
        proc->yptr->optr = proc->optr;
ffffffffc02045e6:	10e7b023          	sd	a4,256(a5)
    nr_process--;
ffffffffc02045ea:	00098717          	auipc	a4,0x98
ffffffffc02045ee:	5a670713          	addi	a4,a4,1446 # ffffffffc029cb90 <nr_process>
ffffffffc02045f2:	431c                	lw	a5,0(a4)
ffffffffc02045f4:	37fd                	addiw	a5,a5,-1
ffffffffc02045f6:	c31c                	sw	a5,0(a4)
    if (flag)
ffffffffc02045f8:	e5a9                	bnez	a1,ffffffffc0204642 <do_wait.part.0+0x170>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02045fa:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc02045fc:	c02007b7          	lui	a5,0xc0200
ffffffffc0204600:	04f6ee63          	bltu	a3,a5,ffffffffc020465c <do_wait.part.0+0x18a>
ffffffffc0204604:	00098797          	auipc	a5,0x98
ffffffffc0204608:	56c7b783          	ld	a5,1388(a5) # ffffffffc029cb70 <va_pa_offset>
ffffffffc020460c:	8e9d                	sub	a3,a3,a5
    if (PPN(pa) >= npage)
ffffffffc020460e:	82b1                	srli	a3,a3,0xc
ffffffffc0204610:	00098797          	auipc	a5,0x98
ffffffffc0204614:	5487b783          	ld	a5,1352(a5) # ffffffffc029cb58 <npage>
ffffffffc0204618:	06f6fa63          	bgeu	a3,a5,ffffffffc020468c <do_wait.part.0+0x1ba>
    return &pages[PPN(pa) - nbase];
ffffffffc020461c:	00003517          	auipc	a0,0x3
ffffffffc0204620:	02c53503          	ld	a0,44(a0) # ffffffffc0207648 <nbase>
ffffffffc0204624:	8e89                	sub	a3,a3,a0
ffffffffc0204626:	069a                	slli	a3,a3,0x6
ffffffffc0204628:	00098517          	auipc	a0,0x98
ffffffffc020462c:	53853503          	ld	a0,1336(a0) # ffffffffc029cb60 <pages>
ffffffffc0204630:	9536                	add	a0,a0,a3
ffffffffc0204632:	4589                	li	a1,2
ffffffffc0204634:	867fd0ef          	jal	ra,ffffffffc0201e9a <free_pages>
    kfree(proc);
ffffffffc0204638:	8522                	mv	a0,s0
ffffffffc020463a:	edafd0ef          	jal	ra,ffffffffc0201d14 <kfree>
    return 0;
ffffffffc020463e:	4501                	li	a0,0
ffffffffc0204640:	bde5                	j	ffffffffc0204538 <do_wait.part.0+0x66>
        intr_enable();
ffffffffc0204642:	b2cfc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0204646:	bf55                	j	ffffffffc02045fa <do_wait.part.0+0x128>
        proc->parent->cptr = proc->optr;
ffffffffc0204648:	701c                	ld	a5,32(s0)
ffffffffc020464a:	fbf8                	sd	a4,240(a5)
ffffffffc020464c:	bf79                	j	ffffffffc02045ea <do_wait.part.0+0x118>
        intr_disable();
ffffffffc020464e:	b26fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0204652:	4585                	li	a1,1
ffffffffc0204654:	bf95                	j	ffffffffc02045c8 <do_wait.part.0+0xf6>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204656:	f2840413          	addi	s0,s0,-216
ffffffffc020465a:	b781                	j	ffffffffc020459a <do_wait.part.0+0xc8>
    return pa2page(PADDR(kva));
ffffffffc020465c:	00002617          	auipc	a2,0x2
ffffffffc0204660:	e5460613          	addi	a2,a2,-428 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0204664:	07c00593          	li	a1,124
ffffffffc0204668:	00002517          	auipc	a0,0x2
ffffffffc020466c:	dc850513          	addi	a0,a0,-568 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0204670:	ddffb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("wait idleproc or initproc.\n");
ffffffffc0204674:	00003617          	auipc	a2,0x3
ffffffffc0204678:	8dc60613          	addi	a2,a2,-1828 # ffffffffc0206f50 <default_pmm_manager+0xb80>
ffffffffc020467c:	32600593          	li	a1,806
ffffffffc0204680:	00003517          	auipc	a0,0x3
ffffffffc0204684:	87850513          	addi	a0,a0,-1928 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204688:	dc7fb0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020468c:	86dff0ef          	jal	ra,ffffffffc0203ef8 <pa2page.part.0>

ffffffffc0204690 <init_main>:
init_main(void *arg) {
ffffffffc0204690:	1101                	addi	sp,sp,-32
ffffffffc0204692:	ec06                	sd	ra,24(sp)
ffffffffc0204694:	e822                	sd	s0,16(sp)
ffffffffc0204696:	e426                	sd	s1,8(sp)
ffffffffc0204698:	e04a                	sd	s2,0(sp)
    size_t nr_free_pages_store = nr_free_pages();
ffffffffc020469a:	841fd0ef          	jal	ra,ffffffffc0201eda <nr_free_pages>
ffffffffc020469e:	892a                	mv	s2,a0
    size_t kernel_allocated_store = kallocated();
ffffffffc02046a0:	dc0fd0ef          	jal	ra,ffffffffc0201c60 <kallocated>
ffffffffc02046a4:	84aa                	mv	s1,a0
    size_t kalloc_pages_store = kalloc_pages();
ffffffffc02046a6:	d90fd0ef          	jal	ra,ffffffffc0201c36 <kalloc_pages>
ffffffffc02046aa:	842a                	mv	s0,a0
    int pid = kernel_thread(user_main, NULL, 0);
ffffffffc02046ac:	4601                	li	a2,0
ffffffffc02046ae:	4581                	li	a1,0
ffffffffc02046b0:	00000517          	auipc	a0,0x0
ffffffffc02046b4:	5fe50513          	addi	a0,a0,1534 # ffffffffc0204cae <user_main>
ffffffffc02046b8:	c7bff0ef          	jal	ra,ffffffffc0204332 <kernel_thread>
    if (pid <= 0) {
ffffffffc02046bc:	00a04563          	bgtz	a0,ffffffffc02046c6 <init_main+0x36>
ffffffffc02046c0:	a06d                	j	ffffffffc020476a <init_main+0xda>
        schedule();
ffffffffc02046c2:	155000ef          	jal	ra,ffffffffc0205016 <schedule>
    if (code_store != NULL) {
ffffffffc02046c6:	4581                	li	a1,0
ffffffffc02046c8:	4501                	li	a0,0
ffffffffc02046ca:	e09ff0ef          	jal	ra,ffffffffc02044d2 <do_wait.part.0>
    while (do_wait(0, NULL) == 0) {
ffffffffc02046ce:	d975                	beqz	a0,ffffffffc02046c2 <init_main+0x32>
    cprintf("all user-mode processes have quit.\n");
ffffffffc02046d0:	00003517          	auipc	a0,0x3
ffffffffc02046d4:	8c050513          	addi	a0,a0,-1856 # ffffffffc0206f90 <default_pmm_manager+0xbc0>
ffffffffc02046d8:	abdfb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    assert(initproc->cptr == NULL && initproc->yptr == NULL && initproc->optr == NULL);
ffffffffc02046dc:	00098797          	auipc	a5,0x98
ffffffffc02046e0:	4ac7b783          	ld	a5,1196(a5) # ffffffffc029cb88 <initproc>
ffffffffc02046e4:	7bf8                	ld	a4,240(a5)
ffffffffc02046e6:	e335                	bnez	a4,ffffffffc020474a <init_main+0xba>
ffffffffc02046e8:	7ff8                	ld	a4,248(a5)
ffffffffc02046ea:	e325                	bnez	a4,ffffffffc020474a <init_main+0xba>
ffffffffc02046ec:	1007b703          	ld	a4,256(a5)
ffffffffc02046f0:	ef29                	bnez	a4,ffffffffc020474a <init_main+0xba>
    assert(nr_process == 2);
ffffffffc02046f2:	00098697          	auipc	a3,0x98
ffffffffc02046f6:	49e6a683          	lw	a3,1182(a3) # ffffffffc029cb90 <nr_process>
ffffffffc02046fa:	4709                	li	a4,2
ffffffffc02046fc:	10e69363          	bne	a3,a4,ffffffffc0204802 <init_main+0x172>
    return listelm->next;
ffffffffc0204700:	00098717          	auipc	a4,0x98
ffffffffc0204704:	40070713          	addi	a4,a4,1024 # ffffffffc029cb00 <proc_list>
    assert(list_next(&proc_list) == &(initproc->list_link));
ffffffffc0204708:	6714                	ld	a3,8(a4)
ffffffffc020470a:	0c878793          	addi	a5,a5,200
ffffffffc020470e:	0cd79a63          	bne	a5,a3,ffffffffc02047e2 <init_main+0x152>
    assert(list_prev(&proc_list) == &(initproc->list_link));
ffffffffc0204712:	6318                	ld	a4,0(a4)
ffffffffc0204714:	0ae79763          	bne	a5,a4,ffffffffc02047c2 <init_main+0x132>
    assert(nr_free_pages_store - (kalloc_pages() - kalloc_pages_store) == nr_free_pages());
ffffffffc0204718:	d1efd0ef          	jal	ra,ffffffffc0201c36 <kalloc_pages>
ffffffffc020471c:	944a                	add	s0,s0,s2
ffffffffc020471e:	8c09                	sub	s0,s0,a0
ffffffffc0204720:	fbafd0ef          	jal	ra,ffffffffc0201eda <nr_free_pages>
ffffffffc0204724:	06a41f63          	bne	s0,a0,ffffffffc02047a2 <init_main+0x112>
    assert(kernel_allocated_store == kallocated());
ffffffffc0204728:	d38fd0ef          	jal	ra,ffffffffc0201c60 <kallocated>
ffffffffc020472c:	04951b63          	bne	a0,s1,ffffffffc0204782 <init_main+0xf2>
    cprintf("init check memory pass.\n");
ffffffffc0204730:	00003517          	auipc	a0,0x3
ffffffffc0204734:	9c050513          	addi	a0,a0,-1600 # ffffffffc02070f0 <default_pmm_manager+0xd20>
ffffffffc0204738:	a5dfb0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc020473c:	60e2                	ld	ra,24(sp)
ffffffffc020473e:	6442                	ld	s0,16(sp)
ffffffffc0204740:	64a2                	ld	s1,8(sp)
ffffffffc0204742:	6902                	ld	s2,0(sp)
ffffffffc0204744:	4501                	li	a0,0
ffffffffc0204746:	6105                	addi	sp,sp,32
ffffffffc0204748:	8082                	ret
    assert(initproc->cptr == NULL && initproc->yptr == NULL && initproc->optr == NULL);
ffffffffc020474a:	00003697          	auipc	a3,0x3
ffffffffc020474e:	86e68693          	addi	a3,a3,-1938 # ffffffffc0206fb8 <default_pmm_manager+0xbe8>
ffffffffc0204752:	00002617          	auipc	a2,0x2
ffffffffc0204756:	8ce60613          	addi	a2,a2,-1842 # ffffffffc0206020 <commands+0x798>
ffffffffc020475a:	24f00593          	li	a1,591
ffffffffc020475e:	00002517          	auipc	a0,0x2
ffffffffc0204762:	79a50513          	addi	a0,a0,1946 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204766:	ce9fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("create user_main failed.\n");
ffffffffc020476a:	00003617          	auipc	a2,0x3
ffffffffc020476e:	80660613          	addi	a2,a2,-2042 # ffffffffc0206f70 <default_pmm_manager+0xba0>
ffffffffc0204772:	24800593          	li	a1,584
ffffffffc0204776:	00002517          	auipc	a0,0x2
ffffffffc020477a:	78250513          	addi	a0,a0,1922 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc020477e:	cd1fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(kernel_allocated_store == kallocated());
ffffffffc0204782:	00003697          	auipc	a3,0x3
ffffffffc0204786:	94668693          	addi	a3,a3,-1722 # ffffffffc02070c8 <default_pmm_manager+0xcf8>
ffffffffc020478a:	00002617          	auipc	a2,0x2
ffffffffc020478e:	89660613          	addi	a2,a2,-1898 # ffffffffc0206020 <commands+0x798>
ffffffffc0204792:	25400593          	li	a1,596
ffffffffc0204796:	00002517          	auipc	a0,0x2
ffffffffc020479a:	76250513          	addi	a0,a0,1890 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc020479e:	cb1fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_pages_store - (kalloc_pages() - kalloc_pages_store) == nr_free_pages());
ffffffffc02047a2:	00003697          	auipc	a3,0x3
ffffffffc02047a6:	8d668693          	addi	a3,a3,-1834 # ffffffffc0207078 <default_pmm_manager+0xca8>
ffffffffc02047aa:	00002617          	auipc	a2,0x2
ffffffffc02047ae:	87660613          	addi	a2,a2,-1930 # ffffffffc0206020 <commands+0x798>
ffffffffc02047b2:	25300593          	li	a1,595
ffffffffc02047b6:	00002517          	auipc	a0,0x2
ffffffffc02047ba:	74250513          	addi	a0,a0,1858 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc02047be:	c91fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_prev(&proc_list) == &(initproc->list_link));
ffffffffc02047c2:	00003697          	auipc	a3,0x3
ffffffffc02047c6:	88668693          	addi	a3,a3,-1914 # ffffffffc0207048 <default_pmm_manager+0xc78>
ffffffffc02047ca:	00002617          	auipc	a2,0x2
ffffffffc02047ce:	85660613          	addi	a2,a2,-1962 # ffffffffc0206020 <commands+0x798>
ffffffffc02047d2:	25200593          	li	a1,594
ffffffffc02047d6:	00002517          	auipc	a0,0x2
ffffffffc02047da:	72250513          	addi	a0,a0,1826 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc02047de:	c71fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(list_next(&proc_list) == &(initproc->list_link));
ffffffffc02047e2:	00003697          	auipc	a3,0x3
ffffffffc02047e6:	83668693          	addi	a3,a3,-1994 # ffffffffc0207018 <default_pmm_manager+0xc48>
ffffffffc02047ea:	00002617          	auipc	a2,0x2
ffffffffc02047ee:	83660613          	addi	a2,a2,-1994 # ffffffffc0206020 <commands+0x798>
ffffffffc02047f2:	25100593          	li	a1,593
ffffffffc02047f6:	00002517          	auipc	a0,0x2
ffffffffc02047fa:	70250513          	addi	a0,a0,1794 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc02047fe:	c51fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_process == 2);
ffffffffc0204802:	00003697          	auipc	a3,0x3
ffffffffc0204806:	80668693          	addi	a3,a3,-2042 # ffffffffc0207008 <default_pmm_manager+0xc38>
ffffffffc020480a:	00002617          	auipc	a2,0x2
ffffffffc020480e:	81660613          	addi	a2,a2,-2026 # ffffffffc0206020 <commands+0x798>
ffffffffc0204812:	25000593          	li	a1,592
ffffffffc0204816:	00002517          	auipc	a0,0x2
ffffffffc020481a:	6e250513          	addi	a0,a0,1762 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc020481e:	c31fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204822 <do_yield>:
    current->need_resched = 1;
ffffffffc0204822:	00098797          	auipc	a5,0x98
ffffffffc0204826:	3567b783          	ld	a5,854(a5) # ffffffffc029cb78 <current>
ffffffffc020482a:	4705                	li	a4,1
ffffffffc020482c:	ef98                	sd	a4,24(a5)
}
ffffffffc020482e:	4501                	li	a0,0
ffffffffc0204830:	8082                	ret

ffffffffc0204832 <do_kill>:
int do_kill(int pid) {
ffffffffc0204832:	1141                	addi	sp,sp,-16
    if (0 < pid && pid < MAX_PID)
ffffffffc0204834:	6789                	lui	a5,0x2
int do_kill(int pid) {
ffffffffc0204836:	e406                	sd	ra,8(sp)
ffffffffc0204838:	e022                	sd	s0,0(sp)
    if (0 < pid && pid < MAX_PID)
ffffffffc020483a:	fff5071b          	addiw	a4,a0,-1
ffffffffc020483e:	17f9                	addi	a5,a5,-2
ffffffffc0204840:	02e7e963          	bltu	a5,a4,ffffffffc0204872 <do_kill+0x40>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204844:	842a                	mv	s0,a0
ffffffffc0204846:	45a9                	li	a1,10
ffffffffc0204848:	2501                	sext.w	a0,a0
ffffffffc020484a:	107000ef          	jal	ra,ffffffffc0205150 <hash32>
ffffffffc020484e:	02051793          	slli	a5,a0,0x20
ffffffffc0204852:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204856:	00094797          	auipc	a5,0x94
ffffffffc020485a:	2aa78793          	addi	a5,a5,682 # ffffffffc0298b00 <hash_list>
ffffffffc020485e:	953e                	add	a0,a0,a5
ffffffffc0204860:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc0204862:	a029                	j	ffffffffc020486c <do_kill+0x3a>
            if (proc->pid == pid)
ffffffffc0204864:	f2c7a703          	lw	a4,-212(a5)
ffffffffc0204868:	00870b63          	beq	a4,s0,ffffffffc020487e <do_kill+0x4c>
ffffffffc020486c:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc020486e:	fef51be3          	bne	a0,a5,ffffffffc0204864 <do_kill+0x32>
    return -E_INVAL;
ffffffffc0204872:	5475                	li	s0,-3
}
ffffffffc0204874:	60a2                	ld	ra,8(sp)
ffffffffc0204876:	8522                	mv	a0,s0
ffffffffc0204878:	6402                	ld	s0,0(sp)
ffffffffc020487a:	0141                	addi	sp,sp,16
ffffffffc020487c:	8082                	ret
        if (!(proc->flags & PF_EXITING)) {
ffffffffc020487e:	fd87a703          	lw	a4,-40(a5)
ffffffffc0204882:	00177693          	andi	a3,a4,1
ffffffffc0204886:	e295                	bnez	a3,ffffffffc02048aa <do_kill+0x78>
            if (proc->wait_state & WT_INTERRUPTED) {
ffffffffc0204888:	4bd4                	lw	a3,20(a5)
            proc->flags |= PF_EXITING;
ffffffffc020488a:	00176713          	ori	a4,a4,1
ffffffffc020488e:	fce7ac23          	sw	a4,-40(a5)
            return 0;
ffffffffc0204892:	4401                	li	s0,0
            if (proc->wait_state & WT_INTERRUPTED) {
ffffffffc0204894:	fe06d0e3          	bgez	a3,ffffffffc0204874 <do_kill+0x42>
                wakeup_proc(proc);
ffffffffc0204898:	f2878513          	addi	a0,a5,-216
ffffffffc020489c:	6fa000ef          	jal	ra,ffffffffc0204f96 <wakeup_proc>
}
ffffffffc02048a0:	60a2                	ld	ra,8(sp)
ffffffffc02048a2:	8522                	mv	a0,s0
ffffffffc02048a4:	6402                	ld	s0,0(sp)
ffffffffc02048a6:	0141                	addi	sp,sp,16
ffffffffc02048a8:	8082                	ret
        return -E_KILLED;
ffffffffc02048aa:	545d                	li	s0,-9
ffffffffc02048ac:	b7e1                	j	ffffffffc0204874 <do_kill+0x42>

ffffffffc02048ae <do_execve>:
do_execve(const char *name, size_t len, unsigned char *binary, size_t size) {
ffffffffc02048ae:	7135                	addi	sp,sp,-160
ffffffffc02048b0:	fc6e                	sd	s11,56(sp)
    struct mm_struct *mm = current->mm;
ffffffffc02048b2:	00098d97          	auipc	s11,0x98
ffffffffc02048b6:	2c6d8d93          	addi	s11,s11,710 # ffffffffc029cb78 <current>
ffffffffc02048ba:	000db783          	ld	a5,0(s11)
do_execve(const char *name, size_t len, unsigned char *binary, size_t size) {
ffffffffc02048be:	e526                	sd	s1,136(sp)
ffffffffc02048c0:	e922                	sd	s0,144(sp)
    struct mm_struct *mm = current->mm;
ffffffffc02048c2:	7784                	ld	s1,40(a5)
do_execve(const char *name, size_t len, unsigned char *binary, size_t size) {
ffffffffc02048c4:	e14a                	sd	s2,128(sp)
ffffffffc02048c6:	f4d6                	sd	s5,104(sp)
ffffffffc02048c8:	ed06                	sd	ra,152(sp)
ffffffffc02048ca:	fcce                	sd	s3,120(sp)
ffffffffc02048cc:	f8d2                	sd	s4,112(sp)
ffffffffc02048ce:	f0da                	sd	s6,96(sp)
ffffffffc02048d0:	ecde                	sd	s7,88(sp)
ffffffffc02048d2:	e8e2                	sd	s8,80(sp)
ffffffffc02048d4:	e4e6                	sd	s9,72(sp)
ffffffffc02048d6:	e0ea                	sd	s10,64(sp)
ffffffffc02048d8:	892a                	mv	s2,a0
ffffffffc02048da:	842e                	mv	s0,a1
ffffffffc02048dc:	8ab2                	mv	s5,a2
    if (mm != NULL && !user_mem_check(mm, (uintptr_t)name, len, 0)) {
ffffffffc02048de:	28048b63          	beqz	s1,ffffffffc0204b74 <do_execve+0x2c6>
ffffffffc02048e2:	862e                	mv	a2,a1
ffffffffc02048e4:	4681                	li	a3,0
ffffffffc02048e6:	85aa                	mv	a1,a0
ffffffffc02048e8:	8526                	mv	a0,s1
ffffffffc02048ea:	cf2ff0ef          	jal	ra,ffffffffc0203ddc <user_mem_check>
ffffffffc02048ee:	36050563          	beqz	a0,ffffffffc0204c58 <do_execve+0x3aa>
    memset(local_name, 0, sizeof(local_name));
ffffffffc02048f2:	02010c93          	addi	s9,sp,32
ffffffffc02048f6:	4641                	li	a2,16
ffffffffc02048f8:	4581                	li	a1,0
ffffffffc02048fa:	8566                	mv	a0,s9
ffffffffc02048fc:	4fb000ef          	jal	ra,ffffffffc02055f6 <memset>
    memcpy(local_name, name, len);
ffffffffc0204900:	47bd                	li	a5,15
ffffffffc0204902:	8622                	mv	a2,s0
ffffffffc0204904:	1c87e163          	bltu	a5,s0,ffffffffc0204ac6 <do_execve+0x218>
ffffffffc0204908:	85ca                	mv	a1,s2
ffffffffc020490a:	8566                	mv	a0,s9
ffffffffc020490c:	4fd000ef          	jal	ra,ffffffffc0205608 <memcpy>
        lcr3(boot_pgdir_pa);
ffffffffc0204910:	00098417          	auipc	s0,0x98
ffffffffc0204914:	23840413          	addi	s0,s0,568 # ffffffffc029cb48 <boot_pgdir_pa>
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) | (pa >> RISCV_PGSHIFT));
ffffffffc0204918:	601c                	ld	a5,0(s0)
ffffffffc020491a:	577d                	li	a4,-1
ffffffffc020491c:	177e                	slli	a4,a4,0x3f
ffffffffc020491e:	83b1                	srli	a5,a5,0xc
ffffffffc0204920:	8fd9                	or	a5,a5,a4
ffffffffc0204922:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204926:	12000073          	sfence.vma
ffffffffc020492a:	589c                	lw	a5,48(s1)
ffffffffc020492c:	fff7871b          	addiw	a4,a5,-1
ffffffffc0204930:	d898                	sw	a4,48(s1)
        if (mm_count_dec(mm) == 0) {
ffffffffc0204932:	18070c63          	beqz	a4,ffffffffc0204aca <do_execve+0x21c>
        current->mm = NULL;
ffffffffc0204936:	000db783          	ld	a5,0(s11)
        current->pgdir = boot_pgdir_pa;
ffffffffc020493a:	6018                	ld	a4,0(s0)
        current->mm = NULL;
ffffffffc020493c:	0207b423          	sd	zero,40(a5)
        current->pgdir = boot_pgdir_pa;
ffffffffc0204940:	f7d8                	sd	a4,168(a5)
    if ((mm = mm_create()) == NULL) {
ffffffffc0204942:	d3dfe0ef          	jal	ra,ffffffffc020367e <mm_create>
ffffffffc0204946:	842a                	mv	s0,a0
ffffffffc0204948:	30050663          	beqz	a0,ffffffffc0204c54 <do_execve+0x3a6>
    if ((page = alloc_page()) == NULL)
ffffffffc020494c:	4505                	li	a0,1
ffffffffc020494e:	d0efd0ef          	jal	ra,ffffffffc0201e5c <alloc_pages>
ffffffffc0204952:	2e050f63          	beqz	a0,ffffffffc0204c50 <do_execve+0x3a2>
    return page - pages + nbase;
ffffffffc0204956:	00098c17          	auipc	s8,0x98
ffffffffc020495a:	20ac0c13          	addi	s8,s8,522 # ffffffffc029cb60 <pages>
ffffffffc020495e:	000c3683          	ld	a3,0(s8)
    return KADDR(page2pa(page));
ffffffffc0204962:	00098b97          	auipc	s7,0x98
ffffffffc0204966:	1f6b8b93          	addi	s7,s7,502 # ffffffffc029cb58 <npage>
    return page - pages + nbase;
ffffffffc020496a:	00003997          	auipc	s3,0x3
ffffffffc020496e:	cde9b983          	ld	s3,-802(s3) # ffffffffc0207648 <nbase>
ffffffffc0204972:	40d506b3          	sub	a3,a0,a3
ffffffffc0204976:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204978:	597d                	li	s2,-1
ffffffffc020497a:	000bb783          	ld	a5,0(s7)
    return page - pages + nbase;
ffffffffc020497e:	96ce                	add	a3,a3,s3
    return KADDR(page2pa(page));
ffffffffc0204980:	00c95913          	srli	s2,s2,0xc
ffffffffc0204984:	0126f733          	and	a4,a3,s2
    return page2ppn(page) << PGSHIFT;
ffffffffc0204988:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020498a:	2cf77c63          	bgeu	a4,a5,ffffffffc0204c62 <do_execve+0x3b4>
ffffffffc020498e:	00098a17          	auipc	s4,0x98
ffffffffc0204992:	1e2a0a13          	addi	s4,s4,482 # ffffffffc029cb70 <va_pa_offset>
ffffffffc0204996:	000a3483          	ld	s1,0(s4)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc020499a:	6605                	lui	a2,0x1
ffffffffc020499c:	00098597          	auipc	a1,0x98
ffffffffc02049a0:	1b45b583          	ld	a1,436(a1) # ffffffffc029cb50 <boot_pgdir_va>
ffffffffc02049a4:	94b6                	add	s1,s1,a3
ffffffffc02049a6:	8526                	mv	a0,s1
ffffffffc02049a8:	461000ef          	jal	ra,ffffffffc0205608 <memcpy>
    if (elf->e_magic != ELF_MAGIC) {
ffffffffc02049ac:	000aa703          	lw	a4,0(s5)
ffffffffc02049b0:	464c47b7          	lui	a5,0x464c4
    mm->pgdir = pgdir;
ffffffffc02049b4:	ec04                	sd	s1,24(s0)
    if (elf->e_magic != ELF_MAGIC) {
ffffffffc02049b6:	57f78793          	addi	a5,a5,1407 # 464c457f <_binary_obj___user_waitkill_out_size+0x464ba697>
ffffffffc02049ba:	0ef71c63          	bne	a4,a5,ffffffffc0204ab2 <do_execve+0x204>
    uintptr_t entry = elf->e_entry;
ffffffffc02049be:	018ab783          	ld	a5,24(s5)
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049c2:	038ad703          	lhu	a4,56(s5)
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc02049c6:	020ab483          	ld	s1,32(s5)
    uintptr_t entry = elf->e_entry;
ffffffffc02049ca:	ec3e                	sd	a5,24(sp)
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049cc:	0007079b          	sext.w	a5,a4
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc02049d0:	94d6                	add	s1,s1,s5
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049d2:	c385                	beqz	a5,ffffffffc02049f2 <do_execve+0x144>
ffffffffc02049d4:	e402                	sd	zero,8(sp)
        if (ph->p_type != ELF_PT_LOAD) {
ffffffffc02049d6:	409c                	lw	a5,0(s1)
ffffffffc02049d8:	4685                	li	a3,1
ffffffffc02049da:	10d78263          	beq	a5,a3,ffffffffc0204ade <do_execve+0x230>
    for (int i = 0; i < elf->e_phnum; i++, ph++) {
ffffffffc02049de:	67a2                	ld	a5,8(sp)
ffffffffc02049e0:	03848493          	addi	s1,s1,56
ffffffffc02049e4:	0017869b          	addiw	a3,a5,1
ffffffffc02049e8:	e436                	sd	a3,8(sp)
ffffffffc02049ea:	0007079b          	sext.w	a5,a4
ffffffffc02049ee:	fef6c4e3          	blt	a3,a5,ffffffffc02049d6 <do_execve+0x128>
    if (mm_map(mm, USTACKTOP - USTACKSIZE, USTACKSIZE,
ffffffffc02049f2:	4701                	li	a4,0
ffffffffc02049f4:	46ad                	li	a3,11
ffffffffc02049f6:	00100637          	lui	a2,0x100
ffffffffc02049fa:	7ff005b7          	lui	a1,0x7ff00
ffffffffc02049fe:	8522                	mv	a0,s0
ffffffffc0204a00:	e11fe0ef          	jal	ra,ffffffffc0203810 <mm_map>
ffffffffc0204a04:	84aa                	mv	s1,a0
ffffffffc0204a06:	22051a63          	bnez	a0,ffffffffc0204c3a <do_execve+0x38c>
    struct trapframe *tf = current->tf;
ffffffffc0204a0a:	000db783          	ld	a5,0(s11)
    memset(tf, 0, sizeof(struct trapframe));
ffffffffc0204a0e:	12000613          	li	a2,288
ffffffffc0204a12:	4581                	li	a1,0
    struct trapframe *tf = current->tf;
ffffffffc0204a14:	0a07b903          	ld	s2,160(a5)
    memset(tf, 0, sizeof(struct trapframe));
ffffffffc0204a18:	854a                	mv	a0,s2
ffffffffc0204a1a:	3dd000ef          	jal	ra,ffffffffc02055f6 <memset>
    tf->gpr.sp = USTACKTOP;
ffffffffc0204a1e:	4785                	li	a5,1
ffffffffc0204a20:	07fe                	slli	a5,a5,0x1f
ffffffffc0204a22:	00f93823          	sd	a5,16(s2) # ffffffff80000010 <_binary_obj___user_waitkill_out_size+0xffffffff7fff6128>
    tf->epc = entry;
ffffffffc0204a26:	67e2                	ld	a5,24(sp)
ffffffffc0204a28:	10f93423          	sd	a5,264(s2)
    tf->status = (read_csr(sstatus) & ~SSTATUS_SPP) | SSTATUS_SPIE;
ffffffffc0204a2c:	100027f3          	csrr	a5,sstatus
    mm->mm_count += 1;
ffffffffc0204a30:	5818                	lw	a4,48(s0)
ffffffffc0204a32:	edf7f793          	andi	a5,a5,-289
ffffffffc0204a36:	0207e793          	ori	a5,a5,32
    lcr3(PADDR(mm->pgdir));
ffffffffc0204a3a:	6c14                	ld	a3,24(s0)
    tf->status = (read_csr(sstatus) & ~SSTATUS_SPP) | SSTATUS_SPIE;
ffffffffc0204a3c:	10f93023          	sd	a5,256(s2)
ffffffffc0204a40:	0017079b          	addiw	a5,a4,1
ffffffffc0204a44:	d81c                	sw	a5,48(s0)
    lcr3(PADDR(mm->pgdir));
ffffffffc0204a46:	c0200637          	lui	a2,0xc0200
ffffffffc0204a4a:	22c6ea63          	bltu	a3,a2,ffffffffc0204c7e <do_execve+0x3d0>
ffffffffc0204a4e:	000a3783          	ld	a5,0(s4)
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) | (pa >> RISCV_PGSHIFT));
ffffffffc0204a52:	577d                	li	a4,-1
ffffffffc0204a54:	177e                	slli	a4,a4,0x3f
    lcr3(PADDR(mm->pgdir));
ffffffffc0204a56:	40f687b3          	sub	a5,a3,a5
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) | (pa >> RISCV_PGSHIFT));
ffffffffc0204a5a:	83b1                	srli	a5,a5,0xc
ffffffffc0204a5c:	8fd9                	or	a5,a5,a4
ffffffffc0204a5e:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204a62:	12000073          	sfence.vma
    current->mm = mm;
ffffffffc0204a66:	000db783          	ld	a5,0(s11)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204a6a:	6c14                	ld	a3,24(s0)
    current->mm = mm;
ffffffffc0204a6c:	f780                	sd	s0,40(a5)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204a6e:	22c6e463          	bltu	a3,a2,ffffffffc0204c96 <do_execve+0x3e8>
ffffffffc0204a72:	000a3703          	ld	a4,0(s4)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204a76:	0b478413          	addi	s0,a5,180
ffffffffc0204a7a:	4641                	li	a2,16
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204a7c:	8e99                	sub	a3,a3,a4
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204a7e:	4581                	li	a1,0
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204a80:	f7d4                	sd	a3,168(a5)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204a82:	8522                	mv	a0,s0
ffffffffc0204a84:	373000ef          	jal	ra,ffffffffc02055f6 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204a88:	463d                	li	a2,15
ffffffffc0204a8a:	85e6                	mv	a1,s9
ffffffffc0204a8c:	8522                	mv	a0,s0
ffffffffc0204a8e:	37b000ef          	jal	ra,ffffffffc0205608 <memcpy>
}
ffffffffc0204a92:	60ea                	ld	ra,152(sp)
ffffffffc0204a94:	644a                	ld	s0,144(sp)
ffffffffc0204a96:	690a                	ld	s2,128(sp)
ffffffffc0204a98:	79e6                	ld	s3,120(sp)
ffffffffc0204a9a:	7a46                	ld	s4,112(sp)
ffffffffc0204a9c:	7aa6                	ld	s5,104(sp)
ffffffffc0204a9e:	7b06                	ld	s6,96(sp)
ffffffffc0204aa0:	6be6                	ld	s7,88(sp)
ffffffffc0204aa2:	6c46                	ld	s8,80(sp)
ffffffffc0204aa4:	6ca6                	ld	s9,72(sp)
ffffffffc0204aa6:	6d06                	ld	s10,64(sp)
ffffffffc0204aa8:	7de2                	ld	s11,56(sp)
ffffffffc0204aaa:	8526                	mv	a0,s1
ffffffffc0204aac:	64aa                	ld	s1,136(sp)
ffffffffc0204aae:	610d                	addi	sp,sp,160
ffffffffc0204ab0:	8082                	ret
    put_pgdir(mm);
ffffffffc0204ab2:	8522                	mv	a0,s0
ffffffffc0204ab4:	c60ff0ef          	jal	ra,ffffffffc0203f14 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204ab8:	8522                	mv	a0,s0
ffffffffc0204aba:	d05fe0ef          	jal	ra,ffffffffc02037be <mm_destroy>
        ret = -E_INVAL;
ffffffffc0204abe:	54f5                	li	s1,-3
    do_exit(ret);
ffffffffc0204ac0:	8526                	mv	a0,s1
ffffffffc0204ac2:	8bdff0ef          	jal	ra,ffffffffc020437e <do_exit>
    memcpy(local_name, name, len);
ffffffffc0204ac6:	463d                	li	a2,15
ffffffffc0204ac8:	b581                	j	ffffffffc0204908 <do_execve+0x5a>
            exit_mmap(mm);
ffffffffc0204aca:	8526                	mv	a0,s1
ffffffffc0204acc:	e8ffe0ef          	jal	ra,ffffffffc020395a <exit_mmap>
            put_pgdir(mm);
ffffffffc0204ad0:	8526                	mv	a0,s1
ffffffffc0204ad2:	c42ff0ef          	jal	ra,ffffffffc0203f14 <put_pgdir>
            mm_destroy(mm);
ffffffffc0204ad6:	8526                	mv	a0,s1
ffffffffc0204ad8:	ce7fe0ef          	jal	ra,ffffffffc02037be <mm_destroy>
ffffffffc0204adc:	bda9                	j	ffffffffc0204936 <do_execve+0x88>
        if (ph->p_filesz > ph->p_memsz) {
ffffffffc0204ade:	7490                	ld	a2,40(s1)
ffffffffc0204ae0:	709c                	ld	a5,32(s1)
ffffffffc0204ae2:	16f66d63          	bltu	a2,a5,ffffffffc0204c5c <do_execve+0x3ae>
        uintptr_t seg_start = ph->p_va;
ffffffffc0204ae6:	689c                	ld	a5,16(s1)
        if (mm_map(mm, seg_start, ph->p_memsz, VM_READ | VM_WRITE | VM_EXEC, NULL) != 0) {
ffffffffc0204ae8:	4701                	li	a4,0
ffffffffc0204aea:	469d                	li	a3,7
ffffffffc0204aec:	85be                	mv	a1,a5
ffffffffc0204aee:	8522                	mv	a0,s0
        uintptr_t seg_start = ph->p_va;
ffffffffc0204af0:	e83e                	sd	a5,16(sp)
        uintptr_t seg_end = ph->p_va + ph->p_memsz;
ffffffffc0204af2:	00f60b33          	add	s6,a2,a5
        if (mm_map(mm, seg_start, ph->p_memsz, VM_READ | VM_WRITE | VM_EXEC, NULL) != 0) {
ffffffffc0204af6:	d1bfe0ef          	jal	ra,ffffffffc0203810 <mm_map>
ffffffffc0204afa:	e135                	bnez	a0,ffffffffc0204b5e <do_execve+0x2b0>
        for (uintptr_t va = ROUNDDOWN(seg_start, PGSIZE);
ffffffffc0204afc:	6742                	ld	a4,16(sp)
             va < ROUNDUP(seg_end, PGSIZE); va += PGSIZE) {
ffffffffc0204afe:	6785                	lui	a5,0x1
ffffffffc0204b00:	17fd                	addi	a5,a5,-1
ffffffffc0204b02:	9b3e                	add	s6,s6,a5
        for (uintptr_t va = ROUNDDOWN(seg_start, PGSIZE);
ffffffffc0204b04:	77fd                	lui	a5,0xfffff
ffffffffc0204b06:	00f77d33          	and	s10,a4,a5
             va < ROUNDUP(seg_end, PGSIZE); va += PGSIZE) {
ffffffffc0204b0a:	00fb77b3          	and	a5,s6,a5
ffffffffc0204b0e:	e03e                	sd	a5,0(sp)
        for (uintptr_t va = ROUNDDOWN(seg_start, PGSIZE);
ffffffffc0204b10:	04fd6063          	bltu	s10,a5,ffffffffc0204b50 <do_execve+0x2a2>
ffffffffc0204b14:	a85d                	j	ffffffffc0204bca <do_execve+0x31c>
            clear_parent_pte_u(mm->pgdir, va);
ffffffffc0204b16:	6c08                	ld	a0,24(s0)
ffffffffc0204b18:	85ea                	mv	a1,s10
ffffffffc0204b1a:	e84fe0ef          	jal	ra,ffffffffc020319e <clear_parent_pte_u>
    return page - pages + nbase;
ffffffffc0204b1e:	000c3503          	ld	a0,0(s8)
    return KADDR(page2pa(page));
ffffffffc0204b22:	000bb683          	ld	a3,0(s7)
    return page - pages + nbase;
ffffffffc0204b26:	40ab0533          	sub	a0,s6,a0
ffffffffc0204b2a:	8519                	srai	a0,a0,0x6
ffffffffc0204b2c:	954e                	add	a0,a0,s3
    return KADDR(page2pa(page));
ffffffffc0204b2e:	012577b3          	and	a5,a0,s2
    return page2ppn(page) << PGSHIFT;
ffffffffc0204b32:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204b34:	12d7f663          	bgeu	a5,a3,ffffffffc0204c60 <do_execve+0x3b2>
ffffffffc0204b38:	000a3783          	ld	a5,0(s4)
            memset(page2kva(page), 0, PGSIZE);
ffffffffc0204b3c:	6605                	lui	a2,0x1
ffffffffc0204b3e:	4581                	li	a1,0
ffffffffc0204b40:	953e                	add	a0,a0,a5
             va < ROUNDUP(seg_end, PGSIZE); va += PGSIZE) {
ffffffffc0204b42:	6785                	lui	a5,0x1
ffffffffc0204b44:	9d3e                	add	s10,s10,a5
            memset(page2kva(page), 0, PGSIZE);
ffffffffc0204b46:	2b1000ef          	jal	ra,ffffffffc02055f6 <memset>
        for (uintptr_t va = ROUNDDOWN(seg_start, PGSIZE);
ffffffffc0204b4a:	6782                	ld	a5,0(sp)
ffffffffc0204b4c:	06fd7f63          	bgeu	s10,a5,ffffffffc0204bca <do_execve+0x31c>
            if ((page = pgdir_alloc_page(mm->pgdir, va,
ffffffffc0204b50:	6c08                	ld	a0,24(s0)
ffffffffc0204b52:	4679                	li	a2,30
ffffffffc0204b54:	85ea                	mv	a1,s10
ffffffffc0204b56:	d86fe0ef          	jal	ra,ffffffffc02030dc <pgdir_alloc_page>
ffffffffc0204b5a:	8b2a                	mv	s6,a0
ffffffffc0204b5c:	fd4d                	bnez	a0,ffffffffc0204b16 <do_execve+0x268>
            ret = -E_NO_MEM;
ffffffffc0204b5e:	54f1                	li	s1,-4
    exit_mmap(mm);
ffffffffc0204b60:	8522                	mv	a0,s0
ffffffffc0204b62:	df9fe0ef          	jal	ra,ffffffffc020395a <exit_mmap>
    put_pgdir(mm);
ffffffffc0204b66:	8522                	mv	a0,s0
ffffffffc0204b68:	bacff0ef          	jal	ra,ffffffffc0203f14 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204b6c:	8522                	mv	a0,s0
ffffffffc0204b6e:	c51fe0ef          	jal	ra,ffffffffc02037be <mm_destroy>
ffffffffc0204b72:	b7b9                	j	ffffffffc0204ac0 <do_execve+0x212>
    memset(local_name, 0, sizeof(local_name));
ffffffffc0204b74:	02010c93          	addi	s9,sp,32
ffffffffc0204b78:	4641                	li	a2,16
ffffffffc0204b7a:	4581                	li	a1,0
ffffffffc0204b7c:	8566                	mv	a0,s9
ffffffffc0204b7e:	279000ef          	jal	ra,ffffffffc02055f6 <memset>
    memcpy(local_name, name, len);
ffffffffc0204b82:	47bd                	li	a5,15
ffffffffc0204b84:	8622                	mv	a2,s0
ffffffffc0204b86:	0287e763          	bltu	a5,s0,ffffffffc0204bb4 <do_execve+0x306>
ffffffffc0204b8a:	85ca                	mv	a1,s2
ffffffffc0204b8c:	8566                	mv	a0,s9
ffffffffc0204b8e:	27b000ef          	jal	ra,ffffffffc0205608 <memcpy>
    if (current->mm != NULL) {
ffffffffc0204b92:	000db783          	ld	a5,0(s11)
ffffffffc0204b96:	779c                	ld	a5,40(a5)
ffffffffc0204b98:	da0785e3          	beqz	a5,ffffffffc0204942 <do_execve+0x94>
        panic("load_icode: current->mm must be empty.\n");
ffffffffc0204b9c:	00002617          	auipc	a2,0x2
ffffffffc0204ba0:	57460613          	addi	a2,a2,1396 # ffffffffc0207110 <default_pmm_manager+0xd40>
ffffffffc0204ba4:	26a00593          	li	a1,618
ffffffffc0204ba8:	00002517          	auipc	a0,0x2
ffffffffc0204bac:	35050513          	addi	a0,a0,848 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204bb0:	89ffb0ef          	jal	ra,ffffffffc020044e <__panic>
    memcpy(local_name, name, len);
ffffffffc0204bb4:	463d                	li	a2,15
ffffffffc0204bb6:	85ca                	mv	a1,s2
ffffffffc0204bb8:	8566                	mv	a0,s9
ffffffffc0204bba:	24f000ef          	jal	ra,ffffffffc0205608 <memcpy>
    if (current->mm != NULL) {
ffffffffc0204bbe:	000db783          	ld	a5,0(s11)
ffffffffc0204bc2:	779c                	ld	a5,40(a5)
ffffffffc0204bc4:	d6078fe3          	beqz	a5,ffffffffc0204942 <do_execve+0x94>
ffffffffc0204bc8:	bfd1                	j	ffffffffc0204b9c <do_execve+0x2ee>
        for (size_t j = 0; j < ph->p_filesz; j++) {
ffffffffc0204bca:	709c                	ld	a5,32(s1)
ffffffffc0204bcc:	4b01                	li	s6,0
ffffffffc0204bce:	eba9                	bnez	a5,ffffffffc0204c20 <do_execve+0x372>
ffffffffc0204bd0:	a095                	j	ffffffffc0204c34 <do_execve+0x386>
            if (ptep == NULL || !(*ptep & PTE_V)) {
ffffffffc0204bd2:	611c                	ld	a5,0(a0)
ffffffffc0204bd4:	0017f713          	andi	a4,a5,1
ffffffffc0204bd8:	d359                	beqz	a4,ffffffffc0204b5e <do_execve+0x2b0>
                *(char *)(binary + ph->p_offset + j);
ffffffffc0204bda:	6498                	ld	a4,8(s1)
    if (PPN(pa) >= npage)
ffffffffc0204bdc:	000bb603          	ld	a2,0(s7)
    return pa2page(PTE_ADDR(pte));
ffffffffc0204be0:	078a                	slli	a5,a5,0x2
ffffffffc0204be2:	975a                	add	a4,a4,s6
ffffffffc0204be4:	83b1                	srli	a5,a5,0xc
ffffffffc0204be6:	9756                	add	a4,a4,s5
    if (PPN(pa) >= npage)
ffffffffc0204be8:	08c7f963          	bgeu	a5,a2,ffffffffc0204c7a <do_execve+0x3cc>
    return &pages[PPN(pa) - nbase];
ffffffffc0204bec:	413786b3          	sub	a3,a5,s3
ffffffffc0204bf0:	069a                	slli	a3,a3,0x6
    return page - pages + nbase;
ffffffffc0204bf2:	8699                	srai	a3,a3,0x6
ffffffffc0204bf4:	96ce                	add	a3,a3,s3
    return KADDR(page2pa(page));
ffffffffc0204bf6:	0126f7b3          	and	a5,a3,s2
    return page2ppn(page) << PGSHIFT;
ffffffffc0204bfa:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204bfc:	06c7f363          	bgeu	a5,a2,ffffffffc0204c62 <do_execve+0x3b4>
ffffffffc0204c00:	00074783          	lbu	a5,0(a4)
            *(char *)(page2kva(pte2page(*ptep)) + PGOFF(va)) =
ffffffffc0204c04:	6705                	lui	a4,0x1
ffffffffc0204c06:	000a3603          	ld	a2,0(s4)
ffffffffc0204c0a:	177d                	addi	a4,a4,-1
ffffffffc0204c0c:	00ed75b3          	and	a1,s10,a4
ffffffffc0204c10:	96ae                	add	a3,a3,a1
ffffffffc0204c12:	96b2                	add	a3,a3,a2
ffffffffc0204c14:	00f68023          	sb	a5,0(a3)
        for (size_t j = 0; j < ph->p_filesz; j++) {
ffffffffc0204c18:	709c                	ld	a5,32(s1)
ffffffffc0204c1a:	0b05                	addi	s6,s6,1
ffffffffc0204c1c:	00fb7c63          	bgeu	s6,a5,ffffffffc0204c34 <do_execve+0x386>
            uintptr_t va = seg_start + j;
ffffffffc0204c20:	67c2                	ld	a5,16(sp)
            pte_t *ptep = get_pte(mm->pgdir, va, 0);
ffffffffc0204c22:	6c08                	ld	a0,24(s0)
ffffffffc0204c24:	4601                	li	a2,0
ffffffffc0204c26:	01678d33          	add	s10,a5,s6
ffffffffc0204c2a:	85ea                	mv	a1,s10
ffffffffc0204c2c:	ae8fd0ef          	jal	ra,ffffffffc0201f14 <get_pte>
            if (ptep == NULL || !(*ptep & PTE_V)) {
ffffffffc0204c30:	f14d                	bnez	a0,ffffffffc0204bd2 <do_execve+0x324>
ffffffffc0204c32:	b735                	j	ffffffffc0204b5e <do_execve+0x2b0>
ffffffffc0204c34:	038ad703          	lhu	a4,56(s5)
ffffffffc0204c38:	b35d                	j	ffffffffc02049de <do_execve+0x130>
    exit_mmap(mm);
ffffffffc0204c3a:	8522                	mv	a0,s0
ffffffffc0204c3c:	d1ffe0ef          	jal	ra,ffffffffc020395a <exit_mmap>
    put_pgdir(mm);
ffffffffc0204c40:	8522                	mv	a0,s0
ffffffffc0204c42:	ad2ff0ef          	jal	ra,ffffffffc0203f14 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204c46:	8522                	mv	a0,s0
ffffffffc0204c48:	b77fe0ef          	jal	ra,ffffffffc02037be <mm_destroy>
        ret = -E_NO_MEM;
ffffffffc0204c4c:	54f1                	li	s1,-4
ffffffffc0204c4e:	bd8d                	j	ffffffffc0204ac0 <do_execve+0x212>
    int ret = -E_NO_MEM;
ffffffffc0204c50:	54f1                	li	s1,-4
ffffffffc0204c52:	bf29                	j	ffffffffc0204b6c <do_execve+0x2be>
ffffffffc0204c54:	54f1                	li	s1,-4
ffffffffc0204c56:	b5ad                	j	ffffffffc0204ac0 <do_execve+0x212>
        return -E_INVAL;
ffffffffc0204c58:	54f5                	li	s1,-3
ffffffffc0204c5a:	bd25                	j	ffffffffc0204a92 <do_execve+0x1e4>
            ret = -E_INVAL;
ffffffffc0204c5c:	54f5                	li	s1,-3
ffffffffc0204c5e:	b709                	j	ffffffffc0204b60 <do_execve+0x2b2>
ffffffffc0204c60:	86aa                	mv	a3,a0
ffffffffc0204c62:	00001617          	auipc	a2,0x1
ffffffffc0204c66:	7a660613          	addi	a2,a2,1958 # ffffffffc0206408 <default_pmm_manager+0x38>
ffffffffc0204c6a:	07600593          	li	a1,118
ffffffffc0204c6e:	00001517          	auipc	a0,0x1
ffffffffc0204c72:	7c250513          	addi	a0,a0,1986 # ffffffffc0206430 <default_pmm_manager+0x60>
ffffffffc0204c76:	fd8fb0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0204c7a:	a7eff0ef          	jal	ra,ffffffffc0203ef8 <pa2page.part.0>
    lcr3(PADDR(mm->pgdir));
ffffffffc0204c7e:	00002617          	auipc	a2,0x2
ffffffffc0204c82:	83260613          	addi	a2,a2,-1998 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0204c86:	2c000593          	li	a1,704
ffffffffc0204c8a:	00002517          	auipc	a0,0x2
ffffffffc0204c8e:	26e50513          	addi	a0,a0,622 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204c92:	fbcfb0ef          	jal	ra,ffffffffc020044e <__panic>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204c96:	00002617          	auipc	a2,0x2
ffffffffc0204c9a:	81a60613          	addi	a2,a2,-2022 # ffffffffc02064b0 <default_pmm_manager+0xe0>
ffffffffc0204c9e:	2c200593          	li	a1,706
ffffffffc0204ca2:	00002517          	auipc	a0,0x2
ffffffffc0204ca6:	25650513          	addi	a0,a0,598 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204caa:	fa4fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204cae <user_main>:
user_main(void *arg) {
ffffffffc0204cae:	1141                	addi	sp,sp,-16
ffffffffc0204cb0:	e022                	sd	s0,0(sp)
    KERNEL_EXECVE(exit);
ffffffffc0204cb2:	00098417          	auipc	s0,0x98
ffffffffc0204cb6:	ec640413          	addi	s0,s0,-314 # ffffffffc029cb78 <current>
ffffffffc0204cba:	601c                	ld	a5,0(s0)
ffffffffc0204cbc:	00002617          	auipc	a2,0x2
ffffffffc0204cc0:	47c60613          	addi	a2,a2,1148 # ffffffffc0207138 <default_pmm_manager+0xd68>
ffffffffc0204cc4:	00002517          	auipc	a0,0x2
ffffffffc0204cc8:	47c50513          	addi	a0,a0,1148 # ffffffffc0207140 <default_pmm_manager+0xd70>
ffffffffc0204ccc:	43cc                	lw	a1,4(a5)
user_main(void *arg) {
ffffffffc0204cce:	e406                	sd	ra,8(sp)
    KERNEL_EXECVE(exit);
ffffffffc0204cd0:	cc4fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    int len = strlen(name);
ffffffffc0204cd4:	00002517          	auipc	a0,0x2
ffffffffc0204cd8:	46450513          	addi	a0,a0,1124 # ffffffffc0207138 <default_pmm_manager+0xd68>
ffffffffc0204cdc:	079000ef          	jal	ra,ffffffffc0205554 <strlen>
    int ret = do_execve(name, (size_t)len, binary, size);
ffffffffc0204ce0:	0005059b          	sext.w	a1,a0
ffffffffc0204ce4:	3fe05697          	auipc	a3,0x3fe05
ffffffffc0204ce8:	0c468693          	addi	a3,a3,196 # 9da8 <_binary_obj___user_exit_out_size>
ffffffffc0204cec:	00023617          	auipc	a2,0x23
ffffffffc0204cf0:	89c60613          	addi	a2,a2,-1892 # ffffffffc0227588 <_binary_obj___user_exit_out_start>
ffffffffc0204cf4:	00002517          	auipc	a0,0x2
ffffffffc0204cf8:	44450513          	addi	a0,a0,1092 # ffffffffc0207138 <default_pmm_manager+0xd68>
ffffffffc0204cfc:	bb3ff0ef          	jal	ra,ffffffffc02048ae <do_execve>
    if (ret == 0) {
ffffffffc0204d00:	cd09                	beqz	a0,ffffffffc0204d1a <user_main+0x6c>
    panic("user_main execve failed.\n");
ffffffffc0204d02:	00002617          	auipc	a2,0x2
ffffffffc0204d06:	46660613          	addi	a2,a2,1126 # ffffffffc0207168 <default_pmm_manager+0xd98>
ffffffffc0204d0a:	23c00593          	li	a1,572
ffffffffc0204d0e:	00002517          	auipc	a0,0x2
ffffffffc0204d12:	1ea50513          	addi	a0,a0,490 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204d16:	f38fb0ef          	jal	ra,ffffffffc020044e <__panic>
        forkrets(current->tf);
ffffffffc0204d1a:	601c                	ld	a5,0(s0)
ffffffffc0204d1c:	73c8                	ld	a0,160(a5)
ffffffffc0204d1e:	a94fc0ef          	jal	ra,ffffffffc0200fb2 <forkrets>
ffffffffc0204d22:	b7c5                	j	ffffffffc0204d02 <user_main+0x54>

ffffffffc0204d24 <do_wait>:
do_wait(int pid, int *code_store) {
ffffffffc0204d24:	1101                	addi	sp,sp,-32
ffffffffc0204d26:	e822                	sd	s0,16(sp)
ffffffffc0204d28:	e426                	sd	s1,8(sp)
ffffffffc0204d2a:	ec06                	sd	ra,24(sp)
ffffffffc0204d2c:	842e                	mv	s0,a1
ffffffffc0204d2e:	84aa                	mv	s1,a0
    if (code_store != NULL) {
ffffffffc0204d30:	c999                	beqz	a1,ffffffffc0204d46 <do_wait+0x22>
    struct mm_struct *mm = current->mm;
ffffffffc0204d32:	00098797          	auipc	a5,0x98
ffffffffc0204d36:	e467b783          	ld	a5,-442(a5) # ffffffffc029cb78 <current>
        if (!user_mem_check(mm, (uintptr_t)code_store, sizeof(int), 1)) {
ffffffffc0204d3a:	7788                	ld	a0,40(a5)
ffffffffc0204d3c:	4685                	li	a3,1
ffffffffc0204d3e:	4611                	li	a2,4
ffffffffc0204d40:	89cff0ef          	jal	ra,ffffffffc0203ddc <user_mem_check>
ffffffffc0204d44:	c909                	beqz	a0,ffffffffc0204d56 <do_wait+0x32>
ffffffffc0204d46:	85a2                	mv	a1,s0
}
ffffffffc0204d48:	6442                	ld	s0,16(sp)
ffffffffc0204d4a:	60e2                	ld	ra,24(sp)
ffffffffc0204d4c:	8526                	mv	a0,s1
ffffffffc0204d4e:	64a2                	ld	s1,8(sp)
ffffffffc0204d50:	6105                	addi	sp,sp,32
ffffffffc0204d52:	f80ff06f          	j	ffffffffc02044d2 <do_wait.part.0>
ffffffffc0204d56:	60e2                	ld	ra,24(sp)
ffffffffc0204d58:	6442                	ld	s0,16(sp)
ffffffffc0204d5a:	64a2                	ld	s1,8(sp)
ffffffffc0204d5c:	5575                	li	a0,-3
ffffffffc0204d5e:	6105                	addi	sp,sp,32
ffffffffc0204d60:	8082                	ret

ffffffffc0204d62 <proc_init>:

// proc_init - 把当前执行现场包装成 idleproc，并创建 initproc
void proc_init(void) {
ffffffffc0204d62:	1101                	addi	sp,sp,-32
ffffffffc0204d64:	e426                	sd	s1,8(sp)
    elm->prev = elm->next = elm;
ffffffffc0204d66:	00098797          	auipc	a5,0x98
ffffffffc0204d6a:	d9a78793          	addi	a5,a5,-614 # ffffffffc029cb00 <proc_list>
ffffffffc0204d6e:	ec06                	sd	ra,24(sp)
ffffffffc0204d70:	e822                	sd	s0,16(sp)
ffffffffc0204d72:	e04a                	sd	s2,0(sp)
ffffffffc0204d74:	00094497          	auipc	s1,0x94
ffffffffc0204d78:	d8c48493          	addi	s1,s1,-628 # ffffffffc0298b00 <hash_list>
ffffffffc0204d7c:	e79c                	sd	a5,8(a5)
ffffffffc0204d7e:	e39c                	sd	a5,0(a5)
    int i;

    list_init(&proc_list);
    for (i = 0; i < HASH_LIST_SIZE; i++) {
ffffffffc0204d80:	00098717          	auipc	a4,0x98
ffffffffc0204d84:	d8070713          	addi	a4,a4,-640 # ffffffffc029cb00 <proc_list>
ffffffffc0204d88:	87a6                	mv	a5,s1
ffffffffc0204d8a:	e79c                	sd	a5,8(a5)
ffffffffc0204d8c:	e39c                	sd	a5,0(a5)
ffffffffc0204d8e:	07c1                	addi	a5,a5,16
ffffffffc0204d90:	fef71de3          	bne	a4,a5,ffffffffc0204d8a <proc_init+0x28>
        list_init(hash_list + i);
    }

    if ((idleproc = alloc_proc()) == NULL) {
ffffffffc0204d94:	8e4ff0ef          	jal	ra,ffffffffc0203e78 <alloc_proc>
ffffffffc0204d98:	00098417          	auipc	s0,0x98
ffffffffc0204d9c:	de840413          	addi	s0,s0,-536 # ffffffffc029cb80 <idleproc>
ffffffffc0204da0:	e008                	sd	a0,0(s0)
ffffffffc0204da2:	0e050463          	beqz	a0,ffffffffc0204e8a <proc_init+0x128>
        panic("cannot alloc idleproc.\n");
    }

    /* idleproc 复用内核启动栈，它继承当前执行现场 */
    idleproc->pid = 0;
    idleproc->state = PROC_RUNNABLE;
ffffffffc0204da6:	4789                	li	a5,2
ffffffffc0204da8:	e11c                	sd	a5,0(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc0204daa:	00003797          	auipc	a5,0x3
ffffffffc0204dae:	25678793          	addi	a5,a5,598 # ffffffffc0208000 <bootstack>
ffffffffc0204db2:	e91c                	sd	a5,16(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204db4:	0b450913          	addi	s2,a0,180
    idleproc->need_resched = 1;
ffffffffc0204db8:	4785                	li	a5,1
ffffffffc0204dba:	ed1c                	sd	a5,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204dbc:	4641                	li	a2,16
ffffffffc0204dbe:	4581                	li	a1,0
ffffffffc0204dc0:	854a                	mv	a0,s2
ffffffffc0204dc2:	035000ef          	jal	ra,ffffffffc02055f6 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204dc6:	463d                	li	a2,15
ffffffffc0204dc8:	00002597          	auipc	a1,0x2
ffffffffc0204dcc:	3d858593          	addi	a1,a1,984 # ffffffffc02071a0 <default_pmm_manager+0xdd0>
ffffffffc0204dd0:	854a                	mv	a0,s2
ffffffffc0204dd2:	037000ef          	jal	ra,ffffffffc0205608 <memcpy>
    set_proc_name(idleproc, "idle");
    nr_process++;
ffffffffc0204dd6:	00098717          	auipc	a4,0x98
ffffffffc0204dda:	dba70713          	addi	a4,a4,-582 # ffffffffc029cb90 <nr_process>
ffffffffc0204dde:	431c                	lw	a5,0(a4)

    current = idleproc;
ffffffffc0204de0:	6014                	ld	a3,0(s0)

    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204de2:	4601                	li	a2,0
    nr_process++;
ffffffffc0204de4:	2785                	addiw	a5,a5,1
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204de6:	00002597          	auipc	a1,0x2
ffffffffc0204dea:	3c258593          	addi	a1,a1,962 # ffffffffc02071a8 <default_pmm_manager+0xdd8>
ffffffffc0204dee:	00000517          	auipc	a0,0x0
ffffffffc0204df2:	8a250513          	addi	a0,a0,-1886 # ffffffffc0204690 <init_main>
    nr_process++;
ffffffffc0204df6:	c31c                	sw	a5,0(a4)
    current = idleproc;
ffffffffc0204df8:	00098797          	auipc	a5,0x98
ffffffffc0204dfc:	d8d7b023          	sd	a3,-640(a5) # ffffffffc029cb78 <current>
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204e00:	d32ff0ef          	jal	ra,ffffffffc0204332 <kernel_thread>
ffffffffc0204e04:	842a                	mv	s0,a0
    if (pid <= 0) {
ffffffffc0204e06:	06a05663          	blez	a0,ffffffffc0204e72 <proc_init+0x110>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204e0a:	6789                	lui	a5,0x2
ffffffffc0204e0c:	fff5071b          	addiw	a4,a0,-1
ffffffffc0204e10:	17f9                	addi	a5,a5,-2
ffffffffc0204e12:	2501                	sext.w	a0,a0
ffffffffc0204e14:	02e7e363          	bltu	a5,a4,ffffffffc0204e3a <proc_init+0xd8>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204e18:	45a9                	li	a1,10
ffffffffc0204e1a:	336000ef          	jal	ra,ffffffffc0205150 <hash32>
ffffffffc0204e1e:	02051793          	slli	a5,a0,0x20
ffffffffc0204e22:	01c7d693          	srli	a3,a5,0x1c
ffffffffc0204e26:	96a6                	add	a3,a3,s1
ffffffffc0204e28:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc0204e2a:	a029                	j	ffffffffc0204e34 <proc_init+0xd2>
            if (proc->pid == pid)
ffffffffc0204e2c:	f2c7a703          	lw	a4,-212(a5) # 1f2c <_binary_obj___user_softint_out_size-0x716c>
ffffffffc0204e30:	02870e63          	beq	a4,s0,ffffffffc0204e6c <proc_init+0x10a>
    return listelm->next;
ffffffffc0204e34:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204e36:	fef69be3          	bne	a3,a5,ffffffffc0204e2c <proc_init+0xca>
    return NULL;
ffffffffc0204e3a:	4781                	li	a5,0
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204e3c:	0b478413          	addi	s0,a5,180
ffffffffc0204e40:	4641                	li	a2,16
ffffffffc0204e42:	4581                	li	a1,0
ffffffffc0204e44:	8522                	mv	a0,s0
        panic("create init_main failed.\n");
    }

    initproc = find_proc(pid);
ffffffffc0204e46:	00098717          	auipc	a4,0x98
ffffffffc0204e4a:	d4f73123          	sd	a5,-702(a4) # ffffffffc029cb88 <initproc>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204e4e:	7a8000ef          	jal	ra,ffffffffc02055f6 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204e52:	8522                	mv	a0,s0
    set_proc_name(initproc, "init");
}
ffffffffc0204e54:	6442                	ld	s0,16(sp)
ffffffffc0204e56:	60e2                	ld	ra,24(sp)
ffffffffc0204e58:	64a2                	ld	s1,8(sp)
ffffffffc0204e5a:	6902                	ld	s2,0(sp)
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204e5c:	463d                	li	a2,15
ffffffffc0204e5e:	00002597          	auipc	a1,0x2
ffffffffc0204e62:	37a58593          	addi	a1,a1,890 # ffffffffc02071d8 <default_pmm_manager+0xe08>
}
ffffffffc0204e66:	6105                	addi	sp,sp,32
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204e68:	7a00006f          	j	ffffffffc0205608 <memcpy>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204e6c:	f2878793          	addi	a5,a5,-216
ffffffffc0204e70:	b7f1                	j	ffffffffc0204e3c <proc_init+0xda>
        panic("create init_main failed.\n");
ffffffffc0204e72:	00002617          	auipc	a2,0x2
ffffffffc0204e76:	34660613          	addi	a2,a2,838 # ffffffffc02071b8 <default_pmm_manager+0xde8>
ffffffffc0204e7a:	35100593          	li	a1,849
ffffffffc0204e7e:	00002517          	auipc	a0,0x2
ffffffffc0204e82:	07a50513          	addi	a0,a0,122 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204e86:	dc8fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("cannot alloc idleproc.\n");
ffffffffc0204e8a:	00002617          	auipc	a2,0x2
ffffffffc0204e8e:	2fe60613          	addi	a2,a2,766 # ffffffffc0207188 <default_pmm_manager+0xdb8>
ffffffffc0204e92:	34200593          	li	a1,834
ffffffffc0204e96:	00002517          	auipc	a0,0x2
ffffffffc0204e9a:	06250513          	addi	a0,a0,98 # ffffffffc0206ef8 <default_pmm_manager+0xb28>
ffffffffc0204e9e:	db0fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204ea2 <proc_run>:

// proc_run - 把 CPU 交给 proc：切换 current、页表和上下文
void proc_run(struct proc_struct *proc) {
ffffffffc0204ea2:	7179                	addi	sp,sp,-48
ffffffffc0204ea4:	ec4a                	sd	s2,24(sp)
    if (proc != current) {
ffffffffc0204ea6:	00098917          	auipc	s2,0x98
ffffffffc0204eaa:	cd290913          	addi	s2,s2,-814 # ffffffffc029cb78 <current>
void proc_run(struct proc_struct *proc) {
ffffffffc0204eae:	f026                	sd	s1,32(sp)
    if (proc != current) {
ffffffffc0204eb0:	00093483          	ld	s1,0(s2)
void proc_run(struct proc_struct *proc) {
ffffffffc0204eb4:	f406                	sd	ra,40(sp)
ffffffffc0204eb6:	e84e                	sd	s3,16(sp)
    if (proc != current) {
ffffffffc0204eb8:	02a48a63          	beq	s1,a0,ffffffffc0204eec <proc_run+0x4a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204ebc:	100027f3          	csrr	a5,sstatus
ffffffffc0204ec0:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204ec2:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204ec4:	e3a9                	bnez	a5,ffffffffc0204f06 <proc_run+0x64>
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) | (pa >> RISCV_PGSHIFT));
ffffffffc0204ec6:	755c                	ld	a5,168(a0)
ffffffffc0204ec8:	577d                	li	a4,-1
ffffffffc0204eca:	177e                	slli	a4,a4,0x3f
ffffffffc0204ecc:	83b1                	srli	a5,a5,0xc
        bool intr_flag;
        struct proc_struct *prev = current, *next = proc;
        local_intr_save(intr_flag);
        {
            current = proc;
ffffffffc0204ece:	00a93023          	sd	a0,0(s2)
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) | (pa >> RISCV_PGSHIFT));
ffffffffc0204ed2:	8fd9                	or	a5,a5,a4
ffffffffc0204ed4:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204ed8:	12000073          	sfence.vma
            lcr3(next->pgdir);
            switch_to(&(prev->context), &(next->context));
ffffffffc0204edc:	03050593          	addi	a1,a0,48
ffffffffc0204ee0:	03048513          	addi	a0,s1,48
ffffffffc0204ee4:	048000ef          	jal	ra,ffffffffc0204f2c <switch_to>
    if (flag)
ffffffffc0204ee8:	00099863          	bnez	s3,ffffffffc0204ef8 <proc_run+0x56>
        }
        local_intr_restore(intr_flag);
    }
}
ffffffffc0204eec:	70a2                	ld	ra,40(sp)
ffffffffc0204eee:	7482                	ld	s1,32(sp)
ffffffffc0204ef0:	6962                	ld	s2,24(sp)
ffffffffc0204ef2:	69c2                	ld	s3,16(sp)
ffffffffc0204ef4:	6145                	addi	sp,sp,48
ffffffffc0204ef6:	8082                	ret
ffffffffc0204ef8:	70a2                	ld	ra,40(sp)
ffffffffc0204efa:	7482                	ld	s1,32(sp)
ffffffffc0204efc:	6962                	ld	s2,24(sp)
ffffffffc0204efe:	69c2                	ld	s3,16(sp)
ffffffffc0204f00:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0204f02:	a6dfb06f          	j	ffffffffc020096e <intr_enable>
ffffffffc0204f06:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0204f08:	a6dfb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0204f0c:	6522                	ld	a0,8(sp)
ffffffffc0204f0e:	4985                	li	s3,1
ffffffffc0204f10:	bf5d                	j	ffffffffc0204ec6 <proc_run+0x24>

ffffffffc0204f12 <cpu_idle>:

// cpu_idle - idleproc 的主循环：需要调度时让出 CPU
void cpu_idle(void) {
ffffffffc0204f12:	1141                	addi	sp,sp,-16
ffffffffc0204f14:	e022                	sd	s0,0(sp)
ffffffffc0204f16:	e406                	sd	ra,8(sp)
ffffffffc0204f18:	00098417          	auipc	s0,0x98
ffffffffc0204f1c:	c6040413          	addi	s0,s0,-928 # ffffffffc029cb78 <current>
    while (1) {
        if (current->need_resched) {
ffffffffc0204f20:	6018                	ld	a4,0(s0)
ffffffffc0204f22:	6f1c                	ld	a5,24(a4)
ffffffffc0204f24:	dffd                	beqz	a5,ffffffffc0204f22 <cpu_idle+0x10>
            schedule();
ffffffffc0204f26:	0f0000ef          	jal	ra,ffffffffc0205016 <schedule>
ffffffffc0204f2a:	bfdd                	j	ffffffffc0204f20 <cpu_idle+0xe>

ffffffffc0204f2c <switch_to>:
.text
.globl switch_to
switch_to:
    # a0 = from, a1 = to
    # 保存当前进程的 callee-saved 上下文
    sd ra,  0(a0)
ffffffffc0204f2c:	00153023          	sd	ra,0(a0)
    sd sp,  8(a0)
ffffffffc0204f30:	00253423          	sd	sp,8(a0)
    sd s0, 16(a0)
ffffffffc0204f34:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
ffffffffc0204f36:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
ffffffffc0204f38:	03253023          	sd	s2,32(a0)
    sd s3, 40(a0)
ffffffffc0204f3c:	03353423          	sd	s3,40(a0)
    sd s4, 48(a0)
ffffffffc0204f40:	03453823          	sd	s4,48(a0)
    sd s5, 56(a0)
ffffffffc0204f44:	03553c23          	sd	s5,56(a0)
    sd s6, 64(a0)
ffffffffc0204f48:	05653023          	sd	s6,64(a0)
    sd s7, 72(a0)
ffffffffc0204f4c:	05753423          	sd	s7,72(a0)
    sd s8, 80(a0)
ffffffffc0204f50:	05853823          	sd	s8,80(a0)
    sd s9, 88(a0)
ffffffffc0204f54:	05953c23          	sd	s9,88(a0)
    sd s10, 96(a0)
ffffffffc0204f58:	07a53023          	sd	s10,96(a0)
    sd s11, 104(a0)
ffffffffc0204f5c:	07b53423          	sd	s11,104(a0)

    # 恢复目标进程的 callee-saved 上下文
    ld ra,  0(a1)
ffffffffc0204f60:	0005b083          	ld	ra,0(a1)
    ld sp,  8(a1)
ffffffffc0204f64:	0085b103          	ld	sp,8(a1)
    ld s0, 16(a1)
ffffffffc0204f68:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
ffffffffc0204f6a:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
ffffffffc0204f6c:	0205b903          	ld	s2,32(a1)
    ld s3, 40(a1)
ffffffffc0204f70:	0285b983          	ld	s3,40(a1)
    ld s4, 48(a1)
ffffffffc0204f74:	0305ba03          	ld	s4,48(a1)
    ld s5, 56(a1)
ffffffffc0204f78:	0385ba83          	ld	s5,56(a1)
    ld s6, 64(a1)
ffffffffc0204f7c:	0405bb03          	ld	s6,64(a1)
    ld s7, 72(a1)
ffffffffc0204f80:	0485bb83          	ld	s7,72(a1)
    ld s8, 80(a1)
ffffffffc0204f84:	0505bc03          	ld	s8,80(a1)
    ld s9, 88(a1)
ffffffffc0204f88:	0585bc83          	ld	s9,88(a1)
    ld s10, 96(a1)
ffffffffc0204f8c:	0605bd03          	ld	s10,96(a1)
    ld s11, 104(a1)
ffffffffc0204f90:	0685bd83          	ld	s11,104(a1)

    ret
ffffffffc0204f94:	8082                	ret

ffffffffc0204f96 <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0204f96:	4118                	lw	a4,0(a0)
{
ffffffffc0204f98:	1101                	addi	sp,sp,-32
ffffffffc0204f9a:	ec06                	sd	ra,24(sp)
ffffffffc0204f9c:	e822                	sd	s0,16(sp)
ffffffffc0204f9e:	e426                	sd	s1,8(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0204fa0:	478d                	li	a5,3
ffffffffc0204fa2:	04f70b63          	beq	a4,a5,ffffffffc0204ff8 <wakeup_proc+0x62>
ffffffffc0204fa6:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204fa8:	100027f3          	csrr	a5,sstatus
ffffffffc0204fac:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204fae:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204fb0:	ef9d                	bnez	a5,ffffffffc0204fee <wakeup_proc+0x58>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc0204fb2:	4789                	li	a5,2
ffffffffc0204fb4:	02f70163          	beq	a4,a5,ffffffffc0204fd6 <wakeup_proc+0x40>
        {
            proc->state = PROC_RUNNABLE;
ffffffffc0204fb8:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc0204fba:	0e042623          	sw	zero,236(s0)
    if (flag)
ffffffffc0204fbe:	e491                	bnez	s1,ffffffffc0204fca <wakeup_proc+0x34>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc0204fc0:	60e2                	ld	ra,24(sp)
ffffffffc0204fc2:	6442                	ld	s0,16(sp)
ffffffffc0204fc4:	64a2                	ld	s1,8(sp)
ffffffffc0204fc6:	6105                	addi	sp,sp,32
ffffffffc0204fc8:	8082                	ret
ffffffffc0204fca:	6442                	ld	s0,16(sp)
ffffffffc0204fcc:	60e2                	ld	ra,24(sp)
ffffffffc0204fce:	64a2                	ld	s1,8(sp)
ffffffffc0204fd0:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0204fd2:	99dfb06f          	j	ffffffffc020096e <intr_enable>
            warn("wakeup runnable process.\n");
ffffffffc0204fd6:	00002617          	auipc	a2,0x2
ffffffffc0204fda:	24260613          	addi	a2,a2,578 # ffffffffc0207218 <default_pmm_manager+0xe48>
ffffffffc0204fde:	45d1                	li	a1,20
ffffffffc0204fe0:	00002517          	auipc	a0,0x2
ffffffffc0204fe4:	22050513          	addi	a0,a0,544 # ffffffffc0207200 <default_pmm_manager+0xe30>
ffffffffc0204fe8:	ccefb0ef          	jal	ra,ffffffffc02004b6 <__warn>
ffffffffc0204fec:	bfc9                	j	ffffffffc0204fbe <wakeup_proc+0x28>
        intr_disable();
ffffffffc0204fee:	987fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc0204ff2:	4018                	lw	a4,0(s0)
        return 1;
ffffffffc0204ff4:	4485                	li	s1,1
ffffffffc0204ff6:	bf75                	j	ffffffffc0204fb2 <wakeup_proc+0x1c>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0204ff8:	00002697          	auipc	a3,0x2
ffffffffc0204ffc:	1e868693          	addi	a3,a3,488 # ffffffffc02071e0 <default_pmm_manager+0xe10>
ffffffffc0205000:	00001617          	auipc	a2,0x1
ffffffffc0205004:	02060613          	addi	a2,a2,32 # ffffffffc0206020 <commands+0x798>
ffffffffc0205008:	45a5                	li	a1,9
ffffffffc020500a:	00002517          	auipc	a0,0x2
ffffffffc020500e:	1f650513          	addi	a0,a0,502 # ffffffffc0207200 <default_pmm_manager+0xe30>
ffffffffc0205012:	c3cfb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205016 <schedule>:
    return NULL;
}

// schedule - 选择下一个就绪进程并通过 proc_run 完成切换
void schedule(void)
{
ffffffffc0205016:	1141                	addi	sp,sp,-16
ffffffffc0205018:	e406                	sd	ra,8(sp)
ffffffffc020501a:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020501c:	100027f3          	csrr	a5,sstatus
ffffffffc0205020:	8b89                	andi	a5,a5,2
ffffffffc0205022:	4401                	li	s0,0
ffffffffc0205024:	e7ad                	bnez	a5,ffffffffc020508e <schedule+0x78>
    bool intr_flag;
    struct proc_struct *next = NULL;

    local_intr_save(intr_flag);
    {
        current->need_resched = 0;
ffffffffc0205026:	00098897          	auipc	a7,0x98
ffffffffc020502a:	b528b883          	ld	a7,-1198(a7) # ffffffffc029cb78 <current>
ffffffffc020502e:	0008bc23          	sd	zero,24(a7)
    list_entry_t *start = (current == idleproc) ? &proc_list : &(current->list_link);
ffffffffc0205032:	00098517          	auipc	a0,0x98
ffffffffc0205036:	b4e53503          	ld	a0,-1202(a0) # ffffffffc029cb80 <idleproc>
ffffffffc020503a:	00098697          	auipc	a3,0x98
ffffffffc020503e:	ac668693          	addi	a3,a3,-1338 # ffffffffc029cb00 <proc_list>
ffffffffc0205042:	00a88463          	beq	a7,a0,ffffffffc020504a <schedule+0x34>
ffffffffc0205046:	0c888693          	addi	a3,a7,200
    list_entry_t *le = start;
ffffffffc020504a:	87b6                	mv	a5,a3
        if (le == &proc_list)
ffffffffc020504c:	00098597          	auipc	a1,0x98
ffffffffc0205050:	ab458593          	addi	a1,a1,-1356 # ffffffffc029cb00 <proc_list>
        if (proc != idleproc && proc->state == PROC_RUNNABLE)
ffffffffc0205054:	4809                	li	a6,2
ffffffffc0205056:	679c                	ld	a5,8(a5)
        struct proc_struct *proc = le2proc(le, list_link);
ffffffffc0205058:	f3878713          	addi	a4,a5,-200
        if (le == start)
ffffffffc020505c:	00d78b63          	beq	a5,a3,ffffffffc0205072 <schedule+0x5c>
        if (le == &proc_list)
ffffffffc0205060:	feb78be3          	beq	a5,a1,ffffffffc0205056 <schedule+0x40>
        if (proc != idleproc && proc->state == PROC_RUNNABLE)
ffffffffc0205064:	fee509e3          	beq	a0,a4,ffffffffc0205056 <schedule+0x40>
ffffffffc0205068:	f387a603          	lw	a2,-200(a5)
ffffffffc020506c:	ff0615e3          	bne	a2,a6,ffffffffc0205056 <schedule+0x40>
ffffffffc0205070:	853a                	mv	a0,a4
        {
            /* 没有其他就绪进程时退回 idleproc */
            next = idleproc;
        }

        if (next != current)
ffffffffc0205072:	00a88463          	beq	a7,a0,ffffffffc020507a <schedule+0x64>
        {
            proc_run(next);
ffffffffc0205076:	e2dff0ef          	jal	ra,ffffffffc0204ea2 <proc_run>
    if (flag)
ffffffffc020507a:	e409                	bnez	s0,ffffffffc0205084 <schedule+0x6e>
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc020507c:	60a2                	ld	ra,8(sp)
ffffffffc020507e:	6402                	ld	s0,0(sp)
ffffffffc0205080:	0141                	addi	sp,sp,16
ffffffffc0205082:	8082                	ret
ffffffffc0205084:	6402                	ld	s0,0(sp)
ffffffffc0205086:	60a2                	ld	ra,8(sp)
ffffffffc0205088:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc020508a:	8e5fb06f          	j	ffffffffc020096e <intr_enable>
        intr_disable();
ffffffffc020508e:	8e7fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0205092:	4405                	li	s0,1
ffffffffc0205094:	bf49                	j	ffffffffc0205026 <schedule+0x10>

ffffffffc0205096 <sys_getpid>:
}

/* sys_getpid - 返回当前进程 pid */
static int
sys_getpid(uint64_t arg[]) {
    return current->pid;
ffffffffc0205096:	00098797          	auipc	a5,0x98
ffffffffc020509a:	ae27b783          	ld	a5,-1310(a5) # ffffffffc029cb78 <current>
}
ffffffffc020509e:	43c8                	lw	a0,4(a5)
ffffffffc02050a0:	8082                	ret

ffffffffc02050a2 <sys_pgdir>:
    return 0;
}

/* sys_pgdir - 打印当前进程页表信息 */
static int
sys_pgdir(uint64_t arg[]) {
ffffffffc02050a2:	1141                	addi	sp,sp,-16
ffffffffc02050a4:	e406                	sd	ra,8(sp)
    print_pgdir();
ffffffffc02050a6:	bbcfe0ef          	jal	ra,ffffffffc0203462 <print_pgdir>
    return 0;
}
ffffffffc02050aa:	60a2                	ld	ra,8(sp)
ffffffffc02050ac:	4501                	li	a0,0
ffffffffc02050ae:	0141                	addi	sp,sp,16
ffffffffc02050b0:	8082                	ret

ffffffffc02050b2 <sys_putc>:
    cputchar(c);
ffffffffc02050b2:	4108                	lw	a0,0(a0)
sys_putc(uint64_t arg[]) {
ffffffffc02050b4:	1141                	addi	sp,sp,-16
ffffffffc02050b6:	e406                	sd	ra,8(sp)
    cputchar(c);
ffffffffc02050b8:	912fb0ef          	jal	ra,ffffffffc02001ca <cputchar>
}
ffffffffc02050bc:	60a2                	ld	ra,8(sp)
ffffffffc02050be:	4501                	li	a0,0
ffffffffc02050c0:	0141                	addi	sp,sp,16
ffffffffc02050c2:	8082                	ret

ffffffffc02050c4 <sys_kill>:
    return do_kill(pid);
ffffffffc02050c4:	4108                	lw	a0,0(a0)
ffffffffc02050c6:	f6cff06f          	j	ffffffffc0204832 <do_kill>

ffffffffc02050ca <sys_yield>:
    return do_yield();
ffffffffc02050ca:	f58ff06f          	j	ffffffffc0204822 <do_yield>

ffffffffc02050ce <sys_exec>:
    return do_execve(name, len, binary, size);
ffffffffc02050ce:	6d14                	ld	a3,24(a0)
ffffffffc02050d0:	6910                	ld	a2,16(a0)
ffffffffc02050d2:	650c                	ld	a1,8(a0)
ffffffffc02050d4:	6108                	ld	a0,0(a0)
ffffffffc02050d6:	fd8ff06f          	j	ffffffffc02048ae <do_execve>

ffffffffc02050da <sys_wait>:
    return do_wait(pid, store);
ffffffffc02050da:	650c                	ld	a1,8(a0)
ffffffffc02050dc:	4108                	lw	a0,0(a0)
ffffffffc02050de:	c47ff06f          	j	ffffffffc0204d24 <do_wait>

ffffffffc02050e2 <sys_fork>:
    struct trapframe *tf = current->tf;
ffffffffc02050e2:	00098797          	auipc	a5,0x98
ffffffffc02050e6:	a967b783          	ld	a5,-1386(a5) # ffffffffc029cb78 <current>
ffffffffc02050ea:	73d0                	ld	a2,160(a5)
    return do_fork(0, stack, tf);
ffffffffc02050ec:	4501                	li	a0,0
ffffffffc02050ee:	6a0c                	ld	a1,16(a2)
ffffffffc02050f0:	e87fe06f          	j	ffffffffc0203f76 <do_fork>

ffffffffc02050f4 <sys_exit>:
    return do_exit(error_code);
ffffffffc02050f4:	4108                	lw	a0,0(a0)
ffffffffc02050f6:	a88ff06f          	j	ffffffffc020437e <do_exit>

ffffffffc02050fa <syscall>:
/*
 * syscall - 系统调用分发入口。
 * 用户态约定：a0 = 系统调用号，a1~a5 = 参数，返回值写回 a0。
 */
void
syscall(void) {
ffffffffc02050fa:	7139                	addi	sp,sp,-64
    struct trapframe *tf = current->tf;
ffffffffc02050fc:	00098797          	auipc	a5,0x98
ffffffffc0205100:	a7c7b783          	ld	a5,-1412(a5) # ffffffffc029cb78 <current>
syscall(void) {
ffffffffc0205104:	f822                	sd	s0,48(sp)
    struct trapframe *tf = current->tf;
ffffffffc0205106:	73c0                	ld	s0,160(a5)
syscall(void) {
ffffffffc0205108:	fc06                	sd	ra,56(sp)
    uint64_t arg[5];
    int num = tf->gpr.a0;

    if (num >= 0 && num < NUM_SYSCALLS && syscalls[num] != NULL) {
ffffffffc020510a:	477d                	li	a4,31
ffffffffc020510c:	483c                	lw	a5,80(s0)
ffffffffc020510e:	02f76b63          	bltu	a4,a5,ffffffffc0205144 <syscall+0x4a>
ffffffffc0205112:	078e                	slli	a5,a5,0x3
ffffffffc0205114:	00002717          	auipc	a4,0x2
ffffffffc0205118:	12470713          	addi	a4,a4,292 # ffffffffc0207238 <syscalls>
ffffffffc020511c:	97ba                	add	a5,a5,a4
ffffffffc020511e:	639c                	ld	a5,0(a5)
ffffffffc0205120:	c395                	beqz	a5,ffffffffc0205144 <syscall+0x4a>
        arg[0] = tf->gpr.a1;
ffffffffc0205122:	6c28                	ld	a0,88(s0)
        arg[1] = tf->gpr.a2;
ffffffffc0205124:	702c                	ld	a1,96(s0)
        arg[2] = tf->gpr.a3;
ffffffffc0205126:	7430                	ld	a2,104(s0)
        arg[3] = tf->gpr.a4;
ffffffffc0205128:	7834                	ld	a3,112(s0)
        arg[4] = tf->gpr.a5;
ffffffffc020512a:	7c38                	ld	a4,120(s0)
        arg[0] = tf->gpr.a1;
ffffffffc020512c:	e42a                	sd	a0,8(sp)
        arg[1] = tf->gpr.a2;
ffffffffc020512e:	e82e                	sd	a1,16(sp)
        arg[2] = tf->gpr.a3;
ffffffffc0205130:	ec32                	sd	a2,24(sp)
        arg[3] = tf->gpr.a4;
ffffffffc0205132:	f036                	sd	a3,32(sp)
        arg[4] = tf->gpr.a5;
ffffffffc0205134:	f43a                	sd	a4,40(sp)
        tf->gpr.a0 = syscalls[num](arg);
ffffffffc0205136:	0028                	addi	a0,sp,8
ffffffffc0205138:	9782                	jalr	a5
    } else {
        /* 非法系统调用号：返回错误码，而不是让内核崩溃 */
        tf->gpr.a0 = -E_INVAL;
    }
}
ffffffffc020513a:	70e2                	ld	ra,56(sp)
        tf->gpr.a0 = syscalls[num](arg);
ffffffffc020513c:	e828                	sd	a0,80(s0)
}
ffffffffc020513e:	7442                	ld	s0,48(sp)
ffffffffc0205140:	6121                	addi	sp,sp,64
ffffffffc0205142:	8082                	ret
        tf->gpr.a0 = -E_INVAL;
ffffffffc0205144:	57f5                	li	a5,-3
}
ffffffffc0205146:	70e2                	ld	ra,56(sp)
        tf->gpr.a0 = -E_INVAL;
ffffffffc0205148:	e83c                	sd	a5,80(s0)
}
ffffffffc020514a:	7442                	ld	s0,48(sp)
ffffffffc020514c:	6121                	addi	sp,sp,64
ffffffffc020514e:	8082                	ret

ffffffffc0205150 <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc0205150:	9e3707b7          	lui	a5,0x9e370
ffffffffc0205154:	2785                	addiw	a5,a5,1
ffffffffc0205156:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc020515a:	02000793          	li	a5,32
ffffffffc020515e:	9f8d                	subw	a5,a5,a1
}
ffffffffc0205160:	00f5553b          	srlw	a0,a0,a5
ffffffffc0205164:	8082                	ret

ffffffffc0205166 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc0205166:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc020516a:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc020516c:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205170:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc0205172:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205176:	f022                	sd	s0,32(sp)
ffffffffc0205178:	ec26                	sd	s1,24(sp)
ffffffffc020517a:	e84a                	sd	s2,16(sp)
ffffffffc020517c:	f406                	sd	ra,40(sp)
ffffffffc020517e:	e44e                	sd	s3,8(sp)
ffffffffc0205180:	84aa                	mv	s1,a0
ffffffffc0205182:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc0205184:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc0205188:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc020518a:	03067e63          	bgeu	a2,a6,ffffffffc02051c6 <printnum+0x60>
ffffffffc020518e:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc0205190:	00805763          	blez	s0,ffffffffc020519e <printnum+0x38>
ffffffffc0205194:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc0205196:	85ca                	mv	a1,s2
ffffffffc0205198:	854e                	mv	a0,s3
ffffffffc020519a:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc020519c:	fc65                	bnez	s0,ffffffffc0205194 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc020519e:	1a02                	slli	s4,s4,0x20
ffffffffc02051a0:	00002797          	auipc	a5,0x2
ffffffffc02051a4:	19878793          	addi	a5,a5,408 # ffffffffc0207338 <syscalls+0x100>
ffffffffc02051a8:	020a5a13          	srli	s4,s4,0x20
ffffffffc02051ac:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc02051ae:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02051b0:	000a4503          	lbu	a0,0(s4)
}
ffffffffc02051b4:	70a2                	ld	ra,40(sp)
ffffffffc02051b6:	69a2                	ld	s3,8(sp)
ffffffffc02051b8:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02051ba:	85ca                	mv	a1,s2
ffffffffc02051bc:	87a6                	mv	a5,s1
}
ffffffffc02051be:	6942                	ld	s2,16(sp)
ffffffffc02051c0:	64e2                	ld	s1,24(sp)
ffffffffc02051c2:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02051c4:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc02051c6:	03065633          	divu	a2,a2,a6
ffffffffc02051ca:	8722                	mv	a4,s0
ffffffffc02051cc:	f9bff0ef          	jal	ra,ffffffffc0205166 <printnum>
ffffffffc02051d0:	b7f9                	j	ffffffffc020519e <printnum+0x38>

ffffffffc02051d2 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc02051d2:	7119                	addi	sp,sp,-128
ffffffffc02051d4:	f4a6                	sd	s1,104(sp)
ffffffffc02051d6:	f0ca                	sd	s2,96(sp)
ffffffffc02051d8:	ecce                	sd	s3,88(sp)
ffffffffc02051da:	e8d2                	sd	s4,80(sp)
ffffffffc02051dc:	e4d6                	sd	s5,72(sp)
ffffffffc02051de:	e0da                	sd	s6,64(sp)
ffffffffc02051e0:	fc5e                	sd	s7,56(sp)
ffffffffc02051e2:	f06a                	sd	s10,32(sp)
ffffffffc02051e4:	fc86                	sd	ra,120(sp)
ffffffffc02051e6:	f8a2                	sd	s0,112(sp)
ffffffffc02051e8:	f862                	sd	s8,48(sp)
ffffffffc02051ea:	f466                	sd	s9,40(sp)
ffffffffc02051ec:	ec6e                	sd	s11,24(sp)
ffffffffc02051ee:	892a                	mv	s2,a0
ffffffffc02051f0:	84ae                	mv	s1,a1
ffffffffc02051f2:	8d32                	mv	s10,a2
ffffffffc02051f4:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc02051f6:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc02051fa:	5b7d                	li	s6,-1
ffffffffc02051fc:	00002a97          	auipc	s5,0x2
ffffffffc0205200:	168a8a93          	addi	s5,s5,360 # ffffffffc0207364 <syscalls+0x12c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205204:	00002b97          	auipc	s7,0x2
ffffffffc0205208:	37cb8b93          	addi	s7,s7,892 # ffffffffc0207580 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc020520c:	000d4503          	lbu	a0,0(s10)
ffffffffc0205210:	001d0413          	addi	s0,s10,1
ffffffffc0205214:	01350a63          	beq	a0,s3,ffffffffc0205228 <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc0205218:	c121                	beqz	a0,ffffffffc0205258 <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc020521a:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc020521c:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc020521e:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205220:	fff44503          	lbu	a0,-1(s0)
ffffffffc0205224:	ff351ae3          	bne	a0,s3,ffffffffc0205218 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205228:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc020522c:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0205230:	4c81                	li	s9,0
ffffffffc0205232:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0205234:	5c7d                	li	s8,-1
ffffffffc0205236:	5dfd                	li	s11,-1
ffffffffc0205238:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc020523c:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020523e:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205242:	0ff5f593          	zext.b	a1,a1
ffffffffc0205246:	00140d13          	addi	s10,s0,1
ffffffffc020524a:	04b56263          	bltu	a0,a1,ffffffffc020528e <vprintfmt+0xbc>
ffffffffc020524e:	058a                	slli	a1,a1,0x2
ffffffffc0205250:	95d6                	add	a1,a1,s5
ffffffffc0205252:	4194                	lw	a3,0(a1)
ffffffffc0205254:	96d6                	add	a3,a3,s5
ffffffffc0205256:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0205258:	70e6                	ld	ra,120(sp)
ffffffffc020525a:	7446                	ld	s0,112(sp)
ffffffffc020525c:	74a6                	ld	s1,104(sp)
ffffffffc020525e:	7906                	ld	s2,96(sp)
ffffffffc0205260:	69e6                	ld	s3,88(sp)
ffffffffc0205262:	6a46                	ld	s4,80(sp)
ffffffffc0205264:	6aa6                	ld	s5,72(sp)
ffffffffc0205266:	6b06                	ld	s6,64(sp)
ffffffffc0205268:	7be2                	ld	s7,56(sp)
ffffffffc020526a:	7c42                	ld	s8,48(sp)
ffffffffc020526c:	7ca2                	ld	s9,40(sp)
ffffffffc020526e:	7d02                	ld	s10,32(sp)
ffffffffc0205270:	6de2                	ld	s11,24(sp)
ffffffffc0205272:	6109                	addi	sp,sp,128
ffffffffc0205274:	8082                	ret
            padc = '0';
ffffffffc0205276:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc0205278:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020527c:	846a                	mv	s0,s10
ffffffffc020527e:	00140d13          	addi	s10,s0,1
ffffffffc0205282:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205286:	0ff5f593          	zext.b	a1,a1
ffffffffc020528a:	fcb572e3          	bgeu	a0,a1,ffffffffc020524e <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc020528e:	85a6                	mv	a1,s1
ffffffffc0205290:	02500513          	li	a0,37
ffffffffc0205294:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc0205296:	fff44783          	lbu	a5,-1(s0)
ffffffffc020529a:	8d22                	mv	s10,s0
ffffffffc020529c:	f73788e3          	beq	a5,s3,ffffffffc020520c <vprintfmt+0x3a>
ffffffffc02052a0:	ffed4783          	lbu	a5,-2(s10)
ffffffffc02052a4:	1d7d                	addi	s10,s10,-1
ffffffffc02052a6:	ff379de3          	bne	a5,s3,ffffffffc02052a0 <vprintfmt+0xce>
ffffffffc02052aa:	b78d                	j	ffffffffc020520c <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc02052ac:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc02052b0:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02052b4:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc02052b6:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc02052ba:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc02052be:	02d86463          	bltu	a6,a3,ffffffffc02052e6 <vprintfmt+0x114>
                ch = *fmt;
ffffffffc02052c2:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc02052c6:	002c169b          	slliw	a3,s8,0x2
ffffffffc02052ca:	0186873b          	addw	a4,a3,s8
ffffffffc02052ce:	0017171b          	slliw	a4,a4,0x1
ffffffffc02052d2:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc02052d4:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc02052d8:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc02052da:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc02052de:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc02052e2:	fed870e3          	bgeu	a6,a3,ffffffffc02052c2 <vprintfmt+0xf0>
            if (width < 0)
ffffffffc02052e6:	f40ddce3          	bgez	s11,ffffffffc020523e <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc02052ea:	8de2                	mv	s11,s8
ffffffffc02052ec:	5c7d                	li	s8,-1
ffffffffc02052ee:	bf81                	j	ffffffffc020523e <vprintfmt+0x6c>
            if (width < 0)
ffffffffc02052f0:	fffdc693          	not	a3,s11
ffffffffc02052f4:	96fd                	srai	a3,a3,0x3f
ffffffffc02052f6:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02052fa:	00144603          	lbu	a2,1(s0)
ffffffffc02052fe:	2d81                	sext.w	s11,s11
ffffffffc0205300:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205302:	bf35                	j	ffffffffc020523e <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc0205304:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205308:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc020530c:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020530e:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0205310:	bfd9                	j	ffffffffc02052e6 <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0205312:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205314:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205318:	01174463          	blt	a4,a7,ffffffffc0205320 <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc020531c:	1a088e63          	beqz	a7,ffffffffc02054d8 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0205320:	000a3603          	ld	a2,0(s4)
ffffffffc0205324:	46c1                	li	a3,16
ffffffffc0205326:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc0205328:	2781                	sext.w	a5,a5
ffffffffc020532a:	876e                	mv	a4,s11
ffffffffc020532c:	85a6                	mv	a1,s1
ffffffffc020532e:	854a                	mv	a0,s2
ffffffffc0205330:	e37ff0ef          	jal	ra,ffffffffc0205166 <printnum>
            break;
ffffffffc0205334:	bde1                	j	ffffffffc020520c <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc0205336:	000a2503          	lw	a0,0(s4)
ffffffffc020533a:	85a6                	mv	a1,s1
ffffffffc020533c:	0a21                	addi	s4,s4,8
ffffffffc020533e:	9902                	jalr	s2
            break;
ffffffffc0205340:	b5f1                	j	ffffffffc020520c <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205342:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205344:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205348:	01174463          	blt	a4,a7,ffffffffc0205350 <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc020534c:	18088163          	beqz	a7,ffffffffc02054ce <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0205350:	000a3603          	ld	a2,0(s4)
ffffffffc0205354:	46a9                	li	a3,10
ffffffffc0205356:	8a2e                	mv	s4,a1
ffffffffc0205358:	bfc1                	j	ffffffffc0205328 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020535a:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc020535e:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205360:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205362:	bdf1                	j	ffffffffc020523e <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0205364:	85a6                	mv	a1,s1
ffffffffc0205366:	02500513          	li	a0,37
ffffffffc020536a:	9902                	jalr	s2
            break;
ffffffffc020536c:	b545                	j	ffffffffc020520c <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020536e:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0205372:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205374:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205376:	b5e1                	j	ffffffffc020523e <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc0205378:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc020537a:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc020537e:	01174463          	blt	a4,a7,ffffffffc0205386 <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0205382:	14088163          	beqz	a7,ffffffffc02054c4 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc0205386:	000a3603          	ld	a2,0(s4)
ffffffffc020538a:	46a1                	li	a3,8
ffffffffc020538c:	8a2e                	mv	s4,a1
ffffffffc020538e:	bf69                	j	ffffffffc0205328 <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0205390:	03000513          	li	a0,48
ffffffffc0205394:	85a6                	mv	a1,s1
ffffffffc0205396:	e03e                	sd	a5,0(sp)
ffffffffc0205398:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc020539a:	85a6                	mv	a1,s1
ffffffffc020539c:	07800513          	li	a0,120
ffffffffc02053a0:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02053a2:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc02053a4:	6782                	ld	a5,0(sp)
ffffffffc02053a6:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02053a8:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc02053ac:	bfb5                	j	ffffffffc0205328 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc02053ae:	000a3403          	ld	s0,0(s4)
ffffffffc02053b2:	008a0713          	addi	a4,s4,8
ffffffffc02053b6:	e03a                	sd	a4,0(sp)
ffffffffc02053b8:	14040263          	beqz	s0,ffffffffc02054fc <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc02053bc:	0fb05763          	blez	s11,ffffffffc02054aa <vprintfmt+0x2d8>
ffffffffc02053c0:	02d00693          	li	a3,45
ffffffffc02053c4:	0cd79163          	bne	a5,a3,ffffffffc0205486 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02053c8:	00044783          	lbu	a5,0(s0)
ffffffffc02053cc:	0007851b          	sext.w	a0,a5
ffffffffc02053d0:	cf85                	beqz	a5,ffffffffc0205408 <vprintfmt+0x236>
ffffffffc02053d2:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02053d6:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02053da:	000c4563          	bltz	s8,ffffffffc02053e4 <vprintfmt+0x212>
ffffffffc02053de:	3c7d                	addiw	s8,s8,-1
ffffffffc02053e0:	036c0263          	beq	s8,s6,ffffffffc0205404 <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc02053e4:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02053e6:	0e0c8e63          	beqz	s9,ffffffffc02054e2 <vprintfmt+0x310>
ffffffffc02053ea:	3781                	addiw	a5,a5,-32
ffffffffc02053ec:	0ef47b63          	bgeu	s0,a5,ffffffffc02054e2 <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc02053f0:	03f00513          	li	a0,63
ffffffffc02053f4:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02053f6:	000a4783          	lbu	a5,0(s4)
ffffffffc02053fa:	3dfd                	addiw	s11,s11,-1
ffffffffc02053fc:	0a05                	addi	s4,s4,1
ffffffffc02053fe:	0007851b          	sext.w	a0,a5
ffffffffc0205402:	ffe1                	bnez	a5,ffffffffc02053da <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0205404:	01b05963          	blez	s11,ffffffffc0205416 <vprintfmt+0x244>
ffffffffc0205408:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc020540a:	85a6                	mv	a1,s1
ffffffffc020540c:	02000513          	li	a0,32
ffffffffc0205410:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0205412:	fe0d9be3          	bnez	s11,ffffffffc0205408 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205416:	6a02                	ld	s4,0(sp)
ffffffffc0205418:	bbd5                	j	ffffffffc020520c <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc020541a:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc020541c:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc0205420:	01174463          	blt	a4,a7,ffffffffc0205428 <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0205424:	08088d63          	beqz	a7,ffffffffc02054be <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc0205428:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc020542c:	0a044d63          	bltz	s0,ffffffffc02054e6 <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0205430:	8622                	mv	a2,s0
ffffffffc0205432:	8a66                	mv	s4,s9
ffffffffc0205434:	46a9                	li	a3,10
ffffffffc0205436:	bdcd                	j	ffffffffc0205328 <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0205438:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc020543c:	4761                	li	a4,24
            err = va_arg(ap, int);
ffffffffc020543e:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0205440:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0205444:	8fb5                	xor	a5,a5,a3
ffffffffc0205446:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc020544a:	02d74163          	blt	a4,a3,ffffffffc020546c <vprintfmt+0x29a>
ffffffffc020544e:	00369793          	slli	a5,a3,0x3
ffffffffc0205452:	97de                	add	a5,a5,s7
ffffffffc0205454:	639c                	ld	a5,0(a5)
ffffffffc0205456:	cb99                	beqz	a5,ffffffffc020546c <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0205458:	86be                	mv	a3,a5
ffffffffc020545a:	00000617          	auipc	a2,0x0
ffffffffc020545e:	1ee60613          	addi	a2,a2,494 # ffffffffc0205648 <etext+0x28>
ffffffffc0205462:	85a6                	mv	a1,s1
ffffffffc0205464:	854a                	mv	a0,s2
ffffffffc0205466:	0ce000ef          	jal	ra,ffffffffc0205534 <printfmt>
ffffffffc020546a:	b34d                	j	ffffffffc020520c <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc020546c:	00002617          	auipc	a2,0x2
ffffffffc0205470:	eec60613          	addi	a2,a2,-276 # ffffffffc0207358 <syscalls+0x120>
ffffffffc0205474:	85a6                	mv	a1,s1
ffffffffc0205476:	854a                	mv	a0,s2
ffffffffc0205478:	0bc000ef          	jal	ra,ffffffffc0205534 <printfmt>
ffffffffc020547c:	bb41                	j	ffffffffc020520c <vprintfmt+0x3a>
                p = "(null)";
ffffffffc020547e:	00002417          	auipc	s0,0x2
ffffffffc0205482:	ed240413          	addi	s0,s0,-302 # ffffffffc0207350 <syscalls+0x118>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205486:	85e2                	mv	a1,s8
ffffffffc0205488:	8522                	mv	a0,s0
ffffffffc020548a:	e43e                	sd	a5,8(sp)
ffffffffc020548c:	0e2000ef          	jal	ra,ffffffffc020556e <strnlen>
ffffffffc0205490:	40ad8dbb          	subw	s11,s11,a0
ffffffffc0205494:	01b05b63          	blez	s11,ffffffffc02054aa <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc0205498:	67a2                	ld	a5,8(sp)
ffffffffc020549a:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc020549e:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc02054a0:	85a6                	mv	a1,s1
ffffffffc02054a2:	8552                	mv	a0,s4
ffffffffc02054a4:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02054a6:	fe0d9ce3          	bnez	s11,ffffffffc020549e <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02054aa:	00044783          	lbu	a5,0(s0)
ffffffffc02054ae:	00140a13          	addi	s4,s0,1
ffffffffc02054b2:	0007851b          	sext.w	a0,a5
ffffffffc02054b6:	d3a5                	beqz	a5,ffffffffc0205416 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02054b8:	05e00413          	li	s0,94
ffffffffc02054bc:	bf39                	j	ffffffffc02053da <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc02054be:	000a2403          	lw	s0,0(s4)
ffffffffc02054c2:	b7ad                	j	ffffffffc020542c <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc02054c4:	000a6603          	lwu	a2,0(s4)
ffffffffc02054c8:	46a1                	li	a3,8
ffffffffc02054ca:	8a2e                	mv	s4,a1
ffffffffc02054cc:	bdb1                	j	ffffffffc0205328 <vprintfmt+0x156>
ffffffffc02054ce:	000a6603          	lwu	a2,0(s4)
ffffffffc02054d2:	46a9                	li	a3,10
ffffffffc02054d4:	8a2e                	mv	s4,a1
ffffffffc02054d6:	bd89                	j	ffffffffc0205328 <vprintfmt+0x156>
ffffffffc02054d8:	000a6603          	lwu	a2,0(s4)
ffffffffc02054dc:	46c1                	li	a3,16
ffffffffc02054de:	8a2e                	mv	s4,a1
ffffffffc02054e0:	b5a1                	j	ffffffffc0205328 <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc02054e2:	9902                	jalr	s2
ffffffffc02054e4:	bf09                	j	ffffffffc02053f6 <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc02054e6:	85a6                	mv	a1,s1
ffffffffc02054e8:	02d00513          	li	a0,45
ffffffffc02054ec:	e03e                	sd	a5,0(sp)
ffffffffc02054ee:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc02054f0:	6782                	ld	a5,0(sp)
ffffffffc02054f2:	8a66                	mv	s4,s9
ffffffffc02054f4:	40800633          	neg	a2,s0
ffffffffc02054f8:	46a9                	li	a3,10
ffffffffc02054fa:	b53d                	j	ffffffffc0205328 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc02054fc:	03b05163          	blez	s11,ffffffffc020551e <vprintfmt+0x34c>
ffffffffc0205500:	02d00693          	li	a3,45
ffffffffc0205504:	f6d79de3          	bne	a5,a3,ffffffffc020547e <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc0205508:	00002417          	auipc	s0,0x2
ffffffffc020550c:	e4840413          	addi	s0,s0,-440 # ffffffffc0207350 <syscalls+0x118>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205510:	02800793          	li	a5,40
ffffffffc0205514:	02800513          	li	a0,40
ffffffffc0205518:	00140a13          	addi	s4,s0,1
ffffffffc020551c:	bd6d                	j	ffffffffc02053d6 <vprintfmt+0x204>
ffffffffc020551e:	00002a17          	auipc	s4,0x2
ffffffffc0205522:	e33a0a13          	addi	s4,s4,-461 # ffffffffc0207351 <syscalls+0x119>
ffffffffc0205526:	02800513          	li	a0,40
ffffffffc020552a:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc020552e:	05e00413          	li	s0,94
ffffffffc0205532:	b565                	j	ffffffffc02053da <vprintfmt+0x208>

ffffffffc0205534 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205534:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0205536:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020553a:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc020553c:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020553e:	ec06                	sd	ra,24(sp)
ffffffffc0205540:	f83a                	sd	a4,48(sp)
ffffffffc0205542:	fc3e                	sd	a5,56(sp)
ffffffffc0205544:	e0c2                	sd	a6,64(sp)
ffffffffc0205546:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0205548:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc020554a:	c89ff0ef          	jal	ra,ffffffffc02051d2 <vprintfmt>
}
ffffffffc020554e:	60e2                	ld	ra,24(sp)
ffffffffc0205550:	6161                	addi	sp,sp,80
ffffffffc0205552:	8082                	ret

ffffffffc0205554 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0205554:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0205558:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc020555a:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc020555c:	cb81                	beqz	a5,ffffffffc020556c <strlen+0x18>
        cnt ++;
ffffffffc020555e:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0205560:	00a707b3          	add	a5,a4,a0
ffffffffc0205564:	0007c783          	lbu	a5,0(a5)
ffffffffc0205568:	fbfd                	bnez	a5,ffffffffc020555e <strlen+0xa>
ffffffffc020556a:	8082                	ret
    }
    return cnt;
}
ffffffffc020556c:	8082                	ret

ffffffffc020556e <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc020556e:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205570:	e589                	bnez	a1,ffffffffc020557a <strnlen+0xc>
ffffffffc0205572:	a811                	j	ffffffffc0205586 <strnlen+0x18>
        cnt ++;
ffffffffc0205574:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205576:	00f58863          	beq	a1,a5,ffffffffc0205586 <strnlen+0x18>
ffffffffc020557a:	00f50733          	add	a4,a0,a5
ffffffffc020557e:	00074703          	lbu	a4,0(a4)
ffffffffc0205582:	fb6d                	bnez	a4,ffffffffc0205574 <strnlen+0x6>
ffffffffc0205584:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0205586:	852e                	mv	a0,a1
ffffffffc0205588:	8082                	ret

ffffffffc020558a <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc020558a:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc020558c:	0005c703          	lbu	a4,0(a1)
ffffffffc0205590:	0785                	addi	a5,a5,1
ffffffffc0205592:	0585                	addi	a1,a1,1
ffffffffc0205594:	fee78fa3          	sb	a4,-1(a5)
ffffffffc0205598:	fb75                	bnez	a4,ffffffffc020558c <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc020559a:	8082                	ret

ffffffffc020559c <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc020559c:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02055a0:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02055a4:	cb89                	beqz	a5,ffffffffc02055b6 <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc02055a6:	0505                	addi	a0,a0,1
ffffffffc02055a8:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02055aa:	fee789e3          	beq	a5,a4,ffffffffc020559c <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02055ae:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc02055b2:	9d19                	subw	a0,a0,a4
ffffffffc02055b4:	8082                	ret
ffffffffc02055b6:	4501                	li	a0,0
ffffffffc02055b8:	bfed                	j	ffffffffc02055b2 <strcmp+0x16>

ffffffffc02055ba <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02055ba:	c20d                	beqz	a2,ffffffffc02055dc <strncmp+0x22>
ffffffffc02055bc:	962e                	add	a2,a2,a1
ffffffffc02055be:	a031                	j	ffffffffc02055ca <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc02055c0:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02055c2:	00e79a63          	bne	a5,a4,ffffffffc02055d6 <strncmp+0x1c>
ffffffffc02055c6:	00b60b63          	beq	a2,a1,ffffffffc02055dc <strncmp+0x22>
ffffffffc02055ca:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc02055ce:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02055d0:	fff5c703          	lbu	a4,-1(a1)
ffffffffc02055d4:	f7f5                	bnez	a5,ffffffffc02055c0 <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02055d6:	40e7853b          	subw	a0,a5,a4
}
ffffffffc02055da:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02055dc:	4501                	li	a0,0
ffffffffc02055de:	8082                	ret

ffffffffc02055e0 <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc02055e0:	00054783          	lbu	a5,0(a0)
ffffffffc02055e4:	c799                	beqz	a5,ffffffffc02055f2 <strchr+0x12>
        if (*s == c) {
ffffffffc02055e6:	00f58763          	beq	a1,a5,ffffffffc02055f4 <strchr+0x14>
    while (*s != '\0') {
ffffffffc02055ea:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc02055ee:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc02055f0:	fbfd                	bnez	a5,ffffffffc02055e6 <strchr+0x6>
    }
    return NULL;
ffffffffc02055f2:	4501                	li	a0,0
}
ffffffffc02055f4:	8082                	ret

ffffffffc02055f6 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc02055f6:	ca01                	beqz	a2,ffffffffc0205606 <memset+0x10>
ffffffffc02055f8:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc02055fa:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc02055fc:	0785                	addi	a5,a5,1
ffffffffc02055fe:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0205602:	fec79de3          	bne	a5,a2,ffffffffc02055fc <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0205606:	8082                	ret

ffffffffc0205608 <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc0205608:	ca19                	beqz	a2,ffffffffc020561e <memcpy+0x16>
ffffffffc020560a:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc020560c:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc020560e:	0005c703          	lbu	a4,0(a1)
ffffffffc0205612:	0585                	addi	a1,a1,1
ffffffffc0205614:	0785                	addi	a5,a5,1
ffffffffc0205616:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc020561a:	fec59ae3          	bne	a1,a2,ffffffffc020560e <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc020561e:	8082                	ret
