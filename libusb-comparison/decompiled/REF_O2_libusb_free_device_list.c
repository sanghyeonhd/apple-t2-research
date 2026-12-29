
void _libusb_free_device_list(long *param_1,int param_2)

{
  long lVar1;
  long *plVar2;
  
  if (param_1 == (long *)0x0) {
    return;
  }
  if (param_2 != 0) {
    lVar1 = *param_1;
    plVar2 = param_1;
    while (lVar1 != 0) {
      plVar2 = plVar2 + 1;
      _libusb_unref_device();
      lVar1 = *plVar2;
    }
  }
  _free(param_1);
  return;
}


