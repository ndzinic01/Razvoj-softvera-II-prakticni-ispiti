import 'package:ecommerce_mobile/providers/base_provider.dart';
import '../models/product_discount.dart';



class ProductDiscountProvider extends BaseProvider<ProductDiscount> {
  ProductDiscountProvider() : super('ProductDiscounts');

  @override
  ProductDiscount fromJson(data) => ProductDiscount.fromJson(data as Map<String, dynamic>);

  Future<List<ProductDiscount>> fetchProductDiscounts() async {
    final result = await get(filter: {'page': 1, 'pageSize': 100});
    return result.items ?? [];
  }

  Future<void> deleteProductDiscount(int id) async {
    await remove(id);
  }
}
