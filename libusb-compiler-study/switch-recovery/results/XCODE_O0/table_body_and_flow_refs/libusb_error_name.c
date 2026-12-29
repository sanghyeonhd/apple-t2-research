
char * _libusb_error_name(int param_1)

{
  char *pcVar1;
  
  if (param_1 + 99U < 99 || param_1 == 0) {
                    /* WARNING: Could not recover jumptable at 0x00002174. Too many branches */
                    /* WARNING: Treating indirect jump as call */
    pcVar1 = (char *)(*(code *)((long)INT_ARRAY_0000224c + (long)INT_ARRAY_0000224c[param_1 + 99U]))
                               ();
    return pcVar1;
  }
  return "**UNKNOWN**";
}


