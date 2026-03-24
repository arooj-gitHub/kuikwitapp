import '../../domain/entities/current_subscription.dart';

class CurrentSubscriptionDataModel extends CurrentSubscriptionData {
  const CurrentSubscriptionDataModel({
    required super.packageName,
    required super.price,
    required super.interval,
    required super.intervalCount,
    required super.renewalDate,
    required super.currentUsersCount,
    required super.maxUsersCount,
    required super.paymentMethods,
    required super.invoices,
  });

  factory CurrentSubscriptionDataModel.fromJson(Map<String, dynamic> json) {
    return CurrentSubscriptionDataModel(
      packageName: json['packageName']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      interval: json['interval']?.toString() ?? '',
      intervalCount: (json['intervalCount'] as num?)?.toInt() ?? 1,
      renewalDate: json['renewalDate']?.toString() ?? '',
      currentUsersCount: (json['currentUsersCount'] as num?)?.toInt() ?? 0,
      maxUsersCount: (json['maxUsersCount'] as num?)?.toInt() ?? 1,
      paymentMethods: (json['paymentMethods'] as List<dynamic>?)
              ?.map((pm) => PaymentMethodModel.fromJson(pm))
              .toList() ??
          [],
      invoices: (json['invoices'] as List<dynamic>?)
              ?.map((inv) => InvoiceModel.fromJson(inv))
              .toList() ??
          [],
    );
  }
}

class PaymentMethodModel extends PaymentMethod {
  const PaymentMethodModel({
    required super.id,
    required super.brand,
    required super.last4,
    required super.expiry,
    required super.isDefault,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      last4: json['last4']?.toString() ?? '',
      expiry: json['expiry']?.toString() ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.id,
    required super.amount,
    required super.currency,
    required super.date,
    required super.status,
    required super.invoiceUrl,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['id']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency']?.toString() ?? 'usd',
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      invoiceUrl: json['invoiceUrl']?.toString() ?? '',
    );
  }
}
