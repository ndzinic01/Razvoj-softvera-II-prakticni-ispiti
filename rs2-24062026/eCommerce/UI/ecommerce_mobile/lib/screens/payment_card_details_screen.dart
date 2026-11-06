import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/payment_card.dart';
import 'package:ecommerce_mobile/providers/payment_card_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';


class PaymentCardDetailsScreen extends StatefulWidget {
  final PaymentCard? paymentCard;

  const PaymentCardDetailsScreen({super.key, this.paymentCard});

  @override
  State<PaymentCardDetailsScreen> createState() => _PaymentCardDetailsScreenState();
}

class _PaymentCardDetailsScreenState extends State<PaymentCardDetailsScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  Map<String, dynamic> _initalValue = {};

  late PaymentCardProvider _paymentCardProvider;

  List<Order>? _orders;
  bool _loadingOrders = true;
  
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _initalValue = {
      'cardNumber': widget.paymentCard?.cardNumber,
      'cvc': widget.paymentCard?.cvc,
      'expirationDate': widget.paymentCard?.expirationDate,
      'balance': widget.paymentCard?.balance.toString(),
    };

    _paymentCardProvider = context.read<PaymentCardProvider>();

    
    if(widget.paymentCard != null){
      _loadOrders();
    }
  }

 
Future<void> _loadOrders() async {
    setState(() => _loadingOrders = true);
    try {
      final list = await context.read<OrderProvider>().fetchMyOrders(paymentCardId: widget.paymentCard?.id);
      setState(() {
        _orders = list;
        _loadingOrders = false;
      });
    } on Exception catch (e) {
      setState(() => _loadingOrders = false);
      if (mounted) {
        alertBox(context, 'Error', e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: widget.paymentCard == null ? 
      'Add new payment card' 
      : 'Edit payment card',
      
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildForm(),
                    _buildSaveButton(context),
                    _loadingOrders 
                    ? SizedBox() 
                    : Expanded(
                      child: ListView.builder(
                        itemCount: _orders!.length,
                        itemBuilder: (context, index) {
                          final o = _orders![index];
                          return ListTile(
                            title: Text(o.orderNumber),
                            subtitle: Text(
                              '${o.orderDate.toLocal().toString().split('.').first} · ${o.orderItems.length} item(s)',
                            ),
                            trailing: Text('\$${o.totalAmount.toStringAsFixed(2)}'),
                           
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
          
            ),
          ),
        ),
      
    );
  }

  ElevatedButton _buildSaveButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        _formKey.currentState?.save();

        try {
          if (_formKey.currentState!.validate()) {
            if(widget.paymentCard != null){
              Map<String, dynamic> request = Map.of(_formKey.currentState!.value);

              request['id'] = widget.paymentCard?.id;
              var balance = double.tryParse(_formKey.currentState!.value['balance']);
              request['balance'] = balance;
              request['expirationDate'] = dateEncode(_formKey.currentState!.value['expirationDate']);
              request['userId'] = int.tryParse(AuthProvider.accessTokenDecoded?['Id'] ?? '0') ?? 0;

              await _paymentCardProvider.update(widget.paymentCard!.id!, request);

              ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text("Payment card successfully edited")),
              );

              Navigator.pop(context, 'reload');  
            }
            else{
            Map<String, dynamic> request = Map.of(_formKey.currentState!.value);

              request['id'] = widget.paymentCard?.id;
              var balance = double.tryParse(_formKey.currentState!.value['balance']);
              request['balance'] = balance;
              request['expirationDate'] = dateEncode(_formKey.currentState!.value['expirationDate']);
              request['userId'] = int.tryParse(AuthProvider.accessTokenDecoded?['Id'] ?? '0') ?? 0;

              await _paymentCardProvider.insert(request);

              ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text("Payment card successfully added.")),
              );

              Navigator.pop(context, 'reload');
          }
          }
          
        } on Exception catch (e) {
          alertBox(context, "Error", e.toString());
        }
        
      },
      child: Text("Save", style: TextStyle(fontSize: 16)),
    );
  }

  FormBuilder _buildForm() {
    return FormBuilder(
      key: _formKey,
      initialValue: _initalValue,
      child: Column(
        children: [
          FormBuilderTextField(
            name: "cardNumber",
            decoration: InputDecoration(labelText: "Card number"),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return mField;
              } else if (value.length != 12){
                return "Card number must have exactly 12 digits.";
              } else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderTextField(
            name: "cvc",
            decoration: InputDecoration(labelText: "CVC"),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return mField;
              } else if(value.length != 3){
                return "CVC must have exactly 3 digits.";
              }
              else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderDateTimePicker(
            name: "expirationDate",
            firstDate: DateTime.now().add(const Duration(days: 1)),
            decoration: InputDecoration(labelText: "Expiration date"),
          ),

          SizedBox(height: 10),
          FormBuilderTextField(
            name: "balance",
            decoration: InputDecoration(labelText: "Balance"),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return mField;
              } else if(double.tryParse(value)! < 0){
                return "Balance must be greater or equal to 0.";
              }else {
                return null;
              }
            },
          ),    
        
        ],
      ),
    );
  }
}
