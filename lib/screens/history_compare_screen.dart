import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../hidden/hidden_accounts.dart';
import '../history/history_compare.dart';
import '../l10n/app_locale.dart';
import '../l10n/gen/app_localizations.dart';
import 'analysis_visualization_screen.dart';

const _pink = Color(0xFFEC4899);

String formatSnapshotDate(HistorySnapshot s, AppLocalizations l10n) {
  final day = appDateFormat(l10n.localeName).format(s.date);
  return s.dateFromFileName ? day : l10n.compareAnalysisDay(day);
}

/// 두 분석 기록 사이에 달라진 팔로워를 보여 주는 화면
class HistoryCompareScreen extends StatefulWidget {
  const HistoryCompareScreen({super.key, required this.diff, this.hiddenStore});

  final HistoryDiff diff;
  final HiddenAccountsStore? hiddenStore;

  @override
  State<HistoryCompareScreen> createState() => _HistoryCompareScreenState();
}

class _HistoryCompareScreenState extends State<HistoryCompareScreen> {
  HistoryDiff get diff => widget.diff;
  HiddenAccountsStore get _hidden => widget.hiddenStore ?? HiddenAccountsStore.instance;

  @override
  void initState() {
    super.initState();
    _hidden.addListener(_changed);
    _hidden.load().then((_) => _changed());
  }

  @override
  void dispose() {
    _hidden.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  // 비교 기록은 인스타그램 분석에서만 쌓입니다. 여기서 숨기는 계정은 언팔이 아니라고 본 계정이라
  // 이유를 묻지 않고 '비활성화·탈퇴'로 바로 숨기고, 스낵바의 '되돌리기'로 되살립니다.
  Future<void> _hide(String username) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await _hidden.hide('instagram', username, HideReason.inactive);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l10n.hiddenToast(username)),
        action: SnackBarAction(
          label: l10n.hiddenUndo,
          onPressed: () => _hidden.unhide('instagram', username),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 언팔이 아닌 계정만 빼고, '그냥 빼기'로 숨긴 계정은 '숨긴 계정' 표시를 달아 보여 줍니다.
    final excluded = _hidden.notUnfollowNames('instagram', newer: diff.newer.date);
    final hiddenNames = _hidden.names('instagram');
    final lost = [
      for (final name in diff.lostFollowers)
        if (!excluded.contains(name.toLowerCase())) name,
    ];
    final hiddenLost = diff.lostFollowers.length - lost.length;
    final uncertain = diff.uncertainLost.toSet();
    final uncertainCount = lost.where(uncertain.contains).length;
    final vanished = [
      for (final name in diff.vanished)
        if (!hiddenNames.contains(name.toLowerCase())) name,
    ];
    final usesAnalysisDate =
        !diff.older.dateFromFileName || !diff.newer.dateFromFileName;
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(l10n.compareTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l10n.compareRecentStats,
            icon: const Icon(Icons.bar_chart, color: Colors.black54),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) =>
                  AnalysisVisualizationScreen(analysisId: diff.newer.id),
            )),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(diff: diff, lostCount: lost.length),
          if (usesAnalysisDate)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.compareAnalysisDayNote,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          const SizedBox(height: 16),
          _Section(
            icon: Icons.person_remove_outlined,
            color: Colors.red,
            title: l10n.compareLostTitle,
            names: lost,
            emptyText: l10n.compareLostEmpty,
            initiallyExpanded: true,
            note: hiddenLost > 0 ? l10n.hiddenExcluded('$hiddenLost') : null,
            onHide: _hide,
            hideLabel: l10n.hiddenHide,
            hiddenNames: hiddenNames,
            hiddenBadge: l10n.hiddenBadge,
            footer: uncertainCount > 0 ? l10n.compareUncertainNote('$uncertainCount') : null,
          ),
          _Section(
            icon: Icons.person_add_alt_outlined,
            color: Colors.green,
            title: l10n.commonNewFollowers,
            names: diff.newFollowers,
            emptyText: l10n.compareNewEmpty,
          ),
          if (vanished.isNotEmpty)
            _Section(
              icon: Icons.person_off_outlined,
              color: Colors.grey,
              title: l10n.compareVanishedTitle,
              names: vanished,
              emptyText: '',
              header: l10n.compareVanishedNote,
            ),
          if (diff.renamed.isNotEmpty)
            _Section(
              icon: Icons.sync,
              color: Colors.grey,
              title: l10n.compareRenamedTitle,
              names: [for (final r in diff.renamed) r.to],
              labels: [for (final r in diff.renamed) '@${r.from} → @${r.to}'],
              emptyText: '',
            ),
          const SizedBox(height: 12),
          Text(
            l10n.compareDisappearedNote,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.diff, required this.lostCount});
  final HistoryDiff diff;
  final int lostCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final change = diff.followerChange;
    final changeText = change == 0 ? l10n.compareNoChange : (change > 0 ? '+$change' : '$change');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.pink.shade50),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatSnapshotDate(diff.older, l10n)} → ${formatSnapshotDate(diff.newer, l10n)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(l10n.compareExportDateNote,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 12),
          Row(
            children: [
              _Stat(label: l10n.commonFollowers, value: '${diff.older.followers.length} → ${diff.newer.followers.length}'),
              _Stat(label: l10n.compareChange, value: changeText),
              _Stat(label: l10n.compareLost, value: '$lostCount', color: Colors.red),
              _Stat(label: l10n.commonNewFollowers, value: '${diff.newFollowers.length}', color: Colors.green.shade700),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color = Colors.black87});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.color,
    required this.title,
    required this.names,
    required this.emptyText,
    this.labels,
    this.initiallyExpanded = false,
    this.note,
    this.onHide,
    this.hideLabel,
    this.hiddenNames = const {},
    this.hiddenBadge,
    this.header,
    this.footer,
  });

  /// 펼친 목록 위·아래에 붙이는 안내
  final String? header;
  final String? footer;

  /// 이미 숨긴 계정('그냥 빼기'). 숨기기 버튼 대신 '숨긴 계정' 표시를 답니다.
  final Set<String> hiddenNames;
  final String? hiddenBadge;

  /// 목록 위에 붙이는 짧은 안내(숨긴 계정 N개 제외)
  final String? note;

  /// 있으면 각 줄에 숨기기 버튼을 붙입니다.
  final void Function(String username)? onHide;
  final String? hideLabel;

  final IconData icon;
  final Color color;
  final String title;
  final List<String> names;
  final List<String>? labels;
  final String emptyText;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        initiallyExpanded: initiallyExpanded && names.isNotEmpty,
        leading: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Text('${names.length}',
            style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
        subtitle: note == null
            ? null
            : Text(note!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        children: names.isEmpty
            ? [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(emptyText, style: const TextStyle(color: Colors.grey)),
                )
              ]
            : [
                if (header != null) _note(header!, top: false),
                for (var i = 0; i < names.length; i++)
                  ListTile(
                    dense: true,
                    title: Text(labels?[i] ?? '@${names[i]}'),
                    trailing: onHide == null
                        ? const Icon(Icons.open_in_new, size: 18, color: _pink)
                        : Row(mainAxisSize: MainAxisSize.min, children: [
                            if (hiddenNames.contains(names[i].toLowerCase()))
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(hiddenBadge ?? '',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              )
                            else
                              IconButton(
                                tooltip: hideLabel,
                                icon: const Icon(Icons.visibility_off_outlined,
                                    size: 20, color: Colors.grey),
                                onPressed: () => onHide!(names[i]),
                              ),
                            const Icon(Icons.open_in_new, size: 18, color: _pink),
                          ]),
                    onTap: () => launchUrl(
                      Uri.parse('https://www.instagram.com/${names[i]}/'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                if (footer != null) _note(footer!, top: true),
              ],
      ),
    );
  }

  Widget _note(String text, {required bool top}) => Padding(
        padding: EdgeInsets.fromLTRB(16, top ? 4 : 0, 16, top ? 16 : 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ),
      );
}
