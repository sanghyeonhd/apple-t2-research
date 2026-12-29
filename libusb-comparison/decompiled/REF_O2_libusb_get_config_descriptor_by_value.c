
undefined8 _libusb_get_config_descriptor_by_value(long param_1,char param_2,undefined8 param_3)

{
  long lVar1;
  undefined8 uVar2;
  byte bVar3;
  undefined1 auStack_44 [4];
  undefined8 uStack_40;
  undefined1 auStack_36 [5];
  char cStack_31;
  
  lVar1 = _usbi_backend;
  if (*(char *)(param_1 + 0x52) != '\0') {
    bVar3 = 0;
    uStack_40 = param_3;
    do {
      uVar2 = (**(code **)(lVar1 + 0x40))(param_1,bVar3,auStack_36,6,auStack_44);
      if ((int)uVar2 < 0) {
        return uVar2;
      }
      if (cStack_31 == param_2) {
        uVar2 = _libusb_get_config_descriptor(param_1,bVar3,uStack_40);
        return uVar2;
      }
      bVar3 = bVar3 + 1;
    } while (bVar3 < *(byte *)(param_1 + 0x52));
  }
  return 0xfffffffb;
}


