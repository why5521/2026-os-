# lab6提示词
|IDE|AI工具|
|-|-|
|VScode|Claude Code(deepseek)|
## 实践任务一
自行完成并验收，包括`alloc_proc()`和`interrupt_handler()`
## 实践任务二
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
## 实践任务三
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
## 运行验证
```text
运行make qemu查看调度状况

为啥make run-priority报错

运行make grade并检查错误
```
