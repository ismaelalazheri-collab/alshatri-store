import 'dart:async';
import 'dart:io';

import 'package:building_materials/core/extensions/string_extension.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/helpers/helper_user.dart';
import '../../../core/networking/type_response.dart';
import '../../../core/services/notifications/notification_service.dart';
import '../../../core/services/services_locator.dart';
import '../../../core/widgets/choose_currency.dart';
import '../../orders/data/order_item_model.dart';
import '../../orders/data/order_model.dart';
import '../../orders/data/order_repository.dart';
import '../../tools/data/sub_tool_model.dart';
import '../../tools/data/tool_model.dart';
import '../data/cart_repository.dart';

part 'cart_state.dart';

enum PaymentMethod {
  bankTransfer(title: 'حوالة بنكية'),
  cashOnDelivery(title: 'الدفع عند الاستلام'),
  bankCard(title: 'بطاقة البنكية'),
  tabbyTamara(title: 'تابي تمارا', subtitle: 'اشتري الآن وادفع لاحقاً');

  final String title;
  final String? subtitle;

  const PaymentMethod({required this.title, this.subtitle});
}

class CartCubit extends Cubit<CartState> {
  CartCubit({required BaseCartRepository cartRepository, required FirebaseAuth firebaseAuth})
    : _cartRepository = cartRepository,
      _firebaseAuth = firebaseAuth,
      super(CartInitial());

  final BaseCartRepository _cartRepository;
  final FirebaseAuth _firebaseAuth;

  final Map<String, ToolModel> _items = {};
  final Map<String, int> _quantities = {};
  final Map<String, SubToolModel?> _selectedSubTools = {}; // Store selected SubTool for each tool
  final Map<String, List<String>> _selectedColors = {}; // Store selected colors for each tool
  PaymentMethod? _selectedPaymentMethod;
  String? _customerLocation;

  Timer? _locationPersistDebounce;

  Map<String, ToolModel> get items => Map.unmodifiable(_items);
  Map<String, int> get quantities => Map.unmodifiable(_quantities);
  Map<String, SubToolModel?> get selectedSubTools => Map.unmodifiable(_selectedSubTools);
  Map<String, List<String>> get selectedColors => Map.unmodifiable(_selectedColors);

  List<ToolModel> get orders => _items.values.toList();

  /// تحميل السلة من Firebase عند فتح الصفحة إذا كانت السلة المحلية فارغة.
  Future<void> loadPersistedCartIfLoggedIn() async {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      if (!isClosed) emit(OnAddOrderState());
      return;
    }
    if (_items.isNotEmpty) {
      if (!isClosed) emit(OnAddOrderState());
      return;
    }

    emit(CartLoadingState());
    final response = await _cartRepository.loadCart(uid);
    if (isClosed) return;

    if (response case Failure<String, PersistedCartData?>(:final failure)) {
      emit(CartLoadErrorState(failure.validate()));
      return;
    }

    final data = response.success;
    if (data != null && data.items.isNotEmpty) {
      _hydrateFromPersisted(data);
    } else if (data != null) {
      _customerLocation = data.customerLocation;
      _selectedPaymentMethod = _parsePaymentMethod(data.paymentMethodName);
    }

    emit(OnAddOrderState());
  }

  Future<void> retryLoadPersistedCart() async {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      if (!isClosed) emit(OnAddOrderState());
      return;
    }
    emit(CartLoadingState());
    final response = await _cartRepository.loadCart(uid);
    if (isClosed) return;

    if (response case Failure<String, PersistedCartData?>(:final failure)) {
      emit(CartLoadErrorState(failure.validate()));
      return;
    }

    final data = response.success;
    if (data != null && data.items.isNotEmpty) {
      _hydrateFromPersisted(data);
    } else if (data != null) {
      _customerLocation = data.customerLocation;
      _selectedPaymentMethod = _parsePaymentMethod(data.paymentMethodName);
    }

    emit(OnAddOrderState());
  }

  /// مزامنة كاملة من السيرفر (مثلاً بعد السحب للتحديث).
  Future<void> refreshCartFromRemote() async {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) return;

    final response = await _cartRepository.loadCart(uid);
    if (isClosed) return;

    if (response case Failure<String, PersistedCartData?>(:final failure)) {
      emit(CartRemoteSaveFailedState(failure.validate()));
      emit(OnAddOrderState());
      return;
    }

    _items.clear();
    _quantities.clear();
    _selectedSubTools.clear();
    _selectedColors.clear();
    _selectedPaymentMethod = null;
    _customerLocation = null;

    final data = response.success;
    if (data != null && data.items.isNotEmpty) {
      _hydrateFromPersisted(data);
    } else if (data != null) {
      _customerLocation = data.customerLocation;
      _selectedPaymentMethod = _parsePaymentMethod(data.paymentMethodName);
    }

    emit(OnAddOrderState());
  }

  PaymentMethod? _parsePaymentMethod(String? name) {
    if (name == null || name.isEmpty) return null;
    try {
      return PaymentMethod.values.byName(name);
    } catch (_) {
      return null;
    }
  }

  void _hydrateFromPersisted(PersistedCartData data) {
    _items.clear();
    _quantities.clear();
    _selectedSubTools.clear();
    _selectedColors.clear();

    for (final line in data.items) {
      try {
        final cartItemId = line['cartItemId'] as String?;
        final quantityRaw = line['quantity'];
        final toolRaw = line['tool'];
        if (cartItemId == null || cartItemId.isEmpty) continue;
        if (toolRaw is! Map) continue;

        final tm = Map<String, dynamic>.from(toolRaw);
        final toolId = tm['id'] as String? ?? '';
        final tool = ToolModel.fromMap(tm, toolId);

        final q = quantityRaw is int ? quantityRaw : (quantityRaw is num ? quantityRaw.toInt() : 1);

        SubToolModel? sub;
        final subRaw = line['selectedSubTool'];
        if (subRaw is Map<String, dynamic>) {
          sub = SubToolModel.fromMap(subRaw);
        } else if (subRaw is Map) {
          sub = SubToolModel.fromMap(Map<String, dynamic>.from(subRaw));
        }

        final colorsRaw = line['selectedColors'];
        final colors = <String>[];
        if (colorsRaw is List) {
          for (final c in colorsRaw) {
            colors.add(c.toString());
          }
        }

        _items[cartItemId] = tool;
        _quantities[cartItemId] = q;
        _selectedSubTools[cartItemId] = sub;
        _selectedColors[cartItemId] = colors;
      } catch (_) {
        continue;
      }
    }

    _customerLocation = data.customerLocation;
    _selectedPaymentMethod = _parsePaymentMethod(data.paymentMethodName);
  }

  List<Map<String, dynamic>> _lineItemsPayload() {
    return _items.entries.map((e) {
      final tool = e.value;
      final toolMap = Map<String, dynamic>.from(tool.toMap());
      if (tool.id != null && tool.id!.isNotEmpty) {
        toolMap['id'] = tool.id;
      }
      final sub = _selectedSubTools[e.key];
      return <String, dynamic>{
        'cartItemId': e.key,
        'quantity': _quantities[e.key] ?? 1,
        'tool': toolMap,
        'selectedSubTool': sub != null ? _subToolPersistMap(sub) : null,
        'selectedColors': List<String>.from(_selectedColors[e.key] ?? const []),
      };
    }).toList();
  }

  Map<String, dynamic> _subToolPersistMap(SubToolModel s) {
    return {
      'id': s.id,
      'name': s.name,
      'price': s.price,
      'description': s.description,
      'quantity': s.quantity,
    };
  }

  Future<void> _persistCartToRemote() async {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) return;

    final response = await _cartRepository.saveCart(
      userId: uid,
      items: _lineItemsPayload(),
      customerLocation: _customerLocation,
      paymentMethodName: _selectedPaymentMethod?.name,
    );
    if (isClosed) return;

    if (response case Failure<String, void>(:final failure)) {
      emit(CartRemoteSaveFailedState(failure.validate()));
      emit(OnAddOrderState());
    }
  }

  void _schedulePersistCart() {
    unawaited(_persistCartToRemote());
  }

  int getItemQuantity(String? toolId) {
    if (toolId == null) return 0;
    return _quantities[toolId] ?? 0;
  }

  void addOrder(ToolModel order, {SubToolModel? selectedSubTool, List<String>? selectedColors}) {
    // Use a unique identifier: id if available, otherwise use a combination of name and timestamp
    // If SubTool is selected, include it in the id to make it unique
    // Also include selected colors in the id to make items with different colors unique
    final baseId = order.id ?? '${order.name}_${order.timestamp.millisecondsSinceEpoch}';
    final colorsId = (selectedColors != null && selectedColors.isNotEmpty)
        ? '_colors_${selectedColors.join('_')}'
        : '';
    final subToolId = selectedSubTool != null
        ? '_${selectedSubTool.id ?? selectedSubTool.name}'
        : '';
    final id = '$baseId$subToolId$colorsId';

    if (_items.containsKey(id)) {
      _quantities[id] = (_quantities[id] ?? 0) + 1;
    } else {
      // Create a copy with the generated id if original id was null
      final orderWithId = order.id == null ? order.copyWith(id: baseId) : order;
      _items[id] = orderWithId;
      _quantities[id] = 1;
      _selectedSubTools[id] = selectedSubTool;
      _selectedColors[id] = selectedColors ?? [];
    }
    emit(OnAddOrderState());
    _schedulePersistCart();
  }

  void increaseQuantity(String? toolId) {
    if (toolId == null || !_items.containsKey(toolId)) return;
    _quantities[toolId] = (_quantities[toolId] ?? 0) + 1;
    emit(OnAddOrderState());
    _schedulePersistCart();
  }

  void decreaseQuantity(String? toolId) {
    if (toolId == null || !_items.containsKey(toolId)) return;
    final currentQuantity = _quantities[toolId] ?? 0;
    if (currentQuantity > 1) {
      _quantities[toolId] = currentQuantity - 1;
    } else {
      _items.remove(toolId);
      _quantities.remove(toolId);
      _selectedSubTools.remove(toolId);
      _selectedColors.remove(toolId);
    }
    emit(OnAddOrderState());
    _schedulePersistCart();
  }

  void removeItem(String? toolId) {
    if (toolId == null) return;
    _items.remove(toolId);
    _quantities.remove(toolId);
    _selectedSubTools.remove(toolId);
    _selectedColors.remove(toolId);
    emit(OnAddOrderState());
    _schedulePersistCart();
  }

  double getSubtotal() {
    double total = 0.0;
    for (var entry in _items.entries) {
      final quantity = _quantities[entry.key] ?? 0;
      final selectedSubTool = _selectedSubTools[entry.key];
      // Use SubTool price if selected, otherwise use tool price
      final price = selectedSubTool != null ? selectedSubTool.price : entry.value.price;
      total += price * quantity;
    }
    return total;
  }

  double getTax() {
    // Calculate 15% tax on subtotal
    return getSubtotal() * 0.15;
  }

  double getDeliveryFee() {
    return 0;
    // final subtotal = getSubtotal();
    // // Free delivery if subtotal >= 1000 SAR, otherwise 20 SAR
    // if (subtotal >= 1000) {
    //   return 0.0;
    // }
    // return 20.0;
  }

  double getTotal() {
    return getSubtotal() + getTax() + getDeliveryFee();
  }

  bool isFreeDelivery() {
    return getSubtotal() >= 1000;
  }

  CurrencyTypeEnum getPrimaryCurrency() {
    if (_items.isEmpty) return CurrencyTypeEnum.sar;

    // Count currencies
    final currencyCount = <CurrencyTypeEnum, int>{};
    for (var item in _items.values) {
      currencyCount[item.currencyType] = (currencyCount[item.currencyType] ?? 0) + 1;
    }

    // Return the most common currency, or SAR as default
    if (currencyCount.isEmpty) return CurrencyTypeEnum.sar;

    CurrencyTypeEnum? mostCommon;
    int maxCount = 0;
    currencyCount.forEach((currency, count) {
      if (count > maxCount) {
        maxCount = count;
        mostCommon = currency;
      }
    });

    return mostCommon ?? CurrencyTypeEnum.sar;
  }

  PaymentMethod? get selectedPaymentMethod => _selectedPaymentMethod;
  String? get customerLocation => _customerLocation;

  void setPaymentMethod(PaymentMethod? method) {
    _selectedPaymentMethod = method;
    emit(OnAddOrderState());
    _schedulePersistCart();
  }

  void setCustomerLocation(String? location) {
    _customerLocation = location;
    emit(OnAddOrderState());
    _locationPersistDebounce?.cancel();
    _locationPersistDebounce = Timer(const Duration(milliseconds: 650), () {
      if (!isClosed) unawaited(_persistCartToRemote());
    });
  }

  @override
  Future<void> close() {
    _locationPersistDebounce?.cancel();
    return super.close();
  }

  Future<String?> confirmOrder() async {
    if (_items.isEmpty || _selectedPaymentMethod == null) {
      return 'الرجاء إضافة منتجات واختيار طريقة الدفع';
    }

    final userId = _firebaseAuth.currentUser?.uid;
    if (userId == null) {
      return 'الرجاء تسجيل الدخول أولاً';
    }

    try {
      // Convert cart items to order items
      final orderItems = _items.entries.map((entry) {
        final tool = entry.value;
        final quantity = _quantities[entry.key] ?? 1;
        final selectedSubTool = _selectedSubTools[entry.key];
        final selectedColors = _selectedColors[entry.key] ?? [];
        // Use SubTool price if selected, otherwise use tool price
        final price = selectedSubTool != null ? selectedSubTool.price : tool.price;
        return OrderItemModel(
          productId: tool.id ?? '',
          productName: tool.name,
          productImage: tool.images.first,
          price: price,
          quantity: quantity,
          ownerId: tool.ownerId,
          location: tool.location,
          category: tool.category,
          currencyType: tool.currencyType,
          selectedSubTool: selectedSubTool,
          selectedColors: selectedColors,
        );
      }).toList();

      // Create order model
      final order = OrderModel(
        userId: userId,
        items: orderItems,
        subtotal: getSubtotal(),
        tax: getTax(),
        deliveryFee: getDeliveryFee(),
        total: getTotal(),
        paymentMethod: _selectedPaymentMethod!,
        currency: getPrimaryCurrency(),
        timestamp: DateTime.now(),
        status: 'pending',
        customerLocation: _customerLocation,
      );

      // Save order to Firebase
      final orderRepository = getIt<BaseOrderRepository>();
      final response = await orderRepository.addOrder(order);

      if (response is Success) {
        final createdOrderId = (response as Success).success;
        final clearCartResp = await _cartRepository.clearCart(userId);
        if (clearCartResp case Failure<String, void>(:final failure)) {
          if (!isClosed) {
            emit(CartRemoteSaveFailedState(failure.validate()));
            emit(OnAddOrderState());
          }
        }
        clearCart();
        // إشعار خادم Web Push (Vercel) بالطلب الجديد دون حجب العميل
        unawaited(_notifyWebPushBackend(orderId: createdOrderId, itemsCount: orderItems.length));
        // إرسال إشعار للمالك/الملاك بأنه تم حجز أدواتهم
        await _sendOwnerOrderNotifications(
          orderItems: orderItems,
          orderId: createdOrderId,
        );
        return null; // Success
      } else {
        return response.failure; // Error message
      }
    } catch (e) {
      return 'حدث خطأ أثناء حفظ الطلب: ${e.toString()}';
    }
  }

  Future<void> _notifyWebPushBackend({required String orderId, required int itemsCount}) async {
    try {
      await DioFactory.getDio().post(
        'https://shatiri-share.vercel.app/api/notify-order',
        data: <String, dynamic>{
          'mode': 'new_order',
          'orderId': orderId,
          'itemsCount': itemsCount,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 6),
          receiveTimeout: const Duration(seconds: 6),
        ),
      );
    } catch (e) {
      debugPrint('WebPush backend notify skipped: $e');
    }
  }

  static const int _orderNotificationMaxAttempts = 3;

  /// إرسال إشعار لكل مالك بالأدوات التي تم حجزها من قبل المستخدم
  Future<void> _sendOwnerOrderNotifications({
    required List<OrderItemModel> orderItems,
    required String orderId,
  }) async {
    final orderRepository = getIt<BaseOrderRepository>();
    final notificationService = getIt<NotificationService>();
    final customerName = _resolveCustomerDisplayName();
    final currentUserId = _firebaseAuth.currentUser?.uid;

    final itemsByOwner = <String, List<OrderItemModel>>{};
    for (final item in orderItems) {
      if (item.ownerId.isEmpty) {
        debugPrint('Order $orderId: skipped item "${item.productName}" — empty ownerId');
        continue;
      }
      itemsByOwner.putIfAbsent(item.ownerId, () => []).add(item);
    }

    if (itemsByOwner.isEmpty) return;

    await Future.wait(
      itemsByOwner.entries.map(
        (entry) => _notifyOwnerOfOrder(
          orderRepository: orderRepository,
          notificationService: notificationService,
          ownerId: entry.key,
          ownerItems: entry.value,
          orderId: orderId,
          customerName: customerName,
          currentUserId: currentUserId,
        ),
      ),
    );
  }

  String _resolveCustomerDisplayName() {
    final userHelper = getIt<UserHelper>();
    final cached = userHelper.getUsername().trim();
    if (cached.isNotEmpty) return cached;

    final displayName = _firebaseAuth.currentUser?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;

    final email = _firebaseAuth.currentUser?.email?.trim();
    if (email != null && email.isNotEmpty) return email.split('@').first;

    return 'عميل';
  }

  String _buildOwnerNotificationMessage({
    required List<OrderItemModel> items,
    required String customerName,
  }) {
    final lines = items
        .map((item) {
          final qty = item.quantity > 1 ? ' (${item.quantity})' : '';
          return '${item.productName}$qty';
        })
        .toSet()
        .join('، ');

    return 'تم حجز $lines من المستخدم $customerName';
  }

  Future<void> _notifyOwnerOfOrder({
    required BaseOrderRepository orderRepository,
    required NotificationService notificationService,
    required String ownerId,
    required List<OrderItemModel> ownerItems,
    required String orderId,
    required String customerName,
    required String? currentUserId,
  }) async {
    if (ownerId == currentUserId) return;

    final message = _buildOwnerNotificationMessage(items: ownerItems, customerName: customerName);

    final tokenResponse = await orderRepository.getUserDeviceToken(ownerId);
    if (tokenResponse is Failure) {
      debugPrint(
        'Order $orderId: could not fetch token for owner $ownerId — ${tokenResponse.failure}',
      );
      return;
    }

    final ownerToken = tokenResponse.success;
    if (ownerToken == null || ownerToken.isEmpty) {
      debugPrint('Order $orderId: owner $ownerId has no mtoken in Firestore');
      return;
    }

    final sent = await _sendOrderNotificationWithRetry(
      notificationService: notificationService,
      receiverToken: ownerToken,
      message: message,
      orderId: orderId,
      ownerId: ownerId,
    );

    if (!sent) {
      debugPrint(
        'Order $orderId: owner $ownerId will not receive notification after $_orderNotificationMaxAttempts attempts',
      );
    }
  }

  Future<bool> _sendOrderNotificationWithRetry({
    required NotificationService notificationService,
    required String receiverToken,
    required String message,
    required String orderId,
    required String ownerId,
  }) async {
    for (var attempt = 1; attempt <= _orderNotificationMaxAttempts; attempt++) {
      try {
        await notificationService.sendOrderNotification(
          receiverMToken: receiverToken,
          message: message,
          title: 'طلب جديد',
          orderId: orderId,
        );
        return true;
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;
        debugPrint(
          'Order notification attempt $attempt/$_orderNotificationMaxAttempts failed '
          '| orderId=$orderId | ownerId=$ownerId | status=$statusCode | $e',
        );
        if (statusCode == 401 || statusCode == 404) return false;
      } on SocketException catch (e) {
        debugPrint(
          'Order notification attempt $attempt/$_orderNotificationMaxAttempts failed '
          '| orderId=$orderId | ownerId=$ownerId | no internet | $e',
        );
      } catch (e, stack) {
        debugPrint(
          'Order notification attempt $attempt/$_orderNotificationMaxAttempts failed '
          '| orderId=$orderId | ownerId=$ownerId | $e\n$stack',
        );
      }

      if (attempt == _orderNotificationMaxAttempts) return false;

      await Future<void>.delayed(Duration(seconds: attempt * 2));
    }

    return false;
  }

  void clearCart() {
    _items.clear();
    _quantities.clear();
    _selectedSubTools.clear();
    _selectedColors.clear();
    _selectedPaymentMethod = null;
    _customerLocation = null;
    emit(OnAddOrderState());
  }
}
