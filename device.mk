#
# Copyright 2018 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

LOCAL_PATH := device/xiaomi/chime

# Display
TARGET_SCREEN_HEIGHT := 2340
TARGET_SCREEN_WIDTH := 1080

# Namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Packages
PRODUCT_PACKAGES += \
    qcom_decrypt \
    qcom_decrypt_fbe

# qseecomd/keymaster blobs need libion, not in the ramdisk by default
TARGET_RECOVERY_DEVICE_MODULES += libion
TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libion.so

# API level
PRODUCT_SHIPPING_API_LEVEL := 29

# Device assertions
TARGET_OTA_ASSERT_DEVICE := citrus,lime,lemon,pomelo,juice,chime

# Vendor partition
TARGET_COPY_OUT_VENDOR := vendor

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Crypto settings
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
PLATFORM_SECURITY_PATCH := 2099-12-31
PLATFORM_VERSION := 99.87.36
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)

# Recovery settings
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab

# TWRP specific flags
TW_THEME := portrait_hdpi
RECOVERY_SDCARD_ON_DATA := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TARGET_RECOVERY_QCOM_RTC_FIX := true
TW_EXTRA_LANGUAGES := true
TW_INCLUDE_NTFS_3G := true
TW_USE_TOOLBOX := true
TW_INCLUDE_RESETPROP := true
TW_INPUT_BLACKLIST := hbtp_vm
TW_BRIGHTNESS_PATH := /sys/class/backlight/panel0-backlight/brightness
TW_DEFAULT_BRIGHTNESS := 1200
TW_MAX_BRIGHTNESS := 4095
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
TARGET_USES_MKE2FS := true
TW_NO_SCREEN_BLANK := true
TW_EXCLUDE_APEX := true
TW_FRAMERATE := 60
TW_INCLUDE_FASTBOOTD := true

# System properties override
TW_OVERRIDE_SYSTEM_PROPS := \
    "ro.vendor.build.fingerprint=ro.vendor.build.fingerprint;ro.build.fingerprint=ro.vendor.build.fingerprint;ro.system.build.fingerprint=ro.vendor.build.fingerprint;ro.product.build.fingerprint=ro.vendor.build.fingerprint;ro.build.version.incremental=ro.vendor.build.version.incremental"
TW_OVERRIDE_PROPS_ADDITIONAL_PARTITIONS := "/product /vendor"
TW_SYSTEM_BUILD_PROP_ADDITIONAL_PATHS := "etc/build.prop"


PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    persist.sys.timezone=Asia/Jakarta \
    sys.usb.controller=4e00000.dwc3 \
    sys.usb.configfs=1 \
    service.adb.root=1 \
    vendor.gatekeeper.disable_spu=true \
    fbe.metadata.wrappedkey=true
