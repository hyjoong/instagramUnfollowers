import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hidden/hidden_accounts.dart';
import '../l10n/gen/app_localizations.dart';

const _pink = Color(0xFFEC4899);

String hideReasonLabel(AppLocalizations l10n, HideReason reason) => switch (reason) {
      HideReason.inactive => l10n.hiddenReasonInactive,
      HideReason.renamed => l10n.hiddenReasonRenamed,
      HideReason.other => l10n.hiddenReasonOther,
      HideReason.unknown => l10n.hiddenReasonUnknown,
    };

/// 이유를 고르는 시트. 고르지 않고 닫으면 null입니다.
Future<HideReason?> pickHideReason(BuildContext context, String username) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<HideReason>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('@$username · ${l10n.hiddenReasonTitle}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          for (final reason in [HideReason.inactive, HideReason.renamed, HideReason.other])
            ListTile(
              leading: const Icon(Icons.visibility_off_outlined, color: _pink),
              title: Text(hideReasonLabel(l10n, reason)),
              onTap: () => Navigator.of(context).pop(reason),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// 숨긴 계정 모아 보기: 이유·숨긴 날짜를 보고 다시 보이게 합니다.
class HiddenAccountsScreen extends StatefulWidget {
  const HiddenAccountsScreen({super.key, this.store});

  final HiddenAccountsStore? store;

  @override
  State<HiddenAccountsScreen> createState() => _HiddenAccountsScreenState();
}

class _HiddenAccountsScreenState extends State<HiddenAccountsScreen> {
  HiddenAccountsStore get _store => widget.store ?? HiddenAccountsStore.instance;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _store.addListener(_changed);
    _store.load().then((_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _store.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _unhide(String network, HiddenEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await _store.unhide(network, entry.username);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l10n.hiddenUnhidden(entry.username)),
        action: SnackBarAction(
          label: l10n.hiddenUndo,
          onPressed: () => _store.restore(network, entry),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = [
      for (final network in hiddenNetworks)
        if (_store.entries(network).isNotEmpty) network,
    ];
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(l10n.hiddenTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.hiddenIntro,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                const SizedBox(height: 16),
                if (sections.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(children: [
                      Icon(Icons.visibility_off_outlined, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(l10n.hiddenEmpty,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(l10n.hiddenEmptyBody,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey)),
                    ]),
                  ),
                for (final network in sections) ...[
                  if (sections.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
                      child: Text(network == 'threads' ? 'Threads' : 'Instagram',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    clipBehavior: Clip.antiAlias,
                    child: Column(children: [
                      for (final entry in _store.entries(network))
                        ListTile(
                          title: Text('@${entry.username}', overflow: TextOverflow.ellipsis),
                          subtitle: Text([
                            hideReasonLabel(l10n, entry.reason),
                            if (entry.hiddenAt != null) l10n.hiddenOn(entry.hiddenAt!),
                          ].join(' · ')),
                          onTap: () => launchUrl(
                            Uri.parse(network == 'threads'
                                ? 'https://www.threads.com/@${entry.username}'
                                : 'https://www.instagram.com/${entry.username}/'),
                            mode: LaunchMode.externalApplication,
                          ),
                          trailing: TextButton(
                            onPressed: () => _unhide(network, entry),
                            child: Text(l10n.hiddenUnhide, style: const TextStyle(color: _pink)),
                          ),
                        ),
                    ]),
                  ),
                ],
              ],
            ),
    );
  }
}
