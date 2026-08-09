import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_billing_app/core/di/injection_container.dart' as di;
import 'package:pos_billing_app/presentation/bloc/cart/cart_bloc.dart';
import 'package:pos_billing_app/presentation/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.initDependencies();
  runApp(const PosBillingApp());
}

class PosBillingApp extends StatelessWidget {
  const PosBillingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // App-wide singleton: one CartBloc for the whole app lifetime,
        // resolved once from get_it so every screen shares the same bill.
        BlocProvider<CartBloc>.value(value: di.sl<CartBloc>()),
      ],
      child: MaterialApp.router(
        title: 'POS Billing',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1565C0),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: false),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
