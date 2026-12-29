
void _libusb_free_config_descriptor(libusb_config_descriptor *source_arg_0)

{
  void *pvVar1;
  long lVar2;
  ulong uVar3;
  
  if (source_arg_0 == (libusb_config_descriptor *)0x0) {
    return;
  }
  pvVar1 = *(void **)(source_arg_0 + 0x10);
  if (pvVar1 != (void *)0x0) {
    if (source_arg_0[4] != (libusb_config_descriptor)0x0) {
      lVar2 = 0;
      uVar3 = 0;
      do {
        _clear_interface(*(long *)(source_arg_0 + 0x10) + lVar2);
        uVar3 = uVar3 + 1;
        lVar2 = lVar2 + 0x10;
      } while (uVar3 < (byte)source_arg_0[4]);
      pvVar1 = *(void **)(source_arg_0 + 0x10);
    }
    _free(pvVar1);
  }
  if (*(void **)(source_arg_0 + 0x18) != (void *)0x0) {
    _free(*(void **)(source_arg_0 + 0x18));
  }
  _free(source_arg_0);
  return;
}


