
long _libusb_ref_device(long param_1)

{
  _pthread_mutex_lock();
  *(int *)(param_1 + 0x40) = *(int *)(param_1 + 0x40) + 1;
  _pthread_mutex_unlock(param_1);
  return param_1;
}


