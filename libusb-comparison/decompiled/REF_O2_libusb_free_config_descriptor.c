
void _libusb_free_config_descriptor(long param_1)

{
  long lVar1;
  ulong uVar2;
  
  if (param_1 == 0) {
    return;
  }
  lVar1 = *(long *)(param_1 + 0x10);
  if (lVar1 != 0) {
    if (*(char *)(param_1 + 4) != '\0') {
      lVar1 = 0;
      uVar2 = 0;
      do {
        _clear_interface(*(long *)(param_1 + 0x10) + lVar1);
        uVar2 = uVar2 + 1;
        lVar1 = lVar1 + 0x10;
      } while (uVar2 < *(byte *)(param_1 + 4));
      lVar1 = *(long *)(param_1 + 0x10);
    }
    _free(lVar1);
  }
  if (*(long *)(param_1 + 0x18) != 0) {
    _free();
  }
  _free(param_1);
  return;
}


