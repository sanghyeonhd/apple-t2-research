
void _libusb_free_config_descriptor(void *param_1)

{
  if (param_1 != (void *)0x0) {
    _clear_configuration(param_1);
    _free(param_1);
  }
  return;
}


