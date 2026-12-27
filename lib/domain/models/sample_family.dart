import '../assessment/compare.dart';
import '../assessment/scoring.dart';
import 'assessment.dart';
import 'challenge.dart';
import 'family.dart';
import 'user_profile.dart';
import 'weekly_wrapped.dart';

/// Complete in-memory demo household for the zero-account / no-family Sandbox.
/// Localized naturally for English (`en`) and Simplified Chinese (`zh`).
class SampleFamilyData {
  const SampleFamilyData({
    required this.family,
    required this.members,
    required this.parentPersona,
    required this.childPersona,
    required this.assessments,
    required this.challenge,
    required this.activity,
    required this.today,
    required this.now,
  });

  final Family family;
  final List<Member> members;
  final Member parentPersona;
  final Member childPersona;

  /// Newest first, matching `AssessmentRepository.watchFamily`.
  final List<Assessment> assessments;
  final Challenge challenge;
  final List<ActivityEntry> activity;
  final String today;
  final DateTime now;

  static const parentUid = 'demo-parent-1';
  static const coParentUid = 'demo-parent-2';
  static const teenUid = 'demo-child-1';
  static const childUid = 'demo-child-2';

  /// Creates realistic, deterministic sample data anchored to [now].
  factory SampleFamilyData.forLocale(String languageCode, {DateTime? now}) {
    final isZh = languageCode.toLowerCase().startsWith('zh');
    final clock = now ?? DateTime.now();
    final todayDate = DateTime(clock.year, clock.month, clock.day, 18, 30);
    final todayStr = localDate(todayDate);

    final mom = Member(
      uid: parentUid,
      role: Role.parent,
      displayName: isZh ? '林妈妈' : 'Maya',
    );
    final dad = Member(
      uid: coParentUid,
      role: Role.parent,
      displayName: isZh ? '林爸爸' : 'David',
    );
    final teen = Member(
      uid: teenUid,
      role: Role.child,
      displayName: isZh ? '小满' : 'Mia',
    );
    final kid = Member(
      uid: childUid,
      role: Role.child,
      displayName: isZh ? '乐乐' : 'Leo',
    );

    final family = Family(
      id: 'demo-family',
      name: isZh ? '林家小屋' : 'The Lin Family',
      createdBy: mom.uid,
    );

    Assessment makeAssessment({
      required String id,
      required String raterId,
      required String subjectParentId,
      required Perspective perspective,
      required int warmth,
      required int demandingness,
      required int daysAgo,
    }) => Assessment(
      id: id,
      raterId: raterId,
      subjectParentId: subjectParentId,
      perspective: perspective,
      warmth: warmth,
      demandingness: demandingness,
      style: styleFor(warmth, demandingness),
      contentVersion: '1.0',
      createdAt: todayDate.subtract(Duration(days: daysAgo)),
    );

    // Newest first. Includes two checkpoints ~4 weeks apart so both the
    // Quadrant Scatter Chart and History Line Charts tell a real growth story.
    final assessments = [
      // Recent check-ins (this week)
      makeAssessment(
        id: 'a-mom-2',
        raterId: mom.uid,
        subjectParentId: mom.uid,
        perspective: Perspective.self,
        warmth: 78,
        demandingness: 68,
        daysAgo: 2,
      ),
      makeAssessment(
        id: 'a-mia-mom-2',
        raterId: teen.uid,
        subjectParentId: mom.uid,
        perspective: Perspective.childView,
        warmth: 72,
        demandingness: 82,
        daysAgo: 2,
      ),
      makeAssessment(
        id: 'a-leo-mom-2',
        raterId: kid.uid,
        subjectParentId: mom.uid,
        perspective: Perspective.childView,
        warmth: 84,
        demandingness: 64,
        daysAgo: 3,
      ),
      makeAssessment(
        id: 'a-dad-2',
        raterId: dad.uid,
        subjectParentId: dad.uid,
        perspective: Perspective.self,
        warmth: 66,
        demandingness: 74,
        daysAgo: 4,
      ),
      makeAssessment(
        id: 'a-mia-dad-2',
        raterId: teen.uid,
        subjectParentId: dad.uid,
        perspective: Perspective.childView,
        warmth: 64,
        demandingness: 78,
        daysAgo: 4,
      ),
      // Earlier baseline (~28 days ago) showing warmth rising over time
      makeAssessment(
        id: 'a-mom-1',
        raterId: mom.uid,
        subjectParentId: mom.uid,
        perspective: Perspective.self,
        warmth: 70,
        demandingness: 76,
        daysAgo: 28,
      ),
      makeAssessment(
        id: 'a-mia-mom-1',
        raterId: teen.uid,
        subjectParentId: mom.uid,
        perspective: Perspective.childView,
        warmth: 56,
        demandingness: 88,
        daysAgo: 27,
      ),
      makeAssessment(
        id: 'a-leo-mom-1',
        raterId: kid.uid,
        subjectParentId: mom.uid,
        perspective: Perspective.childView,
        warmth: 74,
        demandingness: 68,
        daysAgo: 27,
      ),
      makeAssessment(
        id: 'a-dad-1',
        raterId: dad.uid,
        subjectParentId: dad.uid,
        perspective: Perspective.self,
        warmth: 58,
        demandingness: 78,
        daysAgo: 26,
      ),
      makeAssessment(
        id: 'a-mia-dad-1',
        raterId: teen.uid,
        subjectParentId: dad.uid,
        perspective: Perspective.childView,
        warmth: 52,
        demandingness: 84,
        daysAgo: 26,
      ),
    ];

    // Day 5 of a 7-day challenge; Mom and Mia have not checked in today yet so
    // the visitor can tap "Check in today" interactively in either perspective.
    final startDate = addDays(todayStr, -4);
    final endDate = addDays(startDate, Challenge.length - 1);
    final challenge = Challenge(
      id: 'demo-challenge',
      adviceId: 'demo-advice-screens',
      title: isZh ? '晚饭后全家手机放客厅 30 分钟，轮流分享今天的一件小事' : 'Park phones in the living room for 30 minutes after dinner and share one highlight.',
      createdBy: mom.uid,
      participants: [mom.uid, dad.uid, teen.uid, kid.uid],
      startDate: startDate,
      endDate: endDate,
      finished: false,
      checkIns: {
        mom.uid: [
          addDays(startDate, 0),
          addDays(startDate, 1),
          addDays(startDate, 2),
          addDays(startDate, 3),
        ],
        dad.uid: [
          addDays(startDate, 0),
          addDays(startDate, 2),
          addDays(startDate, 3),
          todayStr,
        ],
        teen.uid: [
          addDays(startDate, 0),
          addDays(startDate, 1),
          addDays(startDate, 3),
        ],
        kid.uid: [
          addDays(startDate, 0),
          addDays(startDate, 1),
          addDays(startDate, 2),
          addDays(startDate, 3),
          todayStr,
        ],
      },
    );

    final activity = [
      ActivityEntry(
        id: 'act-1',
        type: ActivityType.assessmentDone,
        actorId: teen.uid,
        createdAt: todayDate.subtract(const Duration(days: 2, hours: 1)),
      ),
      ActivityEntry(
        id: 'act-2',
        type: ActivityType.assessmentDone,
        actorId: mom.uid,
        createdAt: todayDate.subtract(const Duration(days: 2, hours: 3)),
      ),
      ActivityEntry(
        id: 'act-3',
        type: ActivityType.challengeStarted,
        actorId: mom.uid,
        createdAt: todayDate.subtract(const Duration(days: 4, hours: 2)),
      ),
      ActivityEntry(
        id: 'act-4',
        type: ActivityType.memberJoined,
        actorId: kid.uid,
        createdAt: todayDate.subtract(const Duration(days: 6)),
      ),
    ];

    return SampleFamilyData(
      family: family,
      members: [mom, dad, teen, kid],
      parentPersona: mom,
      childPersona: teen,
      assessments: assessments,
      challenge: challenge,
      activity: activity,
      today: todayStr,
      now: todayDate,
    );
  }

  /// Computes Compare cards for either the Parent or Child demo persona.
  List<ParentComparison> comparisonsFor(Role role) {
    final parents = [
      for (final m in members)
        if (m.role == Role.parent) m,
    ];
    final children = [
      for (final m in members)
        if (m.role == Role.child) m,
    ];
    if (role == Role.parent) {
      return [compareParent(parentPersona, children, assessments)];
    }
    return [
      for (final p in parents) compareParent(p, [childPersona], assessments),
    ];
  }

  /// Builds the live Weekly Wrapped summary for this demo family.
  WeeklyWrappedSummary wrappedFor({
    required Challenge currentChallenge,
    required String viewerUid,
    required String formerMemberLabel,
  }) => buildWeeklyWrapped(
    family: family,
    members: members,
    challenge: currentChallenge,
    assessments: assessments,
    activity: activity,
    viewerUid: viewerUid,
    formerMemberLabel: formerMemberLabel,
    now: now,
  );
}
