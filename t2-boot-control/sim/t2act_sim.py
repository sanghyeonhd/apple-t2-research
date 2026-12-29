#!/usr/bin/env python3
"""t2act_sim - offline model of the T2 activation-state decision chain.

Based on decompiled bridgeOS 11.0.1 mobileactivationd and the macOS 15.x
BaseSystem KeyRecoveryAssistant / MobileActivationMacOS (see ../logs).

  dealwith_activation                     0x100017864  bridgeOS mobileactivationd
  handle_deactivate                       0x100018b5c
  getActivationStateWithCompletionBlock   0x100026590
  copyUCRTActivationLockStateMacOS        0x100028df4
  -[KRADefaultActivationProvider deviceIsActivatedWithError:]         0x10002b9d1
  -[KRADefaultActivationProvider deviceIsActivationLockedWithError:]  0x10002ba1a

It is a *model*, not a VM.  It is the fast iteration loop between hardware
reboots: feed it the state that is on disk (+ which files carry `uchg`),
and it prints the state transitions bridgeOS would make, plus what
KeyRecoveryAssistant would conclude.

Run:
  python3 t2act_sim.py                      # all scenarios + the last snapshot
  python3 t2act_sim.py --snapshot snapshots/20261225_2052
"""

import argparse
import copy
import plistlib
import sys
from pathlib import Path

from cryptography import x509
from cryptography.x509.oid import ObjectIdentifier

OID_ACTLOCK = ObjectIdentifier("1.2.840.113635.100.10.2")

K_ACT = "-ActivationState"
K_BRICK = "-BrickState"
K_FUC = "-FactoryUCRTForbidden"
K_SUC = "-SoftwareUpdateUCRTForbidden"


# --------------------------------------------------------------------------
# UCRT parsing: the activation-lock bit lives in extension OID 1.2.840.113635.100.10.2
#   observed DER: 30 03 02 01 00  = SEQUENCE { INTEGER 0 }  -> Unlocked
#   (bridgeOS copyUCRTActivationLockStateMacOS: boolValue 0 => kMAUCRTActivationUnlocked)
# --------------------------------------------------------------------------
def _der_int_from_ext(b: bytes) -> int:
    """Minimal parser for SEQUENCE { INTEGER n } (what the OID's value is)."""
    i = 0
    if i >= len(b) or b[i] != 0x30:
        raise ValueError("not SEQUENCE: %r" % b[:16])
    i += 1
    ln = b[i]
    i += 1
    if ln & 0x80:
        n = ln & 0x7F
        ln = int.from_bytes(b[i:i + n], "big")
        i += n
    if i < len(b) and b[i] == 0x02:
        i += 1
        il = b[i]
        i += 1
        return int.from_bytes(b[i:i + il], "big")
    raise ValueError("no INTEGER in ext: %r" % b[:32])


def ucrt_activation_lock_value(pem_bytes: bytes):
    """Return 0 / 1 (the OID .10.2 value), or None if absent."""
    cert = x509.load_pem_x509_certificate(pem_bytes)
    for ext in cert.extensions:
        if ext.oid == OID_ACTLOCK:
            return _der_int_from_ext(ext.value.value)
    return None


def ucrt_summary(pem_bytes: bytes) -> str:
    cert = x509.load_pem_x509_certificate(pem_bytes)
    v = ucrt_activation_lock_value(pem_bytes)
    return "subject=%s  actlock_oid_value=%s  (%s)" % (
        cert.subject.rfc4514_string()[:70], v,
        "Unlocked" if v == 0 else ("Locked" if v else "?"),
    )


# --------------------------------------------------------------------------
# World = files on disk + flags
# --------------------------------------------------------------------------
class World:
    def __init__(self, ark: dict, ucrt: bytes | None = None,
                 ark_uchg=False, ucrt_uchg=False, dir_uchg=False,
                 daemon_disabled=False,
                 anchors_patched=False, uik_matches_ucrt=False,
                 uik_bumped=False):
        self.ark = copy.deepcopy(ark)      # data_ark.plist content on disk
        self.ucrt = ucrt                  # bytes of activation_records/ucrt.pem (None = absent)
        self.ark_uchg = ark_uchg
        self.ucrt_uchg = ucrt_uchg
        self.dir_uchg = dir_uchg
        self.daemon_disabled = daemon_disabled
        # whether verify_ucrt() would succeed (normally False after a UIK bump;
        # in the palera1n ramdisk boot the anchors are patched by /cores/a dylib)
        self.anchors_patched = anchors_patched
        self.uik_matches_ucrt = uik_matches_ucrt
        self.uik_bumped = uik_bumped

    def copy(self, **kw):
        w = copy.deepcopy(self)
        for k, v in kw.items():
            setattr(w, k, v)
        return w


def boot_with_recovery_query(w: World) -> dict:
    """One boot -> recoveryOS -> KeyRecoveryAssistant queries.

    Returns a dict with the (modelled) outcomes.
    """
    out = {"steps": []}
    st = w.ark.get(K_ACT, "Unactivated")
    out["firmware_sees_state"] = st
    out["steps"].append("firmware: data_ark.ActivationState = %s" % st)
    # firmware rule (Apple PSG): no valid activation record -> boots recoveryOS
    out["firmware_env"] = "recoveryOS" if st != "Activated" else "?? (no macOS volume -> recovery anyway)"

    if w.daemon_disabled:
        out["activation_state_query"] = "XPC failure (service disabled)"
        out["ucrt_lock_state"] = "n/a"
        out["deviceIsActivated"] = None
        out["deviceIsActivationLocked"] = None
        out["verdict"] = "FAILED to create activation request (daemon disabled)"
        out["steps"].append("mobileactivationd disabled -> CreateActivationInfo XPC fails -> nil -> "
                            "MAECreateActivationRequestMacOSWithError fails")
        return out

    # daemon starts because of the XPC request. In memory store = copy of disk data_ark.
    mem = copy.deepcopy(w.ark)
    out["steps"].append("mobileactivationd(start): data_ark store loaded from disk")

    # --- performMigration -> dealwith_activation -------------------------
    ucrt_ok = (w.ucrt is not None)
    verify_ok = bool(w.ucrt is not None and w.anchors_patched and w.uik_matches_ucrt)

    if verify_ok:
        out["steps"].append("verify_ucrt OK -> Activated")
        mem[K_ACT] = "Activated"
        mem[K_BRICK] = False
        mem[K_FUC] = True
        mem[K_SUC] = True
        if not w.ark_uchg:
            w.ark = copy.deepcopy(mem)
        out["verify"] = "OK"
    else:
        why = ("ucrt.pem missing" if w.ucrt is None else
               ("UIK mismatch" if not w.uik_matches_ucrt else "anchor sig fail"))
        out["verify"] = "FAIL: " + why
        out["steps"].append("dealwith_activation: Invalid UIK/UCRT (... %s)" % why)
        # --- handle_deactivate(param, 1) ---
        can_delete = not (w.ucrt_uchg or w.dir_uchg)
        if can_delete:
            w.ucrt = None
            out["steps"].append("handle_deactivate: activation_records deleted")
        else:
            out["steps"].append("handle_deactivate: delete activation_records -> EPERM (uchg), UCRT stays")
        w.uik_bumped = True
        w.uik_matches_ucrt = False
        out["steps"].append("handle_deactivate: UIK bumped/committed")

        # in-memory store is mutated first; disk write only if not uchg
        mem[K_ACT] = "Unactivated"
        mem[K_BRICK] = True
        mem[K_FUC] = True
        mem[K_SUC] = True
        if w.ark_uchg:
            out["steps"].append("handle_deactivate: data_ark store -> Unactivated (mem); disk write EPERM (uchg) -> disk still %s"
                                % w.ark.get(K_ACT))
        else:
            w.ark = copy.deepcopy(mem)
            out["steps"].append("handle_deactivate: data_ark -> Unactivated (mem+disk)")

    # --- getActivationStateWithCompletionBlock ---------------------------
    # If dataMigrationCompleted is false it returns "Unavailable".  The daemon sets
    # that flag (in-memory) during performMigration; we assume it is set by now.
    state_after = mem.get(K_ACT, "Unactivated")
    out["activation_state_query"] = state_after
    out["disk_state_after"] = w.ark.get(K_ACT)

    # --- copyUCRTActivationLockStateMacOS ---------------------------------
    if state_after != "Activated":
        lock = "UCRTUnavailable"
    elif w.ucrt is None:
        lock = "UCRTUnavailable"     # _copyUCRT fails, ActivationState=Activated branch
    else:
        try:
            v = ucrt_activation_lock_value(w.ucrt)
            lock = "Locked" if (v is None or v != 0) else "Unlocked"
        except Exception:
            lock = "UCRTUnavailable"
    out["ucrt_lock_state"] = lock

    # --- KeyRecoveryAssistant (deviceIsActivatedWithError / ...Locked...) -
    dev_act = (state_after == "Activated")
    dev_locked = (lock == "Locked")
    out["deviceIsActivated"] = dev_act
    out["deviceIsActivationLocked"] = dev_locked

    if dev_act and not dev_locked:
        out["verdict"] = "PASS: device activated and not activation-locked -> skip activation UI"
    elif dev_locked:
        out["verdict"] = "Activation Lock screen (Apple Account prompt) / lock state"
    else:
        out["verdict"] = ("NOT ACTIVATED (state=%s) -> 'Activate Mac' flow -> "
                          "createActivationInfo/request -> 'Failed to create activation request' or Apple ID screen"
                          % state_after)
    return out


# --------------------------------------------------------------------------
# Scenarios: the states we actually went through (from the 12/25 session log)
# --------------------------------------------------------------------------
def load_snapshot(dirpath: Path):
    ark = plistlib.loads((dirpath / "data_ark.plist").read_bytes())
    ucrt = (dirpath / "ucrt.pem").read_bytes() if (dirpath / "ucrt.pem").exists() else None
    dis = plistlib.loads((dirpath / "disabled.plist").read_bytes()) if (dirpath / "disabled.plist").exists() else {}
    return ark, ucrt, bool(dis.get("com.apple.mobileactivationd", False))


def mk(name, w: World):
    return (name, w)


def default_scenarios(ark, ucrt):
    return [
        mk("S1 11:19 after patched validate (ramdisk, anchors patched)", World(
            ark, ucrt, daemon_disabled=False, anchors_patched=True, uik_matches_ucrt=True)),
        mk("S2 11:51 unpatched daemon (no uchg yet) -> resets", World(
            ark, ucrt, daemon_disabled=False, anchors_patched=False, uik_matches_ucrt=False)),
        mk("S3 11:52 after chflags, ucrt deleted, daemon enabled", World(
            ark, None, ark_uchg=True, daemon_disabled=False)),
        mk("S4 21:24 current: ucrt restored+uchg, ark uchg, daemon enabled", World(
            ark, ucrt, ark_uchg=True, ucrt_uchg=True, dir_uchg=True, daemon_disabled=False)),
        mk("S5 same but dcrt/anchors not patched & uik mismatch (normal boot)", World(
            ark, ucrt, ark_uchg=True, ucrt_uchg=True, dir_uchg=True, daemon_disabled=False,
            anchors_patched=False, uik_matches_ucrt=False)),
        mk("S6 what-if: daemon disabled + ark Activated (12/24 recipe)", World(
            ark, ucrt, ark_uchg=True, daemon_disabled=True)),
        mk("S7 what-if: verify OK (anchors patched+uik match) + ark uchg", World(
            ark, ucrt, ark_uchg=True, ucrt_uchg=True, dir_uchg=True, daemon_disabled=False,
            anchors_patched=True, uik_matches_ucrt=True)),
    ]


def print_result(name, w, out):
    print("=" * 78)
    print(name)
    print("  state on disk before: %s   ucrt.present=%s   uchg(ark=%s ucrt=%s dir=%s)  daemon_disabled=%s"
          % (w.ark.get(K_ACT), w.ucrt is not None, w.ark_uchg, w.ucrt_uchg, w.dir_uchg, w.daemon_disabled))
    for s in out["steps"]:
        print("   - " + s)
    print("  -> getActivationState  : %s" % out.get("activation_state_query"))
    print("  -> UCRTActivationLockState: %s" % out.get("ucrt_lock_state"))
    print("  -> deviceIsActivated=%s  deviceIsActivationLocked=%s"
          % (out.get("deviceIsActivated"), out.get("deviceIsActivationLocked")))
    print("  => " + out.get("verdict", ""))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--snapshot", default=str(Path(__file__).parent / "snapshots" / "20261225_2052"))
    ap.add_argument("--all", action="store_true", help="run built-in scenarios (default)")
    args = ap.parse_args()
    snap = Path(args.snapshot)
    ark, ucrt, disabled = load_snapshot(snap)
    print("snapshot:", snap)
    print("data_ark:", {k: v for k, v in ark.items()})
    if ucrt:
        print("ucrt:", ucrt_summary(ucrt))
    print("mobileactivationd disabled:", disabled)
    print()
    for name, w in default_scenarios(ark, ucrt):
        out = boot_with_recovery_query(w.copy())
        print_result(name, w, out)


if __name__ == "__main__":
    main()
