#!/bin/bash
export DYLD_FRAMEWORK_PATH="/Volumes/UTM/UTM.app/Contents/Frameworks"
VM=/Users/deniallee/Desktop/apple-t2-research/vm
exec $VM/qemu_launch \
 -machine q35,accel=hvf -cpu host -m 4096 -smp 4 \
 -device isa-applesmc,osk="ourhardworkbythesewordsguardedpleasedontsteal(c)AppleComputerInc" \
 -drive if=pflash,format=raw,readonly=on,file=$VM/edk2-x86_64-code.fd \
 -drive if=pflash,format=raw,file=$VM/vars.fd \
 -device ich9-ahci,id=sata \
 -drive id=OpenCoreBoot,if=none,format=raw,file=$VM/OpenCore.img \
 -device ide-hd,bus=sata.2,drive=OpenCoreBoot \
 -drive id=MacHDD,if=none,format=raw,file=$VM/BaseSystem.raw \
 -device ide-hd,bus=sata.3,drive=MacHDD \
 -drive id=SHARE,if=none,format=raw,file=$VM/share.img \
 -device ide-hd,bus=sata.4,drive=SHARE \
 -drive id=SHARE3,if=none,format=raw,file=$VM/share3.img \
 -device ide-hd,bus=sata.5,drive=SHARE3 \
 -device e1000-82545em,netdev=net0,mac=52:54:00:12:34:56 -netdev user,id=net0 \
 -device VGA,vgamem_mb=64 \
 -device qemu-xhci,id=xhci -device usb-kbd,bus=xhci.0 -device usb-tablet,bus=xhci.0 \
 -display none -vnc 127.0.0.1:1 \
 -monitor unix:/tmp/vmmon.sock,server,nowait \
 -qmp unix:/tmp/vmqmp.sock,server,nowait \
 -L /Volumes/UTM/UTM.app/Contents/Resources/qemu
