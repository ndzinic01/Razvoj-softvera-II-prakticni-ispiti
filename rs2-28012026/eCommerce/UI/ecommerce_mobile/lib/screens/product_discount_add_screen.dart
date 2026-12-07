import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/product_discount.dart';
import '../providers/product_discount_provider.dart';


class ProductDiscountAddScreen extends StatefulWidget {

   final ProductDiscount? discount; 
   const ProductDiscountAddScreen({super.key, this.discount});

  @override
  State<ProductDiscountAddScreen> createState() => _ProductDiscountAddScreenState();
}

class _ProductDiscountAddScreenState extends State<ProductDiscountAddScreen> {

  late ProductProvider _productProvider;
  late ProductDiscountProvider _discountProvider;

  List<Product> products = [];
  int? selectedProductId ;
  bool isLoadingProducts = true;


  final TextEditingController _discountController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    if(widget.discount != null){
      selectedProductId = widget.discount!.productId;
      _discountController.text = widget.discount!.discount.toString();
      _fromDate = widget.discount!.fromDate;
      _toDate = widget.discount!.toDate;
    }

    _productProvider = context.read<ProductProvider>();
    _discountProvider = context.read<ProductDiscountProvider>();
    _loadProducts();

  }
 Future<void> _loadProducts() async {
    
    try {
      final result = await _productProvider.get();
      if(!mounted) return;

      setState(() {
        products = result.items ?? [];
        isLoadingProducts = false;
      });
    } on Exception catch (e) {
      if(!mounted) return;

      setState(() {
        isLoadingProducts = false;
      });

      alertBox(context, 'Greška', e.toString());
      }
    }


    @override
  Widget build(BuildContext context) {
    final isEditing = widget.discount != null;
  return MasterScreen(
    title: isEditing ? 'Uredi popust' : 'Dodaj popust',
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProductDropdown(),
            const SizedBox(height: 16),
            TextField(
              controller: _discountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration( labelText: 'Popust (%)',),
            ),
            ListTile(
  title: Text(_fromDate == null ? 'Odaberi datum OD' : 'OD: $_fromDate'),
  onTap: () async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked;
      });
    }
  },
),

ListTile(
  title: Text(_toDate == null ? 'Odaberi datum DO' : 'DO: $_toDate'),
  onTap: () async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        _toDate = picked;
      });
    }
  },
),
ElevatedButton(
  onPressed: _saveDiscount,
  child: const Text('Sačuvaj'),
),
          ],),
      ),
      ),
    );
  }
Future<void> _saveDiscount() async {
  final discount = double.tryParse(
    _discountController.text.replaceAll(',', '.'),
  );

  if (selectedProductId == null) {
    alertBox(context, 'Greška', 'Odaberi proizvod.');
    return;
  }

  if (discount == null || discount < 0 || discount > 100) {
    alertBox(context, 'Greška', 'Popust mora biti između 0 i 100%.');
    return;
  }

  if (_fromDate == null || _toDate == null) {
    alertBox(context, 'Greška', 'Odaberi datume OD i DO.');
    return;
  }

  if (!_fromDate!.isBefore(_toDate!)) {
    alertBox(context, 'Greška', 'Datum OD mora biti prije datuma DO.');
    return;
  }

  try {
    // Dohvati popuste za isti proizvod.
    final result = await _discountProvider.get(
      filter: {'productId': selectedProductId},
    );

    final overlaps = (result.items ?? []).any((item){
        if(widget.discount?.id == item.id){
          return false;
        }

        return !_fromDate!.isAfter(item.toDate!) &&
        !_toDate!.isBefore(item.fromDate!);
    });

    if (overlaps) {
      alertBox(context, 'Greška', 'Proizvod već ima popust u tom periodu.');
      return;
    }

    final request = {
      'productId': selectedProductId,
      'discount': discount,
      'fromDate': _fromDate!.toUtc().toIso8601String(),
      'toDate': _toDate!.toUtc().toIso8601String(),
    };

    if(widget.discount == null){
      await _discountProvider.insert(request);
    }
    else {
      await _discountProvider.update(widget.discount!.id!, {
        ...request,
        'id': widget.discount!.id,
      });
    }
    
    if (!mounted) return;
    Navigator.pop(context, true);
  } on Exception catch (e) {
    if (!mounted) return;
    alertBox(context, 'Greška', e.toString());
  }
}
  Widget _buildProductDropdown() {
    if(isLoadingProducts){
      return const Center(child: CircularProgressIndicator());
    }
    if(products.isEmpty){
      return const Center(child: Text('Nema dostupnih proizvoda.'));
    }
    return DropdownButtonFormField<int>(
                  initialValue: selectedProductId,
                  hint: const Text('Odaberi proizvod'),
                  items: products.map((product) {
                    return DropdownMenuItem<int>(
                      value: product.id,
                      child: Text(product.name ?? 'Bez naziva'),
                    );
                  }).toList(),
                  onChanged:(value) {
                    setState(() {
                      selectedProductId = value;
                    });
                  },
                );
  }

  

  @override
  void dispose(){
    _discountController.dispose();
    super.dispose();
  }
}

  

