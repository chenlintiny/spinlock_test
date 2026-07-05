.intel_syntax noprefix

.text

# void bts_spin_lock(volatile uint64_t *lock);
# rdi = lock 指针
# 我们用 bit 0 表示锁状态（0=unlocked, 1=locked）
.globl bts_spin_lock
bts_spin_lock:

spin:
    pause                           # 尽早 pause，优化自旋等待
    bt      QWORD PTR [rdi], 0      # 普通测试 bit 0（不带 lock，减少压力）
    jc      spin                    # CF=1 → bit 0 已设为 1（被锁），继续自旋

try_acquire:
    lock bts QWORD PTR [rdi], 0     # 原子测试并设置 bit 0
    jc      spin                    # CF=1 → 失败（别人抢先），回去自旋

    ret


# void bts_spin_unlock(volatile uint64_t *lock);
.globl bts_spin_unlock
bts_spin_unlock:
    # 推荐用 lock btr 来原子重置 bit 0（确保原子性 + 内存序）
    lock btr QWORD PTR [rdi], 0
    # 备选：mov QWORD PTR [rdi], 0 （如果 lock 只用 bit 0，且对齐，通常够用但不如 btr 精确）
    ret

