
ulong _libusb_get_max_packet_size(long param_1,undefined1 param_2)

{
  int iVar1;
  long lVar2;
  ulong uVar3;
  undefined8 uStack_20;
  
  iVar1 = _libusb_get_active_config_descriptor(param_1,&uStack_20);
  if (iVar1 < 0) {
    _usbi_log(*(undefined8 *)(param_1 + 0x48),3,"libusb_get_max_packet_size",
              "could not retrieve active config descriptor");
    uVar3 = 0xffffff9d;
  }
  else {
    lVar2 = _find_endpoint(uStack_20,param_2);
    if (lVar2 == 0) {
      uVar3 = 0xfffffffb;
    }
    else {
      uVar3 = (ulong)*(ushort *)(lVar2 + 4);
      _libusb_free_config_descriptor(uStack_20);
    }
  }
  return uVar3;
}


