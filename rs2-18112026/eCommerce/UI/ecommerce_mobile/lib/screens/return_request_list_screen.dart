import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/return_request.dart';
import 'package:ecommerce_mobile/providers/return_request_provider.dart';
import 'package:ecommerce_mobile/screens/return_request_details__screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/utils_widgets.dart';

class ReturnRequestListScreen extends StatefulWidget {
  const ReturnRequestListScreen({super.key});

  @override
  State<ReturnRequestListScreen> createState() => _ReturnRequestListScreenState();
}

class _ReturnRequestListScreenState extends State<ReturnRequestListScreen> {
  late ReturnRequestProvider _returnRequestProvider;
  List<ReturnRequest> requests = [];

  bool isLoading = true;

  String searchText = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _returnRequestProvider = context.read<ReturnRequestProvider>();

    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      var data = await _returnRequestProvider.get();
      var requestResult = data.items ?? [];

      if(!mounted) return;
      setState(() {
        requests = requestResult;
        isLoading = false;
      });
    } on Exception catch (e) {
      if(!mounted) return;
      alertBox(context, 'Error', e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Moje reklamacije",
      child: Column(
        children: [
          _buildSearch(),
          SizedBox(height: 20,),
          isLoading ? CircularProgressIndicator() : buildReviewList(),

          if(!isLoading)
          Padding(padding: EdgeInsets.all(16),
          child: Text('Ukupan iznos povrata: ${_totalRefundAmount.toStringAsFixed(2)} \$'),
          )
        ],
      ),
    );
  }
 String _statusLabel(int status) {
    const names = [
      'Pending',
      'Approved',
      'Rejected'
    ];
    if (status >= 0 && status < names.length) {
      return names[status];
    }
    return 'Unknown';
  }
  Padding _buildSearch() {
    return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Unesite naziv',
                    prefixIcon: Icon(Icons.search)
                  ),
                  onChanged:(value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                ),
              ),
              
            ],
          ),
        );
  }

  double get _totalRefundAmount {
    return _filteredRequests
    .where((request) => request.status != 2)
    .fold<double>(
      0,
      (total,request) => total + (request.refundAmount ?? 0),
    );
  }
   
  Expanded buildReviewList() {
    return Expanded(
      child: ListView.builder(
        itemCount: _filteredRequests.length,
        itemBuilder: (context, index) {
          final request = _filteredRequests[index];
          final statusRequest = _statusLabel(request.status!);
          
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(request.productName ?? ''),
              subtitle: 
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(  
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Broj narudžbe: ${request.orderNumber ?? ''}'),
                Text('Datum podnošenja: ${request.returnDate ?? ''}'),
                Text('Reklamirana količina: ${request.quantity} \\ ${request.orderedQuantity}'),
                Text('Razlog: ${request.reason ?? ''}'),
                Text('Iznos povrata: ${request.refundAmount}'),
                Text('Status: $statusRequest')
                  ],
                ),
                
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete),
                onPressed: () => deleteRequest(request),
                ),
                onTap: request.status != 0
                  ? null
                  : () async {
                    final quantity = request.quantity ?? 0;
                    final unitPrice = 
                      quantity > 0 ? (request.refundAmount ?? 0) / quantity : 0.0;

                    final updated = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReturnRequestDetailsScreen(
                          orderItemId: request.orderItemId!,
                          productName: request.productName ?? '',
                          orderNumber: request.orderNumber ?? '',
                          unitPrice: unitPrice,
                          orderedQuantity: request.orderedQuantity ?? 0,
                          returnRequest: request,
                            ),
                          ),
                        );
                        if(updated == true) {
                          await _loadRequests();
                        }
                  },
            ),
          );
        },
      ),
    );
  }

  Future<void> deleteRequest(ReturnRequest request) async {
    if(request.status != 0){
      alertBox(context, 'Greška', 'Brisanje reklamacije koja nije na čekanju nije dozvoljeno.');
      return;
    }
    if(request.id == null) return;

    try{
      await _returnRequestProvider.remove(request.id!);

      if(!mounted) return;
      setState(() {
        requests.removeWhere((item) => item.id == request.id);
      });
    }
    
    on Exception catch (e){
      if(!mounted) return;
      alertBox(context, 'Greška', e.toString());
    }
  }

  List<ReturnRequest> get _filteredRequests {
    final query = searchText.trim().toLowerCase();

    return requests.where((request){
      return (request.productName ?? '').toLowerCase().contains(query);
    }).toList();
    
  }
}
