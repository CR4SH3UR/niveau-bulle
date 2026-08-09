import 'package:flutter/widgets.dart';

/// Expose la locale choisie et permet d'en changer depuis n'importe où
/// dans l'arbre (via [LocaleController.of]).
class LocaleController extends InheritedWidget {
  const LocaleController({
    super.key,
    required this.locale,
    required this.setLocale,
    required super.child,
  });

  /// Locale forcée par l'utilisateur, ou null pour suivre le système.
  final Locale? locale;

  /// Change la locale (null = langue du système).
  final ValueChanged<Locale?> setLocale;

  static LocaleController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleController>()!;

  @override
  bool updateShouldNotify(LocaleController oldWidget) =>
      oldWidget.locale != locale;
}
