
int _usbi_mutex_init_recursive(undefined8 param_1,undefined1 *param_2)

{
  int iVar1;
  undefined1 auStack_38 [16];
  
  if ((param_2 == (undefined1 *)0x0) &&
     (iVar1 = _pthread_mutexattr_init(auStack_38), param_2 = auStack_38, iVar1 != 0)) {
    return iVar1;
  }
  iVar1 = _pthread_mutexattr_settype(param_2,2);
  if (iVar1 == 0) {
    iVar1 = _pthread_mutex_init(param_1,param_2);
  }
  if (param_2 == auStack_38) {
    _pthread_mutexattr_destroy(auStack_38);
  }
  return iVar1;
}


