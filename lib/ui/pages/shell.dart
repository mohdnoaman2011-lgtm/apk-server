import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' hide Text;

import '../../state/app_store.dart';
import '../glass.dart';
import '../i18n.dart';
import '../theme.dart';
import '../upload.dart';
import 'dashboard_page.dart';
import 'settings_page.dart';
import 'versions_page.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [DashboardPage(), VersionsPage(), SettingsPage()];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: store,
            builder: (_, __) => Column(children: [
              if (store.picking) const LinearProgressIndicator(minHeight: 3),
              Expanded(child: pages[tab]),
              if (tab == 0)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 6, 16, 10),
                  child: _UploadButton(),
                ),
              _FloatingNav(index: tab, onChanged: (i) => setState(() => tab = i)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// زر رفع عريض بتدرّج نعناعي-سماوي.
class _UploadButton extends StatelessWidget {
  const _UploadButton();

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF04201B);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(colors: [Color(0xFF3CF0C5), Color(0xFF22CDE6)]),
          boxShadow: const [BoxShadow(color: Color(0x4422E5C0), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => uploadApk(context),
          child: const SizedBox(
            height: 52,
            width: double.infinity,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.upload_rounded, color: ink, size: 20),
              SizedBox(width: 10),
              Text('رفع ملف APK', style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 15)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// شريط تنقل عائم زجاجي بحواف دائرية.
class _FloatingNav extends StatelessWidget {
  const _FloatingNav({required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final items = <(IconData, String)>[
      (Icons.home_rounded, 'الرئيسية'),
      (Icons.history_rounded, 'السجل'),
      (Icons.settings_rounded, 'الإعدادات'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: context.isDark ? const Color(0x14FFFFFF) : const Color(0xCCFFFFFF),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: i == index ? cs.primary.withValues(alpha: .18) : Colors.transparent,
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(items[i].$1, size: 22, color: i == index ? cs.primary : cs.onSurfaceVariant),
                        const SizedBox(height: 3),
                        Text(
                          items[i].$2,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                            color: i == index ? cs.primary : cs.onSurfaceVariant,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
