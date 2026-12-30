import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/mock_pharmacy_data.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/reports_provider.dart';
import 'screens/auth/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = Firebase.apps.isNotEmpty;
  } catch (e) {
    debugPrint(
      'Firebase initialization skipped; falling back to local mode: $e',
    );
  }

  runApp(PharmaLiteApp(useFirebase: firebaseReady));
}

class PharmaLiteApp extends StatelessWidget {
  const PharmaLiteApp({super.key, this.useFirebase = false});

  final bool useFirebase;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(useFirebase: useFirebase),
        ),
        ChangeNotifierProxyProvider<AuthProvider, InventoryProvider>(
          create: (_) => InventoryProvider(useFirebase: useFirebase),
          update: (_, auth, inventory) {
            final provider =
                inventory ?? InventoryProvider(useFirebase: useFirebase);
            provider.bindToAuth(auth.isLoggedIn);
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider(useFirebase: useFirebase),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ReportsProvider>(
          create: (_) => ReportsProvider(
            useFirebase: useFirebase,
            initialSales: useFirebase ? null : MockPharmacyData.initialSales(),
          ),
          update: (_, auth, reports) {
            final provider =
                reports ??
                ReportsProvider(
                  useFirebase: useFirebase,
                  initialSales: useFirebase
                      ? null
                      : MockPharmacyData.initialSales(),
                );
            provider.bindToAuth(auth.isLoggedIn);
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'PharmaLite',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
