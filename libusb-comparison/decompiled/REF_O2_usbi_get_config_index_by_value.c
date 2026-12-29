
undefined8 _usbi_get_config_index_by_value(long param_1,char param_2,uint *param_3)

{
  long lVar1;
  undefined8 uVar2;
  uint uVar3;
  undefined1 auStack_44 [6];
  undefined1 auStack_3e [5];
  char cStack_39;
  uint *puStack_38;
  
  lVar1 = _usbi_backend;
  puStack_38 = param_3;
  if (*(char *)(param_1 + 0x52) != '\0') {
    uVar3 = 0;
    do {
      uVar2 = (**(code **)(lVar1 + 0x40))(param_1,uVar3 & 0xff,auStack_3e,6,auStack_44);
      if ((int)uVar2 < 0) {
        return uVar2;
      }
      if (cStack_39 == param_2) {
        *puStack_38 = uVar3;
        return 0;
      }
      uVar3 = uVar3 + 1;
    } while ((byte)uVar3 < *(byte *)(param_1 + 0x52));
  }
  *puStack_38 = 0xffffffff;
  return 0;
}


