import 'package:flutter/material.dart' hide Text;
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../state/app_store.dart';
import '../brand.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'tunnel_settings_page.dart';

/// الإعدادات بتصميم المجموعات الزجاجية: كل مجموعة بطاقة واحدة تفصل صفوفها خطوط رفيعة.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _showLog(BuildContext context) {
    final text = store.tunnelLog.isEmpty ? tr(context, 'لا توجد سجلات بعد') : store.tunnelLog.join('\n');
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('سجل النفق'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(text, style: const TextStyle(fontSize: 12, height: 1.5)),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => copyLink(c, text), child: const Text('نسخ')),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final chevron = Icon(
      rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
      color: cs.onSurfaceVariant,
    );
    final Widget tunnelSub = store.tunnelBusy
        ? const Text('جارٍ فتح النفق…')
        : store.publicUrl != null
            ? LtrText(store.publicUrl!, style: TextStyle(color: cs.primary))
            : store.tunnelError != null
                ? Text(store.tunnelError!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: cs.error))
                : const Text('ينشئ رابط https عاماً');

    return ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 12), children: [
      const Text('الإعدادات', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      _Group(children: [
        _SettingRow(
          icon: Icons.dark_mode_outlined,
          title: 'المظهر',
          trailing: _Seg<ThemeMode>(
            options: const [
              (ThemeMode.dark, 'داكن'),
              (ThemeMode.light, 'فاتح'),
              (ThemeMode.system, 'تلقائي'),
            ],
            value: store.themeMode,
            onChanged: store.setThemeMode,
          ),
        ),
        _SettingRow(
          icon: Icons.translate_rounded,
          title: 'اللغة',
          trailing: _Seg<AppLang>(
            options: const [(AppLang.ar, 'العربية'), (AppLang.en, 'English')],
            value: store.lang,
            onChanged: store.setLang,
          ),
        ),
      ]),
      const _Label('الخادم والاتصال'),
      _Group(children: [
        _SettingRow(
          icon: Icons.power_settings_new_rounded,
          title: 'تشغيل السيرفر',
          subtitle: Text(store.running ? 'يعمل الآن' : 'متوقف'),
          trailing: Switch(value: store.serverOn, onChanged: store.setServer),
        ),
        _SettingRow(
          icon: Icons.public_rounded,
          title: 'الوصول من الإنترنت',
          subtitle: tunnelSub,
          trailing: Switch(value: store.tunnelOn, onChanged: store.serverOn ? store.setTunnel : null),
        ),
        _SettingRow(
          icon: Icons.tune_rounded,
          title: 'نوع النفق',
          subtitle: Text(store.tunnelConfig.label),
          trailing: chevron,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TunnelSettingsPage()),
          ),
        ),
        _SettingRow(
          icon: Icons.description_outlined,
          title: 'سجل النفق',
          subtitle: const Text('تتبّع مراحل الاتصال لمعرفة سبب الفشل'),
          trailing: chevron,
          onTap: () => _showLog(context),
        ),
      ]),
      const _Label('التخصيص'),
      const _Warning(),
      const SizedBox(height: 10),
      const _Group(children: [_BatteryRow()]),
    ]);
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
        child: Text(text,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.cs.onSurfaceVariant)),
      );
}

/// بطاقة زجاجية واحدة تضم عدة صفوف تفصل بينها خطوط رفيعة.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: context.cs.outlineVariant),
            children[i],
          ],
        ]),
      );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.icon, required this.title, this.subtitle, this.trailing, this.onTap});
  final IconData icon;
  final String title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(children: [
            IconBadge(icon, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(fontSize: 11.5, color: context.cs.onSurfaceVariant),
                      child: subtitle!,
                    ),
                  ),
              ]),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          ]),
        ),
      );
}

/// مفتاح اختيار مدمج: الخيار المحدد بتدرّج نعناعي.
class _Seg<T> extends StatelessWidget {
  const _Seg({required this.options, required this.value, required this.onChanged});
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.isDark ? const Color(0x33000000) : const Color(0x0F000000),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final o in options)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(o.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: o.$1 == value
                    ? const LinearGradient(colors: [Color(0xFF3CF0C5), Color(0xFF22CDE6)])
                    : null,
              ),
              child: Text(
                o.$2,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: o.$1 == value ? FontWeight.w700 : FontWeight.w500,
                  color: o.$1 == value ? const Color(0xFF04201B) : cs.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning();

  @override
  Widget build(BuildContext context) {
    final c = context.cs.secondary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.withValues(alpha: .35)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: c.withValues(alpha: .16), borderRadius: BorderRadius.circular(13)),
          child: Icon(Icons.shield_outlined, color: c, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تنبيه', style: TextStyle(color: c, fontSize: 14.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(
              'أي شخص لديه رابط تطبيق يستطيع تنزيله، فعطّل الرابط من صفحة التطبيق عند الحاجة. بيانات النفق تُحفظ داخل مجلد التطبيق الخاص.',
              style: TextStyle(fontSize: 11.5, height: 1.6, color: context.cs.onSurface.withValues(alpha: .8)),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// تشغيل في الخلفية: يعكس استثناء التطبيق من توفير البطارية.
class _BatteryRow extends StatefulWidget {
  const _BatteryRow();
  @override
  State<_BatteryRow> createState() => _BatteryRowState();
}

class _BatteryRowState extends State<_BatteryRow> {
  bool _ignoring = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final v = await FlutterForegroundTask.isIgnoringBatteryOptimizations;
    if (mounted) setState(() => _ignoring = v);
  }

  Future<void> _request() async {
    await FlutterForegroundTask.requestIgnoreBatteryOptimization();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => _SettingRow(
        icon: Icons.battery_charging_full_rounded,
        title: 'العمل في الخلفية',
        subtitle: const Text('حتى لا يوقفه النظام'),
        trailing: Switch(value: _ignoring, onChanged: (_) => _request()),
        onTap: _request,
      );
}
