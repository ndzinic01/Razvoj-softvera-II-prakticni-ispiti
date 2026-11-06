
import 'package:json_annotation/json_annotation.dart';

part 'payment_card.g.dart';


@JsonSerializable()
class PaymentCard {
  final int? id;
  final String? cardNumber;
  final String? cvc;
  final DateTime? expirationDate;
  final double? balance;
  final int? userId;

PaymentCard({
  this.id,
  this.cardNumber,
  this.cvc,
  this.expirationDate,
  this.balance,
  this.userId
});

factory PaymentCard.fromJson(Map<String,dynamic> json) => _$PaymentCardFromJson(json);

Map<String, dynamic> toJson() => _$PaymentCardToJson(this);

}