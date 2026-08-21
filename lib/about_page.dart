import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'bubble_level_painter.dart';
import 'l10n/app_localizations.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static const String _iconAsset = 'assets/icon/icon_main.png';
  static const String _githubUrl = 'https://github.com/CR4SH3UR/niveau-bulle';
  static const String _coffeeUrl = 'https://buymeacoffee.com/7Nu2BZiL4W';
  String _version = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _version = '${info.version} (${info.buildNumber})');
  }

  Future<void> _openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    final bool ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(url)));
    }
  }

  void _openLicenses(AppLocalizations l) {
    showLicensePage(
      context: context,
      applicationName: l.appTitle,
      applicationVersion: _version,
      applicationIcon: Padding(
        padding: const EdgeInsets.all(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(_iconAsset, width: 56, height: 56),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.about),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF12181F), Color(0xFF0B0E11)],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, 32 + MediaQuery.paddingOf(context).bottom),
          children: [
            // --- Identité ---
            Center(
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08)),
                      boxShadow: [
                        BoxShadow(
                          color: kLevelGreen.withValues(alpha: 0.15),
                          blurRadius: 30,
                          spreadRadius: -6,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(_iconAsset, width: 96, height: 96),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.appTitle,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.tagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l.version} $_version',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 0.5,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // --- Guide ---
            _SectionLabel(l.guideTitle),
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.crop_free_rounded,
              title: l.guideFlatTitle,
              body: l.guideFlatBody,
            ),
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.stay_current_landscape_rounded,
              title: l.guideEdgeTitle,
              body: l.guideEdgeBody,
            ),
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.tune_rounded,
              title: l.guideActionsTitle,
              body: l.guideActionsBody,
            ),
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.lightbulb_outline_rounded,
              title: l.tipTitle,
              body: l.tipBody,
              accent: kLevelGreen,
            ),
            const SizedBox(height: 28),

            // --- Liens ---
            Row(
              children: [
                Expanded(
                  child: _LinkButton(
                    icon: Icons.code_rounded,
                    label: l.sourceCode,
                    onTap: () => _openUrl(_githubUrl),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LinkButton(
                    icon: Icons.coffee_rounded,
                    label: l.buyMeCoffee,
                    accent: const Color(0xFFFFDD00),
                    onTap: () => _openUrl(_coffeeUrl),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // --- Pied ---
            Center(
              child: Column(
                children: [
                  Text(
                    l.madeBy,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.madeWith,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _openLicenses(l),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white.withValues(alpha: 0.85),
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.15)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 18),
                    label: Text(l.openSourceLicenses),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accent,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final Color a = accent ?? const Color(0xFF9AB0C4);
    return Material(
      color: Colors.white.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              Icon(icon, color: a, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: Colors.white.withValues(alpha: 0.45),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
    this.accent,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final Color a = accent ?? const Color(0xFF9AB0C4);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: a.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: a, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
