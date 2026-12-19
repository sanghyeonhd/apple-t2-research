/*
 * recovered/gaster_checkm8.recovered.c
 *
 * Deobfuscated semantics of MAIN ._gaster_checkm8 (entry 0x100370730).
 * NOT compiled from an original source tree. Recovered from the Hikari
 * control-flow-flattened state machine in full-decomp/inputs/MAIN.
 *
 * Original Ghidra export for this function (full-decomp/c/MAIN.c) contains
 * only the initial 28-byte body and gives up at the computed jump:
 *
 *   void _gaster_checkm8(void) {
 *     (*(code *)PTR_LAB_1005f6ac0)();
 *     return;
 *   }
 *
 * The real function spans 0x100370730..0x1003709b0 (144 instructions,
 * 12 state labels).  --- see crypto-bypass-analysis/evidence/state-graphs.json
 */

#include <stdbool.h>
#include <stdint.h>

typedef struct usb_handle usb_handle_t;              /* opaque, 0x1003709b0 */
typedef bool (*usb_check_cb_t)(usb_handle_t *, void *);

extern void init_usb_handle(usb_handle_t *handle, uint16_t vid, uint16_t pid);
extern bool wait_usb_handle(usb_handle_t *handle, usb_check_cb_t cb, void *arg);
extern bool checkm8_check_usb_device(usb_handle_t *handle, void *pwned);

/*
 * Recovered control flow (state value -> block):
 *
 *   0xe16d4625 0x10037083c -> 0x48e15049
 *   0x48e15049 0x10037084c   two 16-byte stack slots ([-0x10], [-0x18])
 *   0xef9873d3 0x100370878 -> 0xa044db24
 *   0xa044db24 0x100370888 -> 0x40fef1
 *   0x40fef1   0x100370898   *[-0x10] = handle
 *   0x673d21b  0x1003708b3 -> 0x86e697a
 *   0x86e697a  0x1003708c3 -> 0x4fdc69b
 *   0x4fdc69b  0x1003708d3   init_usb_handle(handle, 0x5ac, 0x4141)
 *                            wait_usb_handle(handle, checkm8_check_usb_device, &pwned)
 *                            pwned &= 1
 *   0xbbd259aa 0x10037091b   return pwned & 1
 *
 * A second equivalent path enters at 0x97c4c44a and rejoins at 0x40fef1;
 * another (0xf289d946) calls _init_usb_handle then the Hikari wrapper chain
 * 468 -> 467 -> _wait_usb_handle.  Those are flattened opaque-predicate
 * twins of the same two calls.
 */
bool gaster_checkm8(usb_handle_t *handle)
{
    bool pwned = false;                         /* [rbp-0x18] */

    init_usb_handle(handle, 0x05ac, 0x4141);    /* 0x1003708d3 block */
    wait_usb_handle(handle, checkm8_check_usb_device, &pwned);

    return pwned & 1;                           /* andb $1, %al; ret */
}

/*
 * Note: 0x05ac is Apple's USB vendor ID and 0x4141 is the PongoOS USB
 * product ID (public palera1n / checkra1n definition PONGO_USB_PRODUCT).
 * The 0x7ff/gaster counterpart normally uses DFU_MODE_PID 0x1227; this
 * app's wrapper after the checkm8 stage waits for PongoOS instead.
 */
