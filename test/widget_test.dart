import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:opora_mobile/app.dart';
import 'package:opora_mobile/features/ble/data/coordinator/ble_device_coordinator.dart';
import 'package:opora_mobile/features/ble/presentation/bloc/ble_device_bloc.dart';

void main() {
  testWidgets('App renders with tab navigation', (WidgetTester tester) async {
    final coordinator = BleDeviceCoordinator();

    await tester.pumpWidget(
      RepositoryProvider<BleDeviceCoordinator>(
        create: (_) => coordinator,
        child: BlocProvider<BleDeviceBloc>(
          create: (_) => BleDeviceBloc(coordinator: coordinator),
          child: const OporaApp(),
        ),
      ),
    );

    // Wait for localization to load
    await tester.pumpAndSettle();

    // Verify bottom navigation exists
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    // Verify home tab content
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.history), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);

    await coordinator.dispose();
  });
}
