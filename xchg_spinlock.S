    .intel_syntax noprefix

    .text

    # void xchg_spin_lock(volatile uint64_t *lock);
    .globl xchg_spin_lock
xchg_spin_lock:
spin:
    pause
    cmp     QWORD PTR [rdi], 0
    jne     spin

    mov     rcx, 1
    lock xchg [rdi], rcx
    test    rcx, rcx
    jnz     spin
    ret


    # void xchg_spin_unlock(volatile uint64_t *lock);
    .globl xchg_spin_unlock
xchg_spin_unlock:
    mov     QWORD PTR [rdi], 0      # x86 上对齐的 64bit 写入通常原子
    #可选：加 mfence 或 lock xchg [rdi], 0 来强制更强的内存序，但通常不需要
    ret

