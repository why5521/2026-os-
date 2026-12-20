#include <list.h>
#include <sync.h>
#include <proc.h>
#include <sched.h>
#include <stdio.h>
#include <assert.h>
#include <default_sched.h>

// the list of timer
static list_entry_t timer_list;

static struct sched_class *sched_class;

static struct run_queue *rq;

static inline void
sched_class_enqueue(struct proc_struct *proc)
{
    if (proc != idleproc)
    {
        sched_class->enqueue(rq, proc);
    }
}

static inline void
sched_class_dequeue(struct proc_struct *proc)
{
    sched_class->dequeue(rq, proc);
}

static inline struct proc_struct *
sched_class_pick_next(void)
{
    return sched_class->pick_next(rq);
}

void sched_class_proc_tick(struct proc_struct *proc)
{
    if (proc != idleproc)
    {
        sched_class->proc_tick(rq, proc);
    }
    else
    {
        proc->need_resched = 1;
    }
}

static struct run_queue __rq;

void sched_init(void)
{
    list_init(&timer_list);

    sched_class = &default_sched_class;

    rq = &__rq;
    rq->max_time_slice = MAX_TIME_SLICE;
    sched_class->init(rq);

    cprintf("sched class: %s\n", sched_class->name);
}

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
        {
            proc->state = PROC_RUNNABLE;
            proc->wait_state = 0;
            if (proc != current)
            {
                sched_class_enqueue(proc);
            }
        }
        else
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}

// find_next_runnable - 从当前进程之后开始环形查找下一个就绪进程
// 当前进程是 idleproc 时从链表头开始找，保证其他进程机会均等
static struct proc_struct *
find_next_runnable(void)
{
    list_entry_t *start = (current == idleproc) ? &proc_list : &(current->list_link);
    list_entry_t *le = start;

    while (1)
    {
        le = list_next(le);
        if (le == start)
        {
            break;
        }
        if (le == &proc_list)
        {
            continue;
        }
        struct proc_struct *proc = le2proc(le, list_link);
        if (proc != idleproc && proc->state == PROC_RUNNABLE)
        {
            return proc;
        }
    }
    return NULL;
}

//lab4 请补充你在lab4中的代码
void schedule(void)
{
    bool intr_flag;
    struct proc_struct *next = NULL;

    local_intr_save(intr_flag);
    {
        current->need_resched = 0;

        next = find_next_runnable();
        if (next == NULL)
        {
            /* 没有其他就绪进程时退回 idleproc */
            next = idleproc;
        }

        if (next != current)
        {
            proc_run(next);
        }
    }
    local_intr_restore(intr_flag);
}