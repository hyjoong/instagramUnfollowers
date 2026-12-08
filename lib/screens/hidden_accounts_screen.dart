import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hidden/hidden_accounts.dart';
import '../l10n/gen/app_localizations.dart';

const _pink = Color(0xFFEC4899);

String hideReasonLabel(AppLocalizations l10n, HideReason reason) =>
    switch (reason) {
      HideReason.inactive => l10n.hiddenReasonInactive,
      HideReason.renamed => l10n.hiddenReasonRenamed,
      HideReason.other => l10n.hiddenReasonOther,
      HideReason.unknown => l10n.hiddenReasonUnknown,
    };

/// 숨긴 계정 모아 보기: 이유·숨긴 날짜를 보고 다시 보이게 합니다.
class HiddenAccountsScreen extends StatefulWidget {
  const HiddenAccountsScreen({super.key, this.store});

  final HiddenAccountsStore? store;

  @override
  State<HiddenAccountsScreen> createState() => _HiddenAccountsScreenState();
}

class _HiddenAccountsScreenState extends State<HiddenAccountsScreen> {
  HiddenAccountsStore get _store =>
      widget.store ?? HiddenAccountsStore.instance;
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

  void _openProfile(String network, String username) => launchUrl(
        Uri.parse(network == 'threads'
            ? 'https://www.threads.com/@$username'
            : 'https://www.instagram.com/$username/'),
        mode: LaunchMode.externalApplication,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final networks = [
      for (final network in hiddenNetworks)
        if (_store.entries(network).isNotEmpty) network,
    ];
    final total = _store.count;
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(total > 0 ? '${l10n.hiddenTitle} $total' : l10n.hiddenTitle,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : networks.isEmpty
              ? _EmptyState(title: l10n.hiddenEmpty, body: l10n.hiddenEmptyBody)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    Text(l10n.hiddenIntro,
                        style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Colors.grey.shade600)),
                    for (final network in networks) ...[
                      if (networks.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(left: 4, top: 20),
                          child: Text(
                              network == 'threads' ? 'Threads' : 'Instagram',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold)),
                        ),
                      ..._groups(l10n, network),
                    ],
                  ],
                ),
    );
  }

  /// '목록에서만 숨긴 계정'(나를 언팔하면 기록 비교에 다시 보임)과
  /// '비교에서도 뺀 계정'(비활성·탈퇴·아이디 변경 추정)으로 나눠 보여 줍니다.
  List<Widget> _groups(AppLocalizations l10n, String network) {
    final entries = _store.entries(network);
    final listOnly = [
      for (final e in entries)
        if (e.reason == HideReason.other) e
    ];
    final gone = [
      for (final e in entries)
        if (e.reason != HideReason.other) e
    ];
    return [
      if (gone.isNotEmpty)
        _Group(
          icon: Icons.person_off_outlined,
          color: Colors.blueGrey,
          title: l10n.hiddenGoneTitle,
          note: l10n.hiddenGoneNote,
          children: [
            for (final e in gone)
              _row(l10n, network, e, Colors.blueGrey, [
                hideReasonLabel(l10n, e.reason),
                if (e.hiddenAt != null) l10n.hiddenOn(e.hiddenAt!)
              ]),
          ],
        ),
      if (listOnly.isNotEmpty)
        _Group(
          icon: Icons.visibility_off_outlined,
          color: _pink,
          title: l10n.hiddenListTitle,
          note: l10n.hiddenListNote,
          children: [
            for (final e in listOnly)
              _row(l10n, network, e, _pink,
                  [if (e.hiddenAt != null) l10n.hiddenOn(e.hiddenAt!)]),
          ],
        ),
    ];
  }

  Widget _row(AppLocalizations l10n, String network, HiddenEntry entry,
      Color color, List<String> meta) {
    final initial = entry.username.isEmpty
        ? '?'
        : entry.username.characters.first.toUpperCase();
    return InkWell(
      onTap: () => _openProfile(network, entry.username),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Text(initial,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text('@${entry.username}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(width: 4),
                Icon(Icons.open_in_new, size: 13, color: Colors.grey.shade400),
              ]),
              if (meta.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(meta.join(' · '),
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ),
            ]),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => _unhide(network, entry),
            style: OutlinedButton.styleFrom(
              foregroundColor: _pink,
              side: BorderSide(color: _pink.withValues(alpha: 0.4)),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            child:
                Text(l10n.hiddenUnhide, style: const TextStyle(fontSize: 13)),
          ),
        ]),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.icon,
    required this.color,
    required this.title,
    required this.note,
    required this.children,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Row(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold)),
            ),
            Text('${children.length}',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(width: 4),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
          child: Text(note,
              style: TextStyle(
                  fontSize: 12, height: 1.4, color: Colors.grey.shade600)),
        ),
        Card(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(height: 1, indent: 62, color: Colors.grey.shade200),
              children[i],
            ],
          ]),
        ),
      ]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: _pink.withValues(alpha: 0.08),
            child: const Icon(Icons.visibility_off_outlined,
                size: 30, color: _pink),
          ),
          const SizedBox(height: 16),
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(body,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13, height: 1.5, color: Colors.grey.shade600)),
        ]),
      ),
    );
  }
}
