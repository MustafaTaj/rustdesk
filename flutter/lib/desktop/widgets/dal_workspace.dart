import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Scoped to the main desktop workspace; remote sessions keep their own theme.
class DalWorkspaceTheme extends InheritedWidget {
  const DalWorkspaceTheme({super.key, required super.child});

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DalWorkspaceTheme>() != null;

  @override
  bool updateShouldNotify(DalWorkspaceTheme oldWidget) => false;

  static ThemeData theme(ThemeData base) {
    final dark = base.brightness == Brightness.dark;
    final surface = dark ? const Color(0xFF1B2C3D) : Colors.white;
    final background = dark ? const Color(0xFF0E1D2C) : const Color(0xFFF8F9FB);
    final ink = dark ? const Color(0xFFE9EFF5) : const Color(0xFF17263B);
    final border = dark ? const Color(0xFF344556) : const Color(0xFFDFE5EB);
    final accent = dark ? const Color(0xFF91CFE0) : const Color(0xFF0E2F44);
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border));
    final scheme = base.colorScheme.copyWith(
      primary: accent,
      secondary: accent,
      onPrimary: dark ? const Color(0xFF0E2F44) : Colors.white,
      onSecondary: dark ? const Color(0xFF0E2F44) : Colors.white,
      surface: surface,
      onSurface: ink,
      // Existing desktop controls still read this color.
      background: surface,
      outline: border,
      surfaceContainerHighest: background,
    );
    return base.copyWith(
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      colorScheme: scheme,
      dividerColor: border,
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
      iconTheme: IconThemeData(color: ink, size: 20),
      switchTheme: base.switchTheme.copyWith(
        thumbColor: MaterialStateProperty.resolveWith((states) =>
            !states.contains(MaterialState.disabled) &&
                    states.contains(MaterialState.selected)
                ? accent
                : null),
        trackColor: MaterialStateProperty.resolveWith((states) =>
            !states.contains(MaterialState.disabled) &&
                    states.contains(MaterialState.selected)
                ? accent.withOpacity(0.35)
                : null),
      ),
      checkboxTheme: base.checkboxTheme.copyWith(
        fillColor: MaterialStateProperty.resolveWith((states) =>
            !states.contains(MaterialState.disabled) &&
                    states.contains(MaterialState.selected)
                ? accent
                : null),
        checkColor: MaterialStateProperty.all(scheme.onPrimary),
      ),
      radioTheme: base.radioTheme.copyWith(
        fillColor: MaterialStateProperty.resolveWith((states) =>
            !states.contains(MaterialState.disabled) &&
                    states.contains(MaterialState.selected)
                ? accent
                : null),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: accent,
        thumbColor: accent,
        overlayColor: accent.withOpacity(0.12),
      ),
      cardTheme: base.cardTheme.copyWith(
          color: surface,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: shape),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: background,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: accent, width: 2)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
        foregroundColor: accent,
        side: BorderSide(color: border),
        minimumSize: const Size(0, 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      )),
      textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: accent)),
    );
  }
}

class DalPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const DalPanel(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Theme.of(context).dividerColor)),
        child: Padding(padding: padding, child: child),
      );
}

class DalPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  const DalPageHeader(
      {super.key, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.7)),
                if (subtitle != null) ...[
                  const SizedBox(height: 5),
                  Text(subtitle!,
                      style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.65))),
                ],
              ])),
          if (action != null) action!,
        ]),
      );
}

class DalNavigationItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;
  const DalNavigationItem(this.label, this.icon, this.onTap,
      {this.selected = false});
}

class DalSidebar extends StatelessWidget {
  final List<DalNavigationItem> items;
  final bool compact;
  final String themeLabel;
  final VoidCallback? onToggleTheme;
  const DalSidebar(
      {super.key,
      required this.items,
      required this.compact,
      required this.themeLabel,
      this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final logoColor = accent;
    return Container(
      width: compact ? 68 : 200,
      decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(right: BorderSide(color: theme.dividerColor))),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
            padding: const EdgeInsets.only(top: 48, bottom: 28),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              SvgPicture.asset('assets/dal-logo.svg',
                  width: 30,
                  height: 30,
                  semanticsLabel: 'DAL Viewer',
                  colorFilter: ColorFilter.mode(logoColor, BlendMode.srcIn)),
              if (!compact) ...[
                const SizedBox(width: 8),
                Flexible(
                    child: Text('DAL Viewer',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: logoColor,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5)))
              ],
            ])),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Tooltip(
                message: item.label,
                child: Material(
                  color: item.selected
                      ? accent.withOpacity(0.13)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 13),
                        child: Row(
                            mainAxisAlignment: compact
                                ? MainAxisAlignment.center
                                : MainAxisAlignment.start,
                            children: [
                              Icon(item.icon,
                                  size: 21,
                                  color: item.selected ? accent : null),
                              if (!compact) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Text(item.label,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: item.selected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color:
                                                item.selected ? accent : null)))
                              ],
                            ])),
                  ),
                )),
          ),
        const Spacer(),
        if (!compact) ...[
          const Divider(),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
              child: Row(children: [
                CircleAvatar(
                    radius: 15,
                    backgroundColor: accent.withOpacity(0.15),
                    child: Icon(Icons.person_outline, size: 18, color: accent)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text('DAL Viewer',
                        style: TextStyle(fontSize: 12, color: logoColor))),
              ])),
        ],
        const Divider(),
        Tooltip(
            message: themeLabel,
            child: TextButton(
              style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  minimumSize: Size.zero),
              onPressed: onToggleTheme,
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(
                    theme.brightness == Brightness.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 19),
                if (!compact) ...[
                  const SizedBox(width: 10),
                  Flexible(
                      child: Text(themeLabel, overflow: TextOverflow.ellipsis))
                ],
              ]),
            )),
        const SizedBox(height: 15),
      ]),
    );
  }
}

class DalThemePicker extends StatelessWidget {
  final ThemeMode selected;
  final ValueChanged<ThemeMode>? onChanged;
  final List<String> labels;
  const DalThemePicker(
      {super.key,
      required this.selected,
      required this.onChanged,
      required this.labels});

  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < ThemeMode.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
              child: _tile(
                  context,
                  [ThemeMode.light, ThemeMode.dark, ThemeMode.system][i],
                  labels[i])),
        ],
      ]);

  Widget _tile(BuildContext context, ThemeMode mode, String label) {
    final active = selected == mode;
    final accent = Theme.of(context).colorScheme.primary;
    return Semantics(
        selected: active,
        button: true,
        label: label,
        child: InkWell(
          onTap: onChanged == null ? null : () => onChanged!(mode),
          borderRadius: BorderRadius.circular(10),
          child: Column(children: [
            Container(
                height: 82,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: active ? accent : Theme.of(context).dividerColor,
                        width: active ? 2 : 1)),
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Row(children: [
                      Expanded(child: _preview(mode == ThemeMode.dark)),
                      if (mode == ThemeMode.system)
                        Expanded(child: _preview(true)),
                    ]))),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w400))),
              if (active) ...[
                const SizedBox(width: 4),
                Icon(Icons.check_circle, size: 15, color: accent)
              ],
            ]),
          ]),
        ));
  }

  Widget _preview(bool dark) => Container(
      color: dark ? const Color(0xFF0E1D2C) : const Color(0xFFF3F6F8),
      padding: const EdgeInsets.all(6),
      child: Row(children: [
        Container(
            width: 16,
            color: dark ? const Color(0xFF264354) : const Color(0xFFCBEAE4)),
        const SizedBox(width: 5),
        Expanded(
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < 3; i++)
            Container(
                height: 7,
                margin: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF3D5262)
                        : const Color(0xFFDDE3E8),
                    borderRadius: BorderRadius.circular(2))),
        ])),
      ]));
}
