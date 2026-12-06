import 'package:flutter/material.dart';
import 'package:dalviewer/common.dart';
import 'package:dalviewer/common/formatter/id_formatter.dart';
import 'package:dalviewer/models/peer_model.dart';

import 'dal_workspace.dart';

class DalRecentSessions extends StatelessWidget {
  final List<Peer> peers;
  final ValueChanged<Peer> onReconnect;
  const DalRecentSessions(
      {super.key, required this.peers, required this.onReconnect});

  Widget _cell(String text, int flex, {bool heading = false}) => Expanded(
        flex: flex,
        child: Text(text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: heading ? 11 : 12,
                fontWeight: heading ? FontWeight.w500 : FontWeight.w400)),
      );

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(translate('Recent sessions'),
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Expanded(
              child: DalPanel(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        child: Row(children: [
                          _cell(translate('Devices'), 3, heading: true),
                          _cell(translate('Platform'), 2, heading: true),
                          _cell(translate('Remote ID'), 2, heading: true),
                          const SizedBox(width: 36),
                        ])),
                    const Divider(height: 1),
                    Expanded(
                        child: peers.isEmpty
                            ? Center(
                                child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(translate('empty_recent_tip'),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withOpacity(0.65)))))
                            : ListView.separated(
                                padding: EdgeInsets.zero,
                                itemCount: peers.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final peer = peers[index];
                                  final name = peer.alias.isNotEmpty
                                      ? peer.alias
                                      : peer.hostname.isNotEmpty
                                          ? peer.hostname
                                          : formatID(peer.id);
                                  return SizedBox(
                                      height: 42,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14),
                                        child: Row(children: [
                                          Expanded(
                                              flex: 3,
                                              child: Row(children: [
                                                const Icon(
                                                    Icons.computer_outlined,
                                                    size: 16),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                    child: Text(name,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600))),
                                              ])),
                                          _cell(peer.platform, 2),
                                          _cell(formatID(peer.id), 2),
                                          SizedBox(
                                              width: 36,
                                              child: IconButton(
                                                  tooltip:
                                                      translate('Reconnect'),
                                                  icon: Icon(
                                                      Icons.refresh_rounded,
                                                      size: 18,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .primary),
                                                  onPressed: () =>
                                                      onReconnect(peer))),
                                        ]),
                                      ));
                                },
                              )),
                  ]))),
        ],
      );
}
