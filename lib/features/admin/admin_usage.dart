import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_design.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_usage.dart';
import 'admin_ui.dart';

/// Supabase free-plan usage section: local estimate until linked,
/// official number from the Supabase dashboard after linking.
class AdminUsage extends StatelessWidget {
  final AppStore store;
  const AdminUsage(this.store, {super.key});
  String _fmt(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(2)} MB';
    }
    return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(2)} GB';
  }
  String _date(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final u = store.usageEstimate;
    return AdminSection(title: t.t('supabaseUsage'),
      icon: Icons.cloud_outlined, children: [
        Text('${t.t('usagePeriod')}: ${_date(u.periodStart)} - '
          '${_date(u.periodEnd)}',
          style: const TextStyle(fontSize: AppDesign.adminFont,
            fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(u.linked ? t.t('usageLinkedNote')
            : t.t('usageEstimateNote'),
          style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        const SizedBox(height: 10),
        _bar(t, t.t('usageDb'), u.dbBytes, UsageEstimate.dbLimit,
            u.dbFraction),
        _bar(t, t.t('usageStorage'), u.storageBytes,
            UsageEstimate.storageLimit, u.storageFraction),
        Text('${t.t('usageEgress')} (5+5 GB): '
          '${t.t('usageEgressNote')}',
          style: const TextStyle(fontSize: 13,
            color: AppColors.muted)),
        _line(t.t('usageQueue'),
            '${store.syncQueue.length} • ${_fmt(u.queueBytes)}'),
        _line(t.t('usageOrdersMonth'), '${u.monthOrders}'),
        _line(t.t('usageImages'), '${u.imageCount}'),
        _line(t.t('usageEmail'),
            '${u.emailSendsLastHour} / 2 ${t.t('usagePerHour')}'),
      ]);
  }
  Widget _bar(Texts t, String label, int used, int limit, double frac) =>
    Padding(padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(label, style: const TextStyle(
              fontSize: AppDesign.adminFont))),
            Flexible(child: Text(
              '${_fmt(used)} ${t.t('usageOf')} ${_fmt(limit)}',
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: AppDesign.adminFont,
                fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: frac, minHeight: 8,
            color: AppColors.olive, backgroundColor: AppColors.beige),
          Text('${t.t('usageRemaining')}: ${_fmt(limit - used)}',
            style: const TextStyle(fontSize: 13,
              color: AppColors.muted)),
        ]));
  Widget _line(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(a,
        style: const TextStyle(fontSize: AppDesign.adminFont))),
      Flexible(child: Text(b, textAlign: TextAlign.end,
        style: const TextStyle(fontSize: AppDesign.adminFont,
          fontWeight: FontWeight.w700))),
    ]));
}
