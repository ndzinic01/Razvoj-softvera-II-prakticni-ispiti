import 'package:ecommerce_mobile/models/payment_card.dart';
import 'package:ecommerce_mobile/providers/payment_card_provider.dart';
import 'package:ecommerce_mobile/screens/payment_card_details_screen.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class PaymentCardListScreen extends StatefulWidget {
  const PaymentCardListScreen({super.key});

  @override
  State<PaymentCardListScreen> createState() => _PaymentCardListScreenState();
}

class _PaymentCardListScreenState extends State<PaymentCardListScreen> {
  List<PaymentCard>? _paymentCard;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await context.read<PaymentCardProvider>()
      .fetchMyPaymentCards(userId: int.tryParse(AuthProvider.accessTokenDecoded?['Id'] ?? '0') ?? 0);
      setState(() {
        _paymentCard = list;
        _loading = false;
      });
    } on Exception catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        alertBox(context, 'Error', e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your payment cards'),
        centerTitle: true,
      ),
      
      body: Column(children: [
        _loading
            ? Expanded(child: const Center(child: CircularProgressIndicator()))
            : _paymentCard == null || _paymentCard!.isEmpty
                ? Expanded(
                  child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No payment cards yet')),
                      ],
                    ),
                )
                : Expanded(
                  child: ListView.builder(
                      itemCount: _paymentCard!.length,
                      itemBuilder: (context, index) {
                        final o = _paymentCard![index];
                        return ListTile(
                          title: Text(o.cardNumber ?? ''),
                          subtitle: Text(
                            '${o.expirationDate?.toLocal().toString().split('.').first} CVC · ${o.cvc}',
                          ),
                          trailing: Text('\$${o.balance?.toStringAsFixed(2)}'),
                          onTap: () async {
                           var refresh = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PaymentCardDetailsScreen(paymentCard: o),
                              ),
                            );
                            if (refresh == 'reload'){
                              _load();
                            }
                          },
                        );
                      },
                    ),
                ),
                Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: ElevatedButton(onPressed: () async {
                    var refresh = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PaymentCardDetailsScreen(),
                                ),
                              );
                              if (refresh == 'reload'){
                                _load();
                              }
                  }, child: Text("New card")),
                )
      ],)
      
    );
  }
}
