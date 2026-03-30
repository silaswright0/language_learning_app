import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:linguaflow/providers/user_provider.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
import 'package:linguaflow/pages/login_page.dart';
import 'package:linguaflow/pages/my_decks.dart';
import 'package:linguaflow/pages/lessons_page.dart';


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
        final username = context.watch<UserProvider>().username;
        final deckProvider = context.watch<FlashdeckProvider>();
        final decks = deckProvider.decks;
        final deckCount = decks.length;
        final totalCards = deckProvider.totalCards;
        const weeklyLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        const weeklyColors = [
            Color(0xFF3B82F6),
            Color(0xFFFACC15),
            Color(0xFF22C55E),
            Color(0xFFFB7185),
            Color(0xFFA855F7),
            Color(0xFF14B8A6),
            Color(0xFFF97316),
        ];
        const weeklyPractice = [3.0, 2.0, 4.0, 1.0, 5.0, 2.0, 3.0];

        if (_currentDeckIndex >= deckCount && deckCount > 0) {
            _currentDeckIndex = deckCount - 1;
        }

        final currentDeck = deckCount > 0 ? decks[_currentDeckIndex] : null;
        final logoutButton = TextButton.icon(
            style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            onPressed: () async {
                await context.read<UserProvider>().logout();
                if (!context.mounted) {
                    return;
                }
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                    ),
                );
            },
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Log out'),
        );

        return Scaffold(
            body: LayoutBuilder(
                builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final isMobile = width < 700;
                    final isTablet = width >= 700 && width < 1100;
                    final pagePadding = isMobile ? 16.0 : (isTablet ? 24.0 : 32.0);
                    final contentMaxWidth = isTablet ? 960.0 : 1200.0;
                    final chartGap = isMobile ? 12.0 : 16.0;
                    final chartBarWidth = isMobile ? 14.0 : (isTablet ? 18.0 : 22.0);

                    return Container(
                        decoration: const BoxDecoration(
                            gradient: LinearGradient(
                                colors: [Color(0xFFF2F7FF), Color(0xFFE5EEFF), Color(0xFFF9FCFF)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                            ),
                        ),
                        child: SafeArea(
                            child: Center(
                                child: ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: contentMaxWidth),
                                    child: Padding(
                                        padding: EdgeInsets.all(pagePadding),
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                // ── Header ──────────────────────────────────
                                Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(isMobile ? 18 : 20),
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
                                                            style: TextStyle(
                                                                color: Colors.white70,
                                                                fontWeight: FontWeight.w600,
                                                            ),
                                                        ),
                                                    ),
                                                    logoutButton,
                                                ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                                'Hey, $username',
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: isMobile ? 26 : 30,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: -0.3,
                                                ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                                'Ready for your next language sprint?',
                                                style: TextStyle(color: Colors.white70),
                                            ),
                                        ],
                                    ),
                                ),
                                const SizedBox(height: 16),

                                // ── Current Deck Navigator ───────────────────
                                Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(horizontal: isMobile ? 4 : 8, vertical: 14),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(color: const Color(0xFFE6EBFA)),
                                    ),
                                    child: Row(
                                        children: [
                                            IconButton(
                                                icon: const Icon(Icons.chevron_left_rounded, size: 28),
                                                onPressed: deckCount > 0 ? () => _prevDeck(deckCount) : null,
                                                color: const Color(0xFF3249B4),
                                            ),
                                            Expanded(
                                                child: Column(
                                                    children: [
                                                        Text(
                                                            currentDeck?.title ?? 'No decks yet',
                                                            textAlign: TextAlign.center,
                                                            maxLines: 2,
                                                            overflow: TextOverflow.ellipsis,
                                                            style: TextStyle(
                                                                fontSize: isMobile ? 15 : 17,
                                                                fontWeight: FontWeight.w700,
                                                            ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Text(
                                                            deckCount == 0
                                                                ? '0 decks'
                                                                : '${_currentDeckIndex + 1} of $deckCount deck${deckCount == 1 ? '' : 's'}',
                                                            style: const TextStyle(
                                                                color: Colors.black45,
                                                                fontSize: 13,
                                                            ),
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
                                                onPressed: deckCount > 0 ? () => _nextDeck(deckCount) : null,
                                                color: const Color(0xFF3249B4),
                                            ),
                                        ],
                                    ),
                                ),
                                const SizedBox(height: 14),

                                // ── Analytics Charts ──────────────────────────
                                Expanded(
                                    child: Padding(
                                        padding: const EdgeInsets.only(bottom: 12),
                                        child: isMobile
                                            ? Column(
                                                children: [
                                                    Expanded(
                                                        child: _ChartCard(
                                                            title: 'Cards per Deck',
                                                            subtitle: '$totalCards total',
                                                            child: decks.isEmpty
                                                                ? const _EmptyChart()
                                                                : BarChart(
                                                                    BarChartData(
                                                                        barGroups: decks.asMap().entries.map((e) {
                                                                            final count = currentDeck?.cardCount ?? 0;
                                                                            return BarChartGroupData(
                                                                                x: e.key,
                                                                                barRods: [
                                                                                    BarChartRodData(
                                                                                        toY: count.toDouble(),
                                                                                        color: const Color(0xFF3249B4),
                                                                                        width: chartBarWidth,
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
                                                                                        final idx = value.toInt();
                                                                                        if (idx < 0 || idx >= decks.length) return const SizedBox.shrink();
                                                                                        final t = decks[idx].title;
                                                                                        return SideTitleWidget(
                                                                                            axisSide: meta.axisSide,
                                                                                            space: 6,
                                                                                            child: SizedBox(
                                                                                                width: 74,
                                                                                                child: Text(
                                                                                                    t,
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
                                                    SizedBox(height: chartGap),
                                                    Expanded(
                                                        child: _ChartCard(
                                                            title: 'Weekly Practice',
                                                            subtitle: 'Work done per day',
                                                            child: Column(
                                                                children: [
                                                                    Expanded(
                                                                        child: PieChart(
                                                                            PieChartData(
                                                                                sectionsSpace: 3,
                                                                                centerSpaceRadius: 26,
                                                                                sections: List.generate(
                                                                                    weeklyPractice.length,
                                                                                    (index) => PieChartSectionData(
                                                                                        value: weeklyPractice[index],
                                                                                        color: weeklyColors[index],
                                                                                        title: weeklyLabels[index],
                                                                                        radius: 42,
                                                                                        titleStyle: const TextStyle(
                                                                                            fontSize: 10,
                                                                                            fontWeight: FontWeight.w700,
                                                                                            color: Colors.white,
                                                                                        ),
                                                                                    ),
                                                                                ),
                                                                            ),
                                                                        ),
                                                                    ),
                                                                    const SizedBox(height: 8),
                                                                    Wrap(
                                                                        spacing: 8,
                                                                        runSpacing: 6,
                                                                        alignment: WrapAlignment.center,
                                                                        children: List.generate(
                                                                            weeklyLabels.length,
                                                                            (index) => _LegendChip(
                                                                                color: weeklyColors[index],
                                                                                label: weeklyLabels[index],
                                                                            ),
                                                                        ),
                                                                    ),
                                                                ],
                                                            ),
                                                        ),
                                                    ),
                                                ],
                                            )
                                            : Row(
                                                children: [
                                                    Expanded(
                                                        child: _ChartCard(
                                                            title: 'Cards per Deck',
                                                            subtitle: '$totalCards total',
                                                            child: decks.isEmpty
                                                                ? const _EmptyChart()
                                                                : BarChart(
                                                                    BarChartData(
                                                                        barGroups: decks.asMap().entries.map((e) {
                                                                            final count = e.value.cardCount;
                                                                            return BarChartGroupData(
                                                                                x: e.key,
                                                                                barRods: [
                                                                                    BarChartRodData(
                                                                                        toY: count.toDouble(),
                                                                                        color: const Color(0xFF3249B4),
                                                                                        width: chartBarWidth,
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
                                                                                        final idx = value.toInt();
                                                                                        if (idx < 0 || idx >= decks.length) return const SizedBox.shrink();
                                                                                        final t = decks[idx].title;
                                                                                        return SideTitleWidget(
                                                                                            axisSide: meta.axisSide,
                                                                                            space: 6,
                                                                                            child: SizedBox(
                                                                                                width: 74,
                                                                                                child: Text(
                                                                                                    t,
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
                                                    SizedBox(width: chartGap),
                                                    Expanded(
                                                        child: _ChartCard(
                                                            title: 'Weekly Practice',
                                                            subtitle: 'Work done per day',
                                                            child: Column(
                                                                children: [
                                                                    Expanded(
                                                                        child: PieChart(
                                                                            PieChartData(
                                                                                sectionsSpace: 3,
                                                                                centerSpaceRadius: 26,
                                                                                sections: List.generate(
                                                                                    weeklyPractice.length,
                                                                                    (index) => PieChartSectionData(
                                                                                        value: weeklyPractice[index],
                                                                                        color: weeklyColors[index],
                                                                                        title: weeklyLabels[index],
                                                                                        radius: 42,
                                                                                        titleStyle: const TextStyle(
                                                                                            fontSize: 10,
                                                                                            fontWeight: FontWeight.w700,
                                                                                            color: Colors.white,
                                                                                        ),
                                                                                    ),
                                                                                ),
                                                                            ),
                                                                        ),
                                                                    ),
                                                                    const SizedBox(height: 8),
                                                                    Wrap(
                                                                        spacing: 8,
                                                                        runSpacing: 6,
                                                                        alignment: WrapAlignment.center,
                                                                        children: List.generate(
                                                                            weeklyLabels.length,
                                                                            (index) => _LegendChip(
                                                                                color: weeklyColors[index],
                                                                                label: weeklyLabels[index],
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

                                // ── Bottom Buttons ───────────────────────────
                                if (isMobile)
                                    Column(
                                        children: [
                                            SizedBox(
                                                width: double.infinity,
                                                height: 52,
                                                child: ElevatedButton.icon(
                                                    icon: const Icon(Icons.style_outlined),
                                                    onPressed: () {
                                                        Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                                builder: (context) => const FlashdecksPage(),
                                                            ),
                                                        );
                                                    },
                                                    label: const Text('Open Flashdeck'),
                                                ),
                                            ),
                                            const SizedBox(height: 12),
                                            SizedBox(
                                                width: double.infinity,
                                                height: 52,
                                                child: ElevatedButton.icon(
                                                    icon: const Icon(Icons.menu_book_outlined),
                                                    onPressed: () {
                                                        Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                                builder: (context) => const LessonsPage(),
                                                            ),
                                                        );
                                                    },
                                                    style: ElevatedButton.styleFrom(
                                                        backgroundColor: const Color(0xFF4C63D2),
                                                        foregroundColor: Colors.white,
                                                    ),
                                                    label: const Text('Lesson Library'),
                                                ),
                                            ),
                                        ],
                                    )
                                else
                                    Row(
                                        children: [
                                            Expanded(
                                                child: SizedBox(
                                                    height: 52,
                                                    child: ElevatedButton.icon(
                                                        icon: const Icon(Icons.style_outlined),
                                                        onPressed: () {
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                    builder: (context) => const FlashdecksPage(),
                                                                ),
                                                            );
                                                        },
                                                        label: const FittedBox(
                                                            fit: BoxFit.scaleDown,
                                                            child: Text('Open Flashdeck'),
                                                        ),
                                                    ),
                                                ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: SizedBox(
                                                    height: 52,
                                                    child: ElevatedButton.icon(
                                                        icon: const Icon(Icons.menu_book_outlined),
                                                        onPressed: () {
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                    builder: (context) => const LessonsPage(),
                                                                ),
                                                            );
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                            backgroundColor: const Color(0xFF4C63D2),
                                                            foregroundColor: Colors.white,
                                                        ),
                                                        label: const FittedBox(
                                                            fit: BoxFit.scaleDown,
                                                            child: Text('Lesson Library'),
                                                        ),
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
                        ),
                    );
                },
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
