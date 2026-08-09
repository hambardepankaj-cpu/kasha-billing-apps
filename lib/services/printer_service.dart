import 'package:fpdart/fpdart.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/services/receipt_builder.dart';

/// Wraps print_bluetooth_thermal so the rest of the app talks to a
/// stable, testable interface instead of the plugin's static API
/// directly. All calls return Either<Failure, T> to match the rest
/// of the app's error-handling style.
class PrinterService {
  final ReceiptBuilder receiptBuilder;
  PrinterService({required this.receiptBuilder});

  Future<Either<Failure, Unit>> requestPermissions() async {
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    final allGranted = statuses.values.every(
      (s) => s.isGranted || s.isLimited,
    );

    if (!allGranted) {
      return left(const PrinterFailure(
        'Bluetooth/location permission was not granted. Enable it in system settings to print.',
      ));
    }
    return right(unit);
  }

  Future<Either<Failure, List<BluetoothInfo>>> scanPairedPrinters() async {
    try {
      final devices = await PrintBluetoothThermal.pairedBluetooths;
      return right(devices);
    } catch (e) {
      return left(PrinterFailure('Could not list paired Bluetooth devices: $e'));
    }
  }

  Future<Either<Failure, Unit>> connect(String macAddress) async {
    try {
      final connected = await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
      if (!connected) {
        return left(const PrinterFailure('Could not connect to the printer'));
      }
      return right(unit);
    } catch (e) {
      return left(PrinterFailure('Printer connection error: $e'));
    }
  }

  Future<bool> isConnected() async {
    try {
      return await PrintBluetoothThermal.connectionStatus;
    } catch (_) {
      return false;
    }
  }

  Future<Either<Failure, Unit>> disconnect() async {
    try {
      await PrintBluetoothThermal.disconnect;
      return right(unit);
    } catch (e) {
      return left(PrinterFailure('Failed to disconnect printer: $e'));
    }
  }

  /// Builds the ESC/POS byte stream for [invoice] and streams it to
  /// the currently connected printer. Caller is responsible for
  /// ensuring [connect] succeeded first (or gets back a PrinterFailure
  /// here if the connection has since dropped).
  Future<Either<Failure, Unit>> printInvoice(Invoice invoice) async {
    try {
      final connected = await PrintBluetoothThermal.connectionStatus;
      if (!connected) {
        return left(const PrinterFailure('Printer is not connected'));
      }
      final bytes = await receiptBuilder.build(invoice);
      final result = await PrintBluetoothThermal.writeBytes(bytes);
      if (!result) {
        return left(const PrinterFailure('Printer rejected the print job'));
      }
      return right(unit);
    } catch (e) {
      return left(PrinterFailure('Printing failed: $e'));
    }
  }
}
