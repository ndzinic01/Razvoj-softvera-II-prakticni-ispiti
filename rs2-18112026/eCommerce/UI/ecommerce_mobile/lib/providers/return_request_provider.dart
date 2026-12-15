import 'package:ecommerce_mobile/providers/base_provider.dart';
import '../models/return_request.dart';

class ReturnRequestProvider extends BaseProvider<ReturnRequest> {
  ReturnRequestProvider() : super('ReturnRequests');

  @override
  ReturnRequest fromJson(data) =>
      ReturnRequest.fromJson(data as Map<String, dynamic>);
}