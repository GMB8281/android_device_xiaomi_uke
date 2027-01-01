// SPDX-License-Identifier: Apache-2.0

#define LOG_TAG "vendor.lineage.health-service.uke"

#include "ChargingControl.h"

#include <android-base/file.h>
#include <android-base/logging.h>
#include <android-base/parseint.h>
#include <android-base/strings.h>

#include <cstdint>
#include <limits>
#include <string>

using android::base::ParseInt;
using android::base::ReadFileToString;
using android::base::Trim;
using android::base::WriteStringToFile;

namespace aidl {
namespace vendor {
namespace lineage {
namespace health {

static constexpr const char* kSmartChgPath = "/sys/class/qcom-battery/smart_chg";
static constexpr const char* kCapacityPath = "/sys/class/power_supply/battery/capacity";
static constexpr uint32_t kSmartChgEnable = 1u << 0;
static constexpr uint32_t kSmartChgNavigation = 1u << 1;
static constexpr int kSocLimitShift = 16;

static bool readSmartChgValue(uint32_t* value) {
    std::string buffer;
    int parsed = 0;
    if (!ReadFileToString(kSmartChgPath, &buffer)
            || !ParseInt(Trim(buffer), &parsed, 0, std::numeric_limits<int>::max())) {
        return false;
    }
    *value = static_cast<uint32_t>(parsed);
    return true;
}

ndk::ScopedAStatus ChargingControl::getChargingEnabled(bool* _aidl_return) {
    std::lock_guard<std::mutex> lock(mLock);
    uint32_t value = 0;
    if (!readSmartChgValue(&value)) {
        PLOG(ERROR) << "Failed to read " << kSmartChgPath;
        return ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION);
    }

    // Bit zero is set while smart_chg is holding charging at the current SOC.
    *_aidl_return = (value & kSmartChgEnable) == 0;
    return ndk::ScopedAStatus::ok();
}

ndk::ScopedAStatus ChargingControl::setChargingEnabled(bool enabled) {
    std::lock_guard<std::mutex> lock(mLock);
    uint32_t value = kSmartChgNavigation;

    if (!enabled) {
        std::string buffer;
        int soc = 0;
        if (!ReadFileToString(kCapacityPath, &buffer)
                || !ParseInt(Trim(buffer), &soc, 1, 100)) {
            LOG(ERROR) << "Failed to read a valid battery capacity";
            return ndk::ScopedAStatus::fromExceptionCode(EX_ILLEGAL_STATE);
        }
        value |= kSmartChgEnable | (static_cast<uint32_t>(soc) << kSocLimitShift);
    }

    if (!WriteStringToFile(std::to_string(value), kSmartChgPath)) {
        PLOG(ERROR) << "Failed to write " << kSmartChgPath;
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
    *_aidl_return = static_cast<int>(ChargingControlSupportedMode::TOGGLE)
            | static_cast<int>(ChargingControlSupportedMode::BYPASS);
    return ndk::ScopedAStatus::ok();
}

}
}
}
}
