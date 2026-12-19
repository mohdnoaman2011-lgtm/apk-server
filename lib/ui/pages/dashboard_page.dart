import 'package:flutter/material.dart' hide Text;

import '../../core/format.dart';
import '../../models/apk_app.dart';
import '../../state/app_store.dart';
import '../brand.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'detail_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final downloads = store.apps.fold<int>(0, (s, a) => s + a.downloads);
    final bytes = store.apps.fold<int>(0, (s, a) => s + a.versions.fold(0, (x, v) => x + v.size));
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), children: [
      // ── الترويسة: الشعار والاسم + حالة السيرفر ──
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const BrandMark(size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const LtrText('Apk Server',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -.4)),
            const SizedBox(height: 1),
            Text('خادم تطبيقاتك الشخصي',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
          ]),
        ),
        const StatusChip(),
      ]),
      const SizedBox(height: 16),
      // مطابقة للتصميم: لا بطاقة اتصال في الحالة الاعتيادية (محلي وبلا نفق)، وتظهر عند أي حالة تستدعي الانتباه
      if (!store.running ||
          !store.online ||
          store.publicUrl != null ||
          store.tunnelBusy ||
          (store.tunnelOn && store.tunnelError != null)) ...[
        const _Hero(),
        const SizedBox(height: 10),
      ],
      Row(children: [
        _StatCard(Icons.apps_rounded, 'تطبيقات', '${store.apps.length}'),
        const SizedBox(width: 10),
        _StatCard(Icons.download_rounded, 'تحميلات', '$downloads'),
        const SizedBox(width: 10),
        _StatCard(Icons.storage_rounded, 'مساحة', ltr(fmtSize(bytes))),
      ]),
      const SizedBox(height: 22),
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const Text('تطبيقاتي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const Spacer(),
        Text('${store.apps.length} ${tr(context, 'تطبيق')}',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
      ]),
      const SizedBox(height: 10),
      if (store.apps.isEmpty) const _Empty(),
      for (final a in store.apps) _AppTile(app: a),
    ]);
  }
}

/// بطاقة الاتصال: الحالة + الرابط العام + زر الإجراء المناسب.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final IconData icon;
    final String title;
    String sub = '';
    final bool opening = store.tunnelOn && store.tunnelBusy;
    if (!store.running) {
      icon = Icons.power_settings_new_rounded;
      title = 'السيرفر متوقف';
      sub = 'شغّله لبدء استقبال التحميلات';
    } else if (!store.online) {
      icon = Icons.wifi_off_rounded;
      title = 'لا يوجد اتصال';
      sub = 'سيعود تلقائياً عند توفر الشبكة';
    } else if (store.publicUrl != null) {
      icon = Icons.public_rounded;
      title = 'متاح على الإنترنت';
      sub = 'شارك الرابط العام مع أي شخص';
    } else if (opening) {
      icon = Icons.sync_rounded;
      title = 'جارٍ فتح النفق…';
    } else if (store.tunnelOn && store.tunnelError != null) {
      icon = Icons.error_outline_rounded;
      title = 'تعذّر فتح النفق';
      sub = store.tunnelError!;
    } else {
      icon = Icons.wifi_tethering_rounded;
      title = 'يعمل على الشبكة المحلية';
      sub = 'فعّل النفق للوصول من الإنترنت';
    }

    final Widget? action;
    if (!store.running) {
      action = FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
        onPressed: () => store.setServer(true),
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('تشغيل السيرفر'),
      );
    } else if (store.publicUrl != null) {
      action = Row(children: [
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            onPressed: () => copyLink(context, store.publicUrl!),
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('نسخ الرابط'),
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: () => store.setTunnel(false),
          icon: const Icon(Icons.stop_rounded, size: 16),
          label: const Text('إيقاف النفق'),
        ),
      ]);
    } else if (opening) {
      action = Row(children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: const LinearProgressIndicator(minHeight: 4),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 10)),
          onPressed: () => store.setTunnel(false),
          child: const Text('إلغاء'),
        ),
      ]);
    } else if (store.tunnelOn && store.tunnelError != null) {
      action = Row(children: [
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            onPressed: store.retryTunnel,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('إعادة المحاولة'),
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: () => store.setTunnel(false),
          child: const Text('إلغاء'),
        ),
      ]);
    } else if (store.online) {
      action = FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
        onPressed: () => store.setTunnel(true),
        icon: const Icon(Icons.public_rounded, size: 18),
        label: const Text('تفعيل الوصول من الإنترنت'),
      );
    } else {
      action = null;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: heroDecoration(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: cs.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              if (sub.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(sub,
                    maxLines: 7,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
              ],
            ]),
          ),
        ]),
        if (store.publicUrl != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: cs.surface.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              Icon(Icons.link_rounded, size: 16, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: LtrText(store.publicUrl!,
                    style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600, fontSize: 12.5)),
              ),
            ]),
          ),
        ],
        if (action != null) ...[const SizedBox(height: 12), action],
        if (store.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(store.error!, style: TextStyle(color: cs.error)),
          ),
      ]),
    );
  }
}

/// بطاقة إحصاء: أيقونة فوق القيمة فوق الوصف، بتوسيط كامل.
class _StatCard extends StatelessWidget {
  const _StatCard(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Expanded(
      child: SizedBox(
        height: 92,
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 18, color: cs.primary),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 1),
              Text(label, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11.5)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        child: Column(children: [
          const IconBadge(Icons.cloud_upload_outlined, size: 48),
          const SizedBox(height: 12),
          const Text('لم ترفع أي تطبيق بعد', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('اضغط على زر الرفع للبدء', style: TextStyle(color: context.cs.onSurfaceVariant)),
        ]),
      );
}

class _AppTile extends StatelessWidget {
  const _AppTile({required this.app});
  final ApkApp app;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tone = app.enabled ? cs.primary : cs.secondary;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailPage(app: app)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            AppIcon(app, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(app.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                    decoration: BoxDecoration(
                      color: tone.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: tone.withValues(alpha: .35)),
                    ),
                    child: Text(app.enabled ? 'نشط' : 'معطّل', style: TextStyle(color: tone, fontSize: 10.5)),
                  ),
                ]),
                const SizedBox(height: 5),
                Text(
                  '${ltr('v${app.current.versionName} · ${fmtSize(app.current.size)}')} · ${app.downloads} ${tr(context, 'تحميل')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                ),
              ]),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: tr(context, 'نسخ الرابط'),
              icon: const Icon(Icons.copy_rounded, size: 18),
              style: IconButton.styleFrom(
                fixedSize: const Size(40, 40),
                backgroundColor: cs.onSurface.withValues(alpha: .06),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: cs.outlineVariant),
                ),
              ),
              onPressed: () => copyLink(context, store.link(app)),
            ),
          ]),
        ),
      ),
    );
  }
}
