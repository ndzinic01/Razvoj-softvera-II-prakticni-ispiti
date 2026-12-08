import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/providers/product_provider.dart';
import 'package:ecommerce_mobile/screens/product_review_add_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/product_review.dart';
import '../providers/auth_provider.dart';
import '../providers/product_review_provider.dart';
import '../utils/utils_widgets.dart';


class ReviewWithProduct {
  final ProductReview review;
  final Product product;

  ReviewWithProduct({
    required this.review, 
    required this.product});
}

class ProductReviewListScreen extends StatefulWidget {

  const ProductReviewListScreen({
    super.key
  });
  

  @override
  State<ProductReviewListScreen> createState() => _ProductReviewListScreenState();
}

class _ProductReviewListScreenState extends State<ProductReviewListScreen> {
  late ProductReviewProvider _reviewProvider;
  late ProductProvider _productProvider;

  List<ReviewWithProduct> reviews = [];
  bool isLoading = true;
  String searchText = '';

  int? get currentUserId => int.tryParse(AuthProvider.accessTokenDecoded?['Id']?.toString() ?? '');

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _reviewProvider = context.read<ProductReviewProvider>();
    
    _productProvider = context.read<ProductProvider>();

    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      var result = await _reviewProvider.get(
        filter: {
          'page': 1, 'pageSize': 100
        },
      );

      final loaded = <ReviewWithProduct>[];

      for (final review in result.items ?? []) {
      final product = await _productProvider.getById(review.productId);
      loaded.add(ReviewWithProduct(review: review, product: product));
      }

      if (!mounted) return;

      
      setState(() {
        reviews = loaded;
        isLoading = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      alertBox(context, 'Error', e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Recenzije proizvoda",
      child: Column(
        children: [
          _buildSearch(),
          Expanded(child: isLoading  
          ? Center(child: CircularProgressIndicator()) 
          : _buildReviewList()
         ),
         Padding(padding: const EdgeInsets.all(12),
         child: Text(
          visibleReviews.isEmpty
          ? 'Nema ocjena'
          : 'Prosječna ocjena: ${_averageRating.toStringAsFixed(1)} /5',
          ),
         ),
        ],
      ),
    );
  }

  List<ReviewWithProduct> get visibleReviews {
    final query = searchText.trim().toLowerCase();

    if(query.isEmpty)  return reviews;

    return reviews.where((item) {
      return (item.product.name ?? '').toLowerCase().contains(query);
    }).toList();
  }
  Widget _buildSearch() {
    return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Pretraži naziv proizvoda',
                    prefixIcon: Icon(Icons.search), 
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () async {
                final added = await Navigator.push<bool>(
                  context, 
                  MaterialPageRoute(builder: (context) => const ProductReviewAddScreen(),
                  )
                );
                if(!mounted) return;
                if(added == true) {
                  await _loadReviews();
                }      
              }, child: const Text('Dodaj recenziju'),
              ),
            ],
          ),
        );
        
  }

  Widget _buildReviewList() {
    final items = visibleReviews;

    if(items.isEmpty) {
      return const Center(child: Text('Nema recenzija'));
    }

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index){
        final item = items[index];
        final review = item.review;
        final product = item.product;

        return Card(
          child: ListTile(
            leading: SizedBox(
              width: 60,
              height: 60,
              child: product.assets.isNotEmpty &&
              product.assets.first.base64Content != null
              ? imageFromBase64String(product.assets.first.base64Content!)
              : placeholderImage(),
            ),
            title: Text(product.name ?? 'Bez naziva'),
            subtitle: Text(
            '\$${(product.price ?? 0).toStringAsFixed(2)}\n'
            '${review.reviewerDisplayName} · ${review.rating}/5\n'
            '${review.comment}\n'
            '${review.createdAt.toLocal().toString().split('.').first}',
          ),
          trailing: review.userId == currentUserId
          ? IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteReview(review.id),
            )
            : null,
            onTap: review.userId == currentUserId
            ? () async {
              final updated = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => ProductReviewAddScreen(review: review),
                ),
              );
              if(!mounted) return;
              if(updated == true){
                await _loadReviews();
              }
            } : null,
          ),
        );
      });
  }

  Future<void> _deleteReview(int id) async {
    try{
      await _reviewProvider.remove(id);

      if(!mounted) return;
      setState(() {
        reviews.removeWhere((item) => item.review.id == id);
      });
    } on Exception catch (e) {
      if(!mounted) return;
      alertBox(context, 'Greška', e.toString());
    }
  }

  double get _averageRating {
    final items = visibleReviews;
    if(items.isEmpty) return 0;

    final total = items.fold<int>(
      0,
      (sum, item) => sum + item.review.rating,
    );

    return total/items.length;
  }
}
