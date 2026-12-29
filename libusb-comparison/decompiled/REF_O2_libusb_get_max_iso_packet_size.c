
int _libusb_get_max_iso_packet_size(long param_1,char param_2)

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
  long lVar9;
  
  iVar5 = _libusb_get_active_config_descriptor();
  if (iVar5 < 0) {
    _usbi_log(*(undefined8 *)(param_1 + 0x48),3,"libusb_get_max_iso_packet_size",
              "could not retrieve active config descriptor");
    iVar5 = -99;
  }
  else {
    iVar5 = -5;
    if ((ulong)*(byte *)(in_RAX + 4) != 0) {
      uVar6 = 0;
      do {
        lVar7 = (long)*(int *)(*(long *)(in_RAX + 0x10) + 8 + uVar6 * 0x10);
        if (0 < lVar7) {
          lVar3 = *(long *)(uVar6 * 0x10 + *(long *)(in_RAX + 0x10));
          lVar8 = 0;
          do {
            bVar1 = *(byte *)(lVar3 + 4 + lVar8 * 0x28);
            if (bVar1 != 0) {
              lVar4 = *(long *)(lVar3 + lVar8 * 0x28 + 0x10);
              lVar9 = 0;
              do {
                if (*(char *)(lVar4 + 2 + lVar9) == param_2) {
                  uVar2 = *(ushort *)(lVar4 + 4 + lVar9);
                  iVar5 = 1;
                  if ((*(byte *)(lVar4 + 3 + lVar9) & 1) != 0) {
                    iVar5 = (uVar2 >> 0xb & 3) + 1;
                  }
                  _libusb_free_config_descriptor();
                  return (uVar2 & 0x7ff) * iVar5;
                }
                lVar9 = lVar9 + 0x20;
              } while ((ulong)bVar1 * 0x20 != lVar9);
            }
            lVar8 = lVar8 + 1;
          } while (lVar8 != lVar7);
        }
        uVar6 = uVar6 + 1;
      } while (uVar6 != *(byte *)(in_RAX + 4));
    }
  }
  return iVar5;
}


