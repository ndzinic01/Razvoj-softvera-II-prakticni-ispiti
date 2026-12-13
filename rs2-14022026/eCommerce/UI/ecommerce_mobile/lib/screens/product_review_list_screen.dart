import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/screens/product_review_add_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/product_review.dart';
import '../providers/product_review_provider.dart';
import '../utils/utils_widgets.dart';

class ProductReviewListScreen extends StatefulWidget {
  const ProductReviewListScreen({super.key});

  @override
  State<ProductReviewListScreen> createState() => _ProductReviewListScreenState();
}

class _ProductReviewListScreenState extends State<ProductReviewListScreen> {
  late ProductReviewProvider _productReviewProvider;
  late ProductProvider _productProvider;

  List<Product> products = [];
  List<ProductReview> productReviews = [];
  bool isLoading = true;
  String searchText = '';
  

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _productReviewProvider = context.read<ProductReviewProvider>();
     _productProvider = context.read<ProductProvider>();
    initData();
  }

  Future<void> initData() async {
    try {
      final rewiewsResult = await _productReviewProvider.get();
      final reviews = rewiewsResult.items??[];

      final productsResult = await _productProvider.get(
        filter: {
          'includeAssets': true,
        },
      );
      final allProducts = productsResult.items ?? [];

    if(!mounted) return;
      setState(() {
        productReviews = reviews;
        products = allProducts;
        isLoading = false;
      });
    }  catch (e) {
      if(!mounted) return;
      setState(() {
        isLoading = false;
      });
      alertBox(context, 'Error', e.toString());
    }
  }

  double get averageRating {
    final visibleReviews = filteredReviews;

    if(visibleReviews.isEmpty) return 0;

    final total = visibleReviews.fold<int>(
      0,
      (sum, review) => sum + (review.rating ?? 0),
      );
    return total / visibleReviews.length;
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Recenzije",
      child: Column(
        children: [
          _buildSearch(),
          SizedBox(height: 20,),
          isLoading ? CircularProgressIndicator() : 
          buildProductReviewList(),

        if(!isLoading)
        Padding(padding: const EdgeInsets.all(16),
        child: Text('Prosječna ocjena: ${averageRating.toStringAsFixed(2)}'),
        
        )
        ],
      ),
    );
  }

  Padding _buildSearch() {
    return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Unesite naziv proizvoda',
                    icon: Icon(Icons.search)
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
                var added = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductReviewAddScreen())
                    );
                  if(added) initData();
              }, child: Text("Dodaj recenziju"))
            ],
          ),
        );
  }

  Expanded buildProductReviewList() {
    return Expanded(
      child: ListView.builder(
        itemCount: filteredReviews.length,
        itemBuilder: (context, index) {
          final review = filteredReviews[index];
          final product = products.firstWhere(
            (p) => p.id == review.productId);
          
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: 
            ListTile(
              leading: 
                  SizedBox(
                      height: 60,
                      width: 60,
                      child: product.assets.firstOrNull != null
                        ? imageFromBase64String(product.assets[0].base64Content!,)
                        : placeholderImage(),
                      ),
              
              title: Text(product.name ?? ''),
                  
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: 
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [ 
                    Text('Cijena: ${product.price}'),
                    Text('Korisnik: ${review.reviewerDisplayName}'),
                    Text('Ocjena: ${review.rating}'),
                    Text('Komentar: ${review.comment}'),
                    Text('Datum: ${review.createdAt}'),
                  ],
                ),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete),
                onPressed: () => deleteReview(review),),
              
              onTap: () async {
                var updated = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductReviewAddScreen(productReview: review,))
                    );
                  if(updated) initData();
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> deleteReview(ProductReview review) async{
    if(review.id == null) return;

    try{
      await _productReviewProvider.remove(review.id!);

      if(!mounted) return;
      setState(() {
        productReviews.removeWhere((item) => item.id == review.id);
      });
    } on Exception catch (e){
      if(!mounted) return;
      alertBox(context, 'Greška', e.toString());
    }
  }
  List<ProductReview> get filteredReviews {
    final query = searchText.trim().toLowerCase();

    return productReviews.where((review) {
      final product = products.firstWhere((p) => p.id == review.productId,
      );
    
    return (product.name ?? '').toLowerCase().contains(query);
    }).toList();
  }
  
}
