import 'package:equatable/equatable.dart';

class Package extends Equatable {
  final String name;
  final String productId;
  final List<String> features;
  final List<PackagePrice> prices;

  const Package({
    required this.name,
    required this.productId,
    required this.features,
    required this.prices,
  });

  @override
  List<Object?> get props => [name, productId, features, prices];
}

class PackagePrice extends Equatable {
  final String interval;
  final String price;
  final String priceId;
  final int intervalCount;
  final String currency;

  const PackagePrice({
    required this.interval,
    required this.price,
    required this.priceId,
    required this.intervalCount,
    required this.currency,
  });

  @override
  List<Object?> get props => [interval, price, priceId, intervalCount, currency];
}
