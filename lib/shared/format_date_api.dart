import 'package:intl/intl.dart';

// Formato de las columnas con hora (Date+Time) que se envían al REST de iDempiere, que las lee
// con `Instant.parse`: la `Z` significa UTC real, por eso la fecha se convierte antes a UTC.
String formatDateTimeForApi(DateTime date) =>
    DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(date.toUtc());
