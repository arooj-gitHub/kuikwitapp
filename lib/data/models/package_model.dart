import '../../domain/entities/package.dart';

class PackageModel extends Package {
  const PackageModel({
    required super.name,
    required super.productId,
    required super.features,
    required super.prices,
  });

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    return PackageModel(
      name: json['name']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      features: json['features'] != null
          ? (json['features'] as List<dynamic>)
              .map((feature) => feature.toString())
              .toList()
          : [],
      prices: json['prices'] != null
          ? (json['prices'] as List<dynamic>)
              .map((price) => PackagePriceModel.fromJson(price))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'productId': productId,
      'features': features,
      'prices': prices.map((price) => (price as PackagePriceModel).toJson()).toList(),
    };
  }
}

class PackagePriceModel extends PackagePrice {
  const PackagePriceModel({
    required super.interval,
    required super.price,
    required super.priceId,
    required super.intervalCount,
    required super.currency,
  });

  factory PackagePriceModel.fromJson(Map<String, dynamic> json) {
    // Handle price as int or string - convert from cents to dollars
    String priceStr = '0';
    if (json['price'] != null) {
      double priceValue = 0.0;
      if (json['price'] is int) {
        // Price is in cents, convert to dollars
        priceValue = (json['price'] as int) / 100.0;
      } else if (json['price'] is String) {
        // Try to parse as number (might already be in dollars or cents)
        final parsed = double.tryParse(json['price']);
        if (parsed != null) {
          // If the string value is large (> 1000), assume it's in cents
          priceValue = parsed > 1000 ? parsed / 100.0 : parsed;
        }
      } else if (json['price'] is double) {
        // Price is in cents, convert to dollars
        priceValue = (json['price'] as double) / 100.0;
      }
      // Format to 2 decimal places
      priceStr = priceValue.toStringAsFixed(2);
    }

    // Handle priceId as int or string
    String priceIdStr = '';
    if (json['priceId'] != null) {
      if (json['priceId'] is int) {
        priceIdStr = json['priceId'].toString();
      } else {
        priceIdStr = json['priceId'].toString();
      }
    }

    // Handle intervalCount as int or string
    int intervalCountInt = 1;
    if (json['intervalCount'] != null) {
      if (json['intervalCount'] is int) {
        intervalCountInt = json['intervalCount'];
      } else if (json['intervalCount'] is String) {
        intervalCountInt = int.tryParse(json['intervalCount']) ?? 1;
      }
    }

    return PackagePriceModel(
      interval: json['interval']?.toString() ?? '',
      price: priceStr,
      priceId: priceIdStr,
      intervalCount: intervalCountInt,
      currency: json['currency']?.toString() ?? 'USD',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'interval': interval,
      'price': price,
      'priceId': priceId,
      'intervalCount': intervalCount,
      'currency': currency,
    };
  }
}
