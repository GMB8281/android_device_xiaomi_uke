/*
 * SPDX-FileCopyrightText: The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */

#define LOG_TAG "vendor.lineage.health-service.uke"

#include "ChargingControl.h"

#include <android-base/file.h>
#include <android-base/logging.h>
#include <android-base/parseint.h>
#include <android-base/strings.h>

#include <cstdint>
#include <string>

using android::base::ParseInt;
using android::base::ReadFileToString;
using android::base::Trim;
using android::base::WriteStringToFile;

namespace aidl {
namespace vendor {
namespace lineage {
namespace health {

namespace {

constexpr char kSmartChgPath[] = "/sys/class/qcom-battery/smart_chg";
constexpr char kCapacityPath[] = "/sys/class/power_supply/battery/capacity";

constexpr uint32_t kSmartChgEnable = 1u << 0;
constexpr uint32_t kSmartChgNavigation = 1u << 1;
constexpr int kSocLimitShift = 16;
constexpr int kMinSocLimit = 1;
constexpr int kMaxSocLimit = 100;

bool ReadSmartChgValue(uint32_t* value) {
    std::string contents;
    int parsed = 0;

    if (!ReadFileToString(kSmartChgPath, &contents) ||
        !ParseInt(Trim(contents), &parsed) || parsed < 0) {
        PLOG(ERROR) << "Failed to read or parse " << kSmartChgPath;
        return false;
    }

    *value = static_cast<uint32_t>(parsed);
    return true;
}

}  // namespace

ndk::ScopedAStatus ChargingControl::getChargingEnabled(bool* _aidl_return) {
    std::lock_guard<std::mutex> lock(mLock);

    uint32_t value = 0;
    if (!ReadSmartChgValue(&value)) {
        return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
    }

    const uint32_t mode = value & (kSmartChgEnable | kSmartChgNavigation);
    if (mode == kSmartChgNavigation) {
        *_aidl_return = true;
        return ndk::ScopedAStatus::ok();
    }

    if (mode == (kSmartChgEnable | kSmartChgNavigation)) {
        const uint32_t socLimit = value >> kSocLimitShift;
        if (socLimit >= kMinSocLimit && socLimit <= kMaxSocLimit) {
            *_aidl_return = false;
            return ndk::ScopedAStatus::ok();
        }
    }

    LOG(ERROR) << "Unexpected smart_chg state: " << value;
    return ndk::ScopedAStatus::fromExceptionCode(EX_ILLEGAL_STATE);
}

ndk::ScopedAStatus ChargingControl::setChargingEnabled(bool enabled) {
    std::lock_guard<std::mutex> lock(mLock);

    uint32_t value = kSmartChgNavigation;
    if (!enabled) {
        std::string contents;
        int soc = 0;
        if (!ReadFileToString(kCapacityPath, &contents) ||
            !ParseInt(Trim(contents), &soc, kMinSocLimit, kMaxSocLimit)) {
            LOG(ERROR) << "Failed to read a valid battery capacity from " << kCapacityPath;
            return ndk::ScopedAStatus::fromExceptionCode(EX_ILLEGAL_STATE);
        }

        value |= kSmartChgEnable | (static_cast<uint32_t>(soc) << kSocLimitShift);
    }

    if (!WriteStringToFile(std::to_string(value), kSmartChgPath)) {
        PLOG(ERROR) << "Failed to write " << value << " to " << kSmartChgPath;
        return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
    }

    return ndk::ScopedAStatus::ok();
}

ndk::ScopedAStatus ChargingControl::getChargingDeadline(int64_t* /* _aidl_return */) {
    return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
}

ndk::ScopedAStatus ChargingControl::setChargingDeadline(int64_t /* deadline */) {
    return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
}

ndk::ScopedAStatus ChargingControl::getChargingLimit(ChargingLimitInfo* /* _aidl_return */) {
    return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
}

ndk::ScopedAStatus ChargingControl::setChargingLimit(const ChargingLimitInfo& /* limit */) {
    return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
}

ndk::ScopedAStatus ChargingControl::getSupportedMode(int* _aidl_return) {
    *_aidl_return = static_cast<int>(ChargingControlSupportedMode::TOGGLE) |
                    static_cast<int>(ChargingControlSupportedMode::BYPASS);
    return ndk::ScopedAStatus::ok();
}

}  // namespace health
}  // namespace lineage
}  // namespace vendor
}  // namespace aidl
