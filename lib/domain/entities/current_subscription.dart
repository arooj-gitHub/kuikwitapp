import 'package:equatable/equatable.dart';

class CurrentSubscriptionData extends Equatable {
  final String packageName;
  final double price;
  final String interval;
  final int intervalCount;
  final String renewalDate;
  final int currentUsersCount;
  final int maxUsersCount;
  final List<PaymentMethod> paymentMethods;
  final List<Invoice> invoices;

  const CurrentSubscriptionData({
    required this.packageName,
    required this.price,
    required this.interval,
    required this.intervalCount,
    required this.renewalDate,
    required this.currentUsersCount,
    required this.maxUsersCount,
    required this.paymentMethods,
    required this.invoices,
  });

  @override
  List<Object?> get props => [
        packageName,
        price,
        interval,
        intervalCount,
        renewalDate,
        currentUsersCount,
        maxUsersCount,
        paymentMethods,
        invoices,
      ];
}

class PaymentMethod extends Equatable {
  final String id;
  final String brand;
  final String last4;
  final String expiry;
  final bool isDefault;

  const PaymentMethod({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
    required this.isDefault,
  });

  @override
  List<Object?> get props => [id, brand, last4, expiry, isDefault];
}

class Invoice extends Equatable {
  final String id;
  final double amount;
  final String currency;
  final String date;
  final String status;
  final String invoiceUrl;

  const Invoice({
    required this.id,
    required this.amount,
    required this.currency,
    required this.date,
    required this.status,
    required this.invoiceUrl,
  });

  @override
  List<Object?> get props => [id, amount, currency, date, status, invoiceUrl];
}
