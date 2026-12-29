
uint FUN_1000044f0(long param_1,char param_2)

{
  byte bVar1;
  ushort uVar2;
  long lVar3;
  int iVar4;
  uint uVar5;
  int iVar6;
  ushort *puVar7;
  long lVar8;
  long lVar9;
  long lStack_30;
  
  iVar4 = FUN_100005480(param_1,&lStack_30);
  if (iVar4 < 0) {
    FUN_1000040c0(*(undefined8 *)(param_1 + 0x48),3,"libusb_get_max_iso_packet_size",
                  "could not retrieve active config descriptor");
    uVar5 = 0xffffff9d;
  }
  else {
    uVar5 = 0xfffffffb;
    if (*(byte *)(lStack_30 + 4) != 0) {
      lVar8 = 0;
      do {
        iVar4 = *(int *)(*(long *)(lStack_30 + 0x10) + 8 + lVar8 * 0x10);
        if (0 < iVar4) {
          lVar3 = *(long *)(*(long *)(lStack_30 + 0x10) + lVar8 * 0x10);
          lVar9 = 0;
          do {
            bVar1 = *(byte *)(lVar3 + 4 + lVar9 * 0x28);
            if (bVar1 != 0) {
              puVar7 = (ushort *)(*(long *)(lVar3 + 0x10 + lVar9 * 0x28) + 4);
              iVar6 = 0;
              do {
                if ((char)puVar7[-1] == param_2) {
                  if (puVar7 == (ushort *)0x4) {
                    return 0xfffffffb;
                  }
                  uVar2 = *puVar7;
                  bVar1 = *(byte *)((long)puVar7 + -1);
                  FUN_100006260();
                  uVar5 = uVar2 & 0x7ff;
                  if ((bVar1 & 1) == 0) {
                    return uVar5;
                  }
                  return uVar5 * ((uVar2 >> 0xb & 3) + 1);
                }
                puVar7 = puVar7 + 0x10;
                iVar6 = iVar6 + 1;
              } while (iVar6 < (int)(uint)bVar1);
            }
            lVar9 = lVar9 + 1;
          } while ((int)lVar9 < iVar4);
        }
        lVar8 = lVar8 + 1;
      } while ((int)lVar8 < (int)(uint)*(byte *)(lStack_30 + 4));
    }
  }
  return uVar5;
}


