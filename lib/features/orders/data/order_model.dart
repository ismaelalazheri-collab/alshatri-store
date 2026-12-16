import '../../../core/widgets/choose_currency.dart';
import '../../cart/cubit/cart_cubit.dart';
import 'order_item_model.dart';

class OrderModel {
  final String? id;
  final String userId;
  final List<OrderItemModel> items;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double total;
  final PaymentMethod paymentMethod;
  final CurrencyTypeEnum currency;
  final DateTime timestamp;
  final String status; // 'pending', 'confirmed', 'delivered', 'cancelled'
  final String? reasonForRejection;
  final String? confirmationNote;
  final String? customerLocation;

  OrderModel({
    this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    required this.total,
    required this.paymentMethod,
    required this.currency,
    required this.timestamp,
    this.status = 'pending',
    this.reasonForRejection,
    this.confirmationNote,
    this.customerLocation,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'deliveryFee': deliveryFee,
      'total': total,
      'paymentMethod': paymentMethod.name,
      'currency': currency.name,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      if (reasonForRejection != null) 'reasonForRejection': reasonForRejection,
      if (confirmationNote != null) 'confirmationNote': confirmationNote,
      if (customerLocation != null) 'customerLocation': customerLocation,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    final rawPayment = (map['paymentMethod'] as String? ?? 'cashOnDelivery').trim();
    final paymentMethod = rawPayment.toLowerCase() == 'pos'
        ? PaymentMethod.bankCard
        : PaymentMethod.values.firstWhere(
            (e) => e.name.toLowerCase() == rawPayment.toLowerCase(),
            orElse: () => PaymentMethod.cashOnDelivery,
          );

    final rawCurrency = (map['currency'] as String? ?? 'sar').trim();
    final currency = CurrencyTypeEnum.values.firstWhere(
      (e) => e.name.toLowerCase() == rawCurrency.toLowerCase(),
      orElse: () => CurrencyTypeEnum.sar,
    );

    DateTime parsedTimestamp = DateTime.now();
    final rawTs = map['timestamp'];
    if (rawTs is String) {
      parsedTimestamp = DateTime.tryParse(rawTs) ?? DateTime.now();
    } else if (rawTs != null) {
      try {
        parsedTimestamp = (rawTs as dynamic).toDate() as DateTime;
      } catch (_) {}
    }

    final rawItems = map['items'] as List<dynamic>? ?? const [];
    final parsedItems = <OrderItemModel>[];
    for (final item in rawItems) {
      if (item is Map<String, dynamic>) {
        parsedItems.add(OrderItemModel.fromMap(item));
      } else if (item is Map) {
        parsedItems.add(OrderItemModel.fromMap(Map<String, dynamic>.from(item)));
      }
    }

    return OrderModel(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      items: parsedItems,
      subtotal: ((map['subtotal'] as num?) ?? 0).toDouble(),
      tax: ((map['tax'] as num?) ?? 0).toDouble(),
      deliveryFee: ((map['deliveryFee'] as num?) ?? 0).toDouble(),
      total: ((map['total'] as num?) ?? 0).toDouble(),
      paymentMethod: paymentMethod,
      currency: currency,
      timestamp: parsedTimestamp,
      status: map['status'] as String? ?? 'pending',
      reasonForRejection: map['reasonForRejection'] as String?,
      confirmationNote: map['confirmationNote'] as String?,
      customerLocation: map['customerLocation'] as String?,
    );
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    List<OrderItemModel>? items,
    double? subtotal,
    double? tax,
    double? deliveryFee,
    double? total,
    PaymentMethod? paymentMethod,
    CurrencyTypeEnum? currency,
    DateTime? timestamp,
    String? status,
    String? reasonForRejection,
    String? confirmationNote,
    String? customerLocation,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      currency: currency ?? this.currency,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      reasonForRejection: reasonForRejection ?? this.reasonForRejection,
      confirmationNote: confirmationNote ?? this.confirmationNote,
      customerLocation: customerLocation ?? this.customerLocation,
    );
  }
}

