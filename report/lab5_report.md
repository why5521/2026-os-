# 实验五：用户程序（lab5）

> 本报告按 <http://oslab.mobisys.top/lab2026/_book/lab5/lab5_5_lab_requirement.html> 给出的 7 条要求组织：整体逻辑线（第二节）、功能模块理解（第三节）、练习的 spec 与 prompt（第四节）、AI 生成中的 bug 与解决（第五节）、知识点与 OS 原理对照（第六节）、本实验未覆盖的原理（第七节）；运行结果与分支任务 gdb 调试见第八、九节。

## 一、实验目的

lab4 结束时，idleproc、initproc 都还是“跑在内核态的内核线程”。lab5 要把它推进到**用户程序真正运行在用户态、需要内核服务时通过系统调用陷入内核**的阶段，具体目标为：

1. 打通 **U 态 → S 态 → U 态** 的完整往返：`ecall` 陷入、`SAVE_ALL` 建 trapframe、`exception_handler` 分派、`syscall` 分发、`RESTORE_ALL` + `sret` 回到用户态；
2. 创建并装载第一个用户程序：`init_main → user_main → kernel_execve → load_icode`，为用户进程建立**独立的 mm 与页表**，清空 `sstatus.SPP` 后第一次 `sret` 进入 U 态；
3. 复制用户进程：`do_fork → copy_mm → dup_mmap → copy_range`，父子进程地址空间物理隔离、`pid` 唯一、子进程 `a0=0`；
4. 完成进程生命周期的收尾：`exit / wait / kill / yield`，以及 `init_main` 收尸后的内存一致性检查；
5. 完成分支任务：用**单 gdb（内核侧）+ 双 gdb（qemu 侧）**观察 `ecall` 与 `sret` 如何被 QEMU 以软件模拟硬件的方式处理，并结合 TCG 指令翻译解释关键流程。

实验环境：`riscv64-ucore` + `qemu-system-riscv64`（10.2.1）+ `gdb-multiarch`，单核、Sv39、无文件系统（用户程序 link-in-kernel）。

---

## 二、整体逻辑线（报告要求 2）

本章围绕四条主线展开，顺序是“先能进内核 → 再能跑用户程序 → 再能复制 → 最后能收尾”：

```
① 系统调用入口
   用户 user/libs/syscall.c: ecall
     → __alltraps 保存 trapframe
     → exception_handler: cause==CAUSE_USER_ECALL, epc += 4
     → syscall(): a0=号, a1~a5=参数 → sys_* → do_*

② 第一个用户进程
   proc_init → idleproc → kernel_thread(init_main)
     → init_main → kernel_thread(user_main)
     → user_main → kernel_execve → do_execve → load_icode
     → forkrets → __trapret → sret 进入用户态

③ 复制用户进程
   sys_fork → do_fork → copy_mm → dup_mmap → copy_range
     → 子进程独立 mm/pgdir，trapframe 中 a0=0

④ 进程退出与回收
   sys_exit → do_exit：释放 mm、置 ZOMBIE、唤醒父进程、过继子进程
   sys_wait → do_wait：等子进程 ZOMBIE 后 unhash/remove_links/put_kstack/kfree
   sys_kill → 置 PF_EXITING，调度时走 do_exit
```

关键点：**所有“用户态 ↔ 内核态”的往返最终都落在同一套 trapframe + `RESTORE_ALL` + `sret` 上**，这也是本实验的骨架。

---

## 三、核心功能模块（报告要求 3）

### 0. 练习清单与代码位置

仓库中每处待填代码都带 `lab5 functionN <学号>` 注释，本实验共 4 个练习，正好对应 4 条功能主线：

| 练习 | 主题 | 主要落点 |
|---|---|---|
| function1 | 系统调用入口与分发 | `kern/trap/trap.c: exception_handler`、`kern/syscall/syscall.c: syscall/sys_*` |
| function2 | 第一个用户进程 | `kern/process/proc.c: alloc_proc / kernel_thread / copy_thread / do_execve` |
| function3 | 复制用户进程 | `kern/process/proc.c: copy_mm / dup_mmap`、`kern/mm/vmm.c: dup_mmap`、`kern/mm/pmm.c: copy_range` |
| function4 | 进程退出与等待 | `kern/process/proc.c: do_exit / do_wait / do_kill`、`kern/syscall/syscall.c` 中的 `lcr3` 等支撑 |

### 1. 系统调用（功能模块一）

- `exception_handler`（`kern/trap/trap.c:149`）：只处理 `CAUSE_USER_ECALL`（以及 S 态 ecall），把 `epc += 4` 后交给 `syscall()`；其他用户态异常置 `PF_EXITING`，由 `trap()` 统一 `do_exit(-E_KILLED)`。
- `syscall()`（`kern/syscall/syscall.c:108`）：`a0` 为调用号，`a1~a5` 为参数，返回值写回 `tf->gpr.a0`；越界或空表项返回 `-E_INVAL`，不 panic。
- `sys_*`：把“统一的系统调用号”翻译成内核语义，真正工作由 `do_*` 完成（见第 7 节）。
- 约定：**用户指针一律不可信**，`do_wait`、`do_execve` 都用 `user_mem_check` 校验。

### 2. 第一个用户进程（功能模块二）

- `alloc_proc`：初始化 PCB 全部字段（`mm=NULL`、`pgdir=boot_pgdir_pa`、`cptr/yptr/optr=NULL`）。
- `kernel_thread`：构造 trapframe，`s0=fn`、`s1=arg`、`SPP=1`、`SPIE=1`、`SIE=0`，入口 `kernel_thread_entry`。
- `copy_thread`：在**新内核栈顶**放置 trapframe，`context.ra=forkret`、`context.sp=tf`；内核线程的初始 `sp` 设为 `tf` 而不是栈顶（见第 5 节 bug ①）。
- `kernel_execve`：`do_execve()` 成功后 **`forkrets(current->tf)`**，进入 trap 返回路径（不能用 `ecall`，见 bug ④）。
- `do_execve`：校验名字 → 保存进程名 → 释放旧 mm（`lcr3(boot_pgdir_pa)` → `mm_count_dec` → `exit_mmap/put_pgdir/mm_destroy`）→ `load_icode`。
- `load_icode`：`mm_create` → `setup_pgdir`（复制内核页表）→ 解析 ELF → 按 `PT_F_LOAD` 段 `mm_map` + `pgdir_alloc_page(U|R|W|X)` + 清零 bss + 拷贝 filesz → 建栈 VMA → 构造 trapframe（`sp=USTACKTOP`、`epc=e_entry`、清 `SPP`）→ `lcr3` → `mm_count_inc`。
- `init_main`：创建 `user_main`，循环 `do_wait` 回收，最后做内存一致性检查（`nr_free_pages` 按 slob 占用校正、`kallocated`）。

### 3. 复制用户进程（功能模块三）

- `do_fork`：`alloc_proc` → `setup_kstack` → `copy_mm` → `copy_thread` → `get_pid/hash_proc/set_links`（关中断）→ `wakeup_proc`；失败路径逐级回滚。
- `copy_mm` 三种分支：内核线程（`current->mm==NULL`）、`CLONE_VM` 共享、普通复制（`mm_create + setup_pgdir + dup_mmap`），最后 `mm_count_inc`。
- `dup_mmap`：逐个复制 VMA（保持区间/权限一致），并对每个区间调用 `copy_range`。
- `copy_range`：逐页 `alloc_page + memcpy(page2kva) + page_insert`；`share` 参数为 COW 预留（当前始终复制）。

### 4. 进程退出与等待（功能模块四）

- `do_exit`：禁止 idle/init 退出；释放 mm；置 `PROC_ZOMBIE` + `exit_code`；唤醒 `WT_CHILD` 的父进程；把自己的子进程过继给 `initproc`；`schedule()` 不再返回。
- `do_wait`：校验 `code_store`；按 pid 或遍历子进程找 `ZOMBIE`；没有则睡眠（`WT_CHILD`）+ `schedule()`，醒来 `goto repeat`；找到后 `unhash_proc + remove_links + put_kstack + kfree`。
- `do_yield`：`need_resched=1`。
- `do_kill`：置 `PF_EXITING`，必要时 `wakeup_proc`；重复 kill 返回 `-E_KILLED`，无此 pid 返回 `-E_INVAL`。

### 5. 支撑代码（lab2/3/4 回填 + 本实验适配）

- `RESTORE_ALL`（`trapentry.S`）：恢复 `sstatus/sepc` → 计算 `sscratch`（返回用户态时写内核栈顶）→ 恢复 GPR → 最后恢复 `sp` → `sret`。
- `switch_to` / `schedule`：上下文切换与轮转调度（`find_next_runnable`）。
- `page_init/page_insert/page_remove/copy_range`、`dup_mmap/exit_mmap`、best-fit 内存管理。
- `print_pgdir`：遍历用户页表打印有效映射（供 `SYS_pgdir`）。

---

## 四、练习的 spec 与 prompt（报告要求 4）

按 lab0.5 的标准结构：**输入（相关文件/函数）→ 约束 → 输出（接口/行为）→ 验证**。

### 示例 1：功能模块一（系统调用）

**spec（节选）**
- 输入：`kern/trap/trap.c`、`kern/syscall/syscall.c` 现有骨架
- 约束：
  - 用户态约定 `a0=调用号`、`a1~a5=参数`，返回值写回 `a0`
  - `CAUSE_USER_ECALL` 必须 `epc += 4`
  - 非法调用号返回 `-E_INVAL`
  - 用户指针必须校验（`user_mem_check`）
- 输出：`exception_handler`、`syscall`、9 个 `sys_*` 的完整实现
- 验证：`make grade` 中 `[Test Syscall] PASS`、`exit/badarg/waitkill` 用例

**prompt（摘要）**
> 角色：熟悉 riscv64 ucore 的内核开发者。
> 背景：lab5 需要让用户态通过 `ecall` 获得内核服务。
> 任务：补全 `exception_handler/syscall/sys_*`。
> 约束：寄存器约定、`epc+=4`、错误码、用户指针校验、不得改动函数签名。
> 输出格式：完整函数体 + 每处改动说明。
> 自检：非法号是否返回 `-E_INVAL`？返回值是否写回 `a0`？

### 示例 2：功能模块三（复制进程）

**spec（节选）**
- 输入：`do_fork/copy_mm/dup_mmap/copy_range` 骨架
- 约束：`copy_mm` 区分内核线程/`CLONE_VM`/普通复制；失败要回滚；`mm_count` 要正确
- 输出：子进程拥有独立页表、trapframe 的 `a0=0`
- 验证：`forktest`（32 个子进程）、`exit/spin/badarg`、`init check memory pass`

**prompt（摘要）**
> 任务：实现 fork 的地址空间复制链，要求页内容真正复制、VMA 顺序与权限保持一致，失败路径释放已分配资源。

---

## 五、AI 生成中的 bug 与解决（报告要求 5）

| # | 现象 | 根因 | 修复 |
|---|---|---|---|
| ① | `kernel_execve` 后 `local_name` 指针变成 0，`set_proc_name` 缺页 | 内核线程把 `sp` 设在 `kstack+KSTACKSIZE`，与栈顶的 trapframe 重叠；`load_icode` 的 `memset(tf)` 清掉了正在使用的栈帧 | `copy_thread` 中内核线程的 `tf->gpr.sp` 改为 `(uintptr_t)proc->tf` |
| ② | `init check memory pass` 失败，泄漏 8 页 | `load_icode` 新建的 mm 计数为 0，`do_exit` 里 `mm_count_dec()` 变 -1，跳过 `exit_mmap` | `load_icode` 末尾 `mm_count_inc(mm)` |
| ③ | 用户态第一条指令就 exec/load page fault | QEMU 要求非叶子页表项 `U=0`；骨架 `get_pte` 创建的表项带 `U`，用户/S 访问被判不可访问 | `get_pte` 只置 `V`；新增 `clear_parent_pte_u()`，映射后清父级 `U` |
| ④ | `kernel_execve` 用 `ecall` 后直接返回、进不了用户态 | S 态 `ecall`（cause 9）未在 OpenSBI 的 `medeleg` 中委托，被当成 SBI 调用 | `kernel_execve` 改为 `do_execve` 成功后 `forkrets(current->tf)` |
| ⑤ | `testbss`/`forktest` 后内存不一致（少 2 页） | 骨架 `exit_range` 按单个 VMA 处理，text 段就把整个一级页目录释放，bss 段页表变孤儿 | 重写 `exit_mmap`：先 `unmap_range` 所有 VMA，再统一遍历用户页表回收 |
| ⑥ | `make grade` 全 0 分（`no $qemu_out`） | `grade.sh` 用 `riscv64-unknown-elf-gdb` 下断点，本机没有该 gdb，qemu `-S` 一直暂停 | `Makefile` 中 `GDB` 自动回退到 `gdb-multiarch` |

**环境适配（非实验要求，但本机必需）**
- `entry.S` 启动页表补 `VA=0x80000000` 恒等映射（新版 QEMU 不会把 `csrw satp` 后的指令放在同一翻译块）
- `Makefile` 的 `qemu/debug` 改用 `-kernel $(UCOREIMG)`（`-device loader` 下 OpenSBI 不跳转）
- 用户程序用 `-O0` 编译（GCC 13+ 会把 `1/0` 编译期折叠，`divzero` 期望输出 `-1`）

---

## 六、知识点与 OS 原理对照（报告要求 6）

| lab5 知识点 | OS 原理知识点 | 含义 / 关系 / 差异 |
|---|---|---|
| `ecall` + trapframe + `syscall` 分发 | 系统调用机制 | 原理有系统调用表、权限检查、审计；实验只做号分发与用户指针校验 |
| `sstatus.SPP/SPIE` + `sret` | 特权级切换与现场保护 | 原理涉及多级特权、嵌套中断；实验只有 U/S 两级、单核 |
| `satp` 切换（`lcr3`） | 进程地址空间隔离 | 原理用 ASID + TLB shootdown；实验 ASID 恒 0，切表全刷 TLB |
| `copy_range`/`dup_mmap` | fork 与地址空间复制 | 原理有 COW、共享内存、vfork；实验默认全量复制（COW 为 Challenge） |
| link-in-kernel 加载 | 程序加载（execve） | 原理从磁盘 ELF 按需映射、动态链接；实验把程序链接进内核镜像 |
| `PROC_ZOMBIE` + 收尸/过继 | 进程生命周期与回收 | 原理有信号、进程组、`WNOHANG`；实验无信号、wait 全阻塞 |

---

## 七、原理重要但本实验未覆盖（报告要求 7）

1. **文件系统与 VFS**（lab8）：程序从磁盘加载、文件描述符、页缓存
2. **按需分页与页面置换**（lab9）：缺页从文件/swap 取页、FIFO/Clock 置换
3. **调度算法**（lab6）：RR、Stride、优先级与时间片
4. **同步互斥**（lab7）：信号量、管程、死锁
5. **多核与并发**：ASID、TLB shootdown、IPI、自旋锁与内存序
6. **信号与进程控制**：信号投递、进程组/会话、作业控制
7. **安全机制**：SMAP/SMEP 类用户指针保护、系统调用权限审计

---

## 八、运行与评分结果

### 1. `make grade`

```
badsegment OK   divzero OK   softint OK   faultread OK   faultreadkernel OK
hello OK        testbss OK   pgdir OK     yield OK        badarg OK
exit OK         spin OK      forktest OK
Total Score: 130/130
```

### 2. 注入测试（`tools/inject.py`）

```
[Test Process Create] PASS
[Test Syscall] PASS
[Test Process Control] PASS
```

### 3. 典型运行输出（默认 `exit`）

```
kernel_execve: pid = 2, name = "exit".
I am the parent. Forking the child...
I am the child.
waitpid 3 ok.
exit pass.
all user-mode processes have quit.
init check memory pass.
```

### 4. 分支任务（gdb 调试）

分支任务的完整过程、命令、日志与源码分析见下一节（第九节）。

---

## 九、分支任务：gdb 调试系统调用与返回（完整演示记录）

### 9.1 指导书要求与本节对应

指导书 `lab5_4_gdb_ecall.html` 提出了 4 条调试要求，本节按 1:1 组织：

| 指导书要求 | 本节小节 |
|---|---|
| ① 完成整个调试流程，观察 `ecall`/`sret` 被 QEMU 如何处理，阅读 QEMU 源码解释关键流程 | 9.4 ~ 9.7 |
| ② 了解指令翻译（TCG Translation），并思考 lab2 的双重 gdb 是否也涉及 | 9.8、9.9 |
| ③ 记录调试中"抓马有趣"的细节，以及观察"软件模拟硬件"获得的知识 | 9.10 |
| ④ 记录通过大模型解决的问题（情景 / 思路 / 交互过程） | 9.11 |

一句话概括要观测的东西：**一条 `ecall` 指令在 QEMU 里既被"翻译"又被"执行"，我们要同时在"内核视角"和"QEMU 视角"把它切成四段看清楚。**

### 9.2 观测方案：为什么必须"两个 gdb"

lab1~lab4 里我们只调试内核，`make debug`（QEMU 带 `-s -S`）+ `make gdb`（`file bin/kernel` + `target remote`）就够了。lab5 不一样：这次要观测的是"运行在 Linux 上的 QEMU，运行着 ucore，ucore 上运行着用户程序"这一层层嵌套的过程。

第一个坑就是符号表。按习惯在用户库函数上打点：

```
(gdb) b user/libs/syscall.c:26
No source file named user/libs/syscall.c.
```

原因很直白：`make debug`/`make gdb` 只把 **内核** 的符号表灌进了 gdb，而 ucore 采用 **link-in-kernel** 方式——用户程序在编译期被 `ld --format=binary` 链接进内核镜像（生成 `_binary_obj___user_exit_out_start/size` 之类的符号），运行时由 `load_icode` 从这段内存映射到用户页表，**磁盘上没有 ELF 文件，gdb 自然也没有用户程序的符号**。解决办法是手工 `add-symbol-file`：

```
(gdb) add-symbol-file obj/__user_exit.out
(gdb) b user/libs/syscall.c:19
Breakpoint 1 at 0x8001c8: file user/libs/syscall.c, line 19.
```

不用给地址，因为 `tools/user.ld` 把用户程序静态链接到固定虚拟地址（`0x800020` 起），gdb 从 ELF 头就能读出来。

第二个层次是"QEMU 视角"。想看清 `ecall` 指令本身如何被模拟，就必须把 gdb **attach 到 qemu 进程**（而不是远程 stub），在 `riscv_cpu_do_interrupt`、`helper_raise_exception`、`helper_sret` 这些 QEMU 自己的函数上下断点。这就是"双重 gdb"：

- **gdb #1（内核侧）**：通过 `-s` 的 gdbserver 看 ucore 的 C/汇编，看 trapframe、`current`、`tf->cause`；
- **gdb #2（QEMU 侧）**：attach 到 qemu 进程看模拟器源码，看它怎么改 `sepc/scause/sstatus/pc`。

两个 gdb 的作用点不同，缺一不可：内核侧看不到"硬件"如何保存现场，QEMU 侧看不懂 ucore 的进程语义。

### 9.3 环境与启动（演示操作）

本机提供三条 Makefile 目标（`PROG` 可选 `exit/hello/forktest...`）：

```bash
# 终端 1：启动 QEMU，-s 开 gdbserver，-S 让 CPU 一开始就暂停
make debug

# 终端 2：内核侧 gdb —— 自动 file bin/kernel、target remote、加用户程序符号、下 3 个断点
make gdb-user                 # 等价于 make gdb-user PROG=exit
make gdb-user PROG=hello

# 终端 3：QEMU 侧 gdb —— attach 到 qemu 进程（需要 qemu 带调试符号）
make gdb-qemu                 # 内部执行 gdb -p `pgrep -f qemu-system-riscv64`
```

`make gdb-user` 展开后其实是：

```bash
gdb-multiarch \
  -ex 'file bin/kernel' \
  -ex 'set arch riscv:rv64' \
  -ex 'target remote localhost:1234' \
  -ex 'add-symbol-file obj/__user_exit.out' \
  -ex 'break user/libs/syscall.c:19' \
  -ex 'break __alltraps' \
  -ex 'break __trapret' \
  -ex 'continue'
```

而 `tools/gdb_qemu.init` 负责 QEMU 侧，核心三行是：

```gdb
set substitute-path /usr/src/qemu-hwe-1:10.2.1+ds-1ubuntu4.4/b/qemu /home/why/qemu-10.2.1
break riscv_cpu_do_interrupt      # 异常/中断进入的总入口
break helper_raise_exception      # ecall 的指令级实现
break helper_sret                 # sret 的指令级实现
```

想完全手工复现（不依赖 Makefile 的 `qemu-gdb`）可以：

```bash
gdb-multiarch -q -x tools/gdb_qemu.init \
  --args qemu-system-riscv64 -machine virt -nographic -bios default \
         -kernel bin/ucore.img -s -S
(gdb) run
```

这样 QEMU 由 gdb 直接 fork 出来，既不占 gdbserver 端口也不涉及 `ptrace_scope` 权限问题。

### 9.4 第一幕：U 态走到 `ecall` 之前

终端 2 先 `continue`，第一次系统调用停下（`exit` 程序启动后第一件事就是 `printf`，所以先撞上的是 `putc`）：

```
Breakpoint 1, syscall (num=30) at user/libs/syscall.c:19
19	    asm volatile (
(gdb) x/6i $pc
```

`syscall()` 是个 C 函数，内联汇编那一行编译出来是一串指令，所以要连续 `si` 六次才真正走到 `ecall`：

```
(gdb) si   (×6)
=== [U态] 即将执行 ecall ===
=> 0x8001e0 <syscall+132>:	ecall
   0x8001e4 <syscall+136>:	sd	a0,-76(s0)
```

两个关键事实在这里确认：

- `$pc = 0x00000000008001e0`，是 `user.ld` 规定的用户虚拟地址（`0x8xxxxx` 段），说明**此刻 CPU 处于 U 态**，用的是该进程自己的 `satp`；
- `num = 30 = SYS_putc`（`libs/unistd.h` 里 1=exit、2=fork、3=wait、4=exec、10=yield、12=kill、18=getpid、30=putc、31=pgdir），它此刻躺在 `a0` 里——这就是 ucore 的系统调用号约定。

### 9.5 第二幕：`ecall` 陷入 S 态，QEMU 侧发生了什么

此时终端 3（QEMU 侧）还在 `Continuing`，先 `Ctrl+C` 打断，把断点布好（`gdb_qemu.init` 已经布好），再让 QEMU 恢复运行；然后在终端 2 单步一条 `si` 执行掉 `ecall`。

QEMU 侧连续命中三个断点，**实际命中顺序**是：

```
① helper_raise_exception (target/riscv/op_helper.c:60)   ← TCG 代码运行到这里
② riscv_cpu_do_interrupt (target/riscv/cpu_helper.c:2153) ← 主循环发现需要处理异常
③ helper_sret            (target/riscv/op_helper.c:286)   ← 返回用户态那一步（后面才到）
```

在 ② 处看调用链：

```
(gdb) bt 3
#0  riscv_cpu_do_interrupt (cs=...) at target/riscv/cpu_helper.c:2153
#1  cpu_handle_exception (cpu=...) at accel/tcg/cpu-exec.c
#2  cpu_exec_loop / cpu_exec_setjmp (cpu=...) at accel/tcg/cpu-exec.c
(gdb) p cs->exception_index
$1 = 8
(gdb) list
```

`cs->exception_index = 8` 就是 `RISCV_EXCP_U_ECALL`。对应源码的关键几步（`riscv_cpu_do_interrupt`）：

1. **ecall 归一化**：`ecall` 译码时一律先报 `RISCV_EXCP_U_ECALL`，进异常后按 `env->priv` 改写成 `M/S/VS/U_ECALL`——本例 `priv == PRV_U`，仍为 8；
2. **委托判定**：`mode = (env->priv <= PRV_S && ((env->medeleg >> cause) & 1)) ? PRV_S : PRV_M;`，OpenSBI 早已把 `medeleg` 的 bit8 打开，所以 `mode == PRV_S`，异常交给 S 态（ucore）处理，而不是落到 M 态固件；
3. **保存现场**（S 态分支）：
   ```c
   s = set_field(s, MSTATUS_SPIE, get_field(s, MSTATUS_SIE));
   s = set_field(s, MSTATUS_SPP,  env->priv);   /* SPP = U */
   s = set_field(s, MSTATUS_SIE, 0);            /* 进陷阱关中断 */
   env->scause = cause;      /* = 8 */
   env->sepc   = env->pc;    /* = 0x8001e0，ecall 自己的地址 */
   env->pc     = env->stvec; /* 跳到 ucore 的 __alltraps */
   riscv_cpu_set_mode(env, PRV_S, virt);
   ```
4. **`riscv_cpu_set_mode(PRV_S)` 之后，MMU 才按 `satp`（内核页表）翻译**，于是下一条取指落在内核的 `0xffffffffc0200ec0`。

这一段的收获非常直观：**`ecall` 本身什么都没做，它只是"报一个异常"；真正保存现场、切换特权级、跳 `stvec` 的，是 QEMU 里的 `riscv_cpu_do_interrupt`。** 硬件的行为在模拟器里就是几十行 C 代码。

### 9.6 第三幕：内核侧——`__alltraps` 建 trapframe、`syscall` 分发

回到终端 2 `continue`：

```
Breakpoint 2, __alltraps () at kern/trap/trapentry.S:121
121	    SAVE_ALL
(gdb) info registers pc
pc   0xffffffffc0200ec0   <__alltraps>
(gdb) p/x current->tf->cause
$2 = 0x8
(gdb) p/x current->tf->gpr.a0
$3 = 0x1e            # 30 = SYS_putc
(gdb) p/x current->tf->epc
```

`SAVE_ALL` 做的事和 QEMU 刚刚做的事正好对应：把 `sstatus/sepc` 和 31 个通用寄存器依次压到内核栈顶，形成一个 `struct trapframe`，并用 `sscratch` 换回内核栈指针（`RESTORE_ALL` 时再换回去）。**这就是 "trapframe 是 U↔S 往返的唯一载体" 的物理证据**：QEMU 只往 CSR 里存了 `sepc/scause/sstatus`，通用寄存器还得靠软件存。

继续 `continue`：

```
Breakpoint 3, syscall () at kern/syscall/syscall.c:114
114	        arg[0] = tf->gpr.a1;
(gdb) p current->pid
$4 = 2
(gdb) p/x current->tf->gpr.a0
$5 = 0x1e
```

`current->pid == 2` 说明这就是 `user_main` 派生出来的用户进程。从 `__alltraps` 到 `syscall()` 中间还夹着两次跳转：

- `trap()` 根据 `scause` 走向量分支，`exception_handler()` 里只有 `CAUSE_USER_ECALL` 会调用 `syscall()`：
  ```c
  case CAUSE_USER_ECALL:
      /* 关键：返回地址必须跳过 ecall 本身，否则 sret 回去又会再 ecall 一次 */
      tf->epc += 4;
      syscall();
      break;
  ```
- `syscall()` 取出 `a0` 作调用号查表、`a1~a5` 作参数，最后把返回值写回 `tf->gpr.a0`：
  ```c
  int num = tf->gpr.a0;
  if (num >= 0 && num < ARRAY_SIZE(syscalls) && syscalls[num])
      tf->gpr.a0 = syscalls[num](arg);   /* 结果对用户可见 */
  else tf->gpr.a0 = -E_INVAL;
  ```

所以"系统调用的返回值"在实现上根本不是 `return`，而是**改写 trapframe 里的 `a0`**——这是本实验最值得记住的实现细节之一。

### 9.7 第四幕：`__trapret` 与 `sret` 回到 U 态

```
Breakpoint 4, __trapret () at kern/trap/trapentry.S:131
131	    RESTORE_ALL
(gdb) x/2i $pc
=> 0xffffffffc0200f30 <__trapret>:	ld	s1,256(sp)     # 取出 sstatus
   0xffffffffc0200f32 <__trapret+2>:	csrw	sstatus,s1
(gdb) p/x current->tf->status
$6 = 0x...            # SPP 位为 0
```

`RESTORE_ALL` 的顺序是有讲究的，也是我们实现时的关键点：

1. 先 `csrw sstatus` / `csrw sepc`——`sret` 只认这两个 CSR；
2. 再按顺序恢复通用寄存器；
3. **最后**恢复 `sp`，并把"下一次从 U 态陷入时应使用的内核栈顶"写进 `sscratch`；
4. 执行 `sret`。

`tf->status` 里 `SPP = 0` 意味着"回到 U 态"。接着在终端 3 看 QEMU 侧 `helper_sret`：

```
(gdb) p/x env->priv          # 此刻是 S
(gdb) p/x env->mstatus       # SPP=0, SPIE=1
(gdb) next / finish
```

`helper_sret`（`op_helper.c:286`）的逻辑和 9.5 完全对称：

```c
target_ulong retpc = env->sepc & get_xepc_mask(env);  /* 返回地址 = sepc */
prev_priv = get_field(mstatus, MSTATUS_SPP);          /* = U */
mstatus = set_field(mstatus, MSTATUS_SIE,  get_field(mstatus, MSTATUS_SPIE));
mstatus = set_field(mstatus, MSTATUS_SPIE, 1);
mstatus = set_field(mstatus, MSTATUS_SPP,  PRV_U);
...
riscv_cpu_set_mode(env, prev_priv, prev_virt);        /* 特权级降回 U */
return retpc;                                          /* → gen_helper_sret(cpu_pc, env) */
```

注意 `retpc` 是 `sepc`，而 `exception_handler` 已经把它 `+= 4` 过了，所以回到用户态后 `$pc = 0x8001e4`，正好是 `ecall` 的下一条 `sd a0,-76(s0)`——**如果漏掉 `epc += 4`，用户程序会死循环地 repeated ecall**，这是本实验最经典的 bug 之一。

`helper_sret` 返回后 `cpu_pc` 被写成新值、特权级降回 U 态，`satp` 也随之切回该用户进程的页表。至此一次完整的 **U → S → U** 闭环观测完毕，四段证据如下：

| 阶段 | 观测点 | 证据 |
|---|---|---|
| U 态发起 | `user/libs/syscall.c:19` → `ecall @ 0x8001e0` | `$pc` 在 `0x8xxxxx` 用户段，`a0 = 30` |
| QEMU 抛异常 | `helper_raise_exception` → `riscv_cpu_do_interrupt` | `cs->exception_index = 8`，`medeleg` 委托到 S |
| 内核处理 | `__alltraps @ 0xffffffffc0200ec0` → `syscall()` | `current->pid=2`，`tf->cause=0x8`，`tf->epc += 4` |
| 返回 U 态 | `__trapret @ 0xffffffffc0200f30` → `helper_sret` | `sstatus.SPP=0`，`pc ← sepc`，特权级回 U |

### 9.8 TCG 指令翻译：`ecall` / `sret` 是怎么被"编译"出来的

QEMU 不是解释执行 RISC-V 指令，而是 **TCG（Tiny Code Generator）**：把一段 guest 指令翻译成宿主机的中间表示，再编译成本机代码，装进 **TB（Translation Block）** 缓存。所以一条 `ecall` 的生命周期分成"翻译期"和"运行期"两段，这正好解释了我们为什么能在这两个地方下断点。

**翻译期（每个 TB 只做一次）**

`insn32.decode` 中：

```
ecall   000000000000     00000 000 00000 1110011
sret    0001000    00010 00000 000 00000 1110011
```

对应 `trans_privileged.c.inc`：

```c
static bool trans_ecall(DisasContext *ctx, arg_ecall *a)
{
    /* always generates U-level ECALL, fixed in do_interrupt handler */
    generate_exception(ctx, RISCV_EXCP_U_ECALL);
    return true;
}
```

`generate_exception` 只是往 TB 里塞一条"调用 helper 抛异常"的代码，并把 `is_jmp` 置为 `DISAS_NORETURN`：

```c
static void generate_exception(DisasContext *ctx, RISCVException excp)
{
    gen_update_pc(ctx, 0);
    gen_helper_raise_exception(tcg_env, tcg_constant_i32(excp));
    ctx->base.is_jmp = DISAS_NORETURN;   /* TB 到此终止，不能再往后连 */
}
```

`sret` 的翻译同理，但多了一个重点——**no chaining**：

```c
static bool trans_sret(DisasContext *ctx, arg_sret *a)
{
    decode_save_opc(ctx, 0);
    translator_io_start(&ctx->base);
    gen_update_pc(ctx, 0);
    gen_helper_sret(cpu_pc, tcg_env);    /* 新 pc 由 helper 返回 */
    exit_tb(ctx);                        /* 强制退出 TB */
    ctx->base.is_jmp = DISAS_NORETURN;
    return true;
}
```

**运行期**

`ecall` 对应的 TB 执行到那条 helper 调用时进入 `helper_raise_exception`：

```c
void helper_raise_exception(CPURISCVState *env, uint32_t exception)
{ riscv_raise_exception(env, exception, 0); }

G_NORETURN void riscv_raise_exception(CPURISCVState *env, RISCVException exception, uintptr_t pc)
{
    cs->exception_index = exception;     /* 记下 8 */
    cpu_loop_exit_restore(cs, pc);       /* 用 longjmp 跳出 TCG 代码，回主循环 */
}
```

回到 `cpu_exec` 主循环后，`cpu_handle_exception()` 发现 `exception_index != 0`，于是调用 `riscv_cpu_do_interrupt()` 完成 9.5 里的现场保存。`sret` 则是 `helper_sret` 把新 `pc` 写进 `cpu_pc` 并降特权级，然后 `exit_tb` 让 CPU 从主循环重新取指。

由此得到三条很实用的结论：

1. **为什么断点能下在 `helper_raise_exception` / `helper_sret` 上**——它们是普通 C 函数，在 TB 运行时被调用；
2. **为什么 `trans_ecall` 上断点只命中一次**——它属于翻译期，同一个 TB 缓存命中后不再重新翻译；
3. **为什么 `sret` 必须 `exit_tb` 且禁止 TB 链接**——它同时改变 `pc` 和特权级（因而改变地址翻译口径），后续指令必须重新经过翻译与权限检查，不能把用户态指令直接串进同一块 TB 里。

### 9.9 与 lab2「双重 gdb 调试页表查询」的对照

两次调试用的是**同一套方法**：找出"一定会发生"的必经点（lab2 是某个必然缺页的虚拟地址，lab5 是 `ecall`），在内核侧停住 → 在 QEMU 侧把断点布在模拟该行为的函数上 → 单步驱动 → 读源码。

差异在于观测对象的层次：

| 维度 | lab2：地址翻译 | lab5：系统调用 |
|---|---|---|
| 观测的硬件行为 | MMU 软件 walk（`riscv_cpu_tlb_fill` / `get_physical_address`） | trap 语义（`riscv_cpu_do_interrupt`） |
| 触发频率 | 每次 TLB miss 都可能触发，属于"高频" | 每条 `ecall`/`sret` 一次，属于"指令级、一次性的" |
| TCG 关注点 | 访存指令翻译出 `qemu_ld/st`，运行期走 TLB fill helper | `ecall/sret` 在翻译期就生成 `helper` 调用并终止 TB |
| 共同点 | 都是"翻译期生成代码 + 运行期 C 函数完成复杂语义"，都要 QEMU 调试符号 + `substitute-path` | 同左 |

所以 lab2 的那套双重 gdb 环境（dbgsym / 自编 QEMU / `substitute-path`）可以原样复用，只是断点从 MMU 换成了 CSR 与 trap。

### 9.10 调试中踩到的坑与"抓马"细节

1. **用户程序断点打不上**：`No source file named user/libs/syscall.c.` —— 根因是 link-in-kernel，`make gdb` 只加载内核符号；`add-symbol-file obj/__user_exit.out` 后立刻可用。
2. **断点落在 C 行而不是 `ecall` 上**：`user/libs/syscall.c:19` 是内联汇编的第一行，要 `si` 六次才到真正的 `ecall`，一开始误以为是"断点没生效"。
3. **两个 gdb 互相"卡住"**：一方停在断点，另一方的 `continue` 就一直没反应——这是正常的，QEMU 整个进程被暂停了，`-S`/命中断点都会这样。
4. **attach 后无法下断点**：`make gdb-qemu` 后 gdb 显示 `Continuing`，必须先 `Ctrl+C` 才能加断点，否则命令在排队。
5. **attach 只看到裸地址**：本机 `/usr/bin/qemu-system-riscv64` 是 stripped 的，`bt` 只有 `??`。两条路：装 `qemu-system-riscv64-dbgsym`，或自编 `./configure --target-list=riscv64-softmmu --enable-debug`。
6. **`source not found`**：`tools/gdb_qemu.init` 里的 `substitute-path` 必须与二进制版本严格对应（本机 10.2.1 → `/home/why/qemu-10.2.1`），版本不一致会出现"源码行错位"这种更隐蔽的问题。
7. **`ptrace_scope` 拒绝 attach**：可 `sudo`，或改用 `make qemu-gdb` 让 gdb 直接 `run` 出 QEMU，从根上绕开 ptrace。
8. **`__trapret` 第一次命中未必是"返回用户态"**：内核线程（如 `forkrets` 路径）也会经过 `__trapret`，靠 `p/x current->tf->status` 的 `SPP` 位区分是不是要回 U 态，否则会误判。
9. **"软件模拟硬件"的直观感受**：`ecall` 在真机上是一条硬件微码级别的操作，而在 QEMU 里它就是"生成一段 helper 调用 + 运行期改几个 CSR 字段 + 跳 `stvec`"。`sstatus` 的 `SPP/SPIE/SIE` 三个位的翻转，在源码里就是三行 `set_field`——这比读手册直观得多。
10. **附加观测手段**：没有 QEMU 符号时，可用
    ```bash
    qemu-system-riscv64 -machine virt -nographic -bios default \
        -kernel bin/ucore.img -d int -D /tmp/int.log
    ```
    日志里能看到 `desc=user_ecall`、`cause:0x8`、`epc:0x8001e0`，同样能印证"陷入 → 处理 → 返回"的硬件行为。

### 9.11 借助大模型解决的问题（情景 / 思路 / 交互）

| # | 情景 | 我的思路与提问 | 结论 |
|---|---|---|---|
| 1 | `b user/libs/syscall.c` 提示找不到源文件 | 问"ucore 是怎么把用户程序加载进来的？为什么 `make debug` 只加载内核符号？" | 得知 link-in-kernel 机制与 `add-symbol-file obj/__user_exit.out`，并确认 `user.ld` 固定链接地址所以不必手动给 address |
| 2 | QEMU 侧 attach 只有地址、`bt` 无符号 | 问"如何给 `qemu-system-riscv64` 装调试符号，`substitute-path` 怎么配？" | 得到 dbgsym / 自编 `--enable-debug` 两种方案，以及 `substitute-path` 必须版本一致 |
| 3 | `ecall` 之后程序跑飞、进不了用户态 | 问"RISC-V 在 S 态执行 `ecall` 会怎样？为什么它变成了 SBI 调用？" | 定位到 OpenSBI 的 `medeleg` 未委托 cause 9（S-mode ecall），改用 `forkrets(current->tf)` 走 trap 返回路径 |
| 4 | 想确认 `sret` 之后 `pc` 从哪来 | 问"QEMU 的 `helper_sret` 返回值是什么，`gen_helper_sret(cpu_pc, ...)` 怎么更新 PC？" | `retpc = sepc`，因此 `epc += 4` 必须生效；也解释了 `exit_tb` 与 no-chaining 的原因 |
| 5 | 断点地址 `0xffffffffc0200ec0` 看起来"很怪" | 与 lab2 的内核地址对照 | 内核链接在 `0xffffffffc0200000`，该地址就是内核虚拟地址，不是异常 |

整体感受：大模型在这里的价值不是"代写代码"，而是**把"手册里查不到、源码里散落各处"的知识快速定位到具体函数和行**，再自己用 gdb 去验证——验证过的结论才写进报告。

### 9.12 复现速查

```bash
# 终端 1
cd /home/why/Desktop/操作系统环境/lab5 && make && make debug

# 终端 2（内核侧）
make gdb-user            # 默认调试 obj/__user_exit.out
# 或 make gdb-user PROG=hello

# 终端 3（QEMU 侧，可选）
make gdb-qemu
```

常用观察命令（内核侧）：

```gdb
x/2i $pc
p current->pid
p/x current->tf->cause      # 0x8 = CAUSE_USER_ECALL
p/x current->tf->gpr.a0     # 系统调用号
p/x current->tf->epc        # 已被 exception_handler 加 4
p/x current->tf->status     # SPP 位判断回到 U 还是 S
```

QEMU 侧：

```gdb
b riscv_cpu_do_interrupt
b helper_raise_exception
b helper_sret
p cs->exception_index       # 8
bt 3                        # ← cpu_handle_exception ← cpu_exec_loop
```

完整原始日志见 `lab5_gdb_ecall.txt`，分步演示脚本见 `演示操作.md`。

---

## 十、扩展练习 Challenge

### 1. COW（设计，未落到代码）

- 标记位：`PTE_COW = 0x100`（借用 RSW bit8，`PTE_SOFT=0x300`），只设叶子
- fork：`copy_range(share=true)` 不复制页，`page_ref_inc` + 清 `W` + 置 COW
- 写缺页：`ref==1` 直接恢复可写；`ref>1` 分配新页 + `memcpy` + `page_insert` + 旧页 `ref--`，最后 `sfence.vma`
- 状态机：`独占可写 ⇄ 共享只读 → 复制中 → 独占可写`
- dirtycow 模拟：漏 `sfence.vma` / 漏 `memcpy` / 漏 `page_ref_inc` 三种都会造成“父子互相可见”

### 2. 用户程序何时被预先加载

- 编译期由 `ld --format=binary` 把 `obj/__user_*.out` **链接进内核镜像**，生成 `_binary_obj___user_xxx_out_start/size`
- 因此程序**随内核启动就在内存中**，`exec` 只是把这段内存 `load_icode` 到用户页表
- 与常见 OS 的差别：Linux 从磁盘读 ELF、按需分页、动态链接；ucore 无文件系统，只能 link-in-kernel
- 原因：聚焦系统调用与进程管理，简化启动链、便于测试复现；代价是内核镜像变大

---

