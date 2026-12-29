
ulong _usbi_mutex_init_recursive(undefined8 param_1,undefined1 *param_2)

{
  ulong uVar1;
  undefined1 auStack_30 [16];
  
  if ((param_2 != (undefined1 *)0x0) ||
     (uVar1 = _pthread_mutexattr_init(auStack_30), param_2 = auStack_30, (int)uVar1 == 0)) {
    uVar1 = _pthread_mutexattr_settype(param_2,2);
    if ((int)uVar1 == 0) {
      uVar1 = _pthread_mutex_init(param_1,param_2);
    }
    if (param_2 == auStack_30) {
      uVar1 = uVar1 & 0xffffffff;
      _pthread_mutexattr_destroy(auStack_30);
    }
  }
  return uVar1;
}


