import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/screens/body_screen.dart';
import '../../diary/screens/diary_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FeelSpectrum',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.accent2,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Text(
                        'НАВИГАТОР ЧУВСТВ',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.surface2,
                      border:
                          Border.all(color: AppTheme.border, width: 0.5),
                    ),
                    child: const Icon(Icons.person_outline,
                        color: AppTheme.textMuted, size: 18),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border:
                      Border.all(color: AppTheme.border, width: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Этот дневник проведёт тебя по пути',
                      style: TextStyle(
                          fontSize: 13, color: AppTheme.textMuted, height: 1.6),
                    ),
                    const Text(
                      'Тело → Мысль → Эмоция → Спектр',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.accent2,
                      ),
                    ),
                    const Divider(height: 24),
                    ..._steps.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.accent.withOpacity(0.15),
                                  border: Border.all(
                                      color: AppTheme.border, width: 0.5),
                                ),
                                child: Center(
                                  child: Text(
                                    '${s.$1}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.accent2),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                s.$2,
                                style: const TextStyle(
                                    fontSize: 13, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Start button
              ElevatedButton(
                onPressed: () => _startSession(context),
                child: const Text('Начать сессию'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DiaryScreen()),
                ),
                child: const Text('Открыть дневник'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _steps = [
    (1, 'Где в теле живёт ощущение?'),
    (2, 'Что происходило?'),
    (3, 'Диалог с навигатором'),
    (4, 'Спектр твоих чувств'),
  ];

  void _startSession(BuildContext context) {
    context.read<SessionBloc>().add(SessionReset());
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BodyScreen()),
    );
  }
}
