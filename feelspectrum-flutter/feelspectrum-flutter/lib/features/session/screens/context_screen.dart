import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/session_bloc.dart';
import '../../../core/theme/app_theme.dart';

class ContextScreen extends StatefulWidget {
  const ContextScreen({super.key});

  @override
  State<ContextScreen> createState() => _ContextScreenState();
}

class _ContextScreenState extends State<ContextScreen> {
  final _controller = TextEditingController();

  static const _quickOptions = [
    'Работа / учёба',
    'Отношения',
    'Одиночество',
    'Физическое состояние',
    'Без причины',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Шаг 2 — Контекст'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.read<SessionBloc>().add(SessionReset()),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProgressDots(),
            const SizedBox(height: 20),
            const Text(
              'Что происходило?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Что случилось прямо перед тем, как ты это почувствовал?',
              style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              maxLines: 5,
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText:
                    'Например: разговор с коллегой, просмотр новостей, одиночество вечером...',
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'БЫСТРЫЕ ВАРИАНТЫ',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.5,
                color: AppTheme.textDim,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickOptions.map((opt) {
                return GestureDetector(
                  onTap: () {
                    final current = _controller.text;
                    _controller.text =
                        current.isEmpty ? opt : '$current, $opt';
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.10),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.35), width: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      opt,
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.accent2),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () => _submit(context),
              child: const Text('Начать диалог'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => _skip(context),
              child: const Text('Не хочу / не знаю'),
            ),
          ],
        ),
      ),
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
            color: i < 1
                ? AppTheme.textDim
                : i == 1
                    ? AppTheme.accent
                    : AppTheme.surface2,
            border: Border.all(color: AppTheme.border, width: 0.5),
          ),
        );
      }),
    );
  }

  void _submit(BuildContext context) {
    context
        .read<SessionBloc>()
        .add(SessionContextSubmitted(_controller.text.trim()));
  }

  void _skip(BuildContext context) {
    context.read<SessionBloc>().add(SessionContextSubmitted(''));
  }
}
