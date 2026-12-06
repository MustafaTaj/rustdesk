import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dalviewer/desktop/widgets/dal_workspace.dart';
import 'package:dalviewer/desktop/widgets/dal_recent_sessions.dart';
import 'package:dalviewer/models/peer_model.dart';
import 'package:dalviewer/desktop/widgets/dal_access_panel.dart';
import 'package:dalviewer/generated_bridge.dart';
import 'package:dalviewer/models/platform_model.dart';

class _Translations extends Fake implements RustdeskImpl {
  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      name;
}

void main() {
  testWidgets(
      'recent sessions shows real devices and reconnects the selected peer',
      (tester) async {
    platformFFI.setBindingForTesting(_Translations());
    final peer = Peer.fromJson(
        {'id': '123456789', 'alias': 'Office Mac', 'platform': 'macOS'});
    Peer? reconnected;
    for (final dark in [false, true]) {
      await tester.pumpWidget(MaterialApp(
          theme: DalWorkspaceTheme.theme(
              ThemeData(brightness: dark ? Brightness.dark : Brightness.light)),
          home: Scaffold(
              body: SizedBox(
                  height: 200,
                  child: DalRecentSessions(
                      peers: [peer],
                      onReconnect: (value) => reconnected = value)))));
      await tester.pumpAndSettle();
      expect(find.text('Recent sessions'), findsOneWidget);
      expect(find.text('Office Mac'), findsOneWidget);
      expect(find.text('macOS'), findsOneWidget);
      await tester.tap(find.byTooltip('Reconnect'));
      expect(reconnected, same(peer));
      expect(tester.takeException(), isNull);
      reconnected = null;
    }
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SizedBox(
                height: 200,
                child:
                    DalRecentSessions(peers: const [], onReconnect: (_) {})))));
    expect(find.byTooltip('Reconnect'), findsNothing);
    expect(find.text('empty_recent_tip'), findsOneWidget);
  });

  testWidgets('access panel masks passwords and reveals them only on request',
      (tester) async {
    platformFFI.setBindingForTesting(_Translations());
    var refreshes = 0;
    final id = TextEditingController(text: '123 456 789');
    final password = TextEditingController(text: 'temporary');
    addTearDown(id.dispose);
    addTearDown(password.dispose);
    for (final dark in [false, true]) {
      refreshes = 0;
      final theme = DalWorkspaceTheme.theme(
          ThemeData(brightness: dark ? Brightness.dark : Brightness.light));
      await tester.pumpWidget(MaterialApp(
          theme: theme,
          home: Scaffold(
              body: SizedBox(
                  width: 280,
                  child: DalAccessPanel(
                      id: id,
                      password: password,
                      hostname: 'My Mac',
                      passwordAvailable: true,
                      onRefresh: () => refreshes++,
                      notices: const [])))));
      await tester.pumpAndSettle();
      expect(find.text('Access settings'), findsNothing);
      final refresh = find.byTooltip('Refresh Password');
      expect(tester.getCenter(refresh).dy,
          closeTo(tester.getCenter(find.text('One-time Password')).dy, 1));
      await tester.tap(refresh);
      expect(refreshes, 1);
      final fields = find.byType(TextField);
      expect(tester.getSize(fields.first).height,
          tester.getSize(fields.last).height);
      for (final button
          in tester.widgetList<IconButton>(find.byType(IconButton))) {
        expect(button.color, theme.colorScheme.primary);
      }
      expect(tester.widget<TextField>(fields.last).obscureText, isTrue);
      await tester.tap(find.byTooltip('Show'));
      await tester.pump();
      expect(tester.widget<TextField>(fields.last).obscureText, isFalse);
      await tester.tap(find.byTooltip('Hide'));
      await tester.pump();
      expect(tester.widget<TextField>(fields.last).obscureText, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('password shortcut works without a temporary password and notices remain visible',
      (tester) async {
    platformFFI.setBindingForTesting(_Translations());
    final id = TextEditingController(text: '123456789');
    final password = TextEditingController(text: '-');
    addTearDown(id.dispose);
    addTearDown(password.dispose);
    var opened = false;
    Widget panel(VoidCallback? onChange) => MaterialApp(home: Scaffold(
      body: SizedBox(width: 280, child: DalAccessPanel(
        id: id, password: password, hostname: 'My Mac',
        passwordAvailable: false, onRefresh: () {},
        onChangePassword: onChange,
        notices: const [Text('Permission required')],
      )),
    ));
    await tester.pumpWidget(panel(() => opened = true));
    expect(find.text('Permission required'), findsOneWidget);
    expect(find.byTooltip('Refresh Password'), findsNothing);
    await tester.tap(find.byTooltip('Change Password'));
    expect(opened, isTrue);
    await tester.pumpWidget(panel(null));
    expect(find.byTooltip('Change Password'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme previews select light, dark and system', (tester) async {
    var selected = ThemeMode.light;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: StatefulBuilder(
      builder: (context, setState) => SizedBox(
          width: 480,
          child: DalThemePicker(
              selected: selected,
              labels: const ['Light', 'Dark', 'System'],
              onChanged: (mode) => setState(() => selected = mode))),
    ))));
    for (final mode in [ThemeMode.dark, ThemeMode.system, ThemeMode.light]) {
      await tester
          .tap(find.text(mode.name[0].toUpperCase() + mode.name.substring(1)));
      await tester.pump();
      expect(selected, mode);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'workspace navigation and theme action work in both themes and sizes',
      (tester) async {
    var destination = '';
    var switchedTheme = false;
    for (final dark in [false, true]) {
      for (final compact in [false, true]) {
        await tester.pumpWidget(MaterialApp(
          theme: DalWorkspaceTheme.theme(
              ThemeData(brightness: dark ? Brightness.dark : Brightness.light)),
          home: Scaffold(
              body: Row(children: [
            DalSidebar(
                compact: compact,
                themeLabel: 'Change theme',
                onToggleTheme: () => switchedTheme = true,
                items: [
                  DalNavigationItem('Devices', Icons.devices_outlined,
                      () => destination = 'devices'),
                  DalNavigationItem('Settings', Icons.settings_outlined,
                      () => destination = 'settings',
                      selected: true),
                ]),
            const Expanded(child: DalPageHeader(title: 'Settings')),
          ])),
        ));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.settings_outlined));
        expect(destination, 'settings');
        await tester.tap(find.byIcon(Icons.devices_outlined));
        expect(destination, 'devices');
        await tester.tap(find.byType(TextButton));
        expect(switchedTheme, isTrue);
        switchedTheme = false;
        await tester.pump();
      }
    }
  });
}
