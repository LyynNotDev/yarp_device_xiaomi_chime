#!/system/bin/sh
# A16 init shutdown sequence hangs on the 4.19 prebuilt kernel (screen off,
# device never restarts). TWRP already synced and unmounted /data before
# running this, so reboot straight through the syscall instead.
sync
/system/bin/toybox reboot -f
