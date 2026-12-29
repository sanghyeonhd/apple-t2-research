
int _libusb_get_max_packet_size(libusb_device *source_arg_0,uchar source_arg_1)

{
  byte bVar1;
  ushort uVar2;
  long lVar3;
  long lVar4;
  int iVar5;
  libusb_config_descriptor *in_RAX;
  ulong uVar6;
  long lVar7;
  long lVar8;
  long lVar9;
  libusb_config_descriptor *local_28;
  
  local_28 = in_RAX;
  iVar5 = _libusb_get_active_config_descriptor(source_arg_0,&local_28);
  if (iVar5 < 0) {
    _usbi_log(*(undefined8 *)(source_arg_0 + 0x48),3,"libusb_get_max_packet_size",
              "could not retrieve active config descriptor");
    iVar5 = -99;
  }
  else {
    iVar5 = -5;
    if ((ulong)(byte)local_28[4] != 0) {
      uVar6 = 0;
      do {
        lVar7 = (long)*(int *)(*(long *)(local_28 + 0x10) + 8 + uVar6 * 0x10);
        if (0 < lVar7) {
          lVar3 = *(long *)(uVar6 * 0x10 + *(long *)(local_28 + 0x10));
          lVar8 = 0;
          do {
            bVar1 = *(byte *)(lVar3 + 4 + lVar8 * 0x28);
            if (bVar1 != 0) {
              lVar4 = *(long *)(lVar3 + lVar8 * 0x28 + 0x10);
              lVar9 = 0;
              do {
                if (*(uchar *)(lVar4 + 2 + lVar9) == source_arg_1) {
                  uVar2 = *(ushort *)(lVar4 + 4 + lVar9);
                  _libusb_free_config_descriptor(local_28);
                  return (uint)uVar2;
                }
                lVar9 = lVar9 + 0x20;
              } while ((ulong)bVar1 * 0x20 != lVar9);
            }
            lVar8 = lVar8 + 1;
          } while (lVar8 != lVar7);
        }
        uVar6 = uVar6 + 1;
      } while (uVar6 != (byte)local_28[4]);
    }
  }
  return iVar5;
}


