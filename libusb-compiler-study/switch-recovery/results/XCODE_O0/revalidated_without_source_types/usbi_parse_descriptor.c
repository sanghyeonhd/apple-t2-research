
long _usbi_parse_descriptor(undefined2 *param_1,char *param_2,undefined2 *param_3,int param_4)

{
  char *local_48;
  undefined2 *local_38;
  undefined2 *local_30;
  
  local_38 = param_3;
  local_30 = param_1;
  for (local_48 = param_2; *local_48 != '\0'; local_48 = local_48 + 1) {
    if (*local_48 == 'b') {
      *(undefined1 *)local_38 = *(undefined1 *)local_30;
      local_38 = (undefined2 *)((long)local_38 + 1);
      local_30 = (undefined2 *)((long)local_30 + 1);
    }
    else if (*local_48 == 'w') {
      local_38 = (undefined2 *)(((ulong)local_38 & 1) + (long)local_38);
      if (param_4 == 0) {
        *local_38 = *local_30;
      }
      else {
        ___memcpy_chk(local_38,local_30,2,0xffffffffffffffff);
      }
      local_38 = local_38 + 1;
      local_30 = local_30 + 1;
    }
  }
  return (long)local_30 - (long)param_1;
}


