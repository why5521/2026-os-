# lab4 AI Agent提示词
## 功能模块1
**人工完成，AI检查纠错：**
```text
page_insert()原来的 page_ref_inc 只在 *ptep & PTE_V 成立时才做，也就是说只有覆盖已有映射时才会加引用
修正逻辑:

现在开头无条件 page_ref_inc(page)，再分情况：
PTE 原本无效（新映射）：引用 +1，直接写 PTE；
已映射到同一页：page_ref_dec 抵消，净效果只更新权限位；
已映射到别的页：page_remove 撤销旧映射（旧页引用 -1，归零则释放），保留自己那次 +1
```
## 功能模块2
完成其他函数，copy_thread由AI完成
```text
[PROMPT]
完成proc.c中的copy_thread
[RELY]
整个功能模块可以借助的接口函数、结构体、数据结构为：这个模块主要依赖 struct proc_struct、struct context、struct trapframe、list_entry_t、proc_list、hash_list、idleproc、initproc、current、nr_process 等核心数据结构和全局变量，也依赖 kmalloc()、kfree()、memset()、memcpy()、alloc_pages()、free_pages()、page2kva()、kva2page()、set_proc_name()、find_proc()、get_pid()、wakeup_proc()、list_init()、list_add()、boot_pgdir_pa、bootstack、read_csr(sstatus)、SSTATUS_SPP、SSTATUS_SPIE、SSTATUS_SIE、kernel_thread_entry、forkret、forkrets 等已有接口与符号。
[GUARANTEE]
交付copy_thread函数，参数为struct proc_struct *proc, uintptr_t esp, struct trapframe *tf
[SPECIFICATION]
copy_thread完成内核栈中中断帧的分配与构建
```
## 功能模块3
```text
[PROMPT]
功能模块三
[RELY]
可以依赖struct proc_struct、struct context、read_csr()、write_csr()、SATP_MODE_SV39、RISCV_PGSHIFT、boot_pgdir_pa、flush_tlb()、proc_list、current、idleproc、need_resched、runs、PROC_RUNNABLE、local_intr_save()、local_intr_restore()、switch_to()、list_next()、le2proc() 以及 forkret、forkrets、__trapret 这一条首次运行恢复链路。注意 libs/riscv.h 中的 lsatp() 是 Sv32 遗留，无法表达 Sv39 的 satp，本实验中不可用；kern/mm/pmm.c 中的 enable_paging() 为正确写法参照。
[GUARANTEE]
必须实现：
void cpu_idle(void);(kern/process/proc.c)
void schedule(void);(kern/schedule/sched.c)
void proc_run(struct proc_struct *proc);(kern/process/proc.c)
void switch_to(struct context *from, struct context *to);(kern/process/switch.s)
[SPECIFICATION]
先检查已经实现的部分，如果正确就不要改动
```