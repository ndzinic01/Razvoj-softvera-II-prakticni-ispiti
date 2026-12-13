import 'package:json_annotation/json_annotation.dart';

part 'coupon.g.dart';


@JsonSerializable()
class Coupon {
  final int? id;
  final String? code;
  final String? description;
  final double? discountPercentage;
  final DateTime? fromDate;
  final DateTime? toDate;
  final int? maxUsage;
  final bool? isActive;

Coupon({
  this.id,
  this.code,
  this.description,
  this.discountPercentage,
  this.fromDate,
  this.toDate,
  this.maxUsage,
  this.isActive
});

factory Coupon.fromJson(Map<String,dynamic> json) => _$CouponFromJson(json);

Map<String, dynamic> toJson() => _$CouponToJson(this);

}