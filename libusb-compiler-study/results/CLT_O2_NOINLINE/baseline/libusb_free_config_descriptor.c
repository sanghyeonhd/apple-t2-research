
void _libusb_free_config_descriptor(void *param_1)

{
  if (param_1 == (void *)0x0) {
    return;
  }
  _clear_configuration();
  _free(param_1);
  return;
}


