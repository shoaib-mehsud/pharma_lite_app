import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pharma_lite_app/core/theme/app_theme.dart';
import 'package:pharma_lite_app/data/mock_pharmacy_data.dart';
import 'package:pharma_lite_app/providers/auth_provider.dart';
import 'package:pharma_lite_app/providers/cart_provider.dart';
import 'package:pharma_lite_app/providers/inventory_provider.dart';
import 'package:pharma_lite_app/providers/reports_provider.dart';
import 'package:pharma_lite_app/screens/auth/login_screen.dart';
import 'package:pharma_lite_app/screens/inventory/add_edit_product_screen.dart';

void main() {
  testWidgets('LoginScreen renders and rejects empty submission', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('AddEditProductScreen rejects empty fields and invalid price', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => InventoryProvider(),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AddEditProductScreen(),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Save Medicine'));
    await tester.tap(find.text('Save Medicine'));
    await tester.pump();

    expect(find.text('Medicine name is required.'), findsOneWidget);
    expect(find.text('Strength is required.'), findsOneWidget);
    expect(find.text('Enter price > 0.'), findsOneWidget);

    // Enter zero price and re-validate
    await tester.enterText(find.widgetWithText(TextField, 'e.g. 200'), '0');
    await tester.ensureVisible(find.text('Save Medicine'));
    await tester.tap(find.text('Save Medicine'));
    await tester.pump();

    expect(find.text('Enter price > 0.'), findsOneWidget);
  });

  test(
    'Local FEFO checkout on Panadol 500mg splits 60 units across PND-101 & PND-205 with COGS 9100',
    () {
      final inventory = InventoryProvider();
      final reports = ReportsProvider();
      final cart = CartProvider();

      final panadol = inventory.findById('prod-panadol')!;
      for (var i = 0; i < 60; i++) {
        final err = cart.addToCart(panadol);
        expect(err, isNull);
      }

      final sale = cart.checkout(
        inventoryProvider: inventory,
        reportsProvider: reports,
        cashier: MockPharmacyData.ownerUser,
      );

      expect(sale.items, hasLength(1));
      final item = sale.items.first;
      expect(item.quantity, 60);
      expect(item.batchesConsumed, hasLength(2));
      expect(item.batchesConsumed[0].batchNumber, 'PND-101');
      expect(item.batchesConsumed[0].qtyDeducted, 50);
      expect(item.batchesConsumed[1].batchNumber, 'PND-205');
      expect(item.batchesConsumed[1].qtyDeducted, 10);
      expect(sale.totalCogs, 9100);
      expect(sale.netTotal, 12000);
      expect(sale.grossProfit, 2900);

      final updatedPanadol = inventory.findById('prod-panadol')!;
      expect(updatedPanadol.totalUsableStock, 90);
      expect(updatedPanadol.activeBatchCount, 1);
    },
  );
}
