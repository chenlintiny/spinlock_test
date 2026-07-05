#ifndef BTS_SPINLOCK_H
#define BTS_SPINLOCK_H
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

void bts_spin_lock(volatile uint64_t *lock);
void bts_spin_unlock(volatile uint64_t *lock);


#ifdef __cplusplus
}
#endif

#endif