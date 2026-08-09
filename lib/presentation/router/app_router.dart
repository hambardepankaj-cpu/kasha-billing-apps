import 'package:go_router/go_router.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/presentation/screens/add_product_screen.dart';
import 'package:pos_billing_app/presentation/screens/billing_screen.dart';
import 'package:pos_billing_app/presentation/screens/home_screen.dart';
import 'package:pos_billing_app/presentation/screens/invoice_history_screen.dart';
import 'package:pos_billing_app/presentation/screens/product_list_screen.dart';
import 'package:pos_billing_app/presentation/screens/receipt_screen.dart';
import 'package:pos_billing_app/presentation/screens/settings_screen.dart';

class AppRoutes {
  AppRoutes._();
  static const home = '/';
  static const products = '/products';
  static const addProduct = '/products/add';
  static const billing = '/billing';
  static const receipt = '/receipt';
  static const invoices = '/invoices';
  static const settings = '/settings';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.products,
      builder: (context, state) => const ProductListScreen(),
    ),
    GoRoute(
      path: AppRoutes.addProduct,
      builder: (context, state) => const AddProductScreen(),
    ),
    GoRoute(
      path: AppRoutes.billing,
      builder: (context, state) => const BillingScreen(),
    ),
    GoRoute(
      path: AppRoutes.receipt,
      // The just-completed Invoice is passed via `extra` rather than
      // re-fetched by id — checkout already has the object in hand,
      // and this avoids a redundant Hive read right after the write.
      builder: (context, state) => ReceiptScreen(invoice: state.extra as Invoice),
    ),
    GoRoute(
      path: AppRoutes.invoices,
      builder: (context, state) => const InvoiceHistoryScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
