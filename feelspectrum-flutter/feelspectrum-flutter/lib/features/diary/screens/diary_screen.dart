import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/diary_bloc.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';
import 'diary_detail_screen.dart';

class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiaryBloc(context.read())..add(DiaryLoaded()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Дневник'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocBuilder<DiaryBloc, DiaryState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.accent),
              );
            }
            if (state.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_outlined,
                        color: AppTheme.textDim, size: 40),
                    const SizedBox(height: 12),
                    Text(state.error!,
                        style: const TextStyle(
                            color: AppTheme.textMuted, fontSize: 13),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () =>
                          context.read<DiaryBloc>().add(DiaryLoaded()),
                      child: const Text('Повторить',
                          style: TextStyle(color: AppTheme.accent2)),
                    ),
                  ],
                ),
              );
            }
            if (state.sessions.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🌙',
                        style: TextStyle(fontSize: 48)),
                    SizedBox(height: 16),
                    Text(
                      'Пока нет сохранённых сессий',
                      style: TextStyle(
                          color: AppTheme.textDim, fontSize: 14),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.sessions.length,
              itemBuilder: (context, i) =>
                  _SessionCard(session: state.sessions[i], parseColor: _parseColor),
            );
          },
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final SessionListItem session;
  final Color Function(String) parseColor;

  const _SessionCard({required this.session, required this.parseColor});

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMMM, HH:mm', 'ru').format(session.createdAt.toLocal());

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DiaryDetailScreen(session: session),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border, width: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(session.weatherIcon,
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(date,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textDim)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              session.summary.isNotEmpty
                  ? session.summary
                  : 'Сессия завершена',
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textMuted, height: 1.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 5,
              children: session.spectrum.map((e) {
                final color = parseColor(e.color);
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    border: Border.all(
                        color: color.withOpacity(0.35), width: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${e.emotion} ${e.percentage}%',
                    style: TextStyle(fontSize: 11, color: color),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
