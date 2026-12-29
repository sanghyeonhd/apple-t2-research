
ulong FUN_100004400(long param_1,char param_2)

{
  byte bVar1;
  ushort uVar2;
  long lVar3;
  int iVar4;
  int iVar5;
  char *pcVar6;
  long lVar7;
  long lVar8;
  ulong uVar9;
  long lStack_30;
  
  iVar4 = FUN_100005480(param_1,&lStack_30);
  if (iVar4 < 0) {
    FUN_1000040c0(*(undefined8 *)(param_1 + 0x48),3,"libusb_get_max_packet_size",
                  "could not retrieve active config descriptor");
    uVar9 = 0xffffff9d;
  }
  else {
    uVar9 = 0xfffffffb;
    if (*(byte *)(lStack_30 + 4) != 0) {
      lVar7 = 0;
      do {
        iVar4 = *(int *)(*(long *)(lStack_30 + 0x10) + 8 + lVar7 * 0x10);
        if (0 < iVar4) {
          lVar3 = *(long *)(*(long *)(lStack_30 + 0x10) + lVar7 * 0x10);
          lVar8 = 0;
          do {
            bVar1 = *(byte *)(lVar3 + 4 + lVar8 * 0x28);
            if (bVar1 != 0) {
              pcVar6 = (char *)(*(long *)(lVar3 + 0x10 + lVar8 * 0x28) + 2);
              iVar5 = 0;
              do {
                if (*pcVar6 == param_2) {
                  if (pcVar6 == (char *)0x2) {
                    return 0xfffffffb;
                  }
                  uVar2 = *(ushort *)(pcVar6 + 2);
                  FUN_100006260();
                  return (ulong)uVar2;
                }
                pcVar6 = pcVar6 + 0x20;
                iVar5 = iVar5 + 1;
              } while (iVar5 < (int)(uint)bVar1);
            }
            lVar8 = lVar8 + 1;
          } while ((int)lVar8 < iVar4);
        }
        lVar7 = lVar7 + 1;
      } while ((int)lVar7 < (int)(uint)*(byte *)(lStack_30 + 4));
    }
  }
  return uVar9;
}


