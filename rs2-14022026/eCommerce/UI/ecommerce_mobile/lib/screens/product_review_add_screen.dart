import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/product_review.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/product_review_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';

class ProductReviewAddScreen extends StatefulWidget {
  final ProductReview? productReview;

  const ProductReviewAddScreen({super.key, this.productReview});

  @override
  State<ProductReviewAddScreen> createState() => _ProductReviewAddScreenState();
}

class _ProductReviewAddScreenState extends State<ProductReviewAddScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  Map<String, dynamic> _initalValue = {};

  late ProductReviewProvider _productReviewProvider;
  late ProductProvider _productProvider;
  late UserProvider _userProvider;

  int? selectedProductId;
  int? selectedUserId;

  bool isLoadingProducts = true;
  List<Product> products = [];

  bool isLoadingUsers = true;
  List<User> users = [];

  bool isLoading = true;
  List<ProductReview> reviews = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final review = widget.productReview;
    selectedProductId = review?.productId;
    selectedUserId = review?.userId;

    _initalValue = {
      'productId': review?.productId,
      'userId': review?.userId,
      'rating': review?.rating?.toString(),
      'comment': review?.comment,
    };

    _productReviewProvider = context.read<ProductReviewProvider>();
    _productProvider = context.read<ProductProvider>();
    _userProvider = context.read<UserProvider>();

    _loadProducts();
    _loadUsers();
    _loadReviewdProducts();
  }

  Future<void> _loadReviewdProducts() async {
    setState(() => isLoading = true);
    try {
      final list = await _productReviewProvider.get();
      setState(() {
         reviews = list.items ?? [];
         isLoading = false;
      });
    } on Exception catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        alertBox(context, 'Error', e.toString());
      }
    }
  }
  Future<void> _loadProducts() async {
    setState(() => isLoadingProducts = true);
    try {
      final list = await _productProvider.get();
      setState(() {
         products = list.items ?? [];
         isLoadingProducts = false;
      });
    } on Exception catch (e) {
      setState(() => isLoadingProducts = false);
      if (mounted) {
        alertBox(context, 'Error', e.toString());
      }
    }
  }

  Future<void> _loadUsers() async {
    setState(() => isLoadingUsers = true);
    try {
      final list = await _userProvider.get();
      setState(() {
         users = list.items ?? [];
         isLoadingUsers = false;
      });
    } on Exception catch (e) {
      setState(() => isLoadingUsers = false);
      if (mounted) {
        alertBox(context, 'Error', e.toString());
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: widget.productReview == null ? 'Dodaj recenziju' : 'Nova recenzija',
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
      onPressed: _saveReview,
      child: Text("Sačuvaj", style: TextStyle(fontSize: 16)),
    );
  }

  Future<void> _saveReview() async{
    if(!(_formKey.currentState?.saveAndValidate() ?? false)) return;

    if(selectedProductId == null){
      alertBox(context, 'Greška', 'Odaberite proizvod');
      return;
    }
    if(selectedUserId == null){
      alertBox(context, 'Greška', 'Odaberite korisnika');
      return;
    }

    final values = _formKey.currentState!.value;

    final isReviewed =  reviews.any((review) =>
    review.productId == selectedProductId &&
    review.userId == selectedUserId &&
    review.id != widget.productReview?.id);

    if(isReviewed){
       alertBox(context, 'Greška', 'Već ste ocijenili ovaj proizvod');
      return;
    }

    final request = {
      'productId': selectedProductId,
      'userId': selectedUserId,
      'rating': int.parse(values['rating']),
      'comment': values['comment'],
    };

    try{
      if(widget.productReview == null){
        await _productReviewProvider.insert(request);
      }
      else {
        await _productReviewProvider.update(widget.productReview!.id!, {
          ...request,
          'id': widget.productReview!.id
        });
      }
      if(mounted) Navigator.pop(context, true);
    }
    on Exception catch (e){
     if(mounted) alertBox(context, 'Greška', e.toString()); 
    }
  }
  FormBuilder _buildForm() {
    return FormBuilder(
      key: _formKey,
      initialValue: _initalValue,
      child: Column(
        children: [
         DropdownButtonFormField(
                  initialValue: selectedProductId,
                  hint: const Text('Izaberite proizvod'),
                  items: products.map((entry) {
                    return DropdownMenuItem<int>(
                      value: entry.id,
                      child: Text('${entry.name ?? ''} '),
                    );
                  }).toList(),
                  onChanged:(value) {
                    
                    if(value == 0){
                      value = null;
                    }
                    setState(() {
                      selectedProductId = value;
                    });
                  },
                ),
              DropdownButtonFormField(
                  initialValue: selectedUserId,
                  hint: const Text('Izaberite korisnika'),
                  items: users.map((entry) {
                    return DropdownMenuItem<int>(
                      value: entry.id,
                      child: Text('${entry.firstName ?? ''}  ${entry.lastName ?? ''}'),
                    );
                  }).toList(),
                  onChanged:(value) {
                    if(value == 0){
                      value = null;
                    }
                    setState(() {
                      selectedUserId = value;
                    });
                  },
                ),
          SizedBox(height: 10),
          FormBuilderTextField(
            name: "rating",
            decoration: InputDecoration(labelText: "Ocjena:"),
            validator: (value) {
              final rating = int.tryParse(value ?? '');
              if (rating == null || rating < 1 || rating > 5) {
                return 'Ocjena mora biti od 1 do 5';
              }
              else {
                return null;
              }
            },
          ),
          SizedBox(height: 10),
          FormBuilderTextField(
            name: "comment",
            decoration: InputDecoration(labelText: "Komentar:"),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return mField;
              }
              else {
                return null;
              }
            },
          ),
          
        ],
      ),
    );
  }
}
