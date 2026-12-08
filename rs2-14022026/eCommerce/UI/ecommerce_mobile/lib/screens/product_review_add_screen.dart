import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/providers/product_review_provider.dart';
import 'package:ecommerce_mobile/providers/user_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/product_review.dart';
import '../models/user.dart';

class ProductReviewAddScreen extends StatefulWidget {
  final ProductReview? review;

  const ProductReviewAddScreen({
    super.key,
    this.review
  });

  @override
  State<ProductReviewAddScreen> createState() => _ProductReviewAddScreenState();
}

class _ProductReviewAddScreenState extends State<ProductReviewAddScreen> {

  late ProductProvider _productProvider;
  late UserProvider _userProvider;
  late ProductReviewProvider _reviewProvider;

  List<Product> products = [];
  List<User> users = [];

  int? selectedProductId;
  int? selectedUserId;
  bool isLoading = true;
  
  int _rating = 5;
  final _comment = TextEditingController();
  bool _saving = false;

  @override void initState() {
   
    super.initState();

    selectedProductId =  widget.review?.productId;
    selectedUserId = widget.review?.userId;
    _rating = widget.review?.rating ?? 5;
    _comment.text = widget.review?.comment ?? '';

    _productProvider = context.read<ProductProvider>();
    _userProvider = context.read<UserProvider>();
    _reviewProvider = context.read<ProductReviewProvider>();

    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    try{
      final productResult = await _productProvider.get(
        filter: {
          'page': 1, 'pageSize': 100
        },
      );
      final userResult = await _userProvider.get(
        filter: {
          'page': 1, 'pageSize': 100
        },
      );
      if(!mounted) return;

      setState(() {
        products = productResult.items ?? [];
        users = userResult.items ?? [];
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
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {

    final comment = _comment.text.trim();

    if (selectedProductId == null || selectedUserId == null) {
      alertBox(context, 'Greška', 'Odaberi proizvod i korisnika.');
      return;
    }

    if(comment.isEmpty){
      alertBox(context, 'Greška', 'Komentar ne može biti prazan.');
      return;
    }

    setState(() => _saving = true);
    try {

      if(widget.review == null)
      {
        await _reviewProvider.insert({
        'productId': selectedProductId,
        'userId': selectedUserId,
        'rating': _rating,
        'comment': comment,
      });
      } else {
        await _reviewProvider.update(widget.review!.id, {
          'id': widget.review!.id,
          'rating': _rating,
          'comment': comment,
        });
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
  Widget _buildProductDropdown() {
    return DropdownButtonFormField<int>(
      value: selectedProductId,
      decoration: const InputDecoration(labelText: 'Odaberi proizvod'),
      items: products
      .where((product) => product.id != null)
      .map((product) => DropdownMenuItem<int>(
        value: product.id!,
        child: Text(product.name ?? 'Bez naziva'),
      )).toList(),
      onChanged: widget.review == null 
        ? (value) {
        setState(() {
          selectedProductId = value;
        });
      } : null,
    );
  }

   Widget _buildUserDropdown() {
    return DropdownButtonFormField<int>(
      value: selectedUserId,
      decoration: const InputDecoration(labelText: 'Odaberi korisnika'),
      items: users
      .where((user) => user.id != null)
      .map((user) {
        final fullName = 
        '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim();

      return DropdownMenuItem<int>(
      value: user.id!,
      child: Text(
        fullName.isEmpty
        ? user.username ?? 'Korisnik ${user.id}'
        : fullName
      ),
    );
    }).toList(),
      onChanged: widget.review == null 
        ? (value) {
        setState(() {
          selectedUserId = value;
        });
      } : null ,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.review == null ? 'Dodaj recenziju' : 'Uredi recenziju')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if(isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
               _buildProductDropdown(),
               const SizedBox(height: 12),
               _buildUserDropdown(),
            ],
            const SizedBox(height: 24),
            Text('Rating', style: Theme.of(context).textTheme.titleSmall),
            Row(
              children: List.generate(5, (i) {
                final star = i + 1;
                return IconButton(
                  onPressed: () => setState(() => _rating = star),
                  icon: Icon(
                    star <= _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 36,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _comment,
              decoration: const InputDecoration(
                labelText: 'Comment',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
              maxLength: 1000,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    :  Text(widget.review == null ? 'Dodaj recenziju' : 'Sačuvaj izmjene'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
