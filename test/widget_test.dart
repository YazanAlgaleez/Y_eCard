import 'package:y_ecard/features/store/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y_ecard/features/printer/cubit/printer_cubit.dart';
import 'package:y_ecard/features/printer/models/printer_device_model.dart';
import 'package:y_ecard/features/printer/services/bluetooth_printer_service.dart';
import 'package:y_ecard/core/theme/theme_cubit.dart';
import 'package:y_ecard/main.dart';

class _FakeBluetoothPrinterService extends BluetoothPrinterService {
  final List<PrinterDeviceModel> devices;

  const _FakeBluetoothPrinterService(this.devices);

  @override
  Future<List<PrinterDeviceModel>> getPairedDevices({
    String? preferredMacAddress,
  }) async {
    return filterPairedPrinters(
      devices,
      preferredMacAddress: preferredMacAddress,
    );
  }

  @override
  Future<void> connect(PrinterDeviceModel device) async {}

  @override
  Future<void> disconnect() async {}
}

Widget _buildTestApp() {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ThemeCubit()),
      BlocProvider(create: (_) => PrinterCubit()),
    ],
    child: const TopUpStoreApp(home: HomeScreen()),
  );
}

void main() {
  testWidgets('Y eCard home screen renders catalog and wallet summary', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());

    expect(find.text('Y eCard'), findsOneWidget);
    expect(find.text('145.50 د.أ'), findsOneWidget);
    expect(find.text('ببجي موبايل'), findsWidgets);
  });

  testWidgets('Category filter narrows displayed products', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());

    await tester.tap(find.text('بطاقات رقمية'));
    await tester.pumpAndSettle();

    expect(find.text('جوجل بلاي'), findsWidgets);
    expect(find.text('ببجي موبايل'), findsNothing);
  });

  testWidgets(
    'Navigation opens LevelsScreen, AccountSettingsScreen, History, and PrinterSettings',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildTestApp());

      await tester.tap(find.text('جملة - مستوى 2'));
      await tester.pumpAndSettle();
      expect(find.text('مستويات التجار'), findsOneWidget);
      expect(find.text('المستوى الحالي'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('إعدادات الحساب'), findsOneWidget);
      expect(find.text('الوضع الداكن'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('السجل'));
      await tester.pumpAndSettle();
      expect(find.text('سجل العمليات'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('الطابعة'));
      await tester.pumpAndSettle();
      expect(find.text('إعدادات الطابعة'), findsOneWidget);
      expect(find.text('بحث عن الطابعات المقترنة'), findsOneWidget);
    },
  );

  testWidgets('Product details and receipt flow work without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildTestApp());

    final pubgFinder = find.text('ببجي موبايل').first;
    await tester.ensureVisible(pubgFinder);
    await tester.tap(pubgFinder);
    await tester.pumpAndSettle();

    expect(find.text('معرف اللاعب (Player ID)'), findsOneWidget);
    expect(find.text('تأكيد الشراء'), findsOneWidget);

    await tester.tap(find.text('تأكيد الشراء'));
    await tester.pumpAndSettle();

    expect(find.text('تم تنفيذ الطلب بنجاح!'), findsOneWidget);
    expect(find.text('طلب جديد'), findsOneWidget);
  });

  testWidgets(
    'Responsive and adaptive layouts handle ultra-compact, landscape, and tablet sizes',
    (WidgetTester tester) async {
      // Ultra-compact phone (290x580 dp)
      tester.view.physicalSize = const Size(870, 1740);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildTestApp());
      expect(find.text('Y eCard'), findsOneWidget);
      expect(find.text('145.50 د.أ'), findsOneWidget);

      // Compact landscape phone (640x360 dp)
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 3.0;
      await tester.pumpAndSettle();
      expect(find.text('Y eCard'), findsOneWidget);

      // Wide tablet (900x1200 dp -> 4 grid columns)
      tester.view.physicalSize = const Size(1800, 2400);
      tester.view.devicePixelRatio = 2.0;
      await tester.pumpAndSettle();

      final sliverGrid = tester.widget<SliverGrid>(find.byType(SliverGrid));
      final delegate =
          sliverGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 4);
    },
  );

  test('BluetoothPrinterService filters known printers, prioritizes last used, and falls back', () async {
    const posPrinter = PrinterDeviceModel(name: 'POS-58mm', macAddress: '00:11:22:33:44:55');
    const zjPrinter = PrinterDeviceModel(name: 'ZJ-5802', macAddress: '00:11:22:33:44:66');
    const buds = PrinterDeviceModel(name: 'Galaxy Buds', macAddress: 'AA:BB:CC:DD:EE:01');
    const customDevice = PrinterDeviceModel(name: 'OfficeBox', macAddress: 'AA:BB:CC:DD:EE:02');

    const service = BluetoothPrinterService();

    // Only known printers returned when mixed with non-printers.
    final filtered = service.filterPairedPrinters(
      const [buds, posPrinter, zjPrinter, customDevice],
    );
    expect(filtered, const [posPrinter, zjPrinter]);

    // Saved MAC address is included and placed first even with non-standard name.
    final prioritized = service.filterPairedPrinters(
      const [buds, posPrinter, customDevice],
      preferredMacAddress: customDevice.macAddress,
    );
    expect(prioritized, const [customDevice, posPrinter]);

    // Fallback returns full list if nothing matches known printer names or saved MAC.
    final fallback = service.filterPairedPrinters(const [buds, customDevice]);
    expect(fallback, const [buds, customDevice]);

    // PrinterCubit remembers lastPrinterMacAddress across disconnect and reload.
    final cubit = PrinterCubit(
      printerService: const _FakeBluetoothPrinterService([buds, posPrinter, customDevice]),
    );
    addTearDown(cubit.close);

    await cubit.connectToPrinter(customDevice);
    expect(cubit.state.lastPrinterMacAddress, customDevice.macAddress);

    await cubit.disconnectPrinter();
    expect(cubit.state.isConnected, isFalse);
    expect(cubit.state.lastPrinterMacAddress, customDevice.macAddress);

    await cubit.loadPairedPrinters();
    expect(cubit.state.pairedDevices, const [customDevice, posPrinter]);
  });
}
