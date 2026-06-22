import 'package:onest_router_solution/core/constants/app_constants.dart';
import 'package:onest_router_solution/data/drivers/asus_driver.dart';
import 'package:onest_router_solution/data/drivers/generic_driver.dart';
import 'package:onest_router_solution/data/drivers/huawei_driver.dart';
import 'package:onest_router_solution/data/drivers/openwrt_driver.dart';
import 'package:onest_router_solution/data/drivers/router_driver.dart';
import 'package:onest_router_solution/data/drivers/tplink_ax_driver.dart';
import 'package:onest_router_solution/data/drivers/tplink_old_driver.dart';
import 'package:onest_router_solution/data/models/fingerprint_result_model.dart';

/// Selects the appropriate [RouterDriver] implementation based on the
/// fingerprinting result.
///
/// Selection priority:
///   1. Low / none confidence → [GenericDriver]
///   2. TP-Link + AX flag     → [TplinkAxDriver]
///   3. TP-Link (other)       → [TplinkOldDriver]
///   4. ASUS                  → [AsusDriver]
///   5. Huawei                → [HuaweiDriver]
///   6. OpenWrt               → [OpenwrtDriver]
///   7. Everything else       → [GenericDriver]
class DriverRegistry {
  const DriverRegistry._();

  /// Returns a [RouterDriver] matched to the given [fingerprint].
  static RouterDriver select(FingerprintResultModel fingerprint) {
    // Unknown or very low confidence → use generic fallback.
    if (fingerprint.confidence == AppConstants.confidenceNone) {
      return GenericDriver();
    }

    final brand = fingerprint.brand.toLowerCase();

    switch (brand) {
      case AppConstants.brandTpLink:
        if (fingerprint.isAxSeries) return TplinkAxDriver();
        return TplinkOldDriver();

      case AppConstants.brandAsus:
        return AsusDriver();

      case AppConstants.brandHuawei:
        return HuaweiDriver();

      case AppConstants.brandOpenwrt:
        return OpenwrtDriver();

      case AppConstants.brandMikrotik:
      case AppConstants.brandNetgear:
      // MikroTik / Netgear not yet specialised — use generic.
        return GenericDriver();

      default:
        return GenericDriver();
    }
  }
}
