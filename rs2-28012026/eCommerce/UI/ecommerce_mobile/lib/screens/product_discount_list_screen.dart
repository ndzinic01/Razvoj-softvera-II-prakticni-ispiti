import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/providers/product_discount_provider.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/screens/product_discount_add_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/product_discount.dart';
import '../utils/utils_widgets.dart';

class DiscountedProduct{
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
  late ProductDiscountProvider _discountProvider;
  late ProductProvider _productProvider;

  List<DiscountedProduct> discountedProducts = [];
  
  bool isLoading = true;
  String searchText = '';
 

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _discountProvider = context.read<ProductDiscountProvider>();
    _productProvider = context.read<ProductProvider>();
    _loadDiscountedProducts();
  }

  Future<void> _loadDiscountedProducts() async {
    try {
       final productResult = await _productProvider.get(
      filter: {
        'page': 1,
        'pageSize': 100,
        'includeAssets': true,
      },
    );
    final discountsResult = await _discountProvider.get();
    final discounts = discountsResult.items ?? [];

    final products = productResult.items ?? [];
    final loaded = <DiscountedProduct>[];

    for (final discount in discounts) {
      final from = discount.fromDate;
      final to = discount.toDate;

      if(from == null || to == null){
        continue;
      }

      for (final product in products) {
        if(product.id == discount.productId) {
          loaded.add(
            DiscountedProduct(
              product: product,
              discount: discount,
            ),
          );
          break;
        }
      }
    }
    if(!mounted) return;
      setState(() {
        discountedProducts = loaded;
        isLoading = false;
      });
      
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      alertBox(context, 'Greška', e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Proizvodi sa popustom",
      child: Column(
        children: [
          _buildSearch(),
          SizedBox(height: 20,),
          isLoading ? CircularProgressIndicator() : buildProductList(),

          if(!isLoading)
          Padding(padding: const EdgeInsets.all(16),
          child: Text('Ukupna ušteda: ${totalSavings.toStringAsFixed(2)} \$'),
          ),
        ],
      ),
    );
  }

  double get totalSavings {
    return filteredProducts.fold<double>(0, (total, item) {
      final price = item.product.price ?? 0;
      final percent = item.discount.discount ?? 0;

      return total + price * percent/100;
    });
  }

  Padding _buildSearch() {
    return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Pretražite proizvod',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged:(value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                ),
                
              ),
              SizedBox(width: 10),
              ElevatedButton(onPressed: () async{
                var added = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDiscountAddScreen())
                    );
                    if(added == true) _loadDiscountedProducts();
              }, child: Text("Dodaj popust"))
            ],
          ),
        );
  }

  List<DiscountedProduct> get filteredProducts {
    final query = searchText.trim().toLowerCase();
    
    return discountedProducts.where((item) {
      return (item.product.name ?? '').toLowerCase().contains(query);
    }).toList();
  }


  Expanded buildProductList() {
    return Expanded(
      child: ListView.builder(
        itemCount: filteredProducts.length,
        itemBuilder: (context, index) {
          final item = filteredProducts[index];
          final product = item.product;
          final discount = item.discount;

          final percent = discount.discount ?? 0;
          final oldPrice = product.price ?? 0;
          final newPrice = oldPrice * (1 - percent/100);

          final  from = discount.fromDate?.toLocal().toString().split(' ').first ?? '';
          final  to = discount.toDate?.toLocal().toString().split(' ').first ?? '';
        
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: SizedBox(
                  height: 60,
                  width: 60,
                    child: product.assets.firstOrNull != null
                        ? imageFromBase64String(
                            product.assets[0].base64Content!,
                          )
                        : placeholderImage(),
                  ),
              title: Text(product.name ?? 'Bez naziva'),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${oldPrice.toStringAsFixed(2)} \$',
                        style: const TextStyle( decoration: TextDecoration.lineThrough),
                      ),
                      Text('Popust: $percent %'),
                      Text(
                        'Nova cijena ${newPrice.toStringAsFixed(2)} \$',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Važi: $from - $to'),
                  ],
                )
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete),
                onPressed: () => _deleteDiscount(discount.id!),
                ),
                onTap: () async {
                  var updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDiscountAddScreen(productDiscount: discount,))
                    );
                    if(updated == true) _loadDiscountedProducts();
                },
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteDiscount(int id) async{
    try{
      await _discountProvider.remove(id);
      await _loadDiscountedProducts();
    } on Exception catch (e) {
      if(!mounted) return;
      alertBox(context, 'Greška', e.toString());
    }
  }
}

