
void _libusb_free_config_descriptor(void *param_1)

{
  void *pvVar1;
  long lVar2;
  ulong uVar3;
  
  if (param_1 == (void *)0x0) {
    return;
  }
  pvVar1 = *(void **)((long)param_1 + 0x10);
  if (pvVar1 != (void *)0x0) {
    if (*(char *)((long)param_1 + 4) != '\0') {
      lVar2 = 0;
      uVar3 = 0;
      do {
        _clear_interface(*(long *)((long)param_1 + 0x10) + lVar2);
        uVar3 = uVar3 + 1;
        lVar2 = lVar2 + 0x10;
      } while (uVar3 < *(byte *)((long)param_1 + 4));
      pvVar1 = *(void **)((long)param_1 + 0x10);
    }
    _free(pvVar1);
  }
  if (*(void **)((long)param_1 + 0x18) != (void *)0x0) {
    _free(*(void **)((long)param_1 + 0x18));
  }
  _free(param_1);
  return;
}


