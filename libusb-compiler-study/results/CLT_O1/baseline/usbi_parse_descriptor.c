
int _usbi_parse_descriptor(undefined2 *param_1,char *param_2,undefined2 *param_3)

{
  char cVar1;
  undefined1 uVar2;
  int iVar3;
  
  iVar3 = (int)param_1;
  do {
    while( true ) {
      cVar1 = *param_2;
      if (cVar1 != 'b') break;
      uVar2 = *(undefined1 *)param_1;
      param_1 = (undefined2 *)((long)param_1 + 1);
      *(undefined1 *)param_3 = uVar2;
      param_3 = (undefined2 *)((long)param_3 + 1);
      param_2 = param_2 + 1;
    }
    if (cVar1 == 'w') {
      param_3 = (undefined2 *)((ulong)((uint)param_3 & 1) + (long)param_3);
      *param_3 = *param_1;
      param_1 = param_1 + 1;
      param_3 = param_3 + 1;
    }
    else if (cVar1 == '\0') {
      return (int)param_1 - iVar3;
    }
    param_2 = param_2 + 1;
  } while( true );
}


