import 'package:json_annotation/json_annotation.dart';
part 'return_request.g.dart';


@JsonSerializable()
class ReturnRequest {
  final int? id;
  final int? orderItemId;
  final int? userId;
  final int? quantity;
  final String? reason;
  final DateTime? returnDate;
  final int? status;
  final String? productName;
  final String? orderNumber;
  final int? orderedQuantity;
  final double? refundAmount;
  

ReturnRequest({
  this.id,
  this.orderItemId,
  this.userId,
  this.quantity,
  this.reason,
  this.returnDate,
  this.status,
  this.productName,
  this.orderNumber,
  this.orderedQuantity,
  this.refundAmount
});

factory ReturnRequest.fromJson(Map<String,dynamic> json) => _$ReturnRequestFromJson(json);

Map<String, dynamic> toJson() => _$ReturnRequestToJson(this);

}