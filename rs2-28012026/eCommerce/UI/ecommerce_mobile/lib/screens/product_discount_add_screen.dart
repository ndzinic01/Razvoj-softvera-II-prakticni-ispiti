import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/product_discount.dart';
import 'package:ecommerce_mobile/providers/product_discount_provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';


class ProductDiscountAddScreen extends StatefulWidget {
  final ProductDiscount? productDiscount;

  const ProductDiscountAddScreen({super.key, this.productDiscount});

  @override
  State<ProductDiscountAddScreen> createState() => _ProductDiscountAddScreenState();
}

class _ProductDiscountAddScreenState extends State<ProductDiscountAddScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  Map<String, dynamic> _initalValue = {};

  late ProductDiscountProvider _discountProvider;
  late ProductProvider _productProvider;
  List<Product> products = [];
  bool isLoading = true;
  int? selectedProductId;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
     var product = widget.productDiscount;
     selectedProductId = product?.productId;
    _initalValue = {
      'discount': product?.discount.toString(),
      'fromDate': product?.fromDate,
      'toDate': product?.toDate
    };

    _discountProvider = context.read<ProductDiscountProvider>();
    _productProvider = context.read<ProductProvider>();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final list = await _productProvider.get();
      final productResult = list.items?? [];

      if(!mounted) return;
      setState(() {
        products = productResult;
        isLoading = false;
      });
    } on Exception catch (e) {
      if(!mounted) return;
      setState(() {
        isLoading = false;
      });
      alertBox(context, 'Greška', e.toString());
    }
  }
  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: widget.productDiscount == null ? 'Dodaj popust' : 'Izmijeni popust',
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildForm(),
                  SizedBox(height: 15),
                  _buildSaveButton(context),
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
      onPressed: _saveDiscount,
      child: const Text("Sačuvaj"),
    );
  }

  Future<void> _saveDiscount() async {
    if(!(_formKey.currentState?.saveAndValidate() ?? false)) return;
    if(selectedProductId == null){
      alertBox(context, 'Greška', 'Odaberite proizvod');
      return;
    }
    final values = _formKey.currentState!.value;
    final from = values['fromDate'] as DateTime?;
    final to = values['toDate'] as DateTime?;

    if(from == null || to == null || !from.isBefore(to)){
      alertBox(context, 'Greška', 'Datum OD mora biti prije datuma DO');
      return;
    }

    final request = {
      'productId': selectedProductId,
      'discount': double.parse(values['discount'].toString().replaceAll(',', '.')),
      'fromDate': from.toUtc().toIso8601String(),
      'toDate': to.toUtc().toIso8601String()
    };

    try{
      if(widget.productDiscount == null){

        await _discountProvider.insert(request);
      } else {
        await _discountProvider.update(widget.productDiscount!.id!, {
          ...request,
          'id': widget.productDiscount!.id
        });
      }
      if (mounted)  Navigator.pop(context, true);

    } on Exception catch (e){
      if (mounted) alertBox(context, 'Greška', e.toString());
    }
  }

  FormBuilder _buildForm() {
    return FormBuilder(
      key: _formKey,
      initialValue: _initalValue,
      child: Column(
        children: [
                if(isLoading) 
                  const CircularProgressIndicator()
                else
                  DropdownButtonFormField<int>(
                  initialValue: selectedProductId,
                  hint: const Text('Odaberite proizvod'),
                  items: products.map((entry) {
                    return DropdownMenuItem<int>(
                      value: entry.id,
                      child:Text('${entry.name ?? ''} '),
                    );
                  }).toList(),
                  onChanged:(value) {
                    setState(() {
                      selectedProductId = value;
                    });
                  },
                
              ),
          
          SizedBox(height: 10),
          FormBuilderTextField(
            name: "discount",
            decoration: InputDecoration(labelText: "Popust"),
            validator: (value) {
              var discount = double.tryParse(value?.replaceAll(',', '.')??'');
              if (discount == null || discount <= 0 ||discount > 100) {
                return 'Popust mora biti vrijednost između 0 i 100.';
              } else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderDateTimePicker(
            name: "fromDate",
            decoration: InputDecoration(labelText: "Popust važi od:"),
            validator: (value) {
              if (value == null) {
                return mField;
              } else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderDateTimePicker(
            name: "toDate",
            decoration: InputDecoration(labelText: "Popust važi do:"),
            validator: (value) {
              if (value == null) {
                return mField;
              } else {
                return null;
              }
            },
          ),
          
        ],
      ),
    );
  }
}
