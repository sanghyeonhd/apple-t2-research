
void _clear_interface(long *param_1)

{
  long lVar1;
  byte bVar2;
  long lVar3;
  ulong uVar4;
  long lVar5;
  
  lVar5 = *param_1;
  if (lVar5 != 0) {
    if (0 < (int)param_1[1]) {
      lVar5 = 0;
      do {
        lVar1 = *param_1;
        if (*(long *)(lVar1 + 0x18 + lVar5 * 0x28) != 0) {
          _free();
        }
        lVar1 = lVar1 + lVar5 * 0x28;
        lVar3 = *(long *)(lVar1 + 0x10);
        if (lVar3 != 0) {
          bVar2 = *(byte *)(lVar1 + 4);
          if (bVar2 != 0) {
            lVar3 = 0x10;
            uVar4 = 0;
            do {
              if (*(long *)(*(long *)(lVar1 + 0x10) + lVar3) != 0) {
                _free();
                bVar2 = *(byte *)(lVar1 + 4);
              }
              uVar4 = uVar4 + 1;
              lVar3 = lVar3 + 0x20;
            } while (uVar4 < bVar2);
            lVar3 = *(long *)(lVar1 + 0x10);
          }
          _free(lVar3);
        }
        lVar5 = lVar5 + 1;
      } while (lVar5 < (int)param_1[1]);
      lVar5 = *param_1;
    }
    _free(lVar5);
    *param_1 = 0;
  }
  return;
}


