/*
 * SPDX-FileCopyrightText: The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */

#pragma once

#include <aidl/vendor/lineage/health/BnChargingControl.h>
#include <aidl/vendor/lineage/health/ChargingControlSupportedMode.h>
#include <aidl/vendor/lineage/health/ChargingLimitInfo.h>

#include <mutex>

namespace aidl {
namespace vendor {
namespace lineage {
namespace health {

class ChargingControl : public BnChargingControl {
  public:
    ndk::ScopedAStatus getChargingEnabled(bool* _aidl_return) override;
    ndk::ScopedAStatus setChargingEnabled(bool enabled) override;
    ndk::ScopedAStatus getChargingDeadline(int64_t* _aidl_return) override;
    ndk::ScopedAStatus setChargingDeadline(int64_t deadline) override;
    ndk::ScopedAStatus getChargingLimit(ChargingLimitInfo* _aidl_return) override;
    ndk::ScopedAStatus setChargingLimit(const ChargingLimitInfo& limit) override;
    ndk::ScopedAStatus getSupportedMode(int* _aidl_return) override;

  private:
    std::mutex mLock;
    // smart_chg readback is not reliable on UKE; track the last successful
    // command instead of interpreting the PMIC GLINK readback as a mode.
    bool mChargingEnabled = true;
};

}  // namespace health
}  // namespace lineage
}  // namespace vendor
}  // namespace aidl
