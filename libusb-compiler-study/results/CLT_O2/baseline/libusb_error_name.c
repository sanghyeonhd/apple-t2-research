
char * _libusb_error_name(undefined4 param_1)

{
  switch(param_1) {
  case 0:
    return "LIBUSB_SUCCESS";
  case 0xffffff9d:
    return "LIBUSB_ERROR_OTHER";
  default:
    return "**UNKNOWN**";
  case 0xfffffff4:
    return "LIBUSB_ERROR_NOT_SUPPORTED";
  case 0xfffffff5:
    return "LIBUSB_ERROR_NO_MEM";
  case 0xfffffff6:
    return "LIBUSB_ERROR_INTERRUPTED";
  case 0xfffffff7:
    return "LIBUSB_ERROR_PIPE";
  case 0xfffffff8:
    return "LIBUSB_ERROR_OVERFLOW";
  case 0xfffffff9:
    return "LIBUSB_ERROR_TIMEOUT";
  case 0xfffffffa:
    return "LIBUSB_ERROR_BUSY";
  case 0xfffffffb:
    return "LIBUSB_ERROR_NOT_FOUND";
  case 0xfffffffc:
    return "LIBUSB_ERROR_NO_DEVICE";
  case 0xfffffffd:
    return "LIBUSB_ERROR_ACCESS";
  case 0xfffffffe:
    return "LIBUSB_ERROR_INVALID_PARAM";
  case 0xffffffff:
    return "LIBUSB_ERROR_IO";
  }
}


