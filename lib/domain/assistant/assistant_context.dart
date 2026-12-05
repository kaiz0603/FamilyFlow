import '../assessment/compare.dart';
import '../assessment/scoring.dart';
import '../models/assessment.dart';
import '../models/challenge.dart';
import '../models/family.dart';
import '../models/user_profile.dart';

/// The family facts the Assistant gets: what Compare shows this user, with
/// other Members as numbered labels. No names, no Item answers (ADR 0006).
String buildAssistantContext({
  required Role role,
  required String viewerUid,
  required List<ParentComparison> cards,
  required List<Member> children,
  required String locale,
  int? focusIndex,
  Challenge? challenge,
}) {
  final t = locale == 'zh' ? _zh : _en;
  final isParent = role == Role.parent;
  final out = <String>[isParent ? t.youParent : t.youChild];

  String scores(Assessment? x) => x == null
      ? t.none
      : '${t.warmth} ${x.warmth}, ${t.demandingness} ${x.demandingness}, '
            '${t.styles[x.style.index]}';

  String gaps(Assessment? self, Assessment? view) {
    if (self == null || view == null) return '';
    final g = gap(self, view);
    return '; ${t.gap}: ${t.warmth} ${t.bands[gapBand(g.warmth).index]}, '
        '${t.demandingness} ${t.bands[gapBand(g.demandingness).index]}';
  }

  if (isParent) {
    final card = cards.where((c) => c.parent.uid == viewerUid).firstOrNull;
    out.add('${t.yourSelf}: ${scores(card?.self)}');
    if (children.isEmpty) out.add(t.noChildren);
    for (final (i, child) in children.indexed) {
      final view = card?.views
          .where((v) => v.child.uid == child.uid)
          .firstOrNull
          ?.view;
      out.add(
        '${t.child(i + 1)} ${t.viewOfYou}: ${scores(view)}'
        '${gaps(card?.self, view)}',
      );
    }
  } else {
    for (final (i, card) in cards.indexed) {
      final view = card.views
          .where((v) => v.child.uid == viewerUid)
          .firstOrNull
          ?.view;
      final label = t.parent(i + 1);
      out
        ..add('$label ${t.selfOf}: ${scores(card.self)}')
        ..add(
          '${t.yourViewOf} $label: ${scores(view)}${gaps(card.self, view)}',
        );
    }
  }
  if (challenge != null && !challenge.finished) {
    final mine = challenge.participants.contains(viewerUid)
        ? t.checkedIn(challenge.checkIns[viewerUid]?.length ?? 0)
        : t.notIn;
    out.add('${t.challenge}"${challenge.title}" $mine');
  }
  if (focusIndex != null) {
    out.add(
      '${t.focus}${isParent ? t.child(focusIndex) : t.parent(focusIndex)}',
    );
  }
  return out.join('\n');
}

class _Words {
  const _Words({
    required this.youParent,
    required this.youChild,
    required this.yourSelf,
    required this.viewOfYou,
    required this.selfOf,
    required this.yourViewOf,
    required this.none,
    required this.warmth,
    required this.demandingness,
    required this.gap,
    required this.focus,
    required this.challenge,
    required this.noChildren,
    required this.notIn,
    required this.checkedIn,
    required this.styles,
    required this.bands,
    required this.child,
    required this.parent,
  });

  final String youParent, youChild, yourSelf, viewOfYou, selfOf, yourViewOf;
  final String none, warmth, demandingness, gap, focus, challenge, notIn;
  final String noChildren;
  final String Function(int) checkedIn;

  /// In [ParentingStyle] / [GapBand] order.
  final List<String> styles, bands;
  final String Function(int) child, parent;
}

final _en = _Words(
  youParent: 'The user is a Parent.',
  youChild: 'The user is a Child (18 or older).',
  yourSelf: "The user's own self-rating",
  viewOfYou: "rates the user's parenting as",
  selfOf: 'rates their own parenting as',
  yourViewOf: 'The user rates',
  none: 'no assessment yet',
  warmth: 'Warmth',
  demandingness: 'Demandingness',
  gap: 'Perception Gap',
  focus: 'The user wants to talk about: ',
  challenge: "This week's family Challenge: ",
  noChildren: 'There are no children in the family yet.',
  notIn: '(the user is not taking part)',
  checkedIn: (n) => '(the user has checked in $n of 7 days)',
  styles: const ['Authoritative', 'Authoritarian', 'Permissive', 'Neglectful'],
  bands: const ['about the same', 'some difference', 'large difference'],
  child: (n) => 'your child $n',
  parent: (n) => 'your parent $n',
);

final _zh = _Words(
  youParent: '用户是家长。',
  youChild: '用户是孩子（已满 18 岁）。',
  yourSelf: '用户对自己的评分',
  viewOfYou: '对用户的评分',
  selfOf: '对自己的评分',
  yourViewOf: '用户对',
  none: '还没有测评',
  warmth: '温暖回应',
  demandingness: '规则要求',
  gap: '看法差距',
  focus: '用户想聊的是：',
  challenge: '本周的家庭挑战：',
  noChildren: '家庭里还没有孩子。',
  notIn: '（用户没有参加）',
  checkedIn: (n) => '（用户已打卡 $n/7 天）',
  styles: const ['民主权威型', '独断专权型', '宽松溺爱型', '忽视冷漠型'],
  bands: const ['差不多', '有些差异', '差异很大'],
  child: (n) => '你的孩子 $n',
  parent: (n) => '你的家长 $n',
);
