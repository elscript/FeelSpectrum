import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/screens/auth_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/session/bloc/session_bloc.dart';
import 'features/session/screens/body_screen.dart';
import 'features/session/screens/context_screen.dart';
import 'features/chat/screens/chat_screen.dart';
import 'features/result/screens/result_screen.dart';

class AppRouter extends StatefulWidget {
  const AppRouter({super.key});

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listener: (context, state) {
        final nav = _navigatorKey.currentState;
        if (nav == null) return;

        switch (state.step) {
          case SessionStep.body:
            nav.popUntil((r) => r.isFirst);
          case SessionStep.context:
            nav.push(_route(const ContextScreen()));
          case SessionStep.chat:
            nav.push(_route(const ChatScreen()));
          case SessionStep.result:
            nav.push(_route(const ResultScreen()));
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is AuthInitial || authState is AuthLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (authState is AuthUnauthenticated || authState is AuthFailure) {
            return const AuthScreen();
          }

          // AuthAuthenticated
          return Navigator(
            key: _navigatorKey,
            onGenerateRoute: (settings) => _route(const HomeScreen()),
          );
        },
      ),
    );
  }

  PageRoute _route(Widget page) => PageRouteBuilder(
        pageBuilder: (_, animation, __) => page,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeIn),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 280),
      );
}
