import 'package:intl/intl.dart';
import 'package:primware/shared/format_date_api.dart';

// El REST de iDempiere lee las fechas con hora con `Instant.parse`: la `Z` significa UTC real.
// Por eso la entrada se toma como hora local del dispositivo y se convierte a UTC antes de
// enviarla (Panamá, UTC-5: 21:23 local -> 02:23Z del día siguiente); el servidor la guarda en
// su zona. Antes se enviaba la hora local con una `Z` y DateTrx quedaba corrido en la BD por
// la diferencia con UTC (5 h antes en Panamá, 3 h en Chile).
// Si la entrada ya trae `Z`, se asume que ya está en UTC y se envía igual.
String formatCloseCashDateForApi(String input) {
  final s = input.trim();
  if (s.isEmpty) return s;

  if (RegExp(r"Z$").hasMatch(s) && s.contains('T')) return s;

  // `parseStrict` devuelve un DateTime en la zona local del dispositivo.
  DateTime dt;
  try {
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) {
      dt = DateFormat('yyyy-MM-dd').parseStrict(s);
    } else if (RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$').hasMatch(s)) {
      dt = DateFormat('yyyy-MM-dd HH:mm:ss').parseStrict(s);
    } else {
      dt = DateFormat('yyyy-MM-dd HH:mm').parseStrict(s);
    }
  } catch (e) {
    throw FormatException('Formato de fecha no soportado: $s');
  }

  return formatDateTimeForApi(dt);
}

// El REST devuelve DateTrx y DateFrom como instantes reales (en UTC con `Z` o con desfase,
// p. ej. `-05:00`): se muestran en la hora local del dispositivo. Los cierres creados antes
// del arreglo de `formatCloseCashDateForApi` se verán con la hora corrida que quedó en la BD.
String formatCloseCashDateUI(String value) {
  if (value.isEmpty) return '---';
  try {
    final date = DateTime.parse(value).toLocal();
    return DateFormat('dd/MM/yyyy hh:mm a').format(date);
  } catch (_) {
    return value;
  }
}
