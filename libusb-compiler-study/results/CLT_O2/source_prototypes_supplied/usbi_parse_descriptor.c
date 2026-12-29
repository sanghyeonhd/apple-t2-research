
int _usbi_parse_descriptor
              (uchar *source_arg_0,char *source_arg_1,void *source_arg_2,int source_arg_3)

{
  char cVar1;
  uchar uVar2;
  int iVar3;
  
  iVar3 = (int)source_arg_0;
  do {
    while( true ) {
      cVar1 = *source_arg_1;
      if (cVar1 != 'b') break;
      uVar2 = *source_arg_0;
      source_arg_0 = source_arg_0 + 1;
      *(uchar *)source_arg_2 = uVar2;
      source_arg_2 = (void *)((long)source_arg_2 + 1);
      source_arg_1 = source_arg_1 + 1;
    }
    if (cVar1 == 'w') {
      *(undefined2 *)((long)source_arg_2 + (ulong)((uint)source_arg_2 & 1)) =
           *(undefined2 *)source_arg_0;
      source_arg_0 = source_arg_0 + 2;
      source_arg_2 = (uchar *)((long)source_arg_2 + (ulong)((uint)source_arg_2 & 1)) + 2;
    }
    else if (cVar1 == '\0') {
      return (int)source_arg_0 - iVar3;
    }
    source_arg_1 = source_arg_1 + 1;
  } while( true );
}


