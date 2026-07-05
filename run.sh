rm -rf test
gcc xchg_spinlock.S cmpxchg_spinlock.S  bts_spinlock.S ticket64_spinlock.S main.c -o test  -z noexecstack -lpthread 
./test