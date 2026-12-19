#!/system/bin/sh
# Fingerprint from one source: the vendor fingerprint. The ramdisk spoof
# (99.87.36 / twrp_chime) must never win, and every fingerprint prop ends
# up with the same value instead of a mix of qssi, vendor and spoof.

if ! command -v resetprop >/dev/null 2>&1; then
    exit 0
fi

for prop in ro.build.date.utc ro.system.build.date.utc \
    ro.system_ext.build.date.utc ro.vendor.build.date.utc \
    ro.odm.build.date.utc ro.product.build.date.utc; do
    resetprop "$prop" 0000000000
done

real_fp() {
    case "$1" in
        ""|unknown|*99.87.36*|*twrp_chime*) return 1 ;;
        *) return 0 ;;
    esac
}

fp=""
i=0
while [ $i -lt 15 ]; do
    val="$(getprop ro.vendor.build.fingerprint)"
    if real_fp "$val"; then
        fp="$val"
        break
    fi
    i=$((i + 1))
    sleep 1
done

if [ -z "$fp" ]; then
    for prop in ro.build.fingerprint ro.system.build.fingerprint \
        ro.product.build.fingerprint; do
        val="$(getprop "$prop")"
        if real_fp "$val"; then
            fp="$val"
            break
        fi
    done
fi

if [ -n "$fp" ]; then
    for prop in ro.build.fingerprint ro.vendor.build.fingerprint \
        ro.system.build.fingerprint ro.product.build.fingerprint \
        ro.system_ext.build.fingerprint ro.odm.build.fingerprint; do
        resetprop "$prop" "$fp"
    done
fi

exit 0
