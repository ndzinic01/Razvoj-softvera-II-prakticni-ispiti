import 'dart:collection';
import 'package:ecommerce_mobile/models/product.dart';
import 'package:ecommerce_mobile/providers/product_discount_provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/utils/utils_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_discount.dart';
import 'package:ecommerce_mobile/screens/product_discount_add_screen.dart';

class DiscountedProduct {
  final Product product;
  final ProductDiscount discount;

  DiscountedProduct({
    required this.product,
    required this.discount
  });
}
class ProductDiscountListScreen extends StatefulWidget {
  const ProductDiscountListScreen({super.key});

  @override
  State<ProductDiscountListScreen> createState() => _ProductDiscountListScreenState();
}

class _ProductDiscountListScreenState extends State<ProductDiscountListScreen> {
  late ProductProvider _productProvider;
  late ProductDiscountProvider _productDiscountProvider;

  List<DiscountedProduct> discountedProducts = [];
  bool isLoading = true;
  
  String _searchText = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _productProvider = context.read<ProductProvider>();
    _productDiscountProvider = context.read<ProductDiscountProvider>();

    _loadDiscountedProducts();
    
  }

 
  final ScrollController _scrollController = ScrollController();

  Future<void> _loadDiscountedProducts() async {
    try {
      final discounts = await _productDiscountProvider.fetchProductDiscounts();
      final now = DateTime.now().toUtc();

      final activeDiscounts = discounts.where((discount) {
        return discount.productId != null &&
        discount.fromDate != null &&
        discount.toDate != null &&
        discount.discount != null &&
        !discount.fromDate!.isAfter(now) &&
        !discount.toDate!.isBefore(now);
      });

      final loadedItems = <DiscountedProduct>[];
      
      for (final discount in activeDiscounts) {
        final product =  await _productProvider.getById(discount.productId!);

        loadedItems.add(
          DiscountedProduct(product: product, discount: discount)
        );
      }

      if(!mounted) return;
      setState(() {
        discountedProducts = loadedItems;
        isLoading = false;
      });
    } on Exception catch (e) {

      if(!mounted) return;
      setState(() {
        isLoading = false;
      });
      
      alertBox(context, 'Error', e.toString());
    }
  }

  List<DiscountedProduct> get _filteredProducts {
    final query = _searchText.trim().toLowerCase();

    if(query.isEmpty){
      return discountedProducts;
    }

    return discountedProducts.where((item) {
      final name = item.product.name?.toLowerCase() ?? '';
      return name.contains(query);
    }).toList();


  }

  double get _totalSaving {
    return _filteredProducts.fold<double>(0, (total, item) {
      final price = item.product.price ?? 0;
      final percent = item.discount.discount ?? 0;

      return total + price*percent/100;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildSearch(),
          isLoading ? CircularProgressIndicator() : _buildProductsGrid(context),

          Padding(padding: const EdgeInsets.all(16),
          child: Text('Ukupna ušteda: ${_totalSaving.toStringAsFixed(2)} \$',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          ),
          )
        ],
      ),
    );
  }

  Expanded _buildProductsGrid(BuildContext context) {
    final visibleProducts = _filteredProducts;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 0.0),
        child: GridView.builder(
          controller: _scrollController,
          itemCount: visibleProducts.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 5,
            childAspectRatio: 0.6,
          ),
          itemBuilder: (_, int index) {
            final item = visibleProducts[index];
            final product = item.product;
            final discountedPercent = item.discount.discount ?? 0;
            final originalPrice = product.price ?? 0;
            final discountedPrice = originalPrice * (1 - discountedPercent/100);
            final fromDate = item.discount.fromDate?.toLocal().toString().split(' ').first ?? '';
            final toDate = item.discount.toDate?.toLocal().toString().split(' ').first ?? '';
  

            return InkWell(
              onTap: () async {
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDiscountAddScreen(
                      discount: item.discount,
                    ), 
                  ),
                );
                if (updated == true) {
                  await _loadDiscountedProducts();
                }
              },
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: product.assets.firstOrNull != null
                        ? imageFromBase64String(
                            product.assets[0].base64Content!,
                          )
                        : placeholderImage(),
                  ),
                  SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.name ?? "No name",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: item.discount.id == null ? null
                        : () => _deleteDiscount(item.discount.id!),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${originalPrice.toStringAsFixed(2)} \$',
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey
                        ),
                      ),
                      Text('Popust: ${discountedPercent.toString()}%'),
                      Text(
                        '${discountedPrice.toStringAsFixed(2)} \$',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Važi: $fromDate - $toDate'),
                    ],
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }

Padding _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 14.0,
                  horizontal: 16.0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[300],
              ),
              onChanged: (value) {
                  setState(() {
                    _searchText = value;
                  });
                }
            ),
          ),
          const SizedBox(width: 8,), 
          ElevatedButton(onPressed: () async {
            final added = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: 
              (context) => const ProductDiscountAddScreen(),
              ),
            );
            if(added == true){
              await _loadDiscountedProducts();
            }
          },
           child: const Text('Dodaj popust'),
           ),
        ],
      ),
    );
  }

  Future<void> _deleteDiscount(int id) async {
    try{
      await _productDiscountProvider.deleteProductDiscount(id);
      if(!mounted) return;

      setState(() {
        discountedProducts.removeWhere((item) => item.discount.id == id,
        );
      });
    }on Exception catch(e) {
      if(!mounted) return;
      alertBox(context, 'Error', e.toString());
    }
  }
}
