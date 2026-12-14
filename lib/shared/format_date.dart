import 'package:intl/intl.dart';

// El REST de iDempiere devuelve las fechas con hora como instantes reales, con el desfase del
// servidor (`2026-12-07T16:00:00-05:00`) o en UTC con `Z`: se muestran en la hora local del
// dispositivo. Las fechas sin hora (`2026-12-07`) o sin zona no cambian.
// Antes no se convertía y la hora salía adelantada por la diferencia con UTC (en Panamá, un
// pedido de las 16:00 se mostraba a las 09:00 PM). El cierre de caja tiene sus propias
// funciones en `close_cash_dates.dart`.
String formatIdempiereDateUI(String dateStr) {
  if (dateStr.isEmpty) return '---';
  try {
    return DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.parse(dateStr).toLocal());
  } catch (_) {
    return dateStr;
  }
}

String formatDateUI(String dateStr) {
  if (dateStr.isEmpty) return '---';
  try {
    final DateTime dt = DateTime.parse(dateStr).toLocal();
    return DateFormat('dd/MM/yyyy hh:mm a').format(dt);
  } catch (e) {
    return dateStr;
  }
}
