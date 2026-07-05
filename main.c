#define _GNU_SOURCE
#include <stdlib.h>
#include <stdio.h>
#include <pthread.h>
#include <sched.h>
#include <errno.h>
#include <string.h>
#include <unistd.h>
#include "xchg_spinlock.h"
#include "cmpxchg_spinlock.h"
#include "bts_spinlock.h"
#include "ticket64_spinlock.h"

static uint64_t my_lock = 0; // 0 未加锁， 1 加锁

typedef struct
{
    int thread_id; // 线程编号（可选，用于打印）
    int bind_cpu;  // 要绑定的 CPU 核心号
    // 可以继续加其他你需要的参数
} thread_arg_t;

void *worker(void *arg_void)
{
    thread_arg_t *arg = (thread_arg_t *)arg_void;

    // ───────────────────────────────
    //          绑定当前线程到指定 CPU
    // ───────────────────────────────
    cpu_set_t cpuset;
    CPU_ZERO(&cpuset);
    CPU_SET(arg->bind_cpu, &cpuset);

    int ret = pthread_setaffinity_np(
        pthread_self(),
        sizeof(cpu_set_t),
        &cpuset);

    if (ret != 0)
    {
        char buf[128];
        strerror_r(ret, buf, sizeof(buf));
        fprintf(stderr, "thread %d bind CPU %d fail: %s\n",
                arg->thread_id, arg->bind_cpu, buf);
        return NULL;
    }


    while (1)
    {
        //xchg_spin_lock(&my_lock);
        //cmpxchg_spin_lock(&my_lock);
        //bts_spin_lock(&my_lock);
        ticket64_spin_lock(&my_lock);

        printf(" current CPU %d trheadid %d  cpuid %d get lock\n", sched_getcpu(), arg->thread_id, arg->bind_cpu);

        //xchg_spin_unlock(&my_lock);
        //cmpxchg_spin_unlock(&my_lock);
        //bts_spin_unlock(&my_lock);
        ticket64_spin_unlock(&my_lock);

        usleep(100000);
    }

    return NULL;
}

int main()
{

    int thread_count = 4;
    pthread_t *threads = malloc(sizeof(pthread_t) * thread_count);
    if (threads == NULL)
    {
        perror("malloc threads fail\n");
        return 1;
    }
    thread_arg_t *threadargs = malloc(sizeof(thread_arg_t) * thread_count);
    if (threadargs == NULL)
    {
        perror("malloc threadargs fail\n");
        return 1;
    }

    for (int i = 0; i < thread_count; i++)
    {

        threadargs[i].thread_id = i;
        threadargs[i].bind_cpu = i;

        int ret = pthread_create(&threads[i], NULL, worker, &threadargs[i]);
        if (ret != 0)
        {
            fprintf(stderr, "create thread %d fail\n", i);
            return 1;
        }
    }

    // 等待所有线程结束
    for (int i = 0; i < thread_count; i++)
    {
        pthread_join(threads[i], NULL);
    }

    free(threads);
    free(threadargs);
    return 0;
}