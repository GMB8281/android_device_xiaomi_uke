#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/uke
KERNEL_PATH := $(DEVICE_PATH)-kernel

# Hardware feature declarations
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml

# Inherit from the common OEM chipset makefile.
$(call inherit-product, device/xiaomi/sm8635-common/common.mk)

# UKE provides its own IChargingControl service.
PRODUCT_PACKAGES := $(filter-out vendor.lineage.health-service.default,$(PRODUCT_PACKAGES))
PRODUCT_PACKAGES += \
    vendor.lineage.health-service.uke

# Overlays
PRODUCT_PACKAGES += \
    FrameworksResUke \
    SettingsProviderResUke \
    WifiOverlayUke

# UKE-specific network tuning
PRODUCT_PACKAGES += \
    init.uke.network.rc

# Recovery Touch THP
PRODUCT_PACKAGES += \
    init.recovery.uke.rc \
    recovery_touch_thp

PRODUCT_COPY_FILES += \
    vendor/xiaomi/uke/proprietary/odm/lib64/libtensorflowlite_touch_c.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib64/libtensorflowlite_touch_c.so \
    vendor/xiaomi/sm8635-common/proprietary/odm/lib64/libtouchreport.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib64/libtouchreport.so \
    vendor/xiaomi/sm8635-common/proprietary/odm/lib64/libtouchsensor.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib64/libtouchsensor.so

# The NT36532 downloads its firmware during probe; recovery does not mount /odm.
PRODUCT_COPY_FILES += \
    $(foreach panel,csot tm, \
        vendor/xiaomi/uke/proprietary/odm/firmware/novatek_nt36532_o82_fw_$(panel).bin:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/novatek_nt36532_o82_fw_$(panel).bin)

PRODUCT_COPY_FILES += \
    $(foreach file,o82_nova_thp_config.ini o82_nova_tm_thp_config.ini film_model.tflite glove_model.tflite palm_check.tflite water_check.tflite, \
        vendor/xiaomi/uke/proprietary/odm/firmware/$(file):$(TARGET_COPY_OUT_RECOVERY)/root/vendor/odm/firmware/$(file))

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Inherit the proprietary files
$(call inherit-product, vendor/xiaomi/uke/uke-vendor.mk)

# Display
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/display/display_settings.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/display_settings.xml

# SKU-specific stock model and attestation properties
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/odm/ukein_model.prop:$(TARGET_COPY_OUT_ODM)/etc/ukein_model.prop \
    $(DEVICE_PATH)/configs/odm/ukepgl_model.prop:$(TARGET_COPY_OUT_ODM)/etc/ukepgl_model.prop

PRODUCT_PACKAGES += \
    init.uke.identity.rc
