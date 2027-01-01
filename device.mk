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

# SKU-specific stock model and attestation properties
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/odm/ukein_model.prop:$(TARGET_COPY_OUT_ODM)/etc/ukein_model.prop \
    $(DEVICE_PATH)/configs/odm/ukepgl_model.prop:$(TARGET_COPY_OUT_ODM)/etc/ukepgl_model.prop

PRODUCT_PACKAGES += \
    init.uke.identity.rc
