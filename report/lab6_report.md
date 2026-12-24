# 操作系统实验六：进程调度

## 实验基本信息

| 项目 | 内容 |
|---|---|
| 实验名称 | Lab6：进程调度 |
| 小组成员 | 李星泽、魏华阳、张煜坤（沿用此前小组报告名单） |
| 报告整理日期 | 2026-12-24 |
| 仓库代码基线 | `why5521/2026-os-`，`lab6` 分支，提交 `0217788669a527569176fd269d36abbadac3cbd8` |
| 本次验证版本 | 以上基线的本地修复副本，修复范围见第七节及附件补丁 |
| 报告状态 | 本地审阅稿，尚未上传 |

**结果说明：**仓库保存的评分日志记录为 60/60；本次在独立副本完成环境适配和前序内存代码修复后，也实测得到 60/60，并分别运行了 RR、Stride。本文将两类证据分开说明，不把修复副本的结果直接归属于未经修改的仓库版本。Stride 实测表现出执行量随优先级增加的趋势，但没有严格达到 1∶2∶3∶4∶5，相关局限在第六、八节分析。

## 一、实验目的

1. 理解操作系统中调度机制与调度策略的分离，掌握调度类、运行队列与进程控制块之间的关系。
2. 更新进程调度字段和时钟中断处理，使时间片能够持续消耗并触发重新调度。
3. 实现 Round Robin（RR）调度，理解队列顺序、时间片大小及重新调度标志的作用。
4. 实现 Stride Scheduling，理解优先级、累计 stride、步长和 CPU 份额之间的关系。
5. 结合代码接口测试和用户程序运行，分析调度行为与测试结果，认识短期观测和自动评分的边界。

## 二、实验环境

| 项目 | 本次实测环境 |
|---|---|
| 宿主环境 | Windows 下的 WSL Ubuntu |
| 内核与体系结构 | ucore，RISC-V 64 位，Sv39 分页 |
| 模拟器 | QEMU 10.2.1，`qemu-system-riscv64`，virt 单核环境 |
| 启动固件 | QEMU 默认 OpenSBI |
| 交叉编译器 | `riscv64-unknown-elf-gcc` 14.2.0 |
| 调试器 | `gdb-multiarch` 17.1 |
| 构建与评分 | GNU Make、`tools/inject.py`、`tools/grade.sh` |
| 本地工作目录 | `/home/nie/lab6-defense-20261224/code` |

仓库 `report/prompt.md` 记录的原开发工具为 VSCode 与 Claude Code（deepseek）。该记录描述的是已有开发过程，本节版本号描述的是本次复测环境，两者不作混同。

## 三、实验整体逻辑

本实验建立在物理内存、虚拟内存和进程管理基础上，围绕“初始化调度状态 → 接入时钟节拍 → 通过统一框架调度 → 实现并切换算法 → 观察运行结果”展开。

### 1. 项目组成

| 文件 | 主要职责 |
|---|---|
| `kern/process/proc.h`、`proc.c` | 定义进程调度字段，在 `alloc_proc()` 初始化，提供进程运行和优先级设置 |
| `kern/trap/trap.c` | 处理时钟中断，向调度类传递节拍，在适当的异常返回路径检查调度请求 |
| `kern/schedule/sched.h` | 定义 `struct sched_class`、`struct run_queue` 和最大时间片 |
| `kern/schedule/sched.c` | 完成调度初始化、唤醒、选择和队列操作的通用流程 |
| `kern/schedule/default_sched.c` | RR 调度类 |
| `kern/schedule/default_sched_stride.c` | Stride 调度类 |
| `libs/skew_heap.h` | 斜堆的初始化、合并、插入和删除 |
| `user/priority.c` | 创建不同优先级的计算进程，统计执行量 |
| `tools/test_lab6.c`、`inject.py`、`grade.sh` | 注入调度接口检查并运行评分 |

### 2. 初始化顺序

`kern_init()` 在完成基本内存管理后，依次调用 `sched_init()`、`proc_init()`、`clock_init()`，之后开启中断并进入 `cpu_idle()`。先初始化调度器，再创建进程，可使后续唤醒和入队操作使用有效的运行队列。

`sched_init()` 选择调度类，将全局运行队列指针指向 `__rq`，调用调度类的 `init()`，并输出当前调度器名称。仓库基线默认选择：

```c
sched_class = &stride_sched_class;
```

切换到 RR 时选择 `&default_sched_class` 并重新构建。该方式是构建前的策略切换，不是运行中的热切换。

### 3. 完整调度流程

```mermaid
flowchart TD
    A[时钟中断] --> B[interrupt_handler 重设时钟并更新 ticks]
    B --> C[sched_class_proc_tick current]
    C --> D{是否为空闲进程}
    D -- 是 --> E[设置 need_resched]
    D -- 否 --> F[当前调度类 proc_tick 消耗时间片]
    F --> G{时间片耗尽}
    G -- 是 --> E
    G -- 否 --> H[继续执行]
    E --> I[允许调度的位置检查标志]
    I --> J[schedule 清除标志]
    J --> K{当前进程仍可运行}
    K -- 是 --> L[通过调度类入队 排除 idle]
    K -- 否 --> M[pick_next]
    L --> M
    M --> N{有可运行进程}
    N -- 是 --> O[dequeue 选中的进程]
    N -- 否 --> P[选择 idleproc]
    O --> Q{next 与 current 不同}
    P --> Q
    Q -- 是 --> R[proc_run 切换进程]
    Q -- 否 --> S[继续当前进程]
```

当前 `trap()` 只在此次陷入来自用户态时，于处理结束后检查 `need_resched`；idle 还会在循环中主动检查该标志。因此，“时钟中断发生”“设置调度请求”“真正切换进程”是不同阶段，不能认为每次时钟中断都会立即切换。

## 四、功能模块一：调度框架准备与理解

### 1. 更新 `alloc_proc()`

在保留前序实验初始化的基础上，代码新增或初始化以下字段：

| 字段 | 初始状态 | 作用 |
|---|---|---|
| `rq` | `NULL` | 记录进程所属运行队列 |
| `run_link` | `list_init()` | RR 使用的链表节点 |
| `time_slice` | 0 | 剩余时间片，入队时补为有效值 |
| `lab6_run_pool` | `skew_heap_init()` | Stride 使用的斜堆节点 |
| `lab6_stride` | 0 | 累计调度值 |
| `lab6_priority` | 0 | 权重初值，Stride 入队或设置优先级时归一化 |

这些初始化不应直接把进程加入运行队列。新进程仍需完成创建，再由唤醒路径转为就绪并入队。若节点未初始化，队列检查、删除或堆合并可能访问无效指针；若时间片或累计值未初始化，调度顺序也会失去确定性。

### 2. 更新时钟中断

`interrupt_handler()` 的 `IRQ_S_TIMER` 分支主要执行：

```c
clock_set_next_event();
if (++ticks % TICK_NUM == 0) {
    print_ticks();
}
if (current != NULL) {
    sched_class_proc_tick(current);
}
```

第一步保证后续时钟事件继续发生；第二步维护系统节拍；第三步调用统一接口，由当前策略决定时间片如何消耗。这样中断处理不需要写死 RR 或 Stride，替换调度类也不必修改时钟分支。

### 3. `sched_class` 的接口

| 成员 | 职责与典型调用时机 |
|---|---|
| `name` | 标识当前调度器，初始化时打印 |
| `init` | 在调度器启动时初始化运行队列 |
| `enqueue` | 进程唤醒或当前进程重新参与竞争时入队 |
| `dequeue` | 将选中进程移出就绪队列 |
| `pick_next` | 选择下一可运行进程，空队列返回 `NULL` |
| `proc_tick` | 处理当前进程的时钟节拍，维护时间片与重调度标志 |

函数指针将策略封装为可替换的模块。通用框架只依赖这些接口，不依赖链表或斜堆的内部组织；新增算法可以保留主要调度流程。

### 4. 运行队列与 Lab5 的比较

核对本仓库 Lab5 的 `code/kern/schedule/sched.c`，其 `schedule()` 通过 `find_next_runnable()` 在全局 `proc_list` 上环形查找，`wakeup_proc()` 主要改变进程状态。Lab6 使用专门的运行队列，并在唤醒时调用调度类入队。

因此，这里的具体变化是从“遍历全局进程链表”转为“维护就绪队列并调用调度类”，不应把仓库 Lab5 描述成已经具有与 Lab6 相同的 `run_queue` 框架。

Lab6 的 `run_queue` 包含 `run_list`、`proc_num`、`max_time_slice` 和 `lab6_run_pool`。链表支持 RR 的队首、队尾操作；斜堆支持 Stride 的最小值选择。二者为不同策略提供存储支持，并不意味着每个进程都同时加入两种队列。

### 5. 框架核心函数

`wakeup_proc()` 将非僵尸、非就绪进程改为 `PROC_RUNNABLE`，清除等待状态，并在进程不是 `current` 时入队。若只改变状态而不入队，新框架可能无法选中它。

`schedule()` 先保存并关闭本地中断，清除 `current->need_resched`；如果当前进程仍可运行，则通过包装接口入队，idle 被排除。随后选择并移除下一进程；若队列为空则回退到 idle。最后增加被选中进程的 `runs`，仅在 `next != current` 时调用 `proc_run()`，并恢复原中断状态。

`runs` 记录被选中的次数，不是精确 CPU 执行时长。`pick_next()` 完成选择，`proc_run()` 才完成实际切换，二者职责不同。

### 6. 模块一的规格说明与提示词记录

仓库原始记录仅写“自行完成并验收，包括 `alloc_proc()` 和 `interrupt_handler()`”，没有保存该模块的完整 AI 提示词。因此不能补造历史交互。

根据当前代码和任务要求，整理其规格如下；以下是**事后整理的规格，不是原始提示词**：

- 前置条件：前序实验字段已正确初始化，进程与队列结构定义可用。
- 初始化保证：新进程不在运行队列中；队列指针为空；链表与斜堆节点有效；时间片、累计值及权重有确定初值。
- 时钟保证：保持周期事件和 ticks 更新，current 有效时调用统一节拍接口。
- 不变量：不破坏前序初始化，不在中断分支写死某一算法，不提前入队，不对空 current 调用策略接口。

后续若重新编写提示词，应把这些约束、目标文件与函数、允许使用的接口、空指针和初值边界、验证命令一并提供给 AI。

### 7.理解题
- *调度类结构体 struct sched_class:* 

name：调度类名称，sched_init() 打印 sched class: ... 便于确认当前算法。
init(rq)：初始化具体算法的运行队列（如 RR_init 清空链表、proc_num=0），在 sched_init() 中调用。
enqueue(rq, proc)：把可运行进程放入运行队列；wakeup_proc() 唤醒进程时、schedule() 把当前仍可运行的进程重新入队时调用。
dequeue(rq, proc)：把进程从运行队列取出；schedule() 通过 pick_next 选中下一进程后调用。
pick_next(rq)：按算法选择下一进程；schedule() 中调用，返回 NULL 时退回 idleproc。
proc_tick(rq, proc)：每次时钟中断调用，消耗时间片并设置 need_resched；由 sched_class_proc_tick() 转发调用。
用函数指针而不是固定函数，是把调度框架（何时调度、如何切换上下文）与调度策略（选谁、时间片怎么算）解耦，新增算法只需实现同一接口集合，框架代码不用改。
- *运行队列 struct run_queue:* 

lab5 没有独立的调度类/运行队列框架，schedule() 直接扫描 proc_list 找就绪进程（FIFO 式），无 run_queue。
lab6 增加 struct run_queue：run_list（链表头，服务 RR/FIFO 类算法）、proc_num（可运行进程数）、max_time_slice（最大时间片）、lab6_run_pool（斜堆根指针，服务 Stride 等按 stride 取最小值的算法）。
同时支持两种结构，是因为不同调度算法需要不同的组织方式：RR 按入队顺序轮转适合双向链表，Stride 需要反复取最小 stride 的进程适合斜堆（优先队列）。框架只提供统一 run_queue 容器，由各调度类自己选择使用哪部分字段。
- *框架函数变化:*

sched_init()：初始化 timer_list，绑定 sched_class（lab6 中改为 stride_sched_class），初始化 __rq、max_time_slice 并调用 sched_class->init(rq)；本身不涉及具体算法。
wakeup_proc()：把进程状态置为 PROC_RUNNABLE 后，若它不是当前进程则调用 sched_class_enqueue(proc) 入队；入队规则完全交给调度类。
schedule()：不再直接扫描 proc_list，而是先通过 sched_class_enqueue(current)（当前进程仍 RUNNABLE 时）入队，再 sched_class_pick_next() 选下一进程、sched_class_dequeue(next) 出队，必要时 proc_run(next) 切换；所有策略操作经 sched_class 函数指针转发，实现解耦。
- *调度类初始化流程:*

内核启动：kern_init() 中依次 pmm_init() → idt_init() → vmm_init() → sched_init() → proc_init() → clock_init()。
sched_init()：list_init(&timer_list) → sched_class = &default_sched_class（Stride 实验中改为 &stride_sched_class）→ rq = &__rq; rq->max_time_slice = MAX_TIME_SLICE → sched_class->init(rq) → 打印调度类名。
default_sched_class 是定义在 default_sched.c 中的 struct sched_class 实例，内部把 .init/.enqueue/.dequeue/.pick_next/.proc_tick 指向 RR 的具体函数；sched_init() 通过全局指针 sched_class 持有它，之后所有框架调用都经由该指针间接调用，从而建立关联。
- *进程调度流程:*

```text
时钟中断 (IRQ_S_TIMER)
     │
     ▼
trap() → trap_dispatch() → interrupt_handler()
     │                         ├─ clock_set_next_event()
     │                         ├─ ++ticks / print_ticks()
     │                         └─ sched_class_proc_tick(current)
     │                                └─ sched_class->proc_tick(rq, current)
     │                                      ├─ time_slice--
     │                                      └─ time_slice==0 → need_resched = 1
     │
     ▼ (trap 返回前，如果是用户态)
trap(): if (current->need_resched) schedule()
     │
     ▼
schedule(): need_resched = 0
     ├─ current RUNNABLE → sched_class_enqueue(current)
     ├─ next = sched_class_pick_next()
     ├─ next != NULL → sched_class_dequeue(next)
     ├─ next == NULL → next = idleproc
     ├─ next->runs++
     └─ next != current → proc_run(next)  (切换页表/上下文)
```
need_resched 是延迟调度标志：时钟中断或系统调用只负责标记，实际切换统一在 trap() 等安全点检查并调用 schedule()，避免在中断处理或内核临界区中直接切换上下文；内核线程不可抢占，则由 cpu_idle() 等主动检查并调用 schedule()。

- *调度算法切换机制:*

新增/切换算法需要：在对应文件（如 default_sched_stride.c）实现 init/enqueue/dequeue/pick_next/proc_tick 五个函数并定义一个新的 struct sched_class 实例（如 stride_sched_class），在 default_sched.h 中 extern 声明，然后在 sched_init() 中把 sched_class 指向新实例（如把 &default_sched_class 改为 &stride_sched_class）。
框架函数、中断处理、wakeup_proc()、schedule()、proc_run() 等均无需修改，因此框架设计便于切换调度算法；唯一要改的只是 sched_init() 中的绑定行

## 五、功能模块二与三：调度算法实现

### 1. RR 的接口实现

`RR_init()` 初始化双向循环链表，将 `proc_num` 置零，并设置最大时间片。

`RR_enqueue()` 首先断言节点未在队列中，再调用：

```c
list_add_before(&(rq->run_list), &(proc->run_link));
```

由于 `run_list` 是哨兵节点，在哨兵之前插入相当于插入队尾。若剩余时间片为 0 或超过最大值，就补为最大时间片；否则保留剩余时间片。最后记录所属队列并增加进程数。

`RR_dequeue()` 检查节点和所属队列后，使用 `list_del_init()` 删除并重新初始化节点，减少进程数。当前实现没有把出队后的 `proc->rq` 清空，因此不能将“rq 非空”单独当作进程仍在队列中的充分证据；需要结合节点状态和框架调用约定。

`RR_pick_next()` 读取链表首节点并转换为进程；若首节点就是哨兵，说明队列为空，返回 `NULL`。

`RR_proc_tick()` 先在时间片大于 0 时递减，随后检查是否为 0，耗尽则设置 `need_resched=1`。当前最大时间片是 5 个 tick，实际对应毫秒数取决于时钟配置。

### 2. RR 的特点与扩展

RR 简单、轮流服务，适合强调响应性的场景，但基本版本不区分进程权重。时间片过短会增加调度和上下文切换开销；过长则可能增加交互等待，使持续计算任务的行为更接近先来先服务。

若要求 AI 实现带优先级的 RR，需要明确采用多级优先队列还是加权轮转、同级轮转规则、不同级别的抢占与防饥饿规则，而不能只增加一个 priority 字段。若要求多核，还要明确共享队列或每 CPU 队列、锁、迁移和负载均衡；当前仅关闭本地中断的实现不能直接作为多核安全实现。

### 3. Stride 的核心规则

当前代码定义：

```c
#define BIG_STRIDE 0x7FFFFFFF
```

`lab6_stride` 保存累计调度值；每次被选中后增加的 `BIG_STRIDE / lab6_priority` 才是步长。优先级越大，步长越小。

`stride_init()` 将斜堆根指针置空，初始化计数、链表字段和时间片配置。`stride_enqueue()` 将零或过大的优先级归一化为 1，通过 `skew_heap_insert()` 加入斜堆，维护时间片、rq 与进程数。`stride_dequeue()` 删除指定节点，初始化其斜堆节点，将 rq 清空并减少进程数。

`stride_pick_next()` 的核心逻辑为：

```c
skew_heap_entry_t *le = rq->lab6_run_pool;
if (le == NULL) {
    return NULL;
}
struct proc_struct *p = le2proc(le, lab6_run_pool);
/* 对无效优先级进行保护后 */
p->lab6_stride += BIG_STRIDE / p->lab6_priority;
return p;
```

堆顶对应累计值最小的进程。通用框架紧接着将选中节点出堆，再安排运行。当前斜堆删除按节点进行，并合并其子堆；这一调用顺序不能推广成“任意修改堆节点关键字都不需要维护堆序”。

`stride_proc_tick()` 与 RR 一样消耗时间片并设置重调度标志。本实现主要通过被选择次数体现权重，而不是为高优先级进程分配更长的单次最大时间片。

### 4. 优先队列与比较器

斜堆提供最小值优先队列。查看堆顶为 O(1)，插入和删除等相关操作通常按摊还 O(log n) 分析，不保证每次操作的最坏复杂度均为 O(log n)。

比较器使用：

```c
int32_t c = p->lab6_stride - q->lab6_stride;
```

再按 c 的正负返回比较结果。这是一种环绕比较方法：在累计值真实差距受到半个无符号数值环约束、且符合当前编译实现的整数转换行为时，可以处理跨零回绕的顺序。但它不等于无条件解决全部溢出问题。当前 BIG_STRIDE 接近有符号 32 位上限，极端权重、不同进程的累计值跨度、长期反复回绕仍需专门测试。

优先级归零保护避免除零；对异常大优先级的保护也避免整数除法得到无效零步长。上述保护与溢出顺序正确性是不同问题，不能混为一谈。

### 5. CPU 份额与优先级的关系

设第 i 个进程优先级为 p_i，每次被选中后累计值增加 B/p_i。假设进程持续就绪、时间片长度相近，并暂不考虑整数取整和回绕，则经过 n_i 次选择后，其累计增长约为 n_i B/p_i。

算法总是优先选择累计值较小者，因此长期运行时，各进程累计值应在一个受步长约束的范围内接近。于是有：

```text
n_i × B / p_i ≈ n_j × B / p_j
即 n_i / n_j ≈ p_i / p_j
```

这解释了运行机会与权重成正比的目标。它依赖持续就绪、相近有效时间片和正确的累计值比较；任意短窗口、不同阻塞行为或有实现偏差时，不能据此保证实际工作量严格成比例。

### 6. 已保存的提示词与规格完整性

模块二、三的完整已保存提示词见附录 A，原样转录自仓库 `report/prompt.md`，其中原文的“RB算法”应理解为 RR 的笔误。

RR 提示词列出了五个接口、链表辅助函数和状态字段，但没有完整写明队尾入队、空队列返回、重复入队检查及剩余时间片处理。Stride 提示词列出了斜堆接口、调度字段和切换要求，但没有明确限定回绕比较的适用范围及长期比例误差标准。这些是提示词规格的不足。

以下为**事后规格总结**，用于说明实现的约束，不冒充原始交互：

| 模块 | 关键规格 |
|---|---|
| RR | init 后队列空且计数为 0；只允许有效脱队节点入队；队尾加入、队首选择；出队计数一致；有效剩余时间片保留；空队列返回 NULL；时间片耗尽请求调度 |
| Stride | 队列保存可运行进程；选择累计 stride 最小者；每次增加 B/priority；保护除零；堆节点、所属队列与计数保持一致；空队列返回 NULL；回绕比较需有明确边界及测试 |
| 验证 | 编译成功；接口测试通过；RR 运行量接近；Stride 观察权重趋势，并进一步验证稳态比例、边界与长期行为 |

## 六、实验过程与结果

### 1. 仓库历史记录

仓库 `report/make grade.txt` 记录 `Total Score: 60/60`，`report/make qemu.txt` 记录用户进程结束与内存检查通过。该日志是已有证据，不能代替在新环境上的复测。

### 2. 本地复测命令

在独立修复副本运行：

```bash
cd /home/nie/lab6-defense-20261224
bash demo.sh rr
bash demo.sh stride
bash demo.sh grade
```

`demo.sh` 根据参数选择调度类，调用 `make build-priority` 后执行 `make qemu`；grade 参数调用 `make grade`。评分目标会先清理构建产物，再复制到临时目录，注入测试、构建并运行；如需评分后继续演示，应重新构建。

### 3. RR 运行结果

`priority.c` 创建五个子进程，各自设置优先级 1～5并运行相同的计算循环。父进程通过 `waitpid()` 收集退出码中的计数。父进程自身设置为 6，不计入这五个子进程的结果比较。

本地 RR 实测节选：

```text
sched class: RR_scheduler
main: pid 3, acc 808000, time 2010
main: pid 4, acc 772000, time 2010
main: pid 5, acc 776000, time 2010
main: pid 6, acc 772000, time 2010
main: pid 7, acc 776000, time 2010
main: wait pids over
sched result: 1 1 1 1 1
all user-mode processes have quit.
init check memory pass.
```

五个进程的执行量接近。RR 的选择逻辑不读取优先级，因此即使测试设置不同优先级，也主要表现为轮流执行。

### 4. Stride 运行结果

本地 Stride 实测节选：

```text
sched class: stride_scheduler
main: pid 3, acc 320000, time 2010
main: pid 4, acc 468000, time 2020
main: pid 5, acc 648000, time 2020
main: pid 6, acc 816000, time 2020
main: pid 7, acc 928000, time 2020
main: wait pids over
sched result: 1 1 2 3 3
all user-mode processes have quit.
init check memory pass.
```

| 子进程优先级 | acc | 相对优先级 1 的执行量 |
|---|---:|---:|
| 1 | 320000 | 1.00 |
| 2 | 468000 | 1.46 |
| 3 | 648000 | 2.03 |
| 4 | 816000 | 2.55 |
| 5 | 928000 | 2.90 |

`acc` 是相同计算循环的工作量近似指标，不是直接测量的 CPU 时间；`sched result` 又经过整数运算取整，因此不能直接当成优先级列表。

本次结果随优先级单调增加，但明显没有严格达到目标比例。该差异不能仅用打印取整解释，也不能未经验证全部归因于运行环境。后续应同步测试进程起跑、延长稳态测量窗口，记录每次选择的 priority、累计 stride 与时间片，并检查回绕比较和堆状态，以进一步定位误差。本文没有把这些后续实验写成已完成结果。

### 5. 本地评分结果

```text
lab6 injection complete
priority:                (3.2s)
  -check result:                               -RR Scheduler:                             OK
  -Stride Scheduler:                         OK
OK
  -check output:                             OK
Total Score: 60/60
```

该结果对应本地修复副本。评分脚本中 RR、Stride 接口检查各占 10 分，priority 相关输出检查占 30 分，基础初始化输出检查占 10 分。接口测试和输出检查通过，不等于已经验证所有运行窗口中的加权公平性。

### 6. 关于末尾的 `initproc exit`

RR 和 Stride 的完整日志在上述通过信息后均出现：

```text
kernel panic at kern/process/proc.c:454:
    initproc exit.
```

这是测试结束后 init 线程返回触发的退出保护。应结合之前的用户进程退出和内存检查通过判断结果，不能称其为正常关机提示，也不能只要出现该 panic 就认定实验成功。指导书的示例输出也包含相应末尾信息。

## 七、调试问题、原因与处理

仓库没有保存完整 AI 生成过程，因此无法可靠重建当时每个 bug 的发生顺序。下表记录的是本次复测中实际遇到并处理的问题，不将其描述成历史开发记录。

| 现象 | 检查与原因 | 本地处理及验证 |
|---|---|---|
| `tools/grade.sh` 提示回车字符、shell 语法错误 | 脚本使用 CRLF 换行 | 将 `tools/*.sh` 转为 LF，评分继续进入构建阶段 |
| `pgdir_alloc_page`、`clear_parent_pte_u` 隐式声明错误 | 调用处缺少可见声明，当前编译器严格检查 | trap.c 引入 pmm.h；pmm.h 补充已有函数的声明 |
| kva2page 参数类型错误 | 释放接口中整数地址传给 `void *` 参数 | 明确转换为 `(void *)kva`，继续编译 |
| QEMU 仅输出固件信息 | 原命令加载镜像但本机固件没有得到正确内核入口；另有启动页表连续取指问题 | 改用 `-kernel bin/ucore.img`；在启动页表增加物理启动地址区间的恒等映射 |
| 内存检查阶段异常重复进入启动路径 | 非叶子页表项创建时带 U 位，本机分页行为暴露问题 | get_pte 创建非叶子项时仅置 V；后续内存检查、用户程序实测通过 |
| 评分没有得到有效 QEMU 输出 | 默认 `riscv64-unknown-elf-gdb` 在本机不可用，原评分启动参数也需适配 | Makefile 评分变量改用 gdb-multiarch，并适配 grade.sh 的启动命令，最终 60/60 |

其中页表相关修改用于恢复当前环境中前序内存功能的运行，不属于 RR/Stride 策略主体的重写。原代码 `page_insert()` 中仍存在父项 U 位传播及配套清理的历史设计，本文未完成全面重构，也不宣称这次运行已证明所有前序内存边界正确。

对应差异保存在 `Lab6演示副本修改.patch`；该补丁按统一换行比较源文件，不包含 CRLF→LF 的纯换行差异。本次修复尚未提交远程，复现实测结果应使用配套修复副本，不能只更新报告而假定原版代码完全等价。

## 八、边界分析与当前局限

1. **空队列与 idle：**两个算法均在无进程时返回 NULL，框架回退到 idle。idle 不加入普通运行队列。
2. **队列一致性：**RR 有脱队节点及所属队列断言；Stride 有非空与计数检查。不能据此认为所有重复入队、跨队列删除等非法调用都已经被完整覆盖。
3. **剩余时间片：**入队仅重置 0 或越界时间片，保留有效剩余值，避免每次重新入队都无条件补满。
4. **累计值与权重：**priority 的零值保护已实现；回绕比较仍有适用范围，尚未完成长期、极端跨度的系统验证。
5. **观测比例：**Stride 只验证了优先级增加时执行量总体增加，没有严格验证目标比例；仍需进一步定位偏差。
6. **并发范围：**当前依赖单核运行和本地关中断，不能宣称具有完整 SMP 安全性或负载均衡能力。
7. **测试范围：**60/60 反映现有测试通过，不覆盖所有时序、内存错误或长期公平性。扩展 FIFO、SJF、CFS 等未在本次实现和验证。

## 九、实验知识点与操作系统原理的联系

| 实验中的内容 | 对应原理 | 联系与差异 |
|---|---|---|
| sched_class 函数指针 | 机制与策略分离 | 框架统一调度步骤，算法定义进程选择规则；接口约定仍需具体实现保证 |
| 时钟节拍、time_slice | 抢占式调度 | 时钟提供时间片驱动；本实现并非任意内核执行点都可立即抢占 |
| RR 链表 | 时间片轮转与响应性 | 实现轮流服务；性能依赖时间片、切换开销与任务行为 |
| Stride 累计值 | 比例份额与加权公平 | 用累计值折算服务量；实际工作量受窗口、整数计算和实现正确性影响 |
| wakeup_proc 与运行队列 | 进程状态转换 | 唤醒不仅改状态，还需更新调度器可见的数据结构 |
| proc_run | 上下文切换 | 选择策略与执行切换分工明确；选择发生不一定产生真正切换 |
| idleproc | 空闲任务 | 无普通就绪进程时维持内核执行，不与普通任务争份额 |
| local_intr_save/restore | 临界区保护 | 可避免单核中断重入；不等价于多核互斥锁 |

本实验没有完整对应或验证的 OS 原理内容包括：多核负载均衡与进程迁移、NUMA 亲和性、实时调度与期限保证、优先级反转及继承、面向 I/O 交互性的复杂动态策略、调度开销的系统定量评估，以及生产内核调度器的完整实现。不能把这些概念的理论讨论当作本实验已完成的功能。

## 十、实验总结

本实验从进程调度字段和时钟处理入手，将就绪进程管理接入统一调度框架，分别实现链表组织的 RR 与斜堆组织的 Stride。通过比较 Lab5 的全局进程链表扫描与 Lab6 的调度类接口，可以看到可扩展框架如何将选择策略从通用流程中分离。

本地修复副本通过现有评分，RR 运行量接近，Stride 呈现优先级影响执行量的趋势。与此同时，Stride 的比例误差、环绕比较边界及多核支持仍存在验证或实现上的不足。后续工作应围绕稳态测量、累计值轨迹和队列不变量补充测试，而不是仅以总分作为算法完全正确的依据。

## 参考资料与附件

1. [Lab6 练习与功能模块要求](http://oslab.mobisys.top/lab2026/_book/lab6/lab6_2_1_exercises.html)。
2. [Lab6 实验报告要求](http://oslab.mobisys.top/lab2026/_book/lab6/lab6_5_labs_requirement.html)。
3. [Stride 执行结果示例](http://oslab.mobisys.top/lab2026/_book/lab6/lab6_3_5_3_execution_result.html)。
4. [仓库代码基线](https://github.com/why5521/2026-os-/tree/0217788669a527569176fd269d36abbadac3cbd8)。
5. `Lab6-评分实测.log`、`Lab6-RR实测.log`、`Lab6-Stride实测.log`：本次本地实测日志。
6. `Lab6演示副本修改.patch`：源代码及构建配置差异。
7. `Lab6答辩演示副本.tar.gz`：本次修复源码及演示脚本，不含构建产物。

## 附录 A：仓库已保存的提示词

以下内容转录自基线版本 `report/prompt.md`。保留原有拼写和不完整之处，不能据此推断仓库没有保存的对话。

### 原记录：lab6提示词
|IDE|AI工具|
|-|-|
|VScode|Claude Code(deepseek)|
#### 实践任务一
自行完成并验收，包括`alloc_proc()`和`interrupt_handler()`
#### 实践任务二
```text
[PROMPT]
实现功能模块二，实现Round Robin 调度算法

[RELY]
整个功能模块可以借助的接口函数、结构体、数据结构为：可以重点阅读sched.h中的struct sched_class和struct run_queue、proc.h中的struct proc_struct，并使用list_init()、list_add_before()、list_del_init()、list_next()、list_empty()、le2proc()和assert()等已有接口。run_list、proc_num、max_time_slice、run_link、rq、time_slice和need_resched等字段共同记录 RR 调度过程中的状态。

[GUARANTEE]
要求实现：
static void RR_init(struct run_queue *rq);
static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void RR_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *RR_pick_next(struct run_queue *rq);
static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);
[SPECIFICATION]
先检查第一个模块是否正确，并阅读实验手册相关RB算法的介绍，在kern/schedule/default_sched.c中标有//lab6 function2 YOUR CODE的位置生成代码
```
#### 实践任务三
```text
[PROMPT]
实现功能模块三，实现Stride Scheduling 调度算法

[RELY]
整个功能模块可以借助的接口函数、结构体、数据结构为：可以使用sched.h中的struct sched_class和struct run_queue、proc.h中的struct proc_struct，以及skew_heap_insert()、skew_heap_remove()、skew_heap_init()、le2proc()和assert()等已有接口。lab6_run_pool、lab6_stride、lab6_priority、time_slice、need_resched和BIG_STRIDE共同决定 Stride 调度器的队列组织与调度结果。

[GUARANTEE]
要求实现：
static int proc_stride_comp_f(void *a, void *b);
static void stride_init(struct run_queue *rq);
static void stride_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void stride_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *stride_pick_next(struct run_queue *rq);
static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc);
[SPECIFICATION]
阅读网站中关于stride算法的介绍。在kern/schedule/default_sched_stride.c中标有//lab6 function3 YOUR CODE的位置生成完整的 Stride 调度模块。完成后再sched_init()里修改调度器的种类
```
#### 运行验证
```text
运行make qemu查看调度状况

为啥make run-priority报错

运行make grade并检查错误
```
