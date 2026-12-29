
void _libusb_set_debug(undefined4 *param_1,undefined4 param_2)

{
  if (param_1 == (undefined4 *)0x0) {
    param_1 = _usbi_default_context;
  }
  if (param_1[1] == 0) {
    *param_1 = param_2;
  }
  return;
}


