
ulong _libusb_get_max_packet_size(long param_1,char param_2)

{
  byte bVar1;
  ushort uVar2;
  long lVar3;
  long lVar4;
  int iVar5;
  long in_RAX;
  ulong uVar6;
  long lVar7;
  long lVar8;
  ulong uVar9;
  long lVar10;
  long lStack_28;
  
  lStack_28 = in_RAX;
  iVar5 = _libusb_get_active_config_descriptor(param_1,&lStack_28);
  if (iVar5 < 0) {
    _usbi_log(*(undefined8 *)(param_1 + 0x48),3,"libusb_get_max_packet_size",
              "could not retrieve active config descriptor");
    uVar9 = 0xffffff9d;
  }
  else {
    uVar9 = 0xfffffffb;
    if ((ulong)*(byte *)(lStack_28 + 4) != 0) {
      uVar6 = 0;
      do {
        lVar7 = (long)*(int *)(*(long *)(lStack_28 + 0x10) + 8 + uVar6 * 0x10);
        if (0 < lVar7) {
          lVar3 = *(long *)(uVar6 * 0x10 + *(long *)(lStack_28 + 0x10));
          lVar8 = 0;
          do {
            bVar1 = *(byte *)(lVar3 + 4 + lVar8 * 0x28);
            if (bVar1 != 0) {
              lVar4 = *(long *)(lVar3 + lVar8 * 0x28 + 0x10);
              lVar10 = 0;
              do {
                if (*(char *)(lVar4 + 2 + lVar10) == param_2) {
                  uVar2 = *(ushort *)(lVar4 + 4 + lVar10);
                  _libusb_free_config_descriptor();
                  return (ulong)uVar2;
                }
                lVar10 = lVar10 + 0x20;
              } while ((ulong)bVar1 * 0x20 != lVar10);
            }
            lVar8 = lVar8 + 1;
          } while (lVar8 != lVar7);
        }
        uVar6 = uVar6 + 1;
      } while (uVar6 != *(byte *)(lStack_28 + 4));
    }
  }
  return uVar9;
}


