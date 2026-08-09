import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_billing_app/core/di/injection_container.dart';
import 'package:pos_billing_app/presentation/bloc/cart/cart_bloc.dart';
import 'package:pos_billing_app/presentation/bloc/product/product_bloc.dart';
import 'package:pos_billing_app/presentation/router/app_router.dart';
import 'package:pos_billing_app/presentation/widgets/product_tile.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductBloc>()..add(const ProductsLoadRequested()),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatelessWidget {
  const _ProductListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          // Tapping a product below adds it straight to the shared
          // CartBloc; this badge lets the cashier jump to the bill
          // without going back through Home.
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              return IconButton(
                tooltip: 'Go to bill',
                onPressed: () => context.push(AppRoutes.billing),
                icon: Badge(
                  label: Text('${cartState.itemCount}'),
                  isLabelVisible: cartState.itemCount > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name or barcode',
                prefixIcon: Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
              onChanged: (q) => context.read<ProductBloc>().add(ProductSearchChanged(q)),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push(AppRoutes.addProduct);
          if (context.mounted) {
            context.read<ProductBloc>().add(const ProductsLoadRequested());
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state.status == ProductStatus.loading || state.status == ProductStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == ProductStatus.failure) {
            return Center(child: Text(state.errorMessage ?? 'Something went wrong'));
          }
          final products = state.filteredProducts;
          if (products.isEmpty) {
            return const Center(child: Text('No products yet. Tap "Add product" to start.'));
          }
          return ListView.separated(
            itemCount: products.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final product = products[i];
              return ProductTile(
                product: product,
                onTap: () {
                  context.read<CartBloc>().add(CartItemAdded(product));
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text('Added "${product.name}" to bill'),
                      duration: const Duration(seconds: 1),
                    ));
                },
              );
            },
          );
        },
      ),
    );
  }
}
