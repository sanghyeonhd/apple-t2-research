
char * _libusb_error_name(int param_1)

{
  char *pcVar1;
  
  switch(param_1) {
  case 0:
    pcVar1 = "LIBUSB_SUCCESS";
    break;
  case -0xc:
    pcVar1 = "LIBUSB_ERROR_NOT_SUPPORTED";
    break;
  case -0xb:
    pcVar1 = "LIBUSB_ERROR_NO_MEM";
    break;
  case -10:
    pcVar1 = "LIBUSB_ERROR_INTERRUPTED";
    break;
  case -9:
    pcVar1 = "LIBUSB_ERROR_PIPE";
    break;
  case -8:
    pcVar1 = "LIBUSB_ERROR_OVERFLOW";
    break;
  case -7:
    pcVar1 = "LIBUSB_ERROR_TIMEOUT";
    break;
  case -6:
    pcVar1 = "LIBUSB_ERROR_BUSY";
    break;
  case -5:
    pcVar1 = "LIBUSB_ERROR_NOT_FOUND";
    break;
  case -4:
    pcVar1 = "LIBUSB_ERROR_NO_DEVICE";
    break;
  case -3:
    pcVar1 = "LIBUSB_ERROR_ACCESS";
    break;
  case -2:
    pcVar1 = "LIBUSB_ERROR_INVALID_PARAM";
    break;
  case -1:
    pcVar1 = "LIBUSB_ERROR_IO";
    break;
  default:
    if (param_1 == -99) {
      pcVar1 = "LIBUSB_ERROR_OTHER";
    }
    else {
      pcVar1 = "**UNKNOWN**";
    }
  }
  return pcVar1;
}


