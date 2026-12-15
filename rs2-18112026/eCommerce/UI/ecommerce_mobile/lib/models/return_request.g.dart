// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'return_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReturnRequest _$ReturnRequestFromJson(Map<String, dynamic> json) =>
    ReturnRequest(
      id: (json['id'] as num?)?.toInt(),
      orderItemId: (json['orderItemId'] as num?)?.toInt(),
      userId: (json['userId'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt(),
      reason: json['reason'] as String?,
      returnDate: json['returnDate'] == null
          ? null
          : DateTime.parse(json['returnDate'] as String),
      status: (json['status'] as num?)?.toInt(),
      productName: json['productName'] as String?,
      orderNumber: json['orderNumber'] as String?,
      orderedQuantity: (json['orderedQuantity'] as num?)?.toInt(),
      refundAmount: (json['refundAmount'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ReturnRequestToJson(ReturnRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderItemId': instance.orderItemId,
      'userId': instance.userId,
      'quantity': instance.quantity,
      'reason': instance.reason,
      'returnDate': instance.returnDate?.toIso8601String(),
      'status': instance.status,
      'productName': instance.productName,
      'orderNumber': instance.orderNumber,
      'orderedQuantity': instance.orderedQuantity,
      'refundAmount': instance.refundAmount,
    };
