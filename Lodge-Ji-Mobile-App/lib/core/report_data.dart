import 'db.dart';
import 'store.dart';
import 'util.dart';

class ReportTable {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String> notes;
  ReportTable(this.title, this.headers, this.rows, {this.notes = const []});
}

class DateRange {
  final DateTime from, to; // inclusive
  const DateRange(this.from, this.to);
  bool has(String? s) {
    final d = parseDate(s);
    return d != null && !d.isBefore(from) && !d.isAfter(to);
  }

  String get label => '${fmtDate(dateStr(from))} to ${fmtDate(dateStr(to))}';
}

String _n(num v) => v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1);
String d(Rec x, String k) => x.s(k).isEmpty ? '' : fmtDate(x.s(k));

/// The reports of the requirements document. Every figure is calculated from the recorded data, not typed in.
const reportNames = ['Occupancy', 'Arrivals and departures', 'Revenue by payment', 'Outstanding bills', 'Folio charges', 'Housekeeping status', 'Guest history', 'Daily collection'];

Future<ReportTable> buildReport(String name, DateRange r) async {
  switch (name) {
    case 'Occupancy':
      final rooms = await Store.list(tRoom);
      final rows = [for (final x in rooms) [x.s('roomNo'), x.s('type'), x.s('floor'), x.s('capacity'), x.s('tariff'), x.s('status')]];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Room', 'Type', 'Floor', 'Capacity', 'Tariff', 'Status'], rows, notes: [r.label]);
    case 'Arrivals and departures':
      final rows = [for (final x in await Store.sorted(tStay)) if (r.has(x.s('checkIn')) && (x.s('status') != 'Cancelled')) [x.s('guest'), x.s('roomName'), d(x, 'checkIn'), d(x, 'checkOut'), x.s('persons'), x.s('status')]];
      return ReportTable(name, ['Guest', 'Room', 'Check-in', 'Check-out', 'Persons', 'Status'], rows, notes: []);
    case 'Revenue by payment':
      final rows = [for (final x in await Store.sorted(tPayment)) if (r.has(x.s('date'))) [x.s('no'), d(x, 'date'), x.s('guestName'), x.s('kind'), x.s('mode'), x.s('amount')]];
      return ReportTable(name, ['Receipt', 'Date', 'Guest', 'Type', 'Mode', 'Amount'], rows, notes: []);
    case 'Outstanding bills':
      final rows = [for (final x in await Store.sorted(tStay)) if (r.has(x.s('checkOut')) && (x.s('status') != 'Cancelled' && num_(x, 'balance') > 0.5)) [x.s('guest'), x.s('mobile'), d(x, 'checkIn') + ' - ' + d(x, 'checkOut'), x.s('total'), x.s('paid'), x.s('balance'), x.s('status')]];
      return ReportTable(name, ['Guest', 'Mobile', 'Stay', 'Total', 'Paid', 'Balance', 'Status'], rows, notes: []);
    case 'Folio charges':
      final rows = [for (final x in await Store.sorted(tCharge)) if (r.has(x.s('date'))) [d(x, 'date'), x.s('guestName'), x.s('kind'), x.s('description'), x.s('amount')]];
      return ReportTable(name, ['Date', 'Guest', 'Type', 'Description', 'Amount'], rows, notes: []);
    case 'Housekeeping status':
      final rows = [for (final x in await Store.sorted(tTask)) if (r.has(x.s('date'))) [d(x, 'date'), x.s('roomName'), x.s('task'), x.s('assignedTo'), x.s('status')]];
      return ReportTable(name, ['Date', 'Room', 'Task', 'Assigned to', 'Status'], rows, notes: []);
    case 'Guest history':
      final rows = [for (final x in await Store.sorted(tStay)) if (r.has(x.s('checkIn'))) [x.s('guest'), x.s('mobile'), x.s('roomName'), d(x, 'checkIn'), x.s('nights'), x.s('total'), x.s('status')]];
      return ReportTable(name, ['Guest', 'Mobile', 'Room', 'Check-in', 'Nights', 'Bill', 'Status'], rows, notes: []);
    case 'Daily collection':
      final days = <String, List<double>>{};
      for (final p in await Store.list(tPayment)) {
        final k = p.s('date');
        final v = days.putIfAbsent(k, () => [0, 0, 0, 0]);
        final a = p.s('kind') == 'Refund' ? -num_(p, 'amount') : num_(p, 'amount');
        if (p.s('mode') == 'Cash') { v[0] += a; } else { v[1] += a; }
      }
      for (final e in await Store.list(tExpense)) {
        days.putIfAbsent(e.s('date'), () => [0, 0, 0, 0])[2] += num_(e, 'amount');
      }
      final keys = days.keys.toList()..sort((a, b) => b.compareTo(a));
      final rows = [for (final k in keys) [fmtDate(k), days[k]![0].toStringAsFixed(2), days[k]![1].toStringAsFixed(2), days[k]![2].toStringAsFixed(2), (days[k]![0] + days[k]![1] - days[k]![2]).toStringAsFixed(2)]];
      return ReportTable(name, ['Date', 'Cash', 'Digital', 'Expenses', 'Closing'], rows, notes: [r.label]);
  }
  return ReportTable(name, ['Report'], const [], notes: ['Unknown report']);
}
