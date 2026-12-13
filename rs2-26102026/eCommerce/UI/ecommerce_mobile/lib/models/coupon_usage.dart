
import 'package:json_annotation/json_annotation.dart';

part 'coupon_usage.g.dart';


@JsonSerializable()
class CouponUsage {
  final int? id;
  final int? couponId;
  final int? userId;
  final DateTime? usageDate;
  final double? discountAmount;

CouponUsage({
  this.id,
  this.couponId,
  this.userId,
  this.usageDate,
  this.discountAmount
});

factory CouponUsage.fromJson(Map<String,dynamic> json) => _$CouponUsageFromJson(json);

Map<String, dynamic> toJson() => _$CouponUsageToJson(this);

}