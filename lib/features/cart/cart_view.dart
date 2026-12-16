import 'dart:async';

import 'package:building_materials/app.dart';
import 'package:building_materials/core/constants/assets_constants.dart';
import 'package:building_materials/core/constants/default_settings.dart';
import 'package:building_materials/core/extensions/context_extension.dart';
import 'package:building_materials/core/services/app_review_service.dart';
import 'package:building_materials/core/services/services_locator.dart';
import 'package:building_materials/core/theme/app_colors.dart';
import 'package:building_materials/core/theme/theme.dart';
import 'package:building_materials/core/utils/is_user_registered.dart';
import 'package:building_materials/core/widgets/base_app_bar.dart';
import 'package:building_materials/core/widgets/cache_image.dart';
import 'package:building_materials/core/widgets/not_found_data.dart';
import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:building_materials/features/cart/widgets/cart_item_card.dart';
import 'package:building_materials/features/cart/widgets/order_summary.dart';
import 'package:building_materials/features/cart/widgets/payment_method_selector.dart';
import 'package:building_materials/features/home/cubit/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../chat/data/model/product_details_model.dart';

class CartView extends StatefulWidget {
  const CartView({super.key});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CartCubit>().loadPersistedCartIfLoggedIn();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BaseAppBar(
        size: Size.fromHeight(kToolbarHeight),
        title: Text('سلة التسوق'),
        useCustomBackIconButton: false,
      ),
      body: SafeArea(
        child: BlocConsumer<CartCubit, CartState>(
          listenWhen: (previous, current) => current is CartRemoteSaveFailedState,
          listener: (context, state) {
            if (state is CartRemoteSaveFailedState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<CartCubit>();

            if (state is CartLoadingState) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            if (state is CartLoadErrorState) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      NotFoundData(error: state.message, enableShaderMask: false),
                      SizedBox(height: 20.h),
                      FilledButton(
                        onPressed: () => cubit.retryLoadPersistedCart(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final items = cubit.items;
            final quantities = cubit.quantities;

            if (items.isEmpty) {
              return RefreshIndicator(
                color: AppColors.kPrimaryColor,
                onRefresh: () => cubit.refreshCartFromRemote(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: 80.h),
                    Image.asset(
                      ImagesConstants.emptyCart,
                      width: 200.w,
                      height: 200.h,
                      color: context.themeData.primaryColor,
                    ),
                    SizedBox(height: defaultPadding.h),
                    Text(
                      'السلة فارغة',
                      style: context.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.w),
                      child: Text(
                        'قم باستكشاف الأصناف والأدوات المتوفرة في تطبيقنا، واطلب المنتج اللي بخاطرك، ونوصلُه لحد عندك.',
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Text(
                        'اسحب للأسفل للتحقق من السلة المحفوظة في حسابك',
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.customColors?.blackAndWhite?.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              color: AppColors.kPrimaryColor,
              onRefresh: () => cubit.refreshCartFromRemote(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    ...List.generate(items.length, (index) {
                      final tool = items.values.elementAt(index);
                      final cartItemId = items.keys.elementAt(index);
                      final quantity = quantities[cartItemId] ?? 1;
                      final selectedSubTool = cubit.selectedSubTools[cartItemId];
                      final selectedColors = cubit.selectedColors[cartItemId] ?? [];

                      return CartItemCard(
                        tool: tool,
                        quantity: quantity,
                        onIncrease: () => cubit.increaseQuantity(cartItemId),
                        onDecrease: () => cubit.decreaseQuantity(cartItemId),
                        selectedSubTool: selectedSubTool,
                        selectedColors: selectedColors,
                      );
                    }),
                    SizedBox(height: defaultPadding.h * 2),
                    OrderSummary(cubit: cubit),
                    _CustomerLocationInput(cubit: cubit),
                    PaymentMethodSelector(cubit: cubit),
                    _PaymentButton(
                      cubit: cubit,
                      ownerId: items.values.elementAt(0).ownerId,
                      context: context,
                      productDetailsModel: items.values.map((data) {
                        return ProductDetailsModel(
                          id: data.id,
                          productType: data.category.name,
                          currency: data.currencyType.hint,
                          productName: data.name,
                          productImage: data.images.first,
                          productPrice: data.price.toString(),
                          location: data.location,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CustomerLocationInput extends StatefulWidget {
  final CartCubit cubit;

  const _CustomerLocationInput({required this.cubit});

  @override
  State<_CustomerLocationInput> createState() => _CustomerLocationInputState();
}

class _CustomerLocationInputState extends State<_CustomerLocationInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.cubit.customerLocation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      bloc: widget.cubit,
      builder: (context, state) {
        // Update controller text if location changed externally
        if (_controller.text != (widget.cubit.customerLocation ?? '')) {
          _controller.text = widget.cubit.customerLocation ?? '';
        }
        return Container(
          padding: EdgeInsets.all(defaultPadding.w),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //أدخل عنوان التوصيل مع ملاحضاتك (اختياري)
              Text(
                'موقع التوصيل',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _controller,
                onChanged: (value) => widget.cubit.setCustomerLocation(value),
                decoration: InputDecoration(
                  hintText: 'أدخل عنوان التوصيل ،مع ملاحضاتك (اختياري)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: context.customColors?.formColor,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                ),
                maxLines: 3,
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProductImage extends StatelessWidget {
  final String imageUrl;

  const ProductImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80.w,
      height: 80.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: CacheImageWidget(
          url: imageUrl,
          fit: BoxFit.cover,
          width: 80.w,
          height: 80.w,
          loadingBorderAll: 12.r,
        ),
      ),
    );
  }
}

class _PaymentButton extends StatelessWidget {
  final CartCubit cubit;
  final String ownerId;
  final BuildContext context;
  final List<ProductDetailsModel>? productDetailsModel;
  const _PaymentButton({
    required this.cubit,
    required this.ownerId,
    required this.context,
    this.productDetailsModel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      bloc: cubit,
      builder: (context, state) {
        final selectedPaymentMethod = cubit.selectedPaymentMethod;

        return Container(
          padding: EdgeInsets.all(defaultPadding.w),
          decoration: BoxDecoration(
            // color: context.customColors?.formColor,
            border: Border(
              top: BorderSide(
                color: context.customColors?.dividerColor ?? Colors.grey.withValues(alpha: 0.2),
              ),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedPaymentMethod == null
                  ? null
                  : () => IsUserRegistered(
                        context: context,
                        onTap: () async {
                          // Validate location
                          if (cubit.customerLocation == null || cubit.customerLocation!.isEmpty) {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(const SnackBar(content: Text('الرجاء إدخال موقع التوصيل')));
                            return;
                          }

                          // If bank transfer, show bank transfer info modal first
                          if (selectedPaymentMethod == PaymentMethod.bankTransfer) {
                            _showBankTransferModal(context, cubit);
                          } else {
                            // For cash on delivery, proceed directly
                            await _confirmOrder(context, cubit);
                          }
                        },
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.kPrimaryColor,
                disabledBackgroundColor: Colors.grey.withValues(alpha: 0.3),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text(
                'تأكيد الطلب',
                style: context.textTheme.titleMedium?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmOrder(BuildContext context, CartCubit cubit) async {
    final overlayCtx = navigatorKey.currentState?.context;
    overlayCtx?.showLoading();

    final error = await cubit.confirmOrder();

    if (overlayCtx != null && overlayCtx.mounted) {
      overlayCtx.hideLoading();
    }

    // استخدام سياق التطبيق الرئيسي لضمان الانتقال لطلباتي وعرض الرسالة حتى بعد إغلاق النوافذ
    final navContext = navigatorKey.currentContext;
    if (navContext != null && navContext.mounted) {
      if (error == null) {
        _navigateToMyOrdersAndNotify(navContext);
        _requestAppReview();
      } else {
        ScaffoldMessenger.of(navContext).showSnackBar(SnackBar(content: Text(error)));
      }
    } else if (context.mounted) {
      if (error == null) {
        _navigateToMyOrdersAndNotify(context);
        _requestAppReview();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }

  /// طلب تقييم التطبيق بعد إتمام الطلب بنجاح، مع تأخير بسيط ليرى المستخدم
  /// رسالة التأكيد وصفحة طلباته قبل ظهور نافذة التقييم.
  void _requestAppReview() {
    unawaited(
      Future<void>.delayed(
        const Duration(milliseconds: 1500),
        () => getIt<AppReviewService>().requestReviewAfterOrder(),
      ),
    );
  }

  /// بعد تأكيد الطلب بنجاح: الانتقال مباشرة لصفحة طلباتي ليشوف المستخدم طلباته مع رسالة نجاح.
  void _navigateToMyOrdersAndNotify(BuildContext context) {
    context.read<HomeCubit>().onSelectedIndex(HomeCubit.ordersTabIndex);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تأكيد الطلب بنجاح'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showBankTransferModal(BuildContext context, CartCubit cubit) {
    // حفظ الـ context الأصلي قبل فتح النافذة
    final originalContext = context;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) => WoltModalType.bottomSheet(),
      pageListBuilder: (modalSheetContext) {
        return [
          WoltModalSheetPage(
            hasSabGradient: false,
            sabGradientColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            backgroundColor: modalSheetContext.customColors?.bottomSheetColor,
            topBarTitle: Text(
              'معلومات الحوالة البنكية',
              style: modalSheetContext.textTheme.titleLarge?.copyWith(height: 0.1),
            ),
            isTopBarLayerAlwaysVisible: true,
            trailingNavBarWidget: IconButton(
              icon: Icon(
                Icons.close,
                color: modalSheetContext.customColors?.blackAndWhite?.withValues(alpha: 0.6),
              ),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                defaultPadding.w,
                defaultPadding.h,
                defaultPadding.w,
                defaultPadding.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h),

                  SizedBox(height: 16.h),
                  const _BankAccountInfoRow(
                    bankName: 'البنك الأهلي',
                    accountNumber: DefaultSettings.alAhliBankAccountNumber,
                  ),
                  SizedBox(height: 16.h),
                  const _BankAccountInfoRow(
                    bankName: 'البنك الراجحي',
                    accountNumber: DefaultSettings.alRajhiBankAccountNumber,
                  ),
                  SizedBox(height: 24.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.of(modalSheetContext).pop();
                        // استخدام originalContext المحفوظ بدلاً من context
                        if (originalContext.mounted) {
                          await _confirmOrder(originalContext, cubit);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.kPrimaryColor,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: Text(
                        'تاكيد العملية',
                        style: modalSheetContext.textTheme.titleMedium?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ];
      },
    );
  }
}

class _BankAccountInfoRow extends StatelessWidget {
  final String bankName;
  final String accountNumber;

  const _BankAccountInfoRow({required this.bankName, required this.accountNumber});

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ رقم الحساب بنجاح'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$bankName:',
          style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4.h),
        Row(
          children: [
            Expanded(
              child: Text(
                accountNumber,
                style: context.textTheme.bodyMedium,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(width: 8.w),
            IconButton(
              icon: Icon(Icons.copy, size: 20.sp, color: AppColors.kPrimaryColor),
              onPressed: () => _copyToClipboard(context, accountNumber),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'نسخ رقم الحساب',
            ),
          ],
        ),
      ],
    );
  }
}
