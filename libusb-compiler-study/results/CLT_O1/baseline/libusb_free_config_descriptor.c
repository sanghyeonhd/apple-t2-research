
void _libusb_free_config_descriptor(void *param_1)

{
  long lVar1;
  ulong uVar2;
  
  if (param_1 == (void *)0x0) {
    return;
  }
  if (*(long *)((long)param_1 + 0x10) != 0) {
    if (*(char *)((long)param_1 + 4) != '\0') {
      lVar1 = 0;
      uVar2 = 0;
      do {
        _clear_interface(*(long *)((long)param_1 + 0x10) + lVar1);
        uVar2 = uVar2 + 1;
        lVar1 = lVar1 + 0x10;
      } while (uVar2 < *(byte *)((long)param_1 + 4));
    }
    _free(*(void **)((long)param_1 + 0x10));
  }
  if (*(void **)((long)param_1 + 0x18) != (void *)0x0) {
    _free(*(void **)((long)param_1 + 0x18));
  }
  _free(param_1);
  return;
}


