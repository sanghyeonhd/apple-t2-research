
int FUN_100005370(undefined2 *param_1,char *param_2,undefined1 *param_3,int param_4)

{
  undefined1 uVar1;
  int iVar2;
  char cVar3;
  
  iVar2 = (int)param_1;
  cVar3 = *param_2;
  if (cVar3 != '\0') {
    do {
      param_2 = param_2 + 1;
      if (cVar3 == 'w') {
        if (param_4 == 0) {
          *(undefined2 *)(param_3 + ((ulong)param_3 & 1)) = *param_1;
        }
        else {
          *(undefined2 *)(param_3 + ((ulong)param_3 & 1)) = *param_1;
        }
        param_1 = param_1 + 1;
        param_3 = param_3 + ((ulong)param_3 & 1) + 2;
      }
      else if (cVar3 == 'b') {
        uVar1 = *(undefined1 *)param_1;
        param_1 = (undefined2 *)((long)param_1 + 1);
        *param_3 = uVar1;
        param_3 = param_3 + 1;
      }
      cVar3 = *param_2;
    } while (cVar3 != '\0');
  }
  return (int)param_1 - iVar2;
}


