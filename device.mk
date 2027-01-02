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

# The shared SM8635 config disables Bypass Charging by default. UKE has
# its own IChargingControl implementation backed by smart_chg.
$(call soong_config_set_bool,lineage_health,charging_control_supports_bypass,true)

# UKE implements the Lineage charging-control AIDL on top of smart_chg.
# Replace the common sysfs toggle service to avoid a duplicate
# IChargingControl/default registration.
PRODUCT_PACKAGES -= vendor.lineage.health-service.default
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

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Inherit the proprietary files
$(call inherit-product, vendor/xiaomi/uke/uke-vendor.mk)

# High touch polling rate support
PRODUCT_PACKAGES += \
    vendor.lineage.touch-service.uke

# Display
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/display/display_settings.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/display_settings.xml

# Recovery touchscreen
PRODUCT_PACKAGES += \
    recovery_touch_thp \
    init.recovery.qcom.rc

# Recovery has no ODM mount. The THP runtime libraries are staged in its
# system tree, where the recovery dynamic linker can resolve them.
PRODUCT_COPY_FILES += \
    $(foreach lib,libtensorflowlite_touch_c libtouchreport libtouchsensor, \
        vendor/xiaomi/sm8635-common/proprietary/odm/lib64/$(lib).so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib64/$(lib).so)

# NT36532 firmware is requested by the kernel driver during probe.
PRODUCT_COPY_FILES += \
    $(foreach panel,csot tm, \
        vendor/xiaomi/uke/proprietary/odm/firmware/novatek_nt36532_o82_fw_$(panel).bin:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/novatek_nt36532_o82_fw_$(panel).bin)

# libtouchreport opens THP configs and TFLite models by absolute path
# under /odm/firmware. Recovery does not mount the ODM partition, so stage
# them at that exact path in the recovery ramdisk.
PRODUCT_COPY_FILES += \
    $(foreach file,o82_nova_thp_config.ini o82_nova_tm_thp_config.ini film_model.tflite glove_model.tflite palm_check.tflite water_check.tflite, \
        vendor/xiaomi/uke/proprietary/odm/firmware/$(file):$(TARGET_COPY_OUT_RECOVERY)/root/odm/firmware/$(file))

# SKU-specific stock model and attestation properties
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/odm/ukein_model.prop:$(TARGET_COPY_OUT_ODM)/etc/ukein_model.prop \
    $(DEVICE_PATH)/configs/odm/ukepgl_model.prop:$(TARGET_COPY_OUT_ODM)/etc/ukepgl_model.prop

PRODUCT_PACKAGES += \
    init.uke.identity.rc
