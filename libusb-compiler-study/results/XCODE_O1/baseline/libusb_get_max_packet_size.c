
ulong _libusb_get_max_packet_size(long param_1,char param_2)

{
  char *pcVar1;
  ushort uVar2;
  long lVar3;
  long lVar4;
  ulong uVar5;
  long in_RAX;
  long lVar6;
  long lVar7;
  ulong uVar8;
  ulong uVar9;
  ulong uVar10;
  ulong uVar11;
  ulong uVar12;
  bool bVar13;
  bool bVar14;
  
  lVar6 = _libusb_get_active_config_descriptor();
  if ((int)lVar6 < 0) {
    _usbi_log(*(undefined8 *)(param_1 + 0x48),3,"libusb_get_max_packet_size",
              "could not retrieve active config descriptor");
    uVar8 = 0xffffff9d;
  }
  else {
    if ((ulong)*(byte *)(in_RAX + 4) != 0) {
      uVar8 = 0;
      do {
        uVar9 = (ulong)*(int *)(*(long *)(in_RAX + 0x10) + 8 + uVar8 * 0x10);
        bVar14 = 0 < (long)uVar9;
        if (0 < (long)uVar9) {
          lVar3 = *(long *)(uVar8 * 0x10 + *(long *)(in_RAX + 0x10));
          bVar14 = true;
          uVar10 = 0;
          lVar7 = lVar6;
          do {
            uVar12 = (ulong)*(byte *)(lVar3 + 4 + uVar10 * 0x28);
            bVar13 = false;
            lVar6 = lVar7;
            if (uVar12 != 0) {
              lVar6 = *(long *)(lVar3 + uVar10 * 0x28 + 0x10);
              bVar13 = true;
              if (*(char *)(lVar6 + 2) != param_2) {
                uVar5 = 1;
                lVar4 = lVar6;
                do {
                  uVar11 = uVar5;
                  lVar6 = lVar7;
                  if (uVar12 == uVar11) break;
                  pcVar1 = (char *)(lVar4 + 0x22);
                  lVar6 = lVar4 + 0x20;
                  uVar5 = uVar11 + 1;
                  lVar4 = lVar4 + 0x20;
                } while (*pcVar1 != param_2);
                bVar13 = uVar11 < uVar12;
              }
            }
            if (bVar13) break;
            uVar10 = uVar10 + 1;
            bVar14 = uVar10 < uVar9;
            lVar7 = lVar6;
          } while (uVar10 != uVar9);
        }
        if (bVar14) goto LAB_00000c17;
        uVar8 = uVar8 + 1;
      } while (uVar8 != *(byte *)(in_RAX + 4));
      lVar6 = 0;
LAB_00000c17:
      if (lVar6 != 0) {
        uVar2 = *(ushort *)(lVar6 + 4);
        _libusb_free_config_descriptor();
        return (ulong)uVar2;
      }
    }
    uVar8 = 0xfffffffb;
  }
  return uVar8;
}


