import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../domain/assessment/compare.dart';
import '../../../../domain/assessment/scoring.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../domain/models/family.dart';
import '../../../../domain/models/talk_deck.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/assessment_labels.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/compare_view_model.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<CompareViewModel>();
    final scheme = Theme.of(context).colorScheme;

    return AmbientBackdrop(
      mood: AmbientMood.aurora,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.tabCompare)),
        body: vm.loading
            ? const Center(child: CircularProgressIndicator())
            : !vm.hasFamily
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  FadeSlideIn(
                    child: SoftCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          IconBadge(
                            icon: Icons.insights_rounded,
                            size: 56,
                            iconSize: 28,
                            radius: 16,
                            background: context.palette.lavenderSoft,
                            foreground: context.palette.onLavenderSoft,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l.compareNoFamily,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  for (final (i, c) in vm.cards.indexed) ...[
                    FadeSlideIn(
                      delay: Duration(milliseconds: (i * 55).clamp(0, 165)),
                      child: _ParentCard(c),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (!vm.isParent && vm.cards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftCallout(
                        icon: Icons.insights_outlined,
                        text: l.compareChildNone,
                      ),
                    ),
                  for (final p in vm.unratedParents)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: FilledButton.tonalIcon(
                        onPressed: () => context.push(
                          Routes.assessment(p.uid, p.displayName),
                        ),
                        icon: const Icon(Icons.quiz_outlined, size: 19),
                        label: Text(l.compareRateParent(p.displayName)),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// One rater's line or point: Self, or a Child.
typedef _Series = ({String raterId, String name, Color color, bool isSelf});

List<_Series> _series(
  BuildContext context,
  ParentComparison c,
  List<({String uid, String name})> children,
) {
  final l = AppLocalizations.of(context);
  final palette = context.palette.seriesColors;
  return [
    (
      raterId: c.parent.uid,
      name: l.compareSelfName(c.parent.displayName),
      color: Theme.of(context).colorScheme.primary,
      isSelf: true,
    ),
    for (final (i, ch) in children.indexed)
      (
        raterId: ch.uid,
        name: ch.name,
        color: palette[i % palette.length],
        isSelf: false,
      ),
  ];
}

class _ParentCard extends StatelessWidget {
  const _ParentCard(this.c);

  final ParentComparison c;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.read<CompareViewModel>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = context.palette;

    final raters = vm.isParent
        ? [for (final ch in vm.children) (uid: ch.uid, name: ch.displayName)]
        : [(uid: vm.me!.uid, name: vm.me!.displayName)];
    final series = _series(context, c, raters);
    final points = [
      if (c.self case final s?) (series.first, s),
      for (final v in c.views)
        (series.firstWhere((s) => s.raterId == v.child.uid), v.view),
    ];
    final self = c.self;

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MemberAvatar(
                name: c.parent.displayName,
                seed: c.parent.uid,
                radius: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.parent.displayName,
                      style: theme.textTheme.titleLarge,
                    ),
                    if (self != null) ...[
                      const SizedBox(height: 4),
                      Builder(
                        builder: (context) {
                          final sc = p.styleColors(self.style, scheme);
                          return SoftPill(
                            label: self.style.label(l),
                            background: sc.soft,
                            foreground: sc.onSoft,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _QuadrantChart(points),
          const SizedBox(height: 12),
          _Legend([for (final pt in points) pt.$1]),
          if (self != null && c.views.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final v in c.views) ..._gapLines(context, l, self, v),
            const SizedBox(height: 6),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: p.lavenderSoft,
                foregroundColor: p.onLavenderSoft,
              ),
              icon: const Icon(Icons.style_outlined, size: 19),
              label: Text(l.talkDeckTryCard),
              onPressed: () {
                final recommended = recommendedThemeForGap(
                  gap(self, c.views.first.view),
                );
                context.push(Routes.talkDeck(recommended));
              },
            ),
          ],
          if (assistantAllowed(vm.me!.birthYear))
            for (final (focus, name)
                in vm.isParent
                    ? [
                        for (final (i, ch) in vm.children.indexed)
                          if (c.views.any((v) => v.child.uid == ch.uid))
                            (i + 1, ch.displayName),
                      ]
                    : [(vm.cards.indexOf(c) + 1, c.parent.displayName)]) ...[
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: p.warmAccentSoft,
                  foregroundColor: p.onWarmAccentSoft,
                ),
                icon: const Icon(Icons.forum_outlined, size: 19),
                label: Text('${l.assistantAskAbout} · $name'),
                onPressed: () => context.push(Routes.assistant(focus)),
              ),
            ],
          if (vm.isParent && self == null) ...[
            const SizedBox(height: 14),
            SoftCallout(icon: Icons.quiz_outlined, text: l.compareInviteSelf),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: () => context.push(
                Routes.assessment(vm.me!.uid, vm.me!.displayName),
              ),
              child: Text(l.takeIt),
            ),
          ],
          if (vm.isParent && c.views.isEmpty) ...[
            const SizedBox(height: 12),
            SoftCallout(
              icon: Icons.people_outline_rounded,
              text: vm.children.isEmpty
                  ? l.compareNoChildren
                  : l.compareInviteChildren,
            ),
          ],
          if (!vm.isParent && self == null) ...[
            const SizedBox(height: 12),
            SoftCallout(
              icon: Icons.hourglass_bottom_rounded,
              text: l.compareParentNoSelf(c.parent.displayName),
            ),
          ],
          if (c.history.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 16),
            Text(l.historyTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final d in Dimension.values) ...[
              _HistoryChart(dimension: d, history: c.history, series: series),
              const SizedBox(height: 14),
            ],
            if (c.history.map((a) => a.majorVersion).toSet().length > 1)
              Text(l.historyNotComparable, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }

  Iterable<Widget> _gapLines(
    BuildContext context,
    AppLocalizations l,
    Assessment self,
    ({Member child, Assessment view}) v,
  ) {
    final g = gap(self, v.view);
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;

    return [
      for (final (dim, value) in [
        ('warmth', g.warmth),
        ('demandingness', g.demandingness),
      ])
        Builder(
          builder: (context) {
            final band = gapBand(value);
            final text = switch (band) {
              GapBand.same => l.gapSame(
                v.child.displayName,
                c.parent.displayName,
                dim,
              ),
              _ => l.gapDiff(
                v.child.displayName,
                c.parent.displayName,
                dim,
                band == GapBand.large ? 'large' : 'some',
                value > 0 ? 'more' : 'less',
              ),
            };
            final (bg, fg, icon) = switch (band) {
              GapBand.same => (
                scheme.primaryContainer,
                scheme.onPrimaryContainer,
                Icons.check_circle_outline_rounded,
              ),
              GapBand.some => (
                p.amberSoft,
                p.onAmberSoft,
                Icons.compare_arrows_rounded,
              ),
              GapBand.large => (
                p.warmAccentSoft,
                p.onWarmAccentSoft,
                Icons.lightbulb_outline_rounded,
              ),
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(icon, size: 17, color: fg),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        text,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: fg, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
    ];
  }
}

class _QuadrantChart extends StatelessWidget {
  const _QuadrantChart(this.points);

  final List<(_Series, Assessment)> points;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = context.palette;

    final summary = [
      l.chartQuadrantLabel,
      if (points.isEmpty) l.chartEmpty,
      for (final (s, a) in points)
        l.chartPoint(s.name, a.warmth, a.demandingness, a.style.label(l)),
    ].join(' ');

    Widget corner(Alignment at, ParentingStyle style) {
      final sc = p.styleColors(style, scheme);
      return Align(
        alignment: at,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: p.cardSurface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              style.label(l),
              style: theme.textTheme.labelSmall?.copyWith(
                color: sc.onSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: summary,
      child: ExcludeSemantics(
        child: MediaQuery.withNoTextScaling(
          child: AspectRatio(
            aspectRatio: 1.08,
            child: Stack(
              children: [
                // Soft pastel quadrant background regions aligned to the plot area.
                Positioned.fill(
                  left: 62,
                  bottom: 50,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ColoredBox(
                                  color: p.quadrantAuthoritarian,
                                ),
                              ),
                              Expanded(
                                child: ColoredBox(
                                  color: p.quadrantAuthoritative,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ColoredBox(color: p.quadrantNeglectful),
                              ),
                              Expanded(
                                child: ColoredBox(color: p.quadrantPermissive),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ScatterChart(
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  ScatterChartData(
                    backgroundColor: Colors.transparent,
                    minX: 0,
                    maxX: 100,
                    minY: 0,
                    maxY: 100,
                    scatterSpots: [
                      for (final (s, a) in points)
                        ScatterSpot(
                          a.warmth.toDouble(),
                          a.demandingness.toDouble(),
                          dotPainter: s.isSelf
                              ? FlDotSquarePainter(
                                  color: s.color,
                                  size: 15,
                                  strokeWidth: 2.2,
                                  strokeColor: p.cardSurface,
                                )
                              : FlDotCirclePainter(
                                  color: s.color,
                                  radius: 7.5,
                                  strokeWidth: 2.2,
                                  strokeColor: p.cardSurface,
                                ),
                        ),
                    ],
                    gridData: FlGridData(
                      horizontalInterval: 50,
                      verticalInterval: 50,
                      checkToShowHorizontalLine: (v) => v == cutoff,
                      checkToShowVerticalLine: (v) => v == cutoff,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: scheme.outline.withValues(alpha: 0.45),
                        strokeWidth: 1,
                        dashArray: const [5, 5],
                      ),
                      getDrawingVerticalLine: (_) => FlLine(
                        color: scheme.outline.withValues(alpha: 0.45),
                        strokeWidth: 1,
                        dashArray: const [5, 5],
                      ),
                    ),
                    borderData: FlBorderData(
                      border: Border.all(color: p.cardBorder, width: 1.2),
                    ),
                    scatterTouchData: ScatterTouchData(enabled: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      bottomTitles: AxisTitles(
                        axisNameSize: 22,
                        axisNameWidget: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            l.dimWarmth,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                        sideTitles: const SideTitles(
                          showTitles: true,
                          interval: 50,
                          reservedSize: 28,
                        ),
                      ),
                      leftTitles: AxisTitles(
                        axisNameSize: 22,
                        axisNameWidget: Text(
                          l.dimDemandingness,
                          style: theme.textTheme.labelMedium,
                        ),
                        sideTitles: const SideTitles(
                          showTitles: true,
                          interval: 50,
                          reservedSize: 40,
                        ),
                      ),
                    ),
                  ),
                ),
                // Quadrant names inside the plot area.
                // shortcut: insets = axis name (22) + side titles reserved size.
                Positioned.fill(
                  left: 62,
                  bottom: 50,
                  child: IgnorePointer(
                    child: Stack(
                      children: [
                        corner(
                          Alignment.topRight,
                          ParentingStyle.authoritative,
                        ),
                        corner(Alignment.topLeft, ParentingStyle.authoritarian),
                        corner(
                          Alignment.bottomRight,
                          ParentingStyle.permissive,
                        ),
                        corner(Alignment.bottomLeft, ParentingStyle.neglectful),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.series);

  final List<_Series> series;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final s in series)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: p.subtleSurface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: s.color,
                      borderRadius: s.isSelf
                          ? BorderRadius.circular(2.5)
                          : null,
                      shape: s.isSelf ? BoxShape.rectangle : BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    s.name,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryChart extends StatelessWidget {
  const _HistoryChart({
    required this.dimension,
    required this.history,
    required this.series,
  });

  final Dimension dimension;
  final List<Assessment> history; // oldest first
  final List<_Series> series;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = context.palette;
    final t0 = history.first.createdAt;
    double x(Assessment a) => a.createdAt.difference(t0).inMinutes / 1440;
    int value(Assessment a) =>
        dimension == Dimension.warmth ? a.warmth : a.demandingness;
    final lines = [
      for (final s in series)
        if (history.where((a) => a.raterId == s.raterId).toList() case final pts
            when pts.isNotEmpty)
          (s, pts),
    ];
    final dimName = dimension == Dimension.warmth
        ? l.dimWarmth
        : l.dimDemandingness;
    final summary = l.historySummary(
      dimName,
      [for (final (s, pts) in lines) '${s.name}: ${pts.map(value).join(', ')}.']
          .join(' '),
    );
    // A dashed line where each new major Content Version starts.
    final versionStarts = [
      for (final (i, a) in history.indexed)
        if (i > 0 && a.majorVersion != history[i - 1].majorVersion) a,
    ];
    final maxX = history.map(x).fold(1.0, (m, v) => v > m ? v : m);

    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: summary,
      child: ExcludeSemantics(
        child: MediaQuery.withNoTextScaling(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
            decoration: BoxDecoration(
              color: p.subtleSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dimName, style: theme.textTheme.labelLarge),
                const SizedBox(height: 12), // room for the top "100" label
                SizedBox(
                  height: 136,
                  child: LineChart(
                    duration: reduce
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    LineChartData(
                      minX: 0,
                      maxX: maxX,
                      minY: 0,
                      maxY: 100,
                      lineTouchData: const LineTouchData(enabled: false),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: 50,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: p.cardBorder,
                          strokeWidth: 1,
                          dashArray: const [4, 4],
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(
                        topTitles: AxisTitles(),
                        rightTitles: AxisTitles(),
                        bottomTitles: AxisTitles(),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 50,
                            reservedSize: 36,
                          ),
                        ),
                      ),
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          for (final a in versionStarts)
                            VerticalLine(
                              x: x(a),
                              dashArray: const [4, 4],
                              color: theme.colorScheme.outline,
                              label: VerticalLineLabel(
                                show: true,
                                labelResolver: (_) =>
                                    l.historyVersion(a.majorVersion),
                              ),
                            ),
                        ],
                      ),
                      lineBarsData: [
                        for (final (s, pts) in lines)
                          LineChartBarData(
                            spots: [
                              for (final a in pts)
                                FlSpot(x(a), value(a).toDouble()),
                            ],
                            color: s.color,
                            barWidth: s.isSelf ? 2.8 : 2.3,
                            dashArray: s.isSelf ? null : const [6, 3],
                            isCurved: true,
                            curveSmoothness: 0.25,
                            preventCurveOverShooting: true,
                            belowBarData: BarAreaData(
                              show: true,
                              color: s.color.withValues(alpha: 0.08),
                            ),
                            dotData: FlDotData(
                              getDotPainter: (spot, percent, bar, index) =>
                                  s.isSelf
                                  ? FlDotSquarePainter(
                                      size: 7,
                                      color: s.color,
                                      strokeWidth: 1.5,
                                      strokeColor: p.cardSurface,
                                    )
                                  : FlDotCirclePainter(
                                      radius: 3.5,
                                      color: s.color,
                                      strokeWidth: 1.5,
                                      strokeColor: p.cardSurface,
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
