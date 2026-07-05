#ifndef TICKET64_SPINLOCK_H
#define TICKET64_SPINLOCK_H
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

void ticket64_spin_lock(volatile uint64_t *lock);
void ticket64_spin_unlock(volatile uint64_t *lock);

#ifdef __cplusplus
}
#endif

#endif