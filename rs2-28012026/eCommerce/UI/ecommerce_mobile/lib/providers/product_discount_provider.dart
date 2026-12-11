import 'package:ecommerce_mobile/providers/base_provider.dart';
import '../models/product_discount.dart';

class ProductDiscountProvider extends BaseProvider<ProductDiscount> {
  ProductDiscountProvider() : super("ProductDiscounts");

  @override
  ProductDiscount fromJson(data) {
    return ProductDiscount.fromJson(data);
  }
}
