.intel_syntax noprefix

.text

# void ticket64_spin_lock(volatile uint64_t *lock);
# rdi = &lock (uint64_t*)
.globl ticket64_spin_lock
ticket64_spin_lock:
    mov     edx, 1                      # 增量 = 1

    lock xadd [rdi], rdx                # tail += 1，低 32 位递增
                                        # rdx ← 旧值 (old_tail_low | old_head_high)

    shr     edx, 32                     # edx = 我的票号（旧 tail 的高 32 位已移到低位）

spin:
    pause                               # 必须有，现代 CPU 自旋等待标配

    mov     eax, [rdi + 4]              # 只读高 32 位（head），节省一次 shr
    cmp     eax, edx                    # head == 我的票号？
    jne     spin

    ret




# void ticket64_spin_unlock(volatile uint64_t *lock);
.globl ticket64_spin_unlock
ticket64_spin_unlock:
    # 最推荐写法：普通写入高 32 位
    add     DWORD PTR [rdi + 4], 1      # head += 1
    ret

    # 如果你非常在意内存序显式可见性，可以用：
    # lock add DWORD PTR [rdi + 4], 1   # 但几乎没人这么写