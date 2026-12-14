import 'package:flutter_test/flutter_test.dart';
import 'package:primware/shared/format_date.dart';

/// `+hh:mm`/`-hh:mm` de la zona del equipo para [local], como lo envía iDempiere.
String offsetOf(DateTime local) {
  final offset = local.timeZoneOffset;
  String two(int n) => n.abs().toString().padLeft(2, '0');
  return '${offset.isNegative ? '-' : '+'}${two(offset.inHours)}:${two(offset.inMinutes % 60)}';
}

void main() {
  // Los casos se arman con la zona del equipo para que el test pase en cualquier zona. En Chile
  // continental (-03:00) el primero es exactamente el DateOrdered del pedido 80006.
  final local = DateTime(2026, 12, 8, 17, 28, 42);

  test('fecha con desfase de iDempiere se muestra en hora local', () {
    expect(formatIdempiereDateUI('2026-12-08T17:28:42${offsetOf(local)}'), '08/12/2026 05:28 PM');
  });

  test('fecha en UTC con Z se convierte a hora local', () {
    expect(formatIdempiereDateUI(local.toUtc().toIso8601String()), '08/12/2026 05:28 PM');
  });

  test('fechas sin hora o sin zona no se corren', () {
    expect(formatIdempiereDateUI('2026-12-08'), '08/12/2026 12:00 AM');
    expect(formatIdempiereDateUI('2026-12-08T17:28:42'), '08/12/2026 05:28 PM');
  });

  test('vacío e inválido', () {
    expect(formatIdempiereDateUI(''), '---');
    expect(formatIdempiereDateUI('inválida'), 'inválida');
  });
}
