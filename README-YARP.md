# YARP recovery device tree - Xiaomi chime (citrus/lime, SM6115)

Basis: YARP (Yet Another Recovery Project, TWRP-Test) manifest twrp-16.0 (Android 16).
Device tree asal: MRT-project/ORF_device_xiaomi_chime branch 12.1
HEAD 572da151c2e0ee8cdf43756191d19bcc3c7126cc, diaudit dan diperbaiki untuk YARP.
Detail audit bug: AUDIT-DT.md.

Build:
    repo init --depth=1 -u https://github.com/TWRP-Test/platform_manifest_twrp_aosp.git -b twrp-16.0
    repo sync -j4
    # taruh tree ini di device/xiaomi/chime
    export ALLOW_MISSING_DEPENDENCIES=true
    . build/envsetup.sh
    lunch twrp_chime-eng
    mka recoveryimage

Catatan: kernel/dtb/dtbo prebuilt MRT apa adanya untuk build pertama.
Crypto FBE v2 terkonfigurasi tapi belum terbukti di twrp-16.0, hanya bukti device.
Tes: backup recovery lama dulu, flash partisi recovery. fastboot boot tidak
didukung ABL chime.
