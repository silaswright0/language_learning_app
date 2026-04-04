import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:linguaflow/pages/lessons_page.dart';
import 'package:linguaflow/pages/login_page.dart';
import 'package:linguaflow/pages/my_decks.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/user_provider.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentDeckIndex = 0;

  void _prevDeck(int deckCount) {
    if (deckCount == 0) return;
    setState(() {
      _currentDeckIndex = (_currentDeckIndex - 1 + deckCount) % deckCount;
    });
  }

  void _nextDeck(int deckCount) {
    if (deckCount == 0) return;
    setState(() {
      _currentDeckIndex = (_currentDeckIndex + 1) % deckCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final flashdeckProvider = context.watch<FlashdeckProvider>();
    final lessonsProvider = context.watch<LessonsProvider>();
    final decks = flashdeckProvider.decks;
    final weeklyPractice = flashdeckProvider.weeklyReviewCounts;
    final weeklyLabels = flashdeckProvider.weeklyReviewLabels;
    const weeklyColors = [
      Color(0xFF3B82F6),
      Color(0xFFFACC15),
      Color(0xFF22C55E),
      Color(0xFFFB7185),
      Color(0xFFA855F7),
      Color(0xFF14B8A6),
      Color(0xFFF97316),
    ];

    if (_currentDeckIndex >= decks.length && decks.isNotEmpty) {
      _currentDeckIndex = decks.length - 1;
    }

    final currentDeck = decks.isEmpty ? null : decks[_currentDeckIndex];

    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF2F7FF), Color(0xFFE5EEFF), Color(0xFFF9FCFF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3249B4), Color(0xFF5D66D9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x333249B4),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'LinguaFlow Dashboard',
                              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              await context.read<UserProvider>().logout();
                              if (!context.mounted) return;
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginPage()),
                              );
                            },
                            icon: const Icon(Icons.logout, size: 18),
                            label: const Text('Log out'),
                            style: TextButton.styleFrom(foregroundColor: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Hey, ${userProvider.username}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${lessonsProvider.lessonCount} lessons, ${flashdeckProvider.totalCards} cards, ${flashdeckProvider.totalReviewsThisWeek} reviews this week',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE6EBFA)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded, size: 28),
                        onPressed: decks.isNotEmpty ? () => _prevDeck(decks.length) : null,
                        color: const Color(0xFF3249B4),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              currentDeck?.title ?? 'No decks yet',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              decks.isEmpty
                                  ? 'Create your first deck to begin studying.'
                                  : '${_currentDeckIndex + 1} of ${decks.length} decks',
                              style: const TextStyle(color: Colors.black45, fontSize: 13),
                            ),
                            if (currentDeck != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${currentDeck.cardCount} cards',
                                style: const TextStyle(
                                  color: Color(0xFF3249B4),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded, size: 28),
                        onPressed: decks.isNotEmpty ? () => _nextDeck(decks.length) : null,
                        color: const Color(0xFF3249B4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _ChartCard(
                          title: 'Cards per Deck',
                          subtitle: '${flashdeckProvider.totalCards} total',
                          child: decks.isEmpty
                              ? const _EmptyChart()
                              : BarChart(
                                  BarChartData(
                                    barGroups: decks.asMap().entries.map((entry) {
                                      return BarChartGroupData(
                                        x: entry.key,
                                        barRods: [
                                          BarChartRodData(
                                            toY: entry.value.cardCount.toDouble(),
                                            color: const Color(0xFF3249B4),
                                            width: 18,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                    gridData: const FlGridData(show: false),
                                    borderData: FlBorderData(show: false),
                                    titlesData: FlTitlesData(
                                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 40,
                                          getTitlesWidget: (value, meta) {
                                            final index = value.toInt();
                                            if (index < 0 || index >= decks.length) {
                                              return const SizedBox.shrink();
                                            }
                                            return SideTitleWidget(
                                              axisSide: meta.axisSide,
                                              space: 6,
                                              child: SizedBox(
                                                width: 74,
                                                child: Text(
                                                  decks[index].title,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(fontSize: 10, height: 1.1),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _ChartCard(
                          title: 'Weekly Practice',
                          subtitle: '${flashdeckProvider.totalReviewsThisWeek} review actions',
                          child: weeklyPractice.every((value) => value == 0)
                              ? const _EmptyChart()
                              : Column(
                                  children: [
                                    Expanded(
                                      child: PieChart(
                                        PieChartData(
                                          sectionsSpace: 3,
                                          centerSpaceRadius: 26,
                                          sections: List.generate(weeklyPractice.length, (index) {
                                            final value = weeklyPractice[index];
                                            return PieChartSectionData(
                                              value: value == 0 ? 0.001 : value,
                                              color: weeklyColors[index],
                                              title: value == 0 ? '' : weeklyLabels[index],
                                              radius: 42,
                                              titleStyle: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            );
                                          }),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      alignment: WrapAlignment.center,
                                      children: List.generate(weeklyLabels.length, (index) {
                                        return _LegendChip(
                                          color: weeklyColors[index],
                                          label: '${weeklyLabels[index]} ${weeklyPractice[index].toInt()}',
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const FlashdecksPage()),
                            );
                          },
                          icon: const Icon(Icons.style_outlined),
                          label: const Text('Open Flashdeck'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const LessonsPage()),
                            );
                          },
                          icon: const Icon(Icons.menu_book_outlined),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4C63D2),
                            foregroundColor: Colors.white,
                          ),
                          label: const Text('Lesson Library'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EBFA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    subtitle,
                    maxLines: 2,
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black45, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No data yet', style: TextStyle(color: Colors.black38, fontSize: 13)),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

