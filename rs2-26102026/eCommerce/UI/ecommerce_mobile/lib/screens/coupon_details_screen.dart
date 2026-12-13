import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/providers/coupon_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import '../models/coupon.dart';


class CouponDetailsScreen extends StatefulWidget {
  final Coupon? coupon;

  const CouponDetailsScreen({super.key, this.coupon});

  @override
  State<CouponDetailsScreen> createState() => _CouponDetailsScreenState();
}

class _CouponDetailsScreenState extends State<CouponDetailsScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  Map<String, dynamic> _initalValue = {};

  late CouponProvider _couponProvider
  ;
 
  @override
  void initState() {
    super.initState();

    final coupon = widget.coupon;

     _initalValue = {
      'code': coupon?.code ?? '',
      'description': coupon?.description ?? '',
      'discountPercentage': coupon?.discountPercentage?.toString() ?? '',
      'fromDate': coupon?.fromDate,
      'toDate': coupon?.toDate,
      'maxUsage': coupon?.maxUsage?.toString() ?? '',
      'isActive': coupon?.isActive ?? true,
    };

    _couponProvider = context.read<CouponProvider>();
  }


  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: widget.coupon == null ? 'Dodaj kupon' : 'Uredi kupon',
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
      onPressed: _saveCoupon,
      child: const Text('Sačuvaj'),
      );

  }

  Future<void> _saveCoupon() async {
    if(!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    final values = _formKey.currentState!.value;
    final from = values['fromDate'] as DateTime?;
    final to = values['toDate'] as DateTime?;

    if(from == null || to == null || !from.isBefore(to)){
      alertBox(context, 'Greška', 'Datum OD mora biti prije datuma DO');
      return;
    }

    final request = {
      'code': values['code'].toString().trim().toUpperCase(),
      'description': values['description'],
      'discountPercentage': double.parse(values['discountPercentage'].toString().replaceAll(',','.'),
      ),
      'fromDate': from.toUtc().toIso8601String(),
      'toDate': to.toUtc().toIso8601String(),
      'maxUsage': int.parse(values['maxUsage'].toString()),
      'isActive': values['isActive']
    };

    try{
      if(widget.coupon == null) {
        await _couponProvider.insert(request);
      }else{
        await _couponProvider.update(widget.coupon!.id!, {
          ...request,
          'id': widget.coupon!.id,
        });
      }
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (e) {

      if (mounted) alertBox(context, 'Greška', e.toString());
    }
  }

  FormBuilder _buildForm() {
    return FormBuilder(
      key: _formKey,
      initialValue: _initalValue,
      child: Column(
        children: [
          FormBuilderTextField(
            name: "code",
            decoration: InputDecoration(labelText: "Kod kupona"),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return mField;
              } else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderTextField(
            name: "description",
            decoration: InputDecoration(labelText: "Opis"),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return mField;
              } else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderTextField(
            name: "discountPercentage",
            decoration: InputDecoration(labelText: "Popust (%)"),
            validator: (value) {
              final discount = double.tryParse(value?.replaceAll(',','.') ?? '');
              if (discount == null || discount <= 0 || discount > 100) {
                return 'Popust mora biti vrijednost između 0 i 100.';
              }  
              return null;
              
            },
          ),
          SizedBox(height: 10),
          FormBuilderDateTimePicker(
            name: "fromDate",
            decoration: InputDecoration(labelText: "Početak popusta:"),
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
            decoration: InputDecoration(labelText: "Kraj popusta:"),
            validator: (value) {
              if (value == null) {
                return mField;
              } else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderTextField(
            name: "maxUsage",
            decoration: InputDecoration(labelText: "Maksimalan broj upotreba"),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 10),
          FormBuilderSwitch(
            name: 'isActive',
            title: const Text('Kupon je aktivan')
          ),
        ],
      ),
    );
  }
}
