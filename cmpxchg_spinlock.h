#ifndef CMPXCHG_SPINLOCK_H
#define CMPXCHG_SPINLOCK_H
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

void cmpxchg_spin_lock(volatile uint64_t *lock);
void cmpxchg_spin_unlock(volatile uint64_t *lock);


#ifdef __cplusplus
}
#endif

#endif