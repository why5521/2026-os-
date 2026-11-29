#include <unistd.h>
#include <proc.h>
#include <syscall.h>
#include <trap.h>
#include <stdio.h>
#include <pmm.h>
#include <assert.h>


static int (*syscalls[])(uint64_t arg[]) = {
    [SYS_exit]              sys_exit,
    [SYS_fork]              sys_fork,
    [SYS_wait]              sys_wait,
    [SYS_exec]              sys_exec,
    [SYS_yield]             sys_yield,
    [SYS_kill]              sys_kill,
    [SYS_getpid]            sys_getpid,
    [SYS_putc]              sys_putc,
    [SYS_pgdir]             sys_pgdir,
};

#define NUM_SYSCALLS        ((sizeof(syscalls)) / (sizeof(syscalls[0])))

//lab5 function1 YOUR CODE
static int sys_exit(uint64_t arg[]){
    if(current->pid==0){
        panic("idleproc exit!!\n");
    }
    return do_exit(arg[11]);
}
static int sys_fork(uint64_t arg[]){
    return do_fork(0, 0, current->tf);
}
static int sys_wait(uint64_t arg[]){
    return do_wait((int)arg[11], (int *)arg[12]);
}
static int sys_exec(uint64_t arg[]){
    return do_execve(arg[11], (char **)arg[12]);
}   
static int sys_yield(uint64_t arg[]){
    return do_yield();
}  
static int sys_kill(uint64_t arg[]){
    return do_kill(arg[11]);
}   
static int sys_getpid(uint64_t arg[]){
    return current->pid;
}   
static int sys_putc(uint64_t arg[]){
    char ch = (char)arg[11];
    cons_putc(ch);
    return 0;
}  
static int sys_pgdir(uint64_t arg[]){
    return (int)current->pgdir;
} 