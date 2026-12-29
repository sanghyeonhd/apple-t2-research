
char * _libusb_error_name(int source_arg_0)

{
  switch(source_arg_0) {
  case 0:
    return "LIBUSB_SUCCESS";
  case -99:
    return "LIBUSB_ERROR_OTHER";
  default:
    return "**UNKNOWN**";
  case -0xc:
    return "LIBUSB_ERROR_NOT_SUPPORTED";
  case -0xb:
    return "LIBUSB_ERROR_NO_MEM";
  case -10:
    return "LIBUSB_ERROR_INTERRUPTED";
  case -9:
    return "LIBUSB_ERROR_PIPE";
  case -8:
    return "LIBUSB_ERROR_OVERFLOW";
  case -7:
    return "LIBUSB_ERROR_TIMEOUT";
  case -6:
    return "LIBUSB_ERROR_BUSY";
  case -5:
    return "LIBUSB_ERROR_NOT_FOUND";
  case -4:
    return "LIBUSB_ERROR_NO_DEVICE";
  case -3:
    return "LIBUSB_ERROR_ACCESS";
  case -2:
    return "LIBUSB_ERROR_INVALID_PARAM";
  case -1:
    return "LIBUSB_ERROR_IO";
  }
}


