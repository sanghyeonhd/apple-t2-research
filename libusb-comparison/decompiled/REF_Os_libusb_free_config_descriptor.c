
void _libusb_free_config_descriptor(long param_1)

{
  if (param_1 == 0) {
    return;
  }
  _clear_configuration();
  _free(param_1);
  return;
}


