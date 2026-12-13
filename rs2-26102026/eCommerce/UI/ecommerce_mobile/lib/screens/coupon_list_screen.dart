import 'package:ecommerce_mobile/layouts/master_screen.dart';
import 'package:ecommerce_mobile/models/coupon_usage.dart';
import 'package:ecommerce_mobile/providers/coupon_provider.dart';
import 'package:ecommerce_mobile/screens/coupon_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/coupon.dart';
import '../providers/coupon_usage_provider.dart';
import '../utils/utils_widgets.dart';

class CouponListScreen extends StatefulWidget {
  const CouponListScreen({super.key});

  @override
  State<CouponListScreen> createState() => _CouponListScreenState();
}

class _CouponListScreenState extends State<CouponListScreen> {
  late CouponProvider _couponProvider;
  late CouponUsageProvider _couponUsageProvider;

  List<Coupon> coupons = [];
  List<CouponUsage> usages = [];

  bool isLoading = true;

  String searchText = '';
  
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _couponProvider = context.read<CouponProvider>();
    _couponUsageProvider = context.read<CouponUsageProvider>();

    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final couponResult = await _couponProvider.get(
        filter: {
          'page': 1, 'pageSize': 100
       }
      );

      final usageResult = await _couponUsageProvider.get(
        filter: {
          'page': 1, 'pageSize': 100
       }
      );
      if(!mounted) return;
      setState(() {
        coupons = couponResult.items ?? [];
        usages = usageResult.items ?? [];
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

  int get validCouponCount =>
    filteredCoupons.where(_isCouponValid).length;


  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      title: "Kuponi",
      child: Column(
        children: [
          _buildSearch(),
          SizedBox(height: 20,),
          Expanded(
            child: isLoading ? const Center(child: CircularProgressIndicator()) 
            : buildCouponList()),
          if(!isLoading)
            Padding(padding: const EdgeInsets.all(16),
            child: Text('Važeći kuponi: $validCouponCount',)
            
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
                hintText: 'Pretražite kupone',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
              ),
            
            ElevatedButton(
              onPressed: () async {
                final added = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CouponDetailsScreen(),
                  ),
                );
                if (added == true) await _loadData();
              },
              child: const Text('Dodaj kupon'),
            )
           ],
          ),
        );
  }

  List<Coupon> get filteredCoupons{
    final query = searchText.trim().toLowerCase();

    return coupons.where((coupon) {
      return (coupon.code ?? '').toLowerCase().contains(query);
    }).toList();
  }


  Widget buildCouponList() {
    if (filteredCoupons.isEmpty){
      return const Center(child: Text('Nema kupona'));
    }
    return Expanded(
      child: ListView.builder(
        itemCount: filteredCoupons.length,
        itemBuilder: (context, index) {
          final coupon = filteredCoupons[index];

          final usageCount = usages
          .where((usage) => usage.couponId == coupon.id)
          .length;

          final isValid = _isCouponValid(coupon);

          final from = coupon.fromDate?.toLocal().toString().split(' ').first ?? '';
          final to = coupon.toDate?.toLocal().toString().split(' ').first ?? '';

          return Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              title: Text(coupon.code ?? ''),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(coupon.description ?? ''),
                   Text('Popust: ${coupon.discountPercentage ?? 0}%'),
                   Text('Važi: $from - $to'),
                   Text('Korišteno: $usageCount / ${coupon.maxUsage ?? 0}'),
                   Text('Status: ${isValid ? 'Važeći' : 'Nije važeći'}'),
                ],
              
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: coupon.id == null ? null : () => _deleteCoupon(coupon),),

                onTap: () async {
                  final updated = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CouponDetailsScreen(coupon:  coupon,),
                      ),
                    );
                    if(updated == true) await _loadData();
                },
            ),
            
            
          );
        },
      ),
    );
  }

  Future<void> _deleteCoupon(Coupon coupon) async {
    final usageCount = usages.where((usage) => usage.couponId == coupon.id).length;

    if(usageCount > 0){
      alertBox(context, 'Greška', 'Nije moguće obrisati kupon koji je korišten');
      return;
    }

    try{
      await _couponProvider.remove(coupon.id!);
      await _loadData();
    } on Exception catch (e) {
      if (!mounted) return;
      alertBox(context, 'Greška', e.toString());
    }
  }

  bool _isCouponValid(Coupon coupon) {
    final now = DateTime.now();
    final from = coupon.fromDate;
    final to = coupon.toDate;

    final usageCount = usages.where((usage) => usage.couponId == coupon.id).length;

    return coupon.isActive == true &&
    from != null && to != null &&
    !now.isBefore(from) &&
    !now.isAfter(to) && 
    usageCount < (coupon.maxUsage ?? 0);
  }

  
}
