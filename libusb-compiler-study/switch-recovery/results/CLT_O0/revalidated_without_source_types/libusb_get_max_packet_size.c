
uint _libusb_get_max_packet_size(long param_1,undefined1 param_2)

{
  ushort uVar1;
  int iVar2;
  long lVar3;
  undefined8 local_28;
  undefined1 local_19;
  long local_18;
  uint local_c;
  
  local_19 = param_2;
  local_18 = param_1;
  iVar2 = _libusb_get_active_config_descriptor(param_1,&local_28);
  if (iVar2 < 0) {
    _usbi_log(*(undefined8 *)(local_18 + 0x48),3,"libusb_get_max_packet_size",
              "could not retrieve active config descriptor");
    local_c = 0xffffff9d;
  }
  else {
    lVar3 = _find_endpoint(local_28,local_19);
    if (lVar3 == 0) {
      local_c = 0xfffffffb;
    }
    else {
      uVar1 = *(ushort *)(lVar3 + 4);
      _libusb_free_config_descriptor(local_28);
      local_c = (uint)uVar1;
    }
  }
  return local_c;
}


