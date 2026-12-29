
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined8 FUN_100006120(long param_1,char param_2,uint *param_3)

{
  long lVar1;
  undefined8 uVar2;
  byte bVar3;
  uint uVar4;
  undefined1 auStack_3c [6];
  undefined1 auStack_36 [5];
  char cStack_31;
  
  lVar1 = _UNK_100011370;
  if (*(char *)(param_1 + 0x52) != '\0') {
    uVar4 = 0;
    bVar3 = 0;
    do {
      uVar2 = (**(code **)(lVar1 + 0x40))(param_1,bVar3,auStack_36,6,auStack_3c);
      if ((int)uVar2 < 0) {
        return uVar2;
      }
      if (cStack_31 == param_2) {
        *param_3 = uVar4;
        return 0;
      }
      bVar3 = bVar3 + 1;
      uVar4 = (uint)bVar3;
    } while (bVar3 < *(byte *)(param_1 + 0x52));
  }
  *param_3 = 0xffffffff;
  return 0;
}


