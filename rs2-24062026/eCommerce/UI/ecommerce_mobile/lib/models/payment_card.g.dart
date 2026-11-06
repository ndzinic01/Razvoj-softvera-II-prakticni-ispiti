// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentCard _$PaymentCardFromJson(Map<String, dynamic> json) => PaymentCard(
  id: (json['id'] as num?)?.toInt(),
  cardNumber: json['cardNumber'] as String?,
  cvc: json['cvc'] as String?,
  expirationDate: json['expirationDate'] == null
      ? null
      : DateTime.parse(json['expirationDate'] as String),
  balance: (json['balance'] as num?)?.toDouble(),
  userId: (json['userId'] as num?)?.toInt(),
);

Map<String, dynamic> _$PaymentCardToJson(PaymentCard instance) =>
    <String, dynamic>{
      'id': instance.id,
      'cardNumber': instance.cardNumber,
      'cvc': instance.cvc,
      'expirationDate': instance.expirationDate?.toIso8601String(),
      'balance': instance.balance,
      'userId': instance.userId,
    };
