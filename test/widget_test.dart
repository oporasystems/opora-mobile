import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:opora_mobile/app.dart';
import 'package:opora_mobile/features/ble/data/coordinator/ble_device_coordinator.dart';
import 'package:opora_mobile/features/ble/presentation/bloc/ble_device_bloc.dart';

void main() {
  testWidgets('App renders scan button', (WidgetTester tester) async {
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

    expect(find.text('Scan for device'), findsOneWidget);
    expect(find.byIcon(Icons.bluetooth_searching), findsOneWidget);

    await coordinator.dispose();
  });
}
