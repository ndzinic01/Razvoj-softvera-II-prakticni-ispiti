import 'package:json_annotation/json_annotation.dart';

part 'product_discount.g.dart';

@JsonSerializable()
class ProductDiscount {
  final int? id;
  final DateTime? fromDate;
  final DateTime? toDate;
  final double? discount;
  final int? productId;

ProductDiscount({
  this.id,
  this.fromDate,
  this.toDate,
  this.discount,
  this.productId,
});

factory ProductDiscount.fromJson(Map<String,dynamic> json) => _$ProductDiscountFromJson(json);

Map<String, dynamic> toJson() => _$ProductDiscountToJson(this);

}