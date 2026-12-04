#include <defs.h>
#include <mmu.h>
#include <memlayout.h>
#include <clock.h>
#include <trap.h>
#include <riscv.h>
#include <stdio.h>
#include <assert.h>
#include <console.h>
#include <vmm.h>
#include <pmm.h>
#include <kdebug.h>
#include <unistd.h>
#include <syscall.h>
#include <error.h>
#include <sched.h>
#include <sync.h>
#include <sbi.h>

#define TICK_NUM 100

static void print_ticks()
{
    cprintf("%d ticks\n", TICK_NUM);
#ifdef DEBUG_GRADE
    cprintf("End of Test.\n");
    panic("EOT: kernel seems ok.");
#endif
}

/* idt_init - initialize IDT to each of the entry points in kern/trap/vectors.S */
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
}

/* trap_in_kernel - test if trap happened in kernel */
bool trap_in_kernel(struct trapframe *tf)
{
    return (tf->status & SSTATUS_SPP) != 0;
}

void print_trapframe(struct trapframe *tf)
{
    cprintf("trapframe at %p\n", tf);
    // cprintf("trapframe at 0x%x\n", tf);
    print_regs(&tf->gpr);
    cprintf("  status   0x%08x\n", tf->status);
    cprintf("  epc      0x%08x\n", tf->epc);
    cprintf("  tval 0x%08x\n", tf->tval);
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
    cprintf("  ra       0x%08x\n", gpr->ra);
    cprintf("  sp       0x%08x\n", gpr->sp);
    cprintf("  gp       0x%08x\n", gpr->gp);
    cprintf("  tp       0x%08x\n", gpr->tp);
    cprintf("  t0       0x%08x\n", gpr->t0);
    cprintf("  t1       0x%08x\n", gpr->t1);
    cprintf("  t2       0x%08x\n", gpr->t2);
    cprintf("  s0       0x%08x\n", gpr->s0);
    cprintf("  s1       0x%08x\n", gpr->s1);
    cprintf("  a0       0x%08x\n", gpr->a0);
    cprintf("  a1       0x%08x\n", gpr->a1);
    cprintf("  a2       0x%08x\n", gpr->a2);
    cprintf("  a3       0x%08x\n", gpr->a3);
    cprintf("  a4       0x%08x\n", gpr->a4);
    cprintf("  a5       0x%08x\n", gpr->a5);
    cprintf("  a6       0x%08x\n", gpr->a6);
    cprintf("  a7       0x%08x\n", gpr->a7);
    cprintf("  s2       0x%08x\n", gpr->s2);
    cprintf("  s3       0x%08x\n", gpr->s3);
    cprintf("  s4       0x%08x\n", gpr->s4);
    cprintf("  s5       0x%08x\n", gpr->s5);
    cprintf("  s6       0x%08x\n", gpr->s6);
    cprintf("  s7       0x%08x\n", gpr->s7);
    cprintf("  s8       0x%08x\n", gpr->s8);
    cprintf("  s9       0x%08x\n", gpr->s9);
    cprintf("  s10      0x%08x\n", gpr->s10);
    cprintf("  s11      0x%08x\n", gpr->s11);
    cprintf("  t3       0x%08x\n", gpr->t3);
    cprintf("  t4       0x%08x\n", gpr->t4);
    cprintf("  t5       0x%08x\n", gpr->t5);
    cprintf("  t6       0x%08x\n", gpr->t6);
}

extern struct mm_struct *check_mm_struct;

//lab3 请补充你在lab3中的代码
/* 取当前指令长度：低两位不为 0b11 表示 16 位压缩指令 */
static inline size_t get_inst_len(uintptr_t epc)
{
    uint16_t inst = *(uint16_t *)epc;
    if ((inst & 0x3) != 0x3)
    {
        return 2;
    }
    return 4;
}

/*
 * interrupt_handler - 中断处理函数。
 * scause 最高位为 1，去掉最高位后得到真正的中断原因。
 */
void interrupt_handler(struct trapframe *tf)
{
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));

    switch (cause)
    {
    case IRQ_S_TIMER:
        /* 重新设置下一次时钟中断，形成周期性时钟 */
        clock_set_next_event();
        if (++ticks % TICK_NUM == 0)
        {
            print_ticks();
            /* 时间片用完，返回用户态前触发一次调度 */
            current->need_resched = 1;
        }
        break;
    case IRQ_S_SOFT:
        cprintf("supervisor software interrupt\n");
        break;
    case IRQ_S_EXT:
        cprintf("supervisor external interrupt\n");
        break;
    default:
        print_trapframe(tf);
        break;
    }
}

//lab5 function1 YOUR CODE update exception_handler
/*
 * exception_handler - 异常处理函数。
 * 用户态通过 ecall 发起系统调用，这里推进 sepc 后交给 syscall 分发；
 * 用户态的其他异常（非法指令、访问违例、缺页等）直接终止该进程。
 */
void exception_handler(struct trapframe *tf)
{
    switch (tf->cause)
    {
    case CAUSE_USER_ECALL:
    case CAUSE_SUPERVISOR_ECALL:
        /* ecall 是 4 字节指令，必须前移 epc，否则返回后会重复执行 */
        tf->epc += 4;
        syscall();
        break;
    case CAUSE_ILLEGAL_INSTRUCTION:
        print_trapframe(tf);
        cprintf("Illegal instruction caught at 0x%016lx\n", tf->epc);
        if (trap_in_kernel(tf))
        {
            panic("Illegal instruction in kernel mode.\n");
        }
        current->flags |= PF_EXITING;
        break;
    case CAUSE_BREAKPOINT:
        print_trapframe(tf);
        cprintf("Breakpoint caught at 0x%016lx\n", tf->epc);
        if (trap_in_kernel(tf))
        {
            tf->epc += get_inst_len(tf->epc);
        }
        else
        {
            current->flags |= PF_EXITING;
        }
        break;
    case CAUSE_MISALIGNED_FETCH:
    case CAUSE_FETCH_ACCESS:
    case CAUSE_MISALIGNED_LOAD:
    case CAUSE_LOAD_ACCESS:
    case CAUSE_MISALIGNED_STORE:
    case CAUSE_STORE_ACCESS:
        print_trapframe(tf);
        if (trap_in_kernel(tf))
        {
            panic("Unexpected exception in kernel mode, cause = %d.\n", (int)tf->cause);
        }
        cprintf("user process %d is killed by exception %d.\n", current->pid, (int)tf->cause);
        current->flags |= PF_EXITING;
        break;
    case CAUSE_FETCH_PAGE_FAULT:
    case CAUSE_LOAD_PAGE_FAULT:
    case CAUSE_STORE_PAGE_FAULT:
        /* 用户态缺页：若地址落在合法 vma 内（典型情况是用户栈增长），
         * 按需补一页后直接返回用户态重试该指令 */
        if (!trap_in_kernel(tf) && current->mm != NULL)
        {
            uintptr_t addr = tf->tval;
            struct vma_struct *vma = find_vma(current->mm, addr);
            if (vma != NULL && addr >= vma->vm_start)
            {
                if (pgdir_alloc_page(current->mm->pgdir, ROUNDDOWN(addr, PGSIZE),
                                     PTE_U | PTE_R | PTE_W | PTE_X) != NULL)
                {
                    clear_parent_pte_u(current->mm->pgdir, ROUNDDOWN(addr, PGSIZE));
                    break;
                }
            }
        }
        print_trapframe(tf);
        if (trap_in_kernel(tf))
        {
            panic("Page fault in kernel mode, addr = 0x%016lx.\n", tf->tval);
        }
        cprintf("user process %d is killed by page fault at 0x%016lx.\n", current->pid, tf->tval);
        current->flags |= PF_EXITING;
        break;
    default:
        print_trapframe(tf);
        if (trap_in_kernel(tf))
        {
            panic("Unhandled exception in kernel mode, cause = %d.\n", (int)tf->cause);
        }
        current->flags |= PF_EXITING;
        break;
    }
}


static inline void trap_dispatch(struct trapframe *tf)
{
    if ((intptr_t)tf->cause < 0)
    {
        // interrupts
        interrupt_handler(tf);
    }
    else
    {
        // exceptions
        exception_handler(tf);
    }
}

/* *
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
        current->tf = tf;

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
        if (!in_kernel)
        {
            if (current->flags & PF_EXITING)
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
            {
                schedule();
            }
        }
    }
}
