import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:pos_billing_app/data/datasources/settings_local_datasource.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';

/// Builds the raw ESC/POS byte stream for a printed receipt from an
/// [Invoice]. Kept separate from PrinterService so the byte-building
/// logic (which needs no Bluetooth connection) can be unit tested on
/// its own. Shop name/address/phone/footer are read live from
/// [SettingsLocalDataSource] on every build() call, so editing them
/// in the Settings screen takes effect on the very next print — no
/// need to re-resolve this class from DI.
class ReceiptBuilder {
  final SettingsLocalDataSource settings;

  ReceiptBuilder({required this.settings});

  Future<List<int>> build(Invoice invoice) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    final bytes = <int>[];
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);
    final dateFmt = DateFormat('dd-MM-yyyy HH:mm');
    final shopName = settings.shopName;
    final shopAddress = settings.shopAddress;
    final shopPhone = settings.shopPhone;
    final footerNote = settings.footerNote;

    bytes.addAll(generator.text(
      shopName,

      styles: const PosStyles(
        align: PosAlign.center,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
        bold: true,
      ),
    ));

    if (shopAddress != null) {
      bytes.addAll(generator.text(shopAddress!, styles: const PosStyles(align: PosAlign.center)));
    }
    if (shopPhone != null) {
      bytes.addAll(generator.text('Ph: $shopPhone', styles: const PosStyles(align: PosAlign.center)));
    }

    bytes.addAll(generator.hr());
    bytes.addAll(generator.text('Invoice: ${invoice.invoiceNumber}'));
    bytes.addAll(generator.text('Date: ${dateFmt.format(invoice.createdAt)}'));
    bytes.addAll(generator.hr());

    bytes.addAll(generator.row([
      PosColumn(text: 'Item', width: 6, styles: const PosStyles(bold: true)),
      PosColumn(text: 'Qty', width: 2, styles: const PosStyles(bold: true, align: PosAlign.right)),
      PosColumn(text: 'Amt', width: 4, styles: const PosStyles(bold: true, align: PosAlign.right)),
    ]));
    bytes.addAll(generator.hr());

    for (final item in invoice.items) {
      bytes.addAll(generator.row([
        PosColumn(text: item.product.name, width: 6),
        PosColumn(text: '${item.quantity}', width: 2, styles: const PosStyles(align: PosAlign.right)),
        PosColumn(
          text: currency.format(item.lineTotal),
          width: 4,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]));
      if (item.discountAmount > 0) {
        bytes.addAll(generator.text(
          '  discount -${currency.format(item.discountAmount)}',
          styles: const PosStyles(align: PosAlign.right, fontType: PosFontType.fontB),
        ));
      }
    }

    bytes.addAll(generator.hr());
    bytes.addAll(_totalRow(generator, 'Subtotal', invoice.subtotal, currency));
    if (invoice.totalDiscount > 0) {
      bytes.addAll(_totalRow(generator, 'Discount', -invoice.totalDiscount, currency));
    }
    if (invoice.totalTax > 0) {
      bytes.addAll(_totalRow(generator, 'Tax', invoice.totalTax, currency));
    }
    bytes.addAll(generator.hr(ch: '='));
    bytes.addAll(_totalRow(generator, 'TOTAL', invoice.grandTotal, currency, bold: true));
    bytes.addAll(_totalRow(generator, 'Paid (${invoice.paymentMethod})', invoice.amountPaid, currency));
    if (invoice.changeReturned > 0) {
      bytes.addAll(_totalRow(generator, 'Change', invoice.changeReturned, currency));
    }

    bytes.addAll(generator.hr());
    bytes.addAll(generator.text(
      footerNote,
      styles: const PosStyles(align: PosAlign.center),
    ));
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return bytes;
  }

  List<int> _totalRow(
    Generator generator,
    String label,
    double amount,
    NumberFormat currency, {
    bool bold = false,
  }) {
    return generator.row([
      PosColumn(text: label, width: 8, styles: PosStyles(bold: bold)),
      PosColumn(
        text: currency.format(amount),
        width: 4,
        styles: PosStyles(bold: bold, align: PosAlign.right),
      ),
    ]);
  }
}
