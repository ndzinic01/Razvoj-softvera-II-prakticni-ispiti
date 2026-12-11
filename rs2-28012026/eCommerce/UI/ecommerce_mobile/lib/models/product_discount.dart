
import 'package:json_annotation/json_annotation.dart';

part 'product_discount.g.dart';


@JsonSerializable()
class ProductDiscount {
  final int? id;
  final int? productId;
  final double? discount;
  final DateTime? fromDate;
  final DateTime? toDate;
  

ProductDiscount({
  this.id,
  this.productId,
  this.discount,
  this.fromDate,
  this.toDate,
});

factory ProductDiscount.fromJson(Map<String,dynamic> json) => _$ProductDiscountFromJson(json);

Map<String, dynamic> toJson() => _$ProductDiscountToJson(this);

}