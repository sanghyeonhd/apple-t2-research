
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined8 FUN_1000061c0(long param_1,char param_2,undefined8 param_3)

{
  long lVar1;
  undefined8 uVar2;
  byte bVar3;
  undefined1 auStack_3c [6];
  undefined1 auStack_36 [5];
  char cStack_31;
  
  lVar1 = _UNK_100011370;
  if (*(char *)(param_1 + 0x52) != '\0') {
    bVar3 = 0;
    do {
      uVar2 = (**(code **)(lVar1 + 0x40))(param_1,bVar3,auStack_36,6,auStack_3c);
      if ((int)uVar2 < 0) {
        return uVar2;
      }
      if (cStack_31 == param_2) {
        uVar2 = FUN_100005f30(param_1,bVar3,param_3);
        return uVar2;
      }
      bVar3 = bVar3 + 1;
    } while (bVar3 < *(byte *)(param_1 + 0x52));
  }
  return 0xfffffffb;
}


