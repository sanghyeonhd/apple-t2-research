
undefined8
_libusb_get_config_descriptor_by_value(undefined8 param_1,undefined8 param_2,undefined8 param_3)

{
  undefined8 uVar1;
  uint uStack_1c;
  
  uVar1 = _usbi_get_config_index_by_value(param_1,param_2,&uStack_1c);
  if (-1 < (int)uVar1) {
    if (uStack_1c != 0xffffffff) {
      uVar1 = _libusb_get_config_descriptor(param_1,uStack_1c & 0xff,param_3);
      return uVar1;
    }
    uVar1 = 0xfffffffb;
  }
  return uVar1;
}


