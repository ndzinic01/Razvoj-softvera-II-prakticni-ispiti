import 'package:ecommerce_mobile/providers/base_provider.dart';

import '../models/coupon_usage.dart';

class CouponUsageProvider extends BaseProvider<CouponUsage> {
  CouponUsageProvider() : super("CouponUsages");

  @override
  CouponUsage fromJson(data) {
    return CouponUsage.fromJson(data);
  }
}
