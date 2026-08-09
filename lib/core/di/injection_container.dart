import 'package:get_it/get_it.dart';
import 'package:pos_billing_app/data/datasources/invoice_local_datasource.dart';
import 'package:pos_billing_app/data/datasources/product_local_datasource.dart';
import 'package:pos_billing_app/data/datasources/settings_local_datasource.dart';
import 'package:pos_billing_app/data/repositories/invoice_repository_impl.dart';
import 'package:pos_billing_app/data/repositories/product_repository_impl.dart';
import 'package:pos_billing_app/domain/repositories/invoice_repository.dart';
import 'package:pos_billing_app/domain/repositories/product_repository.dart';
import 'package:pos_billing_app/domain/usecases/add_product.dart';
import 'package:pos_billing_app/domain/usecases/checkout.dart';
import 'package:pos_billing_app/domain/usecases/find_product_by_barcode.dart';
import 'package:pos_billing_app/domain/usecases/get_invoices.dart';
import 'package:pos_billing_app/domain/usecases/get_products.dart';
import 'package:pos_billing_app/presentation/bloc/cart/cart_bloc.dart';
import 'package:pos_billing_app/presentation/bloc/invoice/invoice_bloc.dart';
import 'package:pos_billing_app/presentation/bloc/product/product_bloc.dart';
import 'package:pos_billing_app/services/hive_service.dart';
import 'package:pos_billing_app/services/printer_service.dart';
import 'package:pos_billing_app/services/receipt_builder.dart';

final sl = GetIt.instance;

/// Registers every dependency exactly once. Call from main() after
/// HiveService.init() has already opened the boxes, since several
/// registrations below need the open boxes synchronously.
Future<void> initDependencies() async {
  // ---- Services (external/hardware) ----
  final hiveService = HiveService();
  await hiveService.init();
  sl.registerSingleton<HiveService>(hiveService);

  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(sl<HiveService>().settingsBox),
  );

  sl.registerLazySingleton<ReceiptBuilder>(
    () => ReceiptBuilder(settings: sl<SettingsLocalDataSource>()),
  );

  sl.registerLazySingleton<PrinterService>(
    () => PrinterService(receiptBuilder: sl<ReceiptBuilder>()),
  );

  // ---- Data sources ----
  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSource(sl<HiveService>().productBox),
  );
  sl.registerLazySingleton<InvoiceLocalDataSource>(
    () => InvoiceLocalDataSource(sl<HiveService>().invoiceBox),
  );

  // ---- Repositories ----
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(sl<ProductLocalDataSource>()),
  );
  sl.registerLazySingleton<InvoiceRepository>(
    () => InvoiceRepositoryImpl(sl<InvoiceLocalDataSource>()),
  );

  // ---- Usecases ----
  sl.registerLazySingleton(() => GetProducts(sl<ProductRepository>()));
  sl.registerLazySingleton(() => AddProduct(sl<ProductRepository>()));
  sl.registerLazySingleton(() => FindProductByBarcode(sl<ProductRepository>()));
  sl.registerLazySingleton(() => GetInvoices(sl<InvoiceRepository>()));
  sl.registerLazySingleton(() => Checkout(
        invoiceRepository: sl<InvoiceRepository>(),
        productRepository: sl<ProductRepository>(),
      ));

  // ---- BLoCs ----
  // ProductBloc and InvoiceBloc are factories: each screen that needs
  // one creates its own instance and disposes it on navigation away.
  sl.registerFactory(() => ProductBloc(
        getProducts: sl<GetProducts>(),
        addProduct: sl<AddProduct>(),
      ));
  sl.registerFactory(() => InvoiceBloc(getInvoices: sl<GetInvoices>()));

  // CartBloc is a singleton on purpose: the bill being built must
  // survive navigating to the scanner, the product list, and back.
  sl.registerLazySingleton(() => CartBloc(checkoutUseCase: sl<Checkout>()));
}
