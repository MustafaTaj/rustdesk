import 'package:flutter/material.dart';
import 'package:dalviewer/common.dart';
import 'package:dalviewer/consts.dart';
import 'package:dalviewer/desktop/pages/desktop_tab_page.dart';
import 'package:dalviewer/desktop/widgets/tabbar_widget.dart';
import 'package:dalviewer/models/peer_tab_model.dart';
import 'package:dalviewer/models/platform_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'dal_workspace.dart';

class DalDesktopShell extends StatelessWidget {
  final DesktopTabController controller;
  final Widget child;
  const DalDesktopShell(
      {super.key, required this.controller, required this.child});

  void _showPeers(int index) {
    if (isOptionFixed(kOptionPeerTabIndex)) return;
    final model = gFFI.peerTabModel;
    if (model.currentTab != index) model.setCurrentTabCachedPeers([]);
    model.setCurrentTab(index);
    controller.jumpToByKey(kTabLabelHomePage);
    if (index == PeerTabIndex.ab.index) {
      gFFI.abModel.pullAb(force: null, quiet: false);
    } else if (index == PeerTabIndex.group.index) {
      gFFI.groupModel.pull(force: false);
    }
  }

  @override
  Widget build(BuildContext context) => DalWorkspaceTheme(
        child: Theme(
          data: DalWorkspaceTheme.theme(Theme.of(context)),
          child: Builder(
              builder: (context) =>
                  LayoutBuilder(builder: (context, constraints) {
                    return Material(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: Row(children: [
                          Consumer<PeerTabModel>(
                              builder: (context, peers, _) => Obx(() {
                                    final settings = controller
                                            .state.value.selectedTabInfo.key ==
                                        kTabLabelSettingPage;
                                    final dark = Theme.of(context).brightness ==
                                        Brightness.dark;
                                    return DalSidebar(
                                      compact: constraints.maxWidth < 900,
                                      themeLabel:
                                          translate(dark ? 'Light' : 'Dark'),
                                      onToggleTheme:
                                          isOptionFixed(kCommConfKeyTheme)
                                              ? null
                                              : () => MyTheme.changeDarkMode(
                                                  dark
                                                      ? ThemeMode.light
                                                      : ThemeMode.dark),
                                      items: [
                                        DalNavigationItem(
                                            translate('Devices'),
                                            Icons.devices_outlined,
                                            () => _showPeers(
                                                PeerTabIndex.recent.index),
                                            selected: !settings &&
                                                peers.currentTab !=
                                                    PeerTabIndex.fav.index &&
                                                peers.currentTab !=
                                                    PeerTabIndex.ab.index &&
                                                peers.currentTab != PeerTabIndex.lan.index &&
                                                peers.currentTab != PeerTabIndex.group.index),
                                        if (peers
                                            .isEnabled[PeerTabIndex.fav.index])
                                          DalNavigationItem(
                                              translate('Favorites'),
                                              Icons.star_border_rounded,
                                              () => _showPeers(
                                                  PeerTabIndex.fav.index),
                                              selected: !settings &&
                                                  peers.currentTab ==
                                                      PeerTabIndex.fav.index),
                                        if (peers
                                            .isEnabled[PeerTabIndex.ab.index])
                                          DalNavigationItem(
                                              translate('Contacts'),
                                              Icons.people_outline,
                                              () => _showPeers(
                                                  PeerTabIndex.ab.index),
                                              selected: !settings &&
                                                  peers.currentTab ==
                                                      PeerTabIndex.ab.index),
                                        for (final index in [PeerTabIndex.lan, PeerTabIndex.group])
                                          if (peers.isVisibleEnabled[index.index])
                                            DalNavigationItem(
                                                translate(PeerTabModel.tabNames[index.index]),
                                                PeerTabModel.icons[index.index],
                                                () => _showPeers(index.index),
                                                selected: !settings && peers.currentTab == index.index),
                                        if (!bind.isDisableSettings())
                                          DalNavigationItem(
                                              translate('Settings'),
                                              Icons.settings_outlined,
                                              DesktopTabPage.onAddSetting,
                                              selected: settings),
                                      ],
                                    );
                                  })),
                          Expanded(child: child),
                        ]));
                  })),
        ),
      );
}
