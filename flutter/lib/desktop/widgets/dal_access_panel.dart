import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dalviewer/common.dart';

import 'dal_workspace.dart';

class DalAccessPanel extends StatefulWidget {
  final TextEditingController id;
  final TextEditingController password;
  final String hostname;
  final bool passwordAvailable;
  final VoidCallback onRefresh;
  final VoidCallback? onChangePassword;
  final List<Widget> notices;
  const DalAccessPanel(
      {super.key,
      required this.id,
      required this.password,
      required this.hostname,
      required this.passwordAvailable,
      required this.onRefresh,
      this.onChangePassword,
      required this.notices});

  @override
  State<DalAccessPanel> createState() => _DalAccessPanelState();
}

class _DalAccessPanelState extends State<DalAccessPanel> {
  bool _obscure = true;

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    showToast(translate('Copied'));
  }

  Widget _field(String label, TextEditingController controller,
      {bool password = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
          height: 28,
          child: Row(children: [
            Flexible(
                child: Text(translate(label),
                    style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7)))),
            if (password && widget.onChangePassword != null)
              IconButton(
                  color: Theme.of(context).colorScheme.primary,
                  tooltip: translate('Change Password'),
                  onPressed: widget.onChangePassword,
                  constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.edit_outlined, size: 16)),
            if (password && widget.passwordAvailable) ...[
              const SizedBox(width: 6),
              IconButton(
                  color: Theme.of(context).colorScheme.primary,
                  tooltip: translate('Refresh Password'),
                  onPressed: widget.onRefresh,
                  constraints:
                      const BoxConstraints.tightFor(width: 28, height: 28),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.refresh, size: 16)),
            ],
          ])),
      const SizedBox(height: 7),
      TextField(
        controller: controller,
        readOnly: true,
        obscureText: password && widget.passwordAvailable && _obscure,
        style: TextStyle(
            fontSize: password ? 16 : 21,
            fontWeight: FontWeight.w600,
            letterSpacing: password ? 2 : 0.4),
        decoration: InputDecoration(
            constraints: const BoxConstraints(minHeight: 56),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
              if (password && widget.passwordAvailable)
                IconButton(
                    color: Theme.of(context).colorScheme.primary,
                    tooltip: translate(_obscure ? 'Show' : 'Hide'),
                    constraints:
                        const BoxConstraints.tightFor(width: 30, height: 34),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 17),
                    onPressed: () => setState(() => _obscure = !_obscure)),
              if (!password || widget.passwordAvailable)
                IconButton(
                    color: Theme.of(context).colorScheme.primary,
                    tooltip: translate('Copy to clipboard'),
                    constraints:
                        const BoxConstraints.tightFor(width: 32, height: 34),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.copy_outlined, size: 16),
                    onPressed: () => _copy(controller.text)),
            ])),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => DalPanel(
        padding: const EdgeInsets.all(18),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(translate('This device'),
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Row(children: [
            const Icon(Icons.desktop_mac_outlined, size: 26),
            const SizedBox(width: 12),
            Expanded(
                child: Text(widget.hostname,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 22),
          _field('Your device ID', widget.id),
          const SizedBox(height: 17),
          _field('One-time Password', widget.password, password: true),
          const SizedBox(height: 14),
          Text(translate('desk_tip'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.65))),
          ...widget.notices,
        ]),
      );
}
