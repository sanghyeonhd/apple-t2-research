
void FUN_100006470(long *param_1)

{
  byte bVar1;
  int iVar2;
  long lVar3;
  long lVar4;
  long lVar5;
  long lVar6;
  
  lVar4 = *param_1;
  if (lVar4 != 0) {
    lVar6 = 0;
    if (0 < (int)param_1[1]) {
      do {
        if (*(long *)(lVar4 + 0x18 + lVar6 * 0x28) != 0) {
          _free();
        }
        lVar3 = *(long *)(lVar4 + 0x10 + lVar6 * 0x28);
        if (lVar3 != 0) {
          bVar1 = *(byte *)(lVar4 + 4 + lVar6 * 0x28);
          if (bVar1 != 0) {
            iVar2 = 0;
            lVar5 = 0x10;
            do {
              if (*(long *)(lVar3 + lVar5) != 0) {
                _free(*(long *)(lVar3 + lVar5));
                bVar1 = *(byte *)(lVar4 + 4 + lVar6 * 0x28);
                lVar3 = *(long *)(lVar4 + 0x10 + lVar6 * 0x28);
              }
              lVar5 = lVar5 + 0x20;
              iVar2 = iVar2 + 1;
            } while (iVar2 < (int)(uint)bVar1);
          }
          _free();
        }
        lVar6 = lVar6 + 1;
        lVar4 = *param_1;
      } while ((int)lVar6 < (int)param_1[1]);
    }
    _free(lVar4);
    *param_1 = 0;
  }
  return;
}


