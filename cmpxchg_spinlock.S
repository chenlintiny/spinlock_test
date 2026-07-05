.intel_syntax noprefix

.text

# void cmpxchg_spin_lock(volatile uint64_t *lock);
# rdi = lock 指针
.globl cmpxchg_spin_lock
cmpxchg_spin_lock:
    mov     rcx, 1                  # 我们想要写入的值（locked = 1）

spin:
    pause                           # 尽早 pause，现代 CPU 表现更好
    cmp     QWORD PTR [rdi], 0      # 先普通读，减少 cache 写压力
    jne     spin

    mov     rax, 0                  # 期望值：0（锁空闲）
    lock cmpxchg [rdi], rcx         # 如果 [rdi] == rax，则 [rdi] = rcx, ZF = 1,  拿锁成功
                                    # 如果 [rdi] != rax，则 rax = [rdi], ZF = 0， 拿锁失败

    jnz     spin                    # ZF=0 → 失败（rax == [rdi] != 0），回去自旋

    ret


# void cmpxchg_spin_unlock(volatile uint64_t *lock);
.globl cmpxchg_spin_unlock
cmpxchg_spin_unlock:
    mov     QWORD PTR [rdi], 0      # x86 上对齐的 64-bit 普通 mov 通常是原子的
    # 可选：mfence 或 lock add [rdi],0 来加强内存序，但现代代码基本不需要
    ret

