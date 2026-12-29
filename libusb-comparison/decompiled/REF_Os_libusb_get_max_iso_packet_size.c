
int _libusb_get_max_iso_packet_size(long param_1,undefined1 param_2)

{
  ushort uVar1;
  int iVar2;
  undefined8 in_RAX;
  long lVar3;
  undefined8 uStack_28;
  
  uStack_28 = in_RAX;
  iVar2 = _libusb_get_active_config_descriptor(param_1,&uStack_28);
  if (iVar2 < 0) {
    _usbi_log(*(undefined8 *)(param_1 + 0x48),3,"libusb_get_max_iso_packet_size",
              "could not retrieve active config descriptor");
    iVar2 = -99;
  }
  else {
    lVar3 = _find_endpoint(uStack_28,param_2);
    if (lVar3 == 0) {
      iVar2 = -5;
    }
    else {
      uVar1 = *(ushort *)(lVar3 + 4);
      iVar2 = 1;
      if ((*(byte *)(lVar3 + 3) & 1) != 0) {
        iVar2 = (uVar1 >> 0xb & 3) + 1;
      }
      _libusb_free_config_descriptor(uStack_28);
      iVar2 = (uVar1 & 0x7ff) * iVar2;
    }
  }
  return iVar2;
}


