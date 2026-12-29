
void _libusb_set_debug(undefined4 *param_1,undefined4 param_2)

{
  int iVar1;
  
  if (param_1 == (undefined4 *)0x0) {
    iVar1 = _usbi_default_context[1];
    param_1 = _usbi_default_context;
  }
  else {
    iVar1 = param_1[1];
  }
  if (iVar1 == 0) {
    *param_1 = param_2;
    return;
  }
  return;
}


