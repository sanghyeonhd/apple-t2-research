
int FUN_10000ded0(undefined8 param_1,undefined1 *param_2)

{
  undefined *puVar1;
  int iVar2;
  undefined1 auStack_40 [16];
  long lStack_30;
  
  puVar1 = PTR____stack_chk_guard_100011000;
  lStack_30 = *(long *)PTR____stack_chk_guard_100011000;
  if (param_2 == (undefined1 *)0x0) {
    param_2 = auStack_40;
    iVar2 = _pthread_mutexattr_init(param_2);
    if (iVar2 != 0) goto LAB_10000df42;
  }
  iVar2 = _pthread_mutexattr_settype(param_2,2);
  if (iVar2 == 0) {
    iVar2 = _pthread_mutex_init(param_1,param_2);
  }
  if (param_2 == auStack_40) {
    _pthread_mutexattr_destroy(auStack_40);
  }
LAB_10000df42:
  if (*(long *)puVar1 != lStack_30) {
                    /* WARNING: Subroutine does not return */
    ___stack_chk_fail();
  }
  return iVar2;
}


