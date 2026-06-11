import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../session/bloc/session_bloc.dart';
import '../../../core/theme/app_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send(BuildContext context, String text) {
    if (text.trim().isEmpty) return;
    _inputController.clear();
    context.read<SessionBloc>().add(SessionMessageSent(text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Шаг 3 — Диалог'),
        leading: const SizedBox(),
        actions: [
          TextButton(
            onPressed: () =>
                context.read<SessionBloc>().add(SessionFinishForced()),
            child: const Text(
              'Завершить',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
      body: BlocConsumer<SessionBloc, SessionState>(
        listener: (context, state) {},
        builder: (context, state) {
          return Column(
            children: [
              // Progress
              _buildProgressDots(),

              // Messages
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: state.chatMessages.length +
                      (state.isLoading ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (state.isLoading && i == 0) {
                      return _TypingIndicator();
                    }
                    final msgIndex = state.isLoading ? i - 1 : i;
                    final msg = state.chatMessages[
                        state.chatMessages.length - 1 - msgIndex];
                    // Show "Показать спектр" only after the latest bot message
                    final isLatestBotMsg = msg.isBot && msgIndex == 0;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MessageBubble(isBot: msg.isBot, text: msg.text),
                        if (isLatestBotMsg && !state.isLoading)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: GestureDetector(
                              onTap: () => context
                                  .read<SessionBloc>()
                                  .add(SessionFinishForced()),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.accent.withOpacity(0.12),
                                  border: Border.all(
                                      color: AppTheme.accent.withOpacity(0.4),
                                      width: 0.5),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.auto_awesome_rounded,
                                        size: 13, color: AppTheme.accent),
                                    SizedBox(width: 5),
                                    Text(
                                      'Показать спектр',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.accent),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),

              // Option chips
              if (state.currentOptions.isNotEmpty && !state.isLoading)
                _OptionChips(
                  options: state.currentOptions,
                  onTap: (opt) => _send(context, opt),
                ),

              // Error
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.red.withOpacity(0.3), width: 0.5),
                    ),
                    child: Text(
                      state.error!,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFFE07A6A)),
                    ),
                  ),
                ),

              // Input bar
              _InputBar(
                controller: _inputController,
                isLoading: state.isLoading,
                onSend: (text) => _send(context, text),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProgressDots() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (i) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < 2
                  ? AppTheme.textDim
                  : i == 2
                      ? AppTheme.accent
                      : AppTheme.surface2,
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
          );
        }),
      ),
    );
  }
}

class _MessageBubble extends StatefulWidget {
  final bool isBot;
  final String text;

  const _MessageBubble({required this.isBot, required this.text});

  @override
  State<_MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<_MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        duration: const Duration(milliseconds: 300), vsync: this);
    _scale = Tween(begin: 0.92, end: 1.0)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _fade = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeIn));

    // Slight delay for bot messages
    if (widget.isBot) {
      Future.delayed(const Duration(milliseconds: 80), () {
        if (mounted) _anim.forward();
      });
    } else {
      _anim.forward();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        alignment:
            widget.isBot ? Alignment.centerLeft : Alignment.centerRight,
        child: Align(
          alignment:
              widget.isBot ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: widget.isBot
                  ? AppTheme.surface2
                  : AppTheme.accent.withOpacity(0.28),
              border: Border.all(
                color: widget.isBot
                    ? AppTheme.border
                    : AppTheme.accent.withOpacity(0.4),
                width: 0.5,
              ),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft:
                    Radius.circular(widget.isBot ? 4 : 16),
                bottomRight:
                    Radius.circular(widget.isBot ? 16 : 4),
              ),
            ),
            child: Text(
              widget.text,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textPrimary,
                height: 1.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (i) => AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      )..repeat(reverse: true, period: Duration(milliseconds: 1200 + i * 200)),
    );
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 200), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface2,
          border: Border.all(color: AppTheme.border, width: 0.5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return AnimatedBuilder(
              animation: _controllers[i],
              builder: (_, __) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accent.withOpacity(
                      0.4 + 0.6 * _controllers[i].value),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _OptionChips extends StatelessWidget {
  final List<String> options;
  final ValueChanged<String> onTap;

  const _OptionChips({required this.options, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: options.map((opt) {
          return GestureDetector(
            onTap: () => onTap(opt),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final ValueChanged<String> onSend;

  const _InputBar({
    required this.controller,
    required this.isLoading,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + bottomPadding),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: !isLoading,
              maxLines: 4,
              minLines: 1,
              style:
                  const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Напиши или выбери ответ...',
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide:
                        const BorderSide(color: AppTheme.border, width: 0.5)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide:
                        const BorderSide(color: AppTheme.border, width: 0.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                        color: AppTheme.accent, width: 1)),
              ),
              onSubmitted: (v) => onSend(v),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: isLoading ? null : () => onSend(controller.text),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isLoading
                    ? AppTheme.textDim
                    : AppTheme.accent,
              ),
              child: isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(11),
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send_rounded,
                      color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
