import '../assessment/compare.dart';
import '../assessment/scoring.dart';
import 'assessment.dart';
import 'challenge.dart';
import 'family.dart';
import 'mood_weather.dart';
import 'talk_deck.dart';
import 'user_profile.dart';

/// Overall emotional tone of the Weekly Family Wrapped cover card.
enum WrappedTone { thriving, steady, freshStart }

/// Contextual next step suggested on the final slide.
enum WrappedNextStep {
  checkInChallenge,
  revealTalkCard,
  checkInMood,
  startChallenge,
  takeAssessment,
  exploreCompare,
}

/// One participant's check-in standing in the spotlighted Challenge.
class WrappedParticipantStat {
  const WrappedParticipantStat({
    required this.uid,
    required this.displayName,
    required this.checkIns,
    required this.isTopContributor,
  });

  final String uid;
  final String displayName;
  final int checkIns;
  final bool isTopContributor;
}

/// A single parent-child perception highlight (either aligned or worth talking about).
class WrappedGapHighlight {
  const WrappedGapHighlight({
    required this.parentName,
    required this.childName,
    required this.dimension,
    required this.band,
    required this.delta,
  });

  final String parentName;
  final String childName;
  final Dimension dimension;
  final GapBand band;

  /// Child View minus Parent Self.
  final int delta;

  bool get isAligned => band == GapBand.same;
}

/// A positive or notable longitudinal change for one rater on one dimension.
class WrappedTrendHighlight {
  const WrappedTrendHighlight({
    required this.raterName,
    required this.dimension,
    required this.delta,
  });

  final String raterName;
  final Dimension dimension;

  /// Latest score minus previous score in the same major Content Version.
  final int delta;
}

/// Pure-Dart summary powering the Weekly Family Wrapped card and story slides.
class WeeklyWrappedSummary {
  const WeeklyWrappedSummary({
    required this.familyName,
    required this.weekStart,
    required this.weekEnd,
    required this.memberCount,
    required this.challenge,
    required this.challengeIsOver,
    required this.checkInsInWeek,
    required this.challengeTotalCheckIns,
    required this.challengePossibleCheckIns,
    required this.participantStats,
    required this.assessmentsInWeek,
    required this.totalAssessments,
    required this.gapHighlight,
    required this.trendHighlight,
    required this.activitiesInWeek,
    required this.newMembersInWeek,
    this.moodCheckInsInWeek = 0,
    this.moodWeatherCounts = const {},
    this.dominantMood,
    this.moodParticipantsCount = 0,
    this.roughMoodCount = 0,
    this.talkRevealedInWeek = 0,
    this.talkReflectionsInWeek = 0,
    this.talkPendingForViewer = false,
    required this.tone,
    required this.nextStep,
  });

  final String familyName;
  final DateTime weekStart;
  final DateTime weekEnd;
  final int memberCount;

  /// The family's active or most recent Challenge overlapping the past 7 days.
  final Challenge? challenge;
  final bool challengeIsOver;

  /// Check-ins logged within the 7-day rolling window.
  final int checkInsInWeek;

  /// Total check-ins in [challenge] (across its 7-day span).
  final int challengeTotalCheckIns;
  final int challengePossibleCheckIns;
  final List<WrappedParticipantStat> participantStats;

  final int assessmentsInWeek;
  final int totalAssessments;
  final WrappedGapHighlight? gapHighlight;
  final WrappedTrendHighlight? trendHighlight;

  final int activitiesInWeek;
  final int newMembersInWeek;

  /// Daily Mood Weather check-ins logged across the family in the past 7 days.
  final int moodCheckInsInWeek;
  final Map<MoodWeather, int> moodWeatherCounts;
  final MoodWeather? dominantMood;
  final int moodParticipantsCount;
  final int roughMoodCount;

  /// Mutual-reveal Talk Deck rounds & reflections logged in the past 7 days.
  final int talkRevealedInWeek;
  final int talkReflectionsInWeek;
  final bool talkPendingForViewer;

  final WrappedTone tone;
  final WrappedNextStep nextStep;

  double get challengeCompletionRate => challengePossibleCheckIns == 0
      ? 0.0
      : (challengeTotalCheckIns / challengePossibleCheckIns).clamp(0.0, 1.0);

  int get challengeCompletionPercent => (challengeCompletionRate * 100).round();

  bool get hasWeeklyActivity =>
      checkInsInWeek > 0 ||
      assessmentsInWeek > 0 ||
      activitiesInWeek > 0 ||
      moodCheckInsInWeek > 0 ||
      talkReflectionsInWeek > 0;
}

/// Builds a deterministic [WeeklyWrappedSummary] over the rolling 7-day window
/// ending on [now]'s local calendar date (inclusive).
WeeklyWrappedSummary buildWeeklyWrapped({
  required Family family,
  required List<Member> members,
  required Challenge? challenge,
  required List<Assessment> assessments,
  required List<ActivityEntry> activity,
  List<MoodCheckIn> moodCheckIns = const [],
  List<TalkRound> talkRounds = const [],
  required String viewerUid,
  required String formerMemberLabel,
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  final todayDate = DateTime(clock.year, clock.month, clock.day);
  final weekStart = todayDate.subtract(const Duration(days: 6));
  final todayStr = localDate(todayDate);
  final weekStartStr = localDate(weekStart);

  String nameFor(String uid) =>
      members.where((m) => m.uid == uid).firstOrNull?.displayName ??
      formerMemberLabel;

  // Include the latest challenge if it is active or ended within the past 7 days.
  final Challenge? relevantChallenge =
      challenge != null &&
          (!challenge.isOver(todayStr) ||
              challenge.endDate.compareTo(weekStartStr) >= 0)
      ? challenge
      : null;

  var checkInsInWeek = 0;
  var challengeTotalCheckIns = 0;
  var challengePossibleCheckIns = 0;
  final participantStats = <WrappedParticipantStat>[];

  if (relevantChallenge != null) {
    challengePossibleCheckIns =
        relevantChallenge.participants.length * Challenge.length;
    final counts = <String, int>{};
    for (final uid in relevantChallenge.participants) {
      final dates = relevantChallenge.checkIns[uid] ?? const <String>[];
      counts[uid] = dates.length;
      challengeTotalCheckIns += dates.length;
      for (final d in dates) {
        if (d.compareTo(weekStartStr) >= 0 && d.compareTo(todayStr) <= 0) {
          checkInsInWeek++;
        }
      }
    }
    final maxCount = counts.values.fold(0, (m, v) => v > m ? v : m);
    final sortedUids = [...relevantChallenge.participants]
      ..sort((a, b) {
        final cmp = (counts[b] ?? 0).compareTo(counts[a] ?? 0);
        if (cmp != 0) return cmp;
        return nameFor(a).compareTo(nameFor(b));
      });
    for (final uid in sortedUids) {
      final c = counts[uid] ?? 0;
      participantStats.add(
        WrappedParticipantStat(
          uid: uid,
          displayName: nameFor(uid),
          checkIns: c,
          isTopContributor: maxCount > 0 && c == maxCount,
        ),
      );
    }
  }

  final assessmentsInWeek = assessments
      .where((a) => !a.createdAt.isBefore(weekStart))
      .length;
  final recentActivity = activity
      .where((e) => !e.createdAt.isBefore(weekStart))
      .toList();
  final newMembersInWeek = recentActivity
      .where((e) => e.type == ActivityType.memberJoined)
      .length;

  // Perception highlight: prefer a shared alignment (celebratory) if one exists,
  // otherwise surface the most meaningful conversation gap.
  final parents = [
    for (final m in members)
      if (m.role == Role.parent) m,
  ];
  final children = [
    for (final m in members)
      if (m.role == Role.child) m,
  ];

  WrappedGapHighlight? alignedHighlight;
  WrappedGapHighlight? gapConversationHighlight;
  var largestAbsGap = -1;

  for (final p in parents) {
    final comp = compareParent(p, children, assessments);
    final self = comp.self;
    if (self == null) continue;
    for (final v in comp.views) {
      final g = gap(self, v.view);
      for (final (dim, delta) in [
        (Dimension.warmth, g.warmth),
        (Dimension.demandingness, g.demandingness),
      ]) {
        final band = gapBand(delta);
        if (band == GapBand.same && alignedHighlight == null) {
          alignedHighlight = WrappedGapHighlight(
            parentName: p.displayName,
            childName: v.child.displayName,
            dimension: dim,
            band: band,
            delta: delta,
          );
        } else if (band != GapBand.same && delta.abs() > largestAbsGap) {
          largestAbsGap = delta.abs();
          gapConversationHighlight = WrappedGapHighlight(
            parentName: p.displayName,
            childName: v.child.displayName,
            dimension: dim,
            band: band,
            delta: delta,
          );
        }
      }
    }
  }

  // If there is a large gap, gently prioritize it as a helpful conversation
  // spark; otherwise celebrate alignment when available.
  final gapHighlight =
      (gapConversationHighlight != null &&
          gapConversationHighlight.band == GapBand.large)
      ? gapConversationHighlight
      : (alignedHighlight ?? gapConversationHighlight);

  // Longitudinal trend: find the biggest positive warmth/demandingness shift
  // (or largest absolute shift >= 5 pts) between a rater's latest two ratings
  // in the same major Content Version.
  WrappedTrendHighlight? bestTrend;
  final grouped = <String, List<Assessment>>{};
  for (final a in assessments) {
    final key = '${a.raterId}|${a.subjectParentId}|${a.majorVersion}';
    grouped.putIfAbsent(key, () => []).add(a);
  }
  for (final list in grouped.values) {
    if (list.length < 2) continue;
    // Assessments are newest-first, sort defensively just in case.
    final sorted = [...list]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final latest = sorted[0];
    final prev = sorted[1];
    for (final (dim, d) in [
      (Dimension.warmth, latest.warmth - prev.warmth),
      (Dimension.demandingness, latest.demandingness - prev.demandingness),
    ]) {
      if (d.abs() < 5) continue;
      if (bestTrend == null ||
          (d > 0 && bestTrend.delta <= 0) ||
          (d.sign == bestTrend.delta.sign && d.abs() > bestTrend.delta.abs())) {
        bestTrend = WrappedTrendHighlight(
          raterName: nameFor(latest.raterId),
          dimension: dim,
          delta: d,
        );
      }
    }
  }

  // Daily Mood Weather over the rolling 7-day calendar window.
  final recentMoods = [
    for (final m in moodCheckIns)
      if (m.date.compareTo(weekStartStr) >= 0 &&
          m.date.compareTo(todayStr) <= 0)
        m,
  ];
  final moodCounts = <MoodWeather, int>{};
  final moodUids = <String>{};
  var roughMoodCount = 0;
  var viewerCheckedMoodToday = false;
  for (final m in recentMoods) {
    moodCounts[m.mood] = (moodCounts[m.mood] ?? 0) + 1;
    moodUids.add(m.uid);
    if (m.mood.isRough) roughMoodCount++;
    if (m.uid == viewerUid && m.date == todayStr) {
      viewerCheckedMoodToday = true;
    }
  }
  MoodWeather? dominantMood;
  var dominantCount = 0;
  final orderedMoodCounts = <MoodWeather, int>{};
  for (final mood in MoodWeather.values) {
    final c = moodCounts[mood] ?? 0;
    if (c > 0) {
      orderedMoodCounts[mood] = c;
      if (c > dominantCount) {
        dominantCount = c;
        dominantMood = mood;
      }
    }
  }

  // Mutual-reveal Talk Deck activity over the rolling 7-day window.
  final recentTalks = [
    for (final r in talkRounds)
      if (!r.createdAt.isBefore(weekStart)) r,
  ];
  var talkRevealedInWeek = 0;
  var talkReflectionsInWeek = 0;
  var talkPendingForViewer = false;
  for (final r in recentTalks) {
    talkReflectionsInWeek += r.responses.length;
    if (r.responses.length >= 2) talkRevealedInWeek++;
    if (r.othersAnsweredCount(viewerUid) > 0 && !r.hasAnswered(viewerUid)) {
      talkPendingForViewer = true;
    }
  }

  final completionRate = challengePossibleCheckIns == 0
      ? 0.0
      : challengeTotalCheckIns / challengePossibleCheckIns;

  final WrappedTone tone;
  if (checkInsInWeek >= 5 ||
      completionRate >= 0.6 ||
      (checkInsInWeek >= 2 && assessmentsInWeek >= 1) ||
      (recentMoods.length >= 5 && talkRevealedInWeek >= 1) ||
      (checkInsInWeek + recentMoods.length + talkReflectionsInWeek >= 7)) {
    tone = WrappedTone.thriving;
  } else if (checkInsInWeek > 0 ||
      assessmentsInWeek > 0 ||
      recentActivity.isNotEmpty ||
      recentMoods.isNotEmpty ||
      talkReflectionsInWeek > 0) {
    tone = WrappedTone.steady;
  } else {
    tone = WrappedTone.freshStart;
  }

  final bool challengeIsOver =
      relevantChallenge == null || relevantChallenge.isOver(todayStr);

  final WrappedNextStep nextStep;
  if (!challengeIsOver && relevantChallenge.canCheckIn(viewerUid, todayStr)) {
    nextStep = WrappedNextStep.checkInChallenge;
  } else if (talkPendingForViewer) {
    nextStep = WrappedNextStep.revealTalkCard;
  } else if (challengeIsOver) {
    nextStep = WrappedNextStep.startChallenge;
  } else if (assessments.isEmpty) {
    nextStep = WrappedNextStep.takeAssessment;
  } else if (!viewerCheckedMoodToday) {
    nextStep = WrappedNextStep.checkInMood;
  } else {
    nextStep = WrappedNextStep.exploreCompare;
  }

  return WeeklyWrappedSummary(
    familyName: family.name,
    weekStart: weekStart,
    weekEnd: todayDate,
    memberCount: members.length,
    challenge: relevantChallenge,
    challengeIsOver: challengeIsOver,
    checkInsInWeek: checkInsInWeek,
    challengeTotalCheckIns: challengeTotalCheckIns,
    challengePossibleCheckIns: challengePossibleCheckIns,
    participantStats: participantStats,
    assessmentsInWeek: assessmentsInWeek,
    totalAssessments: assessments.length,
    gapHighlight: gapHighlight,
    trendHighlight: bestTrend,
    activitiesInWeek: recentActivity.length,
    newMembersInWeek: newMembersInWeek,
    moodCheckInsInWeek: recentMoods.length,
    moodWeatherCounts: orderedMoodCounts,
    dominantMood: dominantMood,
    moodParticipantsCount: moodUids.length,
    roughMoodCount: roughMoodCount,
    talkRevealedInWeek: talkRevealedInWeek,
    talkReflectionsInWeek: talkReflectionsInWeek,
    talkPendingForViewer: talkPendingForViewer,
    tone: tone,
    nextStep: nextStep,
  );
}
