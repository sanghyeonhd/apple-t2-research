
void FUN_100004ea0(undefined4 *param_1,undefined4 param_2)

{
  if (param_1 == (undefined4 *)0x0) {
    param_1 = DAT_100011808;
  }
  if (param_1[1] == 0) {
    *param_1 = param_2;
  }
  return;
}


