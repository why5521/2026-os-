#include <list.h>
#include <sync.h>
#include <proc.h>
#include <sched.h>
#include <assert.h>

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

// schedule - 选择下一个就绪进程并通过 proc_run 完成切换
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
