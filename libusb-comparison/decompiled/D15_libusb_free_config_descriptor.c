
void FUN_100006260(long param_1)

{
  int iVar1;
  long lVar2;
  long lVar3;
  
  if (param_1 == 0) {
    return;
  }
  lVar2 = *(long *)(param_1 + 0x10);
  if (lVar2 != 0) {
    lVar3 = 0;
    if (*(char *)(param_1 + 4) != '\0') {
      iVar1 = 0;
      do {
        FUN_100006470(lVar2 + lVar3);
        lVar2 = *(long *)(param_1 + 0x10);
        iVar1 = iVar1 + 1;
        lVar3 = lVar3 + 0x10;
      } while (iVar1 < (int)(uint)*(byte *)(param_1 + 4));
    }
    _free();
  }
  if (*(long *)(param_1 + 0x18) != 0) {
    _free();
  }
  _free(param_1);
  return;
}


