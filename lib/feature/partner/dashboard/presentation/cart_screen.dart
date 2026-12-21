import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';

import '../../../../constants/color.dart';
import '../../../../helpers/all_routes.dart';
import '../../../../helpers/toast.dart';
import '../../../../providers/cart_provider.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import 'widgets/commerce/cart_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        context.read<CartProvider>().fetchCart();
      } catch (_) {}
    });
  }

  void _confirmClearCart() {
    showDialog(
      context: context,
      builder: (_) => ClearCartDialog(
        hostContext: context,
        onConfirm: () {
          context.read<CartProvider>().clearCart();
          ToastUtil.showSuccessMessage('Cart cleared');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final cartLines = cartProvider.cartLines;
    final localItems = cartProvider.localCartItems;
    final isCartEmpty = cartLines.isEmpty && localItems.isEmpty;

    final Widget body;
    if (cartProvider.isLoading) {
      body = const CartShimmer();
    } else if (isCartEmpty) {
      body = CartEmptyState(onBrowse: () => Navigator.pop(context));
    } else {
      body = Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  itemCount: cartLines.isNotEmpty
                      ? cartLines.length
                      : localItems.length,
                  itemBuilder: (context, index) => cartLines.isNotEmpty
                      ? _serverLineCard(context, index)
                      : _localItemCard(context, index),
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: CartSummaryPanel(
                itemCount: cartProvider.totalItemsCount,
                subtotalText: cartProvider.formattedSubtotal,
                deliveryFee: cartProvider.deliveryFee,
                grandTotalText: cartProvider.formattedGrandTotal,
                onCheckout: () =>
                    Navigator.pushNamed(context, Routes.orderNowScreen),
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColorsTheme.pageBackground(context),
      body: Column(
        children: [
          HeroPageHeader(
            title: 'My Cart'.tr,
            subtitle: cartProvider.isLoading
                ? 'Loading your cart...'.tr
                : isCartEmpty
                    ? 'Your Cart is Empty'.tr
                    : '${cartProvider.totalItemsCount} items',
            trailing: !isCartEmpty && !cartProvider.isLoading
                ? HeroActionButton(icon: Icons.delete_outline_rounded, label: 'Clear'.tr, onTap: _confirmClearCart)
                : null,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  /// Server cart line (quantity changes go through the cart API).
  Widget _serverLineCard(BuildContext context, int index) {
    final cart = context.read<CartProvider>();
    final line = cart.cartLines[index];
    final product = line.product;
    final quantity = line.quantity ?? 1;

    void changeQuantity(int newQuantity) {
      if (line.id != null && product?.slug != null) {
        cart.updateLineQuantity(
          lineItemId: line.id!,
          productSlug: product!.slug!,
          variantSku: line.variant?.sku,
          newQuantity: newQuantity,
        );
      }
    }

    return CartItemCard(
      accentColor: AccentStripCard.accentAt(index),
      imageUrl: product?.image?.url ?? '',
      title: product?.name ?? '',
      priceText: line.lineTotal?.formatted ?? line.unitPrice?.formatted ?? '',
      quantity: quantity,
      onRemove: () {
        if (line.id != null) {
          cart.deleteLineItem(line.id!);
          ToastUtil.showSuccessMessage('Item removed from cart');
        }
      },
      onDecrement: () => changeQuantity(quantity - 1),
      onIncrement: () => changeQuantity(quantity + 1),
    );
  }

  /// Local (not yet synced) cart item.
  Widget _localItemCard(BuildContext context, int index) {
    final cart = context.read<CartProvider>();
    final item = cart.localCartItems[index];
    final product = item.product;
    final quantity = item.quantity;

    return CartItemCard(
      accentColor: AccentStripCard.accentAt(index),
      imageUrl: product.image?.url ?? '',
      title: product.name ?? 'Product Item',
      priceText: '৳ ${item.totalPrice.toStringAsFixed(2)}',
      quantity: quantity,
      onRemove: () {
        cart.removeFromLocalCart(index);
        ToastUtil.showSuccessMessage('Item removed from cart');
      },
      onDecrement: () => cart.updateLocalQuantity(index, quantity - 1),
      onIncrement: () => cart.updateLocalQuantity(index, quantity + 1),
    );
  }
}

