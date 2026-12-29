
int _usbi_parse_descriptor(undefined2 *param_1,char *param_2,undefined1 *param_3,int param_4)

{
  undefined1 uVar1;
  char cVar2;
  ulong uVar3;
  int iVar4;
  
  iVar4 = (int)param_1;
  if (param_4 == 0) {
    do {
      cVar2 = *param_2;
      if (cVar2 == 'b') goto LAB_00001c70;
      while (cVar2 != 'w') {
        if (cVar2 == '\0') goto LAB_00001c88;
        while( true ) {
          param_2 = param_2 + 1;
          cVar2 = *param_2;
          if (cVar2 != 'b') break;
LAB_00001c70:
          uVar1 = *(undefined1 *)param_1;
          param_1 = (undefined2 *)((long)param_1 + 1);
          *param_3 = uVar1;
          param_3 = param_3 + 1;
        }
      }
      uVar3 = (ulong)((uint)param_3 & 1);
      *(undefined2 *)(param_3 + uVar3) = *param_1;
      param_1 = param_1 + 1;
      param_3 = param_3 + uVar3 + 2;
      param_2 = param_2 + 1;
    } while( true );
  }
  do {
    cVar2 = *param_2;
    while (cVar2 == 'b') {
      uVar1 = *(undefined1 *)param_1;
      param_1 = (undefined2 *)((long)param_1 + 1);
      *param_3 = uVar1;
      param_3 = param_3 + 1;
      param_2 = param_2 + 1;
      cVar2 = *param_2;
    }
    if (cVar2 == 'w') {
      uVar3 = (ulong)((uint)param_3 & 1);
      *(undefined2 *)(param_3 + uVar3) = *param_1;
      param_1 = param_1 + 1;
      param_3 = param_3 + uVar3 + 2;
    }
    else if (cVar2 == '\0') {
LAB_00001c88:
      return (int)param_1 - iVar4;
    }
    param_2 = param_2 + 1;
  } while( true );
}


