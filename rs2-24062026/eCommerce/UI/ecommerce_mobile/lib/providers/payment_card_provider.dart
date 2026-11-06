import 'package:ecommerce_mobile/providers/base_provider.dart';
import '../models/payment_card.dart';


class PaymentCardProvider extends BaseProvider<PaymentCard> {
  PaymentCardProvider() : super('PaymentCard');

  @override
  PaymentCard fromJson(data) => PaymentCard.fromJson(data as Map<String, dynamic>);

  Future<List<PaymentCard>> fetchMyPaymentCards({int? userId}) async {
    final result = await get(filter: {'page': 1, 'pageSize': 100, 'userId': userId});
    return result.items ?? [];
  }
}
