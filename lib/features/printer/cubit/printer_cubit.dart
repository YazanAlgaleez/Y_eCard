import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/app_local_storage.dart';
import '../models/printer_device_model.dart';
import '../models/receipt_print_data.dart';
import '../services/bluetooth_printer_service.dart';
import 'printer_state.dart';

/// Coordinates Bluetooth permissions, paired printer selection, connection,
/// ESC/POS receipt printing, and local printer persistence without blocking the UI.
class PrinterCubit extends Cubit<PrinterState> {
  final BluetoothPrinterService _printerService;
  final AppLocalStorage? _storage;

  PrinterCubit({
    BluetoothPrinterService? printerService,
    AppLocalStorage? storage,
  })  : _printerService = printerService ?? const BluetoothPrinterService(),
        _storage = storage,
        super(
          PrinterState(
            lastPrinterMacAddress: storage?.getLastPrinterMac(),
            lastPrinterName: storage?.getLastPrinterName(),
          ),
        );

  Future<void> loadPairedPrinters() async {
    emit(
      state.copyWith(
        status: PrinterStatus.loadingDevices,
        clearError: true,
        clearStatusMessage: true,
      ),
    );

    try {
      final preferredMac = state.lastPrinterMacAddress ??
          state.connectedPrinter?.macAddress ??
          _storage?.getLastPrinterMac();
      final savedName = state.lastPrinterName ?? _storage?.getLastPrinterName();

      final devices = await _printerService.getPairedDevices(
        preferredMacAddress: preferredMac,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status:
              state.isConnected ? PrinterStatus.connected : PrinterStatus.idle,
          pairedDevices: devices,
          lastPrinterMacAddress: preferredMac,
          lastPrinterName: savedName,
          statusMessage: devices.isEmpty
              ? 'لا توجد أجهزة بلوتوث مقترنة على الهاتف.'
              : null,
          clearError: true,
        ),
      );
    } on PrinterServiceException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          errorMessage: 'حدث خطأ غير متوقع أثناء البحث عن الطابعات المقترنة.',
        ),
      );
    }
  }

  Future<void> connectToPrinter(PrinterDeviceModel device) async {
    emit(
      state.copyWith(
        status: PrinterStatus.connecting,
        clearError: true,
        clearStatusMessage: true,
      ),
    );

    try {
      await _printerService.connect(device);
      if (isClosed) return;

      // Persist the successfully connected printer
      try {
        await _storage?.saveLastPrinter(
          macAddress: device.macAddress,
          name: device.name,
        );
      } catch (_) {}

      emit(
        state.copyWith(
          status: PrinterStatus.connected,
          isConnected: true,
          connectedPrinter: device,
          lastPrinterMacAddress: device.macAddress,
          lastPrinterName: device.name,
          statusMessage: 'تم الاتصال بالطابعة: ${device.name}',
          clearError: true,
        ),
      );
    } on PrinterServiceException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          isConnected: false,
          clearConnectedPrinter: true,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          isConnected: false,
          clearConnectedPrinter: true,
          errorMessage: 'تعذر الاتصال بالطابعة المحددة.',
        ),
      );
    }
  }

  Future<void> connectToLastPrinter() async {
    final mac = state.lastPrinterMacAddress ?? _storage?.getLastPrinterMac();
    final name = state.lastPrinterName ?? _storage?.getLastPrinterName();

    if (mac == null || mac.trim().isEmpty) {
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          errorMessage: 'لا توجد طابعة محفوظة للاتصال السريع بها.',
        ),
      );
      return;
    }

    final targetDevice = PrinterDeviceModel(
      macAddress: mac.trim(),
      name: (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : 'طابعة محفوظة',
    );

    await connectToPrinter(targetDevice);
  }

  Future<void> disconnectPrinter() async {
    try {
      await _printerService.disconnect();
    } catch (_) {
      // Ensure local UI state resets cleanly even if socket already closed.
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        status: PrinterStatus.idle,
        isConnected: false,
        clearConnectedPrinter: true,
        clearError: true,
        statusMessage: 'تم فصل الطابعة.',
      ),
    );
  }

  Future<void> printReceipt(ReceiptPrintData receipt) async {
    if (!state.isConnected || state.connectedPrinter == null) {
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          errorMessage: 'يرجى اختيار طابعة بلوتوث والاتصال بها أولاً.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: PrinterStatus.printing,
        clearError: true,
        clearStatusMessage: true,
      ),
    );

    try {
      await _printerService.printReceipt(receipt);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PrinterStatus.printSuccess,
          statusMessage: 'تمت طباعة الإيصال بنجاح!',
          clearError: true,
        ),
      );
    } on PrinterServiceException catch (error) {
      final stillConnected = await _printerService.isConnected();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          isConnected: stillConnected,
          clearConnectedPrinter: !stillConnected,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PrinterStatus.error,
          errorMessage: 'حدث خطأ أثناء إرسال الإيصال إلى الطابعة.',
        ),
      );
    }
  }

  void clearFeedback() {
    emit(
      state.copyWith(
        status:
            state.isConnected ? PrinterStatus.connected : PrinterStatus.idle,
        clearError: true,
        clearStatusMessage: true,
      ),
    );
  }
}