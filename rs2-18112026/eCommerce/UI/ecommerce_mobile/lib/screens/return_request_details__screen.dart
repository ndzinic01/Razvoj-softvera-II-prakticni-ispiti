import 'package:ecommerce_mobile/models/return_request.dart';
import 'package:ecommerce_mobile/providers/auth_provider.dart';
import 'package:ecommerce_mobile/providers/return_request_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReturnRequestDetailsScreen extends StatefulWidget {
  final int orderItemId;
  final String productName;
  final String orderNumber;
  final double unitPrice;
  final int orderedQuantity;
  final ReturnRequest? returnRequest;

  const ReturnRequestDetailsScreen({
    super.key,
    required this.orderItemId,
    required this.productName,
    required this.orderNumber,
    required this.unitPrice,
    required this.orderedQuantity,
    this.returnRequest
  });

  @override
  State<ReturnRequestDetailsScreen> createState() => _ReturnRequestDetailsScreenState();
}

class _ReturnRequestDetailsScreenState extends State<ReturnRequestDetailsScreen> {

  late ReturnRequestProvider _returnRequestProvider;

  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();

  int _alreadyRequested = 0;
  bool _loadingRequest = true;
  bool _saving = false;


  int get _remainingQuantity =>
    widget.orderedQuantity - _alreadyRequested;

  double get _refundAmount {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    return quantity * widget.unitPrice;
  }


  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override 
  void initState() {
    super.initState();
  
    final existing = widget.returnRequest;
    _quantityController.text = existing?.quantity?.toString() ?? '';
    _reasonController.text = existing?.reason ?? '';

    _returnRequestProvider = context.read<ReturnRequestProvider>();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try{
      final result = await _returnRequestProvider.get(
        filter: {
          'orderItemId': widget.orderItemId,
          'page': 1,
          'pageSize': 100
        },
      );
      final requests = result.items ?? [];

      if(!mounted) return;
      setState(() {
        _alreadyRequested = requests
        .where((r) => r.status != 2 && r.id != widget.returnRequest?.id)
        .fold<int>(0, (sum, r) => sum + (r.quantity ?? 0));
        _loadingRequest = false;
      });
    }
    on Exception catch (e) {
      if(!mounted) return;
      setState(() => _loadingRequest = false);
      alertBox(context, 'Greška', e.toString());
    }
  }

  Future<void> _submit() async {
    final quantity = int.tryParse(_quantityController.text);

    if(quantity == null || quantity <= 0){
      alertBox(context, 'Greška', 'Unesite količinu veću od 0');
      return;
    }
    if(quantity > _remainingQuantity) {
      alertBox(context, 'Greška', 'Preostala količina je $_remainingQuantity');
      return;
    }
    if(_reasonController.text.trim().length < 10){
      alertBox(context, 'Greška', 'Razlog mora imati najmanje 10');
      return;
    }

    setState(() => _saving = true);
    try {

      final userId = int.tryParse(AuthProvider.accessTokenDecoded?['Id']?.toString() ?? '') ?? 0;
      final body = {
        'orderItemId': widget.orderItemId,
        'userId': userId,
        'quantity': quantity,
        'reason': _reasonController.text.trim(),
      };
      
      if(widget.returnRequest == null) {
        await _returnRequestProvider.insert(body);
      }
      else {
        await _returnRequestProvider.update(
          widget.returnRequest!.id!,{
            ...body,
            'id': widget.returnRequest!.id,
          },
        );
      }
      
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on Exception catch (e) {
      if (mounted) {
        alertBox(context, 'Error', e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.returnRequest == null 
          ? 'Podnesi reklamaciju' 
          : 'Uredi reklamaciju'),
         centerTitle: true),
      body: 
      _loadingRequest ? const Center(child: CircularProgressIndicator())
      :
      Padding(
        padding: const EdgeInsets.all(16),
        
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.productName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
           
            const SizedBox(height: 8),
            Text('Narudžba: ${widget.orderNumber}'),
            Text('Jedinična cijena: ${widget.unitPrice.toStringAsFixed(2)} \$'),
            Text('Naručena količina: ${widget.orderedQuantity}'),
            Text('Već reklamirano: $_alreadyRequested'),
            Text('Preostalo za reklamirati: $_remainingQuantity'),
            const SizedBox(height: 20),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Količina za reklamaciju'),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _reasonController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Razlog reklamacije'
              ),
            ),
           
          const SizedBox(height: 16),
          Text('Iznos povrata : ${_refundAmount.toStringAsFixed(2)} \$'),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving || _remainingQuantity <= 0
                 ? null 
                 : _submit,
                child: _saving
                    ? const CircularProgressIndicator()
                    :  Text(widget.returnRequest == null ? 'Pošalji reklamaciju' : 'Sačuvaj izmjenu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
