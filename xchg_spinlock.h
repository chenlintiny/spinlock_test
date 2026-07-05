#ifndef XCHG_SPINLOCK_H
#define XCHG_SPINLOCK_H
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

void xchg_spin_lock(volatile uint64_t *lock);
void xchg_spin_unlock(volatile uint64_t *lock);


#ifdef __cplusplus
}
#endif

#endif