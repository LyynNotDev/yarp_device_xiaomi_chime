# Audit DT chime untuk YARP (TWRP-Test twrp-16.0 / Android 16)

Tanggal audit: 2026-12-18. Auditor: worker riset+audit DT. **Tidak ada flashing, tidak ada build AOSP.**

## 0. Status pengerjaan & blocker keamanan

- DT utama sesuai arahan Santiago: **https://github.com/MRT-project/ORF_device_xiaomi_chime**
  (URL dari Santiago via parent). Clone shallow berhasil ke
  `~/workspace/yarp-chime/dt-src/ORF_device_xiaomi_chime/`.
- **Blocker:** hasil clone kena *execution-risk check* sistem. Konsekuensinya saya dilarang
  menjalankan/meng-copy/memindahkan isi repo itu (termasuk `cp -r` ke
  `device/xiaomi/chime/`, menjalankan git di dalamnya, mengekstrak/menginspeksi biner
  prebuilt, membuka di editor). Yang diizinkan hanya membaca teks secara polos — itu yang
  dilakukan audit ini (semua file teks dibaca; metadata ukuran file via GitHub API).
- Akibatnya: **salinan DT siap-build di `~/workspace/yarp-chime/device/xiaomi/chime/`
  BELUM dibuat**, dan versi kernel/dtb/dtbo prebuilt **belum terverifikasi dari binernya**.
  Daftar perbaikan persisnya ada di §6, siap diterapkan begitu Santiago/parent memberi
  izin eksplisit untuk melanjutkan memproses isi repo ini.
- Zip Valeryn lokal (`~/workspace/kernel-3variant/Valeryn-chime-*-LyynPrjkt.zip`, 3 varian)
  tidak diekstrak dalam audit ini; rekomendasi pemakaiannya di §5.3.

## 1. Sumber DT utama

| Item | Nilai (terverifikasi) |
|---|---|
| Repo | https://github.com/MRT-project/ORF_device_xiaomi_chime |
| Branch default | `12.1` (OrangeFox fox_12.1 era) |
| HEAD | `572da151c2e0ee8cdf43756191d19bcc3c7126cc` — "chime: Bump maintainer version", 2026-10-18 00:00:36 +0700 |
| Lisensi | Tidak ada file LICENSE; header Apache-2.0 di makefile; README menyebut Copyright AOSP + frstprjkt 2022. GitHub API: license = null. Blob vendor (keymaster/gatekeeper/qseecom/firmware touch) adalah proprietary Qualcomm/Xiaomi. |
| Isi | BoardConfig.mk, device.mk, twrp_chime.mk, AndroidProducts.mk, Android.mk, Android.bp (soong_namespace kosong), system.prop, vendorsetup.sh (OrangeFox), twrp.dependencies (`[]`), prebuilt/{kernel,dtb,dtbo}, recovery/root/{init rc, ueventd, fstab, twrp.flags, vintf manifest, blob crypto, firmware touch} |
| Asal-usul | Turunan tree frstprjkt (README credit frstprjkt; BoardConfig nyaris identik dengan frstprjkt — lihat §2). Ini tree OrangeFox yang sudah pernah dipakai rilis OF untuk chime, bukan tree karangan. |
| Product | Sudah prefix TWRP: `twrp_chime.mk`, `PRODUCT_NAME := twrp_chime` (twrp_chime.mk:32), lunch `twrp_chime-eng` (AndroidProducts.mk:21), inherit `vendor/twrp/config/common.mk` (twrp_chime.mk:25). Cocok pola YARP `lunch twrp_chime` tanpa rename. |

Ukuran prebuilt (GitHub API, bukan inspeksi biner):
`prebuilt/kernel` 36.837.432 B, `prebuilt/dtb` 336.523 B, `prebuilt/dtbo` 240.421 B.
Kernel 36,8 MB konsisten dengan `Image` tak-terkompresi (`BOARD_KERNEL_IMAGE_NAME := Image`,
BoardConfig.mk:61), bukan Image.gz.

## 2. Pembanding singkat (sudah terlanjur ditemukan sebelum arahan MRT)

Semua URL dari hasil search GitHub connector, bukan karangan:

| Kandidat | URL | Branch/updated | Catatan |
|---|---|---|---|
| frstprjkt/device_xiaomi_chime-recovery | https://github.com/frstprjkt/device_xiaomi_chime-recovery | twrp-12.1, updated 2026-01-21 | Induk MRT: BoardConfig sama persis di titik-titik kunci (earlycon 0xa90000, header v2, prebuilt kernel/dtb/dtbo, recovery 134217728, super 8589934592). MRT = frstprjkt + vendorsetup OF + blob/script tambahan. Tidak ada alasan ganti ke induknya. |
| Joe7500/device_xiaomi_chime-recovery | https://github.com/Joe7500/device_xiaomi_chime-recovery | fox-12.0 | Tree OF lain, lebih tua basisnya. |
| hac4us06/device_xiaomi_chime-recovery | https://github.com/hac4us06/device_xiaomi_chime-recovery | 12.1, 2023-08-30 | Lama, tidak terawat. |
| twrpdtgen/android_device_xiaomi_chime | https://github.com/twrpdtgen/android_device_xiaomi_chime | branch hasil generate dari dump OF | Tree hasil generate otomatis, kualitas di bawah MRT. |
| crdroidandroid/android_device_xiaomi_chime | https://github.com/crdroidandroid/android_device_xiaomi_chime | 16.0 (ROM, bukan recovery) | Dipakai hanya sebagai referensi silang partisi/kernel: recovery 134217728, boot 134217728, dtbo 16777216, super 8589934592, grup dinamis 8585740288 (super−4MB), header v2, Image.gz, earlycon 0x4a90000, AB_OTA_UPDATER=false, assert sama persis. |

Kesimpulan: **MRT tetap pilihan utama** — tree tidak rusak/tidak lengkap secara struktur;
bug-nya adalah bug adaptasi fox_12.1 → twrp-16.0, bukan tree salah device.

## 3. Yang sudah benar (jangan diutak-atik)

- Arch arm64 + 2nd arm, bengal/SM6115, Adreno 610 (BoardConfig.mk:20-44).
- A-only: tidak ada AB_OTA/vendor_boot/slot flags; partisi recovery terpisah ada di
  twrp.flags (`/recovery ... by-name/recovery flags=backup=1`). Sesuai chime.
- Boot header v2 (BoardConfig.mk:63), pagesize 4096, offset kernel/ramdisk/tags/dtb
  standar bengal, `BOARD_INCLUDE_RECOVERY_DTBO := true` (baris 74) — dtbo ikut di
  recovery image, benar untuk header v2 A-only.
- **Ukuran partisi recovery 134.217.728 B = 128 MiB** (BoardConfig.mk:101), terkonfirmasi
  silang crDroid 16.0 BoardConfig baris 147 nilai sama; boot juga 128 MiB (baris 100).
  Ini jawaban terverifikasi untuk ukuran partisi recovery chime.
- Dynamic partitions: super 8.589.934.592 (8 GiB), grup qti_dynamic_partitions berisi
  product/vendor/system/system_ext (BoardConfig.mk:104-111), metadata partition dipakai
  (baris 135), `PRODUCT_USE_DYNAMIC_PARTITIONS := true` (device.mk:43).
- Display 1080x2340 (device.mk:20-21), pixel format RGBX_8888 (device.mk:55),
  brightness `/sys/class/backlight/panel0-backlight/brightness`, default 1200, max 4095
  (device.mk:76-78) — masuk akal untuk panel chime.
- Crypto flags lengkap di permukaan: `BOARD_USES_QCOM_FBE_DECRYPTION` +
  `BOARD_USES_METADATA_PARTITION` (BoardConfig.mk:134-135); `TW_INCLUDE_CRYPTO`,
  `TW_INCLUDE_CRYPTO_FBE`, `TW_INCLUDE_FBE_METADATA_DECRYPT` (device.mk:46-48);
  paket `qcom_decrypt` + `qcom_decrypt_fbe` (device.mk:29-31);
  `import /init.recovery.qcom_decrypt.rc` (init.recovery.qcom.rc:28).
- Blob crypto hadir: `android.hardware.keymaster@4.0-service-qti`,
  `android.hardware.keymaster@4.1-service-qti`,
  `android.hardware.gatekeeper@1.0-service-qti`, `qseecomd` di recovery/root/system/bin/;
  libQSEEComAPI, libqtikeymaster4, libkeymasterutils/provision/deviceutils,
  gatekeeper@1.0-impl-qti, librpmb, libspcom, libdiag, libdrm* dll di vendor/lib64/.
  Vintf vendor manifest mendeklarasikan keymaster 4.1 + gatekeeper 1.0.
- Firmware touch hadir untuk dua vendor panel: focaltech_ts_fw(.bin/_TRULY) dan
  novatek nt33672a/nt33672d (tianma/truly/xinli) fw+mp di recovery/root/vendor/firmware/.
  (Nama file blob memang `nt33672a`, bukan NT36672A — itu nama dari vendor blob-nya.)
- Assert citrus,lime,lemon,pomelo,juice,chime (device.mk:37) — sama persis crDroid.
- fstab: logical system/system_ext/product/vendor (ext4+erofs), metadata ext4
  wrappedkey first_stage_mount, userdata f2fs FBE v2 inlinecrypt
  `fileencryption=aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized`,
  keydirectory=/metadata/vold/metadata_encryption. `sysfs_path=.../4804000.ufshc`
  sama persis dengan fstab.qcom crDroid — bukan salah ketik MRT, jangan diubah tanpa bukti device.
- USB controller 4e00000.dwc3 konsisten cmdline (BoardConfig.mk:58) + system.prop:7.
- variant-script.sh memetakan sku citrus/lime/lemon/pomelo ke model/marketname dengan
  fallback resetprop; TW_INCLUDE_RESETPROP=true (device.mk:74).

## 4. Bug per file — FATAL (build gagal / recovery tidak boot / fungsi inti mati di twrp-16.0)

### F1. vendorsetup.sh adalah script OrangeFox dan memutasi source tree — `vendorsetup.sh:38-123`
Seluruh isi di dalam `if [ "$1" = "$FDEVICE" ... ]` mengekspor variabel OF_*/FOX_* yang
tidak dikenal YARP/TWRP (diabaikan, kosmetik), **tetapi baris 103 dan 106-114 menjalankan
`cp -v bootable/recovery/gui/theme/portrait_hdpi/themes/styles/Dark.xml .../style.xml` dan
menulis `navbar.xml` ke dalam tree bootable/recovery**. Di AOSP, vendorsetup.sh di-source
oleh envsetup; di twrp-16.0 path tema portrait_hdpi belum tentu ada → cp gagal/mengotori
tree, dan kalaupun ada, memutasi source bukan cara YARP. Juga `OF_DEFAULT_KEYMASTER_VERSION=4.1`
(baris 65) tidak berlaku di TWRP — pemilihan keymaster 4.0 vs 4.1 harus dipastikan lewat
mekanisme qcom_decrypt TWRP, bukan variabel OF.
**Perbaikan:** hapus vendorsetup.sh dari salinan YARP (atau kosongkan), pindahkan yang
masih relevan (tidak ada yang wajib; TARGET_DEVICE_ALT digantikan assert device.mk:37).

### F2. Modul recovery dari era HIDL/display QCOM kemungkinan tidak ada di manifest twrp-16.0 — `device.mk:24-26, 57-64, 99-105`
`TARGET_RECOVERY_DEVICE_MODULES` meminta `libion`, `vendor.display.config@1.0`,
`vendor.display.config@2.0`, `libdisplayconfig.qti`, `vendor.qti.hardware.vibrator.service/impl`,
`libqtivibratoreffect`, dan namespace `vendor/qcom/opensource/commonsys-intf/display`.
Manifest minimal TWRP tidak membawa vendor QCOM display stack; libion sudah digantikan
dma-buf heap sejak Android 12+ dan HIDL display config dihapus di generasi baru.
`BUILD_BROKEN_MISSING_REQUIRED_MODULES := true` (BoardConfig.mk:138) hanya menoleransi
required-module yang hilang, bukan PRODUCT_PACKAGES/TARGET_RECOVERY_DEVICE_MODULES yang
tidak ditemukan soong — ini kandidat error build pertama.
**Perbaikan:** buang libion + vendor.display.config@1.0/2.0 + libdisplayconfig.qti dari
TARGET_RECOVERY_DEVICE_MODULES dan RECOVERY_LIBRARY_SOURCE_FILES, buang namespace display;
vibrator AIDL dipertahankan hanya jika modulnya ada di twrp-16.0 (cek saat build pertama;
kalau tidak ada, buang sekalian beserta service-nya, haptics bukan fungsi inti).
Belum terbukti modul mana persisnya yang hilang — itu baru ketahuan di build pertama worker VPS.

### F3. patchfstab.sh selalu gagal: file .bak yang dirujuk tidak ada di tree — `recovery/root/system/bin/patchfstab.sh:14,31-34`
Script mensyaratkan `/system/etc/recovery.fstab.bak`; daftar file repo tidak punya file itu
(hanya recovery.fstab + twrp.flags). Jadi setiap boot terenkripsi, script log
"ERROR: ... not found, skip patch" lalu keluar. Konsekuensi: jalur FBE v1 / wrappedkey
untuk ROM lama tidak pernah jalan; yang jalan hanya jalur FBE v2 bawaan fstab.
Untuk MIUI 14.0.2 (FBE v2 + metadata encryption) ini mungkin tidak terasa, tapi script-nya
mati dan memberi rasa aman palsu.
**Perbaikan:** sediakan recovery.fstab.bak (varian fstab FBE v1) **atau** hapus
patchfstab service+script sekalian dan nyatakan dukungan hanya FBE v2. Rekomendasi:
hapus — lebih jujur, dan target Santiago MIUI 14/custom ROM modern semuanya v2.
Jangan mengarang isi fstab v1 tanpa referensi ROM v1.

### F4. Grup dynamic partition = ukuran super penuh — `BoardConfig.mk:104-106`
`BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 8589934592` sama dengan
`BOARD_SUPER_PARTITION_SIZE`. Grup harus super dikurangi overhead metadata (4 MiB):
crDroid memakai 8585740288 dengan komentar eksplisit "(BOARD_SUPER_PARTITION_SIZE - 4MB)".
Untuk `mka recoveryimage` saja ini mungkin tidak meledak, tapi fastbootd/dynamic-partition
resize dan pembuatan super image akan salah/gagal.
**Perbaikan:** `BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 8585740288`.

### F5. earlycon kehilangan satu digit — `BoardConfig.mk:49`
`earlycon=msm_geni_serial,0xa90000`; crDroid (dan alamat GENI serial bengal yang benar)
`0x4a90000`. Dampak: early console mati (debug boot buta), bukan gagal boot.
Klasifikasi fatal-untuk-debug, perbaikan satu karakter. Juga cmdline baris 48
`ttyMSM0,115200n8` tanpa `console=` di depannya — token yatim, tidak berbahaya tapi
menunjukkan cmdline warisan; crDroid memakai `console=ttyMSM0,115200n8`.

### F6. health-hal-2-1 di-start tapi tidak didefinisikan di tree — `init.recovery.qcom.rc:68`
Tidak ada service health-hal-2-1 di DT; di fox_12.1 itu datang dari health HAL HIDL 2.1
AOSP/TWRP. Di Android 16 health HAL sudah AIDL (android.hardware.health-service.*),
nama service HIDL lama kemungkinan tidak ada → `start` gagal (init log error, baterai
mungkin tidak terbaca di UI). **Perbaikan:** hapus baris start, biarkan health service
bawaan twrp-16.0 yang jalan; verifikasi nama service saat build pertama.

### F7. Vibrator service: path binary tidak konsisten — `init.recovery.qcom.rc:37` vs `device.mk:95-96`
Init menjalankan `/system/bin/vendor.qti.hardware.vibrator.service`, sedangkan
RECOVERY_BINARY_SOURCE_FILES mengambil dari `$(TARGET_OUT_VENDOR_EXECUTABLES)/hw/...`
(subdir hw). Kalau hasil copy mendarat di /system/bin/hw/, service tidak ketemu.
Ditambah F2 (modulnya mungkin tidak ada di twrp-16.0).
**Perbaikan:** samakan path, atau buang haptics di build pertama (vibrator POCO M3
Santiago sendiri rusak — jangan jadikan sinyal tes).

### F8. DTB: variabel bernama _DIR tapi menunjuk file, plus --dtb manual + BOARD_INCLUDE_DTB_IN_BOOTIMG — `BoardConfig.mk:75,86-87`
`BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb` padahal prebuilt/dtb adalah
file tunggal 336.523 B, lalu `BOARD_MKBOOTIMG_ARGS += --dtb $(BOARD_PREBUILT_DTBIMAGE_DIR)`.
Di fox_12.1 ini jalan karena --dtb manual. Di build system Android 16,
BOARD_PREBUILT_DTBIMAGE_DIR diperlakukan sebagai direktori berisi *.dtb untuk digabung,
dan BOARD_INCLUDE_DTB_IN_BOOTIMG=true bisa menambahkan --dtb kedua → mkbootimg menerima
argumen --dtb ganda / dtb kosong. **Perbaikan:** pilih satu mekanisme: pertahankan --dtb
manual ke file dan hapus BOARD_INCLUDE_DTB_IN_BOOTIMG, atau pindah dtb ke
prebuilt/dtb.dtb di dalam direktori dan pakai mekanisme bawaan. Rekomendasi yang paling
sedikit berubah: --dtb manual saja. Belum terbukti meledak di twrp-16.0 — verifikasi di
build pertama (cek perintah mkbootimg di log).

### F9. PLATFORM_VERSION/SECURITY_PATCH spoof di product makefile — `device.mk:49-52`
`PLATFORM_SECURITY_PATCH := 2099-12-31`, `PLATFORM_VERSION := 99.87.36` adalah hack era
fox_12.1 agar keymaster tidak menolak dekripsi karena anti-rollback. Di Android 16
variabel ini makin dikunci build system (readonly/validasi format versi) dan
`BOARD_AVB_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)` (BoardConfig.mk:91)
akan menghasilkan rollback index tahun 2099. Risiko: error build, atau lolos tapi
mengacaukan AVB footer recovery. **Perbaikan:** jangan tebak — build pertama coba tanpa
spoof; kalau dekripsi gagal karena keymaster, pakai mekanisme spoof yang didukung
twrp-16.0 (cek vendor/twrp config saat sync). Ini titik yang harus diverifikasi worker
build, bukan diputuskan dari audit teks.

### F10. PRODUCT_SHIPPING_API_LEVEL 29 + vintf target-level 5 / sepolicy 30.0 — `device.mk:34`, `recovery/root/vendor/etc/vintf/manifest.xml`
Tree membawa manifest vendor Android 11 utuh (target-level 5, sepolicy 30.0, puluhan HAL
yang tidak ada di recovery: audio, camera, radio, gnss, dll) dan framework manifest
system-sdk 28-31. Di recovery ini biasanya hanya dipakai hwservicemanager untuk
keymaster/gatekeeper, tapi di Android 16 vintf check bisa menolak manifest setua ini
atau HIDL service manager sudah tidak ada. Blob keymaster/gatekeeper HIDL 4.1/1.0 juga
ter-link ke libhidl* generasi lama.
**Ini risiko crypto terbesar dan tidak bisa diputuskan dari audit teks:** apakah
twrp-16.0 masih menyediakan HIDL runtime + qcom_decrypt yang cocok dengan blob ini.
Kalau tidak, dekripsi FBE tidak akan jalan berapa pun flag-nya benar, dan solusinya
bukan di DT ini saja (perlu blob keymaster yang lebih baru dari firmware, atau terima
recovery tanpa dekripsi untuk build pertama).

### F11. External SD menunjuk mmcblk0 — `recovery/root/system/etc/twrp.flags` baris /sdcard1
`/sdcard1 vfat /dev/block/mmcblk0p1 /dev/block/mmcblk0`. Di chime eMMC internal adalah
mmcblk0; kartu SD eksternal umumnya mmcblk1. Entri ini menunjuk partisi pertama eMMC
internal sebagai "External Storage" yang bisa di-wipe dari GUI — salah dan berbahaya.
`/usb_otg /dev/block/sdg1` juga tebakan huruf drive. **Perbaikan:** sdcard1 →
mmcblk1p1/mmcblk1; usb_otg biarkan tapi sadari bisa bergeser tergantung perangkat USB.
Catatan: nomor mmcblk eksternal belum terverifikasi dari device Santiago — verifikasi
dari recovery lama/stock sebelum flash (mis. `ls /dev/block/mmcblk*`).

### F12. USB init custom tidak punya handler `none` untuk configfs — `recovery/root/init.recovery.usb.rc`, `device.mk:70`
TW_EXCLUDE_DEFAULT_USB_INIT=true + rc custom. Handler `sys.usb.config=none` hanya jalan
saat `sys.usb.configfs=0`, padahal rc sendiri set configfs=1 di `on init`. Akibat:
pindah konfigurasi (mtp,adb ↔ adb ↔ fastboot) mencoba rm/symlink function saat gadget
masih ter-bind ke UDC → bisa gagal, MTP/adb/fastbootd macet sampai reboot.
Juga tidak ada handler `mtp` saja dan `sideload` (TWRP memakai adb untuk sideload,
jadi mungkin aman), dan trigger fastboot menduplikasi mkdir/mount functionfs.
**Perbaikan:** tambah handler none untuk configfs=1 (tulis UDC "none" dulu), atau
matikan TW_EXCLUDE_DEFAULT_USB_INIT dan pakai usb init bawaan twrp-16.0 kalau sudah
mendukung configfs bengal. Rekomendasi build pertama: pakai bawaan TWRP, lebih sedikit
yang bisa salah; custom rc ini warisan fox_12.1.

## 5. Bug kosmetik / risiko menengah

- **K1.** `TW_THEME := portrait_hdpi` (device.mk:67): tema TWRP generasi baru mungkin
  sudah tidak memakai nama ini; kalau tema tidak ditemukan build/UI bisa fallback.
  Verifikasi nama tema di bootable/recovery twrp-16.0 saat sync. (vendorsetup F1 juga
  mengasumsikan path tema ini.)
- **K2.** Flag warisan yang kemungkinan diabaikan twrp-16.0: `TW_USE_TOOLBOX` (device.mk:73,
  toolbox sudah lama diganti toybox), `TW_EXCLUDE_APEX` (83), `TW_FRAMERATE` (84),
  `ENABLE_CPUSETS/ENABLE_SCHEDBOOST` (BoardConfig.mk:33-34), `TW_INCLUDE_PYTHON`
  (BoardConfig.mk:141 — di TWRP baru python untuk ABX mungkin sudah bawaan/berbeda nama).
  Diabaikan ≠ fatal, tapi jangan kaget kalau tidak berpengaruh.
- **K3.** `TARGET_2ND_ARCH_VARIANT := armv8-a` (BoardConfig.mk:27) untuk ABI armeabi-v7a;
  crDroid sama, jadi warisan umum bengal — biarkan.
- **K4.** Assert memasukkan `juice` dan `chime` (device.mk:37): juice adalah nama keluarga
  di beberapa ROM; zip bisa terpasang di device juice lain yang bukan chime persis.
  Sama dengan crDroid, risiko diterima upstream; untuk build pribadi Santiago aman.
- **K5.** `PRODUCT_MODEL := SM6115`, marketname SM6115 (twrp_chime.mk:34, system.prop:2):
  kosmetik, variant-script menimpa saat boot. variant-script juga menimpa
  ro.product.board jadi codename varian (citrus/lime) — bisa membingungkan assert zip
  yang mengharapkan chime/juice.
- **K6.** AVB: testkey RSA4096 + `--flag 2` (BoardConfig.mk:90-96) standar TWRP;
  rollback index ikut F9. Tidak ada BOARD_DTBOIMG_PARTITION_SIZE (crDroid: 16777216)
  dan tidak ada BOARD_SUPER_PARTITION_METADATA_DEVICE — tambahkan dtbo size untuk
  kelengkapan, metadata device default-nya super.
- **K7.** `androidboot.selinux=permissive` (BoardConfig.mk:59): umum di recovery,
  sadari saja. `ro.adb.secure=0` (system.prop:14): adb tanpa otorisasi di recovery.
- **K8.** ueventd.qcom.rc: `firmware_directories /vendor/firmware_mnt/image/` saja —
  firmware touch ada di /vendor/firmware/ dan tidak ada di daftar ueventd. Kernel
  firmware loader punya path bawaan, dan tree ini terbukti jalan di OF, jadi ini
  catatan verifikasi (touch panel varian mana yang butuh firmware dari ramdisk),
  bukan vonis bug. Isi ueventd juga warisan generik QCOM (banyak node tidak relevan).
- **K9.** twrp.flags: /data tidak punya flag display/backup eksplisit; /metadata
  backup=0 wrappedkey; /firmware vfat modem tanpa backup; daftar partisi
  bootloader/EFS lengkap. /cust ada. Tidak ada /odm (logical odm tidak ada di super
  chime — benar). Cache ext4 saja di twrp.flags padahal fstab mengizinkan f2fs.
- **K10.** fstab tidak ada entri odm/odm_dlkm/vendor_dlkm padahal BOARD_ROOT_EXTRA_FOLDERS
  membuatnya (BoardConfig.mk:113-121) — folder kosong, tidak fatal.
- **K11.** overrideprops.sh menolkan ro.*.build.date.utc — workaround ARB OrangeFox;
  di TWRP tidak jelas perlu, bisa mengganggu pemeriksaan tanggal OTA. Kandidat hapus
  bersama F1/F3.
- **K12.** `TW_NO_SCREEN_BLANK := true` (device.mk:82) + brightness default 1200/4095:
  layar tidak blank di recovery, boros baterai, bukan bug.
- **K13.** Keymaster 4.0 dan 4.1 dua-duanya dibawa; yang start ditentukan qcom_decrypt.
  Di OF dipaksa 4.1 lewat vendorsetup (F1). Di YARP harus dipastikan 4.1 yang jalan
  untuk MIUI 14.0.2, kalau tidak dekripsi gagal diam-diam.

### 5.3 Kernel prebuilt vs Valeryn
Rekomendasi: **build pertama pakai prebuilt MRT apa adanya** (kernel Image 36,8 MB +
dtb + dtbo pasangan dari tree yang sama, terbukti boot sebagai OF di chime).
Alasan: satu variabel berubah (basis twrp-16.0) — kalau gagal boot, jelas bukan kernel.
Valeryn 4.19.325 (Image.gz + dtb/dtbo citrus/lime dari zip AK3) adalah fase dua:
perlu ganti BOARD_KERNEL_IMAGE_NAME ke Image.gz, pastikan dtb/dtbo pasangan Valeryn
dipakai utuh (jangan campur dtbo MRT), pakai varian vanilla (bukan BakaSU/SukiSU —
root hook di recovery tidak perlu dan menambah permukaan gagal), dan sadari kernel
custom bisa mengubah perilaku touch/brightness/crypto blob. Versi kernel prebuilt MRT
**belum terverifikasi** (blocker §0) — jangan klaim versi apa pun sampai biner boleh
diinspeksi atau recovery hasil build boot dan `uname` terbaca.

## 6. Perbaikan yang siap diterapkan ke salinan `device/xiaomi/chime/` (menunggu izin §0)

1. Hapus `vendorsetup.sh` (F1). Product sudah `twrp_chime`, tidak perlu rename apa pun.
2. device.mk: buang libion, vendor.display.config@1.0/2.0, libdisplayconfig.qti dari
   TARGET_RECOVERY_DEVICE_MODULES + RECOVERY_LIBRARY_SOURCE_FILES; buang namespace
   `vendor/qcom/opensource/commonsys-intf/display` (F2). Vibrator: buang di build
   pertama atau samakan path binary-nya (F7).
3. Hapus patchfstab service+script, nyatakan FBE v2 only (F3). Sekalian nilai
   overrideprops (K11).
4. `BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 8585740288` (F4).
5. earlycon `0x4a90000`, cmdline `console=ttyMSM0,115200n8` (F5).
6. Hapus `start health-hal-2-1` (F6).
7. DTB satu mekanisme: --dtb manual saja, hapus BOARD_INCLUDE_DTB_IN_BOOTIMG (F8),
   verifikasi perintah mkbootimg di log build pertama.
8. PLATFORM_VERSION/SECURITY_PATCH spoof: putuskan dari hasil build pertama +
   isi vendor/twrp twrp-16.0, jangan asal hapus/pertahankan (F9).
9. twrp.flags sdcard1 → mmcblk1p1/mmcblk1 setelah verifikasi di device (F11).
10. USB: coba init bawaan TWRP dulu (matikan TW_EXCLUDE_DEFAULT_USB_INIT + hapus
    init.recovery.usb.rc) atau tambah handler none configfs (F12).
11. Tambah BOARD_DTBOIMG_PARTITION_SIZE := 16777216 (K6).
12. Pertahankan: assert, brightness, crypto flags, blob, firmware touch, fstab,
    partisi recovery/boot 128 MiB, header v2, prebuilt kernel/dtb/dtbo MRT.

## 7. Crypto: jalan atau tidak?

Menurut bukti teks: **konfigurasi dekripsi FBE v2 + metadata encryption lengkap dan
koheren** (flags, qcom_decrypt, blob keymaster 4.1/gatekeeper 1.0/qseecomd, fstab
wrappedkey, system.prop dm-default-key v2). Itu konfigurasi yang sama yang membuat OF
bisa dekripsi di chime pada basis fox_12.1.
Yang **belum terbukti** untuk twrp-16.0: (a) qcom_decrypt/qcom_decrypt_fbe masih ada
dan cocok di manifest YARP; (b) HIDL runtime Android 16 masih menjalankan blob
keymaster/gatekeeper lama (F10); (c) spoof versi/patch masih diperlukan/diterima (F9);
(d) keymaster 4.1 yang terpilih, bukan 4.0 (K13). Jadi: **peluang dekripsi jalan ada,
tapi ini risiko nomor satu build ini dan hanya bisa dibuktikan di device** (dengan
backup boot+dtbo+recovery dulu, dan tanpa mengandalkan fastboot boot — ABL Santiago
terbukti tidak punya handler-nya).

## 8. Sisa risiko & yang belum terbukti

- Versi/asal prebuilt kernel, dtb, dtbo MRT (blocker inspeksi biner §0).
- Modul persis yang hilang di twrp-16.0 (F2, F6, F7, K1) — ketahuan di build pertama.
- Crypto di Android 16 (F10, §7).
- Nomor mmcblk SD eksternal (F11) dan huruf drive USB-OTG.
- Apakah `aosp_base.mk` (twrp_chime.mk:22) masih jalur yang benar di twrp-16.0 atau
  YARP mengharapkan base lain — cek contoh device tree TWRP-Test saat sync.
- Touch firmware path (K8) untuk varian panel Santiago (FT8719/NT36672A).
- Salinan DT siap-build belum dibuat (blocker §0) — butuh izin eksplisit Santiago
  untuk memproses/menyalin isi repo MRT, baru §6 diterapkan.
