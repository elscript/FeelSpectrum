import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../session/bloc/session_bloc.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fadeIn;
  int? _touchedIndex;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeIn = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, state) {
        final result = state.result;
        if (result == null) return const SizedBox();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Спектр чувств'),
            leading: const SizedBox(),
            actions: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  context.read<SessionBloc>().add(SessionReset());
                  Navigator.popUntil(context, (r) => r.isFirst);
                },
              ),
            ],
          ),
          body: FadeTransition(
            opacity: _fadeIn,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProgressDots(),
                  const SizedBox(height: 20),

                  // Weather icon
                  Text(
                    result.weatherIcon,
                    style: const TextStyle(fontSize: 52),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Твои чувства сегодня',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Chart card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      border: Border.all(
                          color: AppTheme.border, width: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback: (event, resp) {
                                  setState(() {
                                    if (!event.isInterestedForInteractions ||
                                        resp == null ||
                                        resp.touchedSection == null) {
                                      _touchedIndex = -1;
                                      return;
                                    }
                                    _touchedIndex = resp
                                        .touchedSection!.touchedSectionIndex;
                                  });
                                },
                              ),
                              sectionsSpace: 3,
                              centerSpaceRadius: 60,
                              sections: result.spectrum
                                  .asMap()
                                  .entries
                                  .map((e) => _buildSection(
                                      e.key, e.value, e.key == _touchedIndex))
                                  .toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Legend
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: result.spectrum.map((e) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _parseColor(e.color),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${e.emotion} ${e.percentage}%',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Summary
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      border: const Border(
                        left: BorderSide(color: AppTheme.accent, width: 2),
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      result.summary,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMuted,
                        height: 1.7,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Emotion bars
                  _EmotionBars(
                      spectrum: result.spectrum,
                      parseColor: _parseColor),

                  const SizedBox(height: 24),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Сохранено в дневник'),
                                backgroundColor: AppTheme.accent,
                              ),
                            );
                          },
                          child: const Text('Сохранить'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            context
                                .read<SessionBloc>()
                                .add(SessionReset());
                            Navigator.popUntil(context, (r) => r.isFirst);
                          },
                          child: const Text('Новая сессия'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  PieChartSectionData _buildSection(
      int index, EmotionDto e, bool isTouched) {
    final color = _parseColor(e.color);
    return PieChartSectionData(
      value: e.percentage.toDouble(),
      title: isTouched ? '${e.percentage}%' : '',
      radius: isTouched ? 58 : 50,
      color: color,
      titleStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      badgeWidget: null,
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < 3
                ? AppTheme.textDim
                : AppTheme.accent,
            border: Border.all(color: AppTheme.border, width: 0.5),
          ),
        );
      }),
    );
  }
}

class _EmotionBars extends StatefulWidget {
  final List<EmotionDto> spectrum;
  final Color Function(String) parseColor;

  const _EmotionBars(
      {required this.spectrum, required this.parseColor});

  @override
  State<_EmotionBars> createState() => _EmotionBarsState();
}

class _EmotionBarsState extends State<_EmotionBars>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    Future.delayed(const Duration(milliseconds: 200),
        () => _ctrl.forward());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.spectrum.map((e) {
        final color = widget.parseColor(e.color);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(e.emotion,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary)),
                  Text('${e.percentage}%',
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textMuted)),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) => LinearProgressIndicator(
                    value: e.percentage / 100 * _ctrl.value,
                    minHeight: 6,
                    backgroundColor: AppTheme.surface2,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
