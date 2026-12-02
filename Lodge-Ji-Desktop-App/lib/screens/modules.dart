import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/perms.dart';
import '../core/store.dart';
import '../core/util.dart';
import '../ui.dart';
import 'forms.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'users_screen.dart';
import 'backup_screen.dart';


/// One module of the app (a tile on the phone dashboard, an entry in the Windows sidebar).
class Module {
  final IconData icon;
  final String label;
  final Color color;
  final bool Function() visible;
  final Widget Function() build;
  final bool badge; // pending-approval badge
  const Module(this.icon, this.label, this.color, this.visible, this.build, {this.badge = false});
}

List<Module> allModules() => [
      Module(Icons.hotel_rounded, 'Bookings and stays', const Color(0xFF2EA66B), () => Perms.canRead(tStay), () => EntityListScreen(spec: specStay, prefill: {'status': 'Booked', 'checkIn': dateStr(today()), 'checkOut': dateStr(today().add(const Duration(days: 1)))})),
      Module(Icons.bed_rounded, 'Rooms', const Color(0xFF2F6AE0), () => Perms.canRead(tRoom), () => EntityListScreen(spec: specRoom)),
      Module(Icons.receipt_long_rounded, 'Folio charges', const Color(0xFFF08A24), () => Perms.canRead(tCharge), () => EntityListScreen(spec: specCharge)),
      Module(Icons.payments_rounded, 'Payments', const Color(0xFFE5484D), () => Perms.canRead(tPayment), () => EntityListScreen(spec: specPayment, prefill: {'date': dateStr(today())})),
      Module(Icons.cleaning_services_rounded, 'Housekeeping', const Color(0xFF8B6CF0), () => Perms.canRead(tTask), () => EntityListScreen(spec: specTask, prefill: {'date': dateStr(today()), 'status': 'Open'})),
      Module(Icons.money_off_rounded, 'Daily expenses', const Color(0xFFE5484D), () => Perms.canRead(tExpense), () => EntityListScreen(spec: specExpense, prefill: {'date': dateStr(today())})),

      Module(Icons.apartment_rounded, 'Lodges', const Color(0xFF8B6CF0), () => Perms.canRead(tUnit), () => EntityListScreen(spec: specUnit)),
      Module(Icons.notifications_active_rounded, 'Alerts', accentViolet, () => true, () => const NotificationsScreen()),
      Module(Icons.insights_rounded, 'Reports', accentSky, () => Perms.reports, () => const ReportsScreen()),
      Module(Icons.manage_accounts_rounded, 'Users', accentViolet, () => AppState.instance.isAdmin, () => const UsersScreen()),
      Module(Icons.how_to_reg_rounded, 'Approvals', accentPink, () => AppState.instance.isAdmin, () => const UsersScreen(), badge: true),
      Module(Icons.backup_rounded, 'Backup', accentGreen, () => true, () => const BackupScreen()),
    ];

List<Module> visibleModules() => [for (final m in allModules()) if (m.visible()) m];

/// "+" shortcuts. Only what this person's roles may add.
List<(IconData, String, Color, Widget Function())> quickAddItems() => [
      if (Perms.canWrite(tStay)) (Icons.hotel_rounded, 'New booking', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specStay, prefill: {'status': 'Booked', 'checkIn': dateStr(today()), 'checkOut': dateStr(today().add(const Duration(days: 1)))})),
      if (Perms.canWrite(tCharge)) (Icons.receipt_long_rounded, 'Add a charge', const Color(0xFFF08A24), () => EntityEditScreen(spec: specCharge)),
      if (Perms.canWrite(tPayment)) (Icons.payments_rounded, 'Take a payment', const Color(0xFFE5484D), () => EntityEditScreen(spec: specPayment, prefill: {'date': dateStr(today())})),
      if (Perms.canWrite(tTask)) (Icons.cleaning_services_rounded, 'Housekeeping task', const Color(0xFF8B6CF0), () => EntityEditScreen(spec: specTask, prefill: {'date': dateStr(today()), 'status': 'Open'})),

    ];
