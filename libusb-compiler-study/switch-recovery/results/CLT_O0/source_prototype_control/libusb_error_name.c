
char * _libusb_error_name(int error_code)

{
  char *local_10;
  
  if (error_code + 99U < 99 || error_code == 0) {
                    /* WARNING: Switch is manually overridden */
    switch(error_code + 99U) {
    case 0:
      local_10 = "LIBUSB_ERROR_OTHER";
      break;
    default:
      goto override_jmp_00002174_case_1;
    case 0x57:
      local_10 = "LIBUSB_ERROR_NOT_SUPPORTED";
      break;
    case 0x58:
      local_10 = "LIBUSB_ERROR_NO_MEM";
      break;
    case 0x59:
      local_10 = "LIBUSB_ERROR_INTERRUPTED";
      break;
    case 0x5a:
      local_10 = "LIBUSB_ERROR_PIPE";
      break;
    case 0x5b:
      local_10 = "LIBUSB_ERROR_OVERFLOW";
      break;
    case 0x5c:
      local_10 = "LIBUSB_ERROR_TIMEOUT";
      break;
    case 0x5d:
      local_10 = "LIBUSB_ERROR_BUSY";
      break;
    case 0x5e:
      local_10 = "LIBUSB_ERROR_NOT_FOUND";
      break;
    case 0x5f:
      local_10 = "LIBUSB_ERROR_NO_DEVICE";
      break;
    case 0x60:
      local_10 = "LIBUSB_ERROR_ACCESS";
      break;
    case 0x61:
      local_10 = "LIBUSB_ERROR_INVALID_PARAM";
      break;
    case 0x62:
      local_10 = "LIBUSB_ERROR_IO";
      break;
    case 99:
      local_10 = "LIBUSB_SUCCESS";
    }
  }
  else {
override_jmp_00002174_case_1:
    local_10 = "**UNKNOWN**";
  }
  return local_10;
}


