import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/session_bloc.dart';
import '../widgets/body_map_widget.dart';
import '../../../core/theme/app_theme.dart';

class BodyScreen extends StatefulWidget {
  const BodyScreen({super.key});

  @override
  State<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends State<BodyScreen> {
  String _selectedZone = '';
  final Set<String> _selectedSensations = {};
  final _descController = TextEditingController();

  static const _sensations = [
    ('🪨', 'Камень'),
    ('🦋', 'Бабочки'),
    ('🌀', 'Пустота'),
    ('🔥', 'Жар'),
    ('⚡', 'Напряжение'),
    ('🌑', 'Тяжесть'),
  ];

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Шаг 1 — Тело'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProgressDots(current: 0),
            const SizedBox(height: 20),
            const Text(
              'Где живёт ощущение?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Тапни на зону тела или выбери ощущение',
              style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),

            // Body map
            Center(
              child: BodyMapWidget(
                selectedZone: _selectedZone,
                onZoneSelected: (zone) => setState(() => _selectedZone = zone),
              ),
            ),

            if (_selectedZone.isNotEmpty) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Выбрана зона: $_selectedZone',
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.accent2),
                ),
              ),
            ],

            const SizedBox(height: 20),
            const Text(
              'ОЩУЩЕНИЯ',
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
              children: _sensations.map((s) {
                final isSelected = _selectedSensations.contains(s.$2);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (isSelected) {
                      _selectedSensations.remove(s.$2);
                    } else {
                      _selectedSensations.add(s.$2);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.accent.withOpacity(0.2)
                          : AppTheme.surface2,
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.accent2
                            : AppTheme.border,
                        width: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${s.$1} ${s.$2}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected
                            ? AppTheme.accent2
                            : AppTheme.textMuted,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            TextField(
              controller: _descController,
              maxLines: 3,
              style: const TextStyle(
                  fontSize: 14, color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Опиши своими словами...',
              ),
            ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _canProceed() ? _proceed : null,
              child: const Text('Дальше'),
            ),
          ],
        ),
      ),
    );
  }

  bool _canProceed() =>
      _selectedZone.isNotEmpty ||
      _selectedSensations.isNotEmpty ||
      _descController.text.trim().isNotEmpty;

  void _proceed() {
    context.read<SessionBloc>().add(SessionBodySelected(
          _selectedZone,
          _selectedSensations.toList(),
          _descController.text.trim(),
        ));
  }
}

class _ProgressDots extends StatelessWidget {
  final int current;
  const _ProgressDots({required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < current
                ? AppTheme.textDim
                : i == current
                    ? AppTheme.accent
                    : AppTheme.surface2,
            border: Border.all(color: AppTheme.border, width: 0.5),
          ),
        ),
      ),
    );
  }
}
